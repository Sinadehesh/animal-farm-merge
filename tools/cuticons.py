"""Cut a sheet of icons on flat magenta into one picture each, by name.

Usage:
    python3 tools/cuticons.py <sheet> <out_dir> <name1> <name2> ... [--size 256] [--join] [--clean]

Names go in reading order: the top row left to right, then the next row. A name
of '-' skips that icon (a sheet that draws one twice). The background goes by its
colour (the median of the sheet's border), with soft edges, and the magenta mixed
into the rim is taken back out, like tools/cutprops.py. Small bits (sparkles, a
puff of smoke) go with the nearest big shape. Each icon is cropped to itself with
a small margin and made at most --size px on its longer side, as .webp.
With --clean (people's faces), patches of a magenta background caught inside a drawing
(between curls: close to its colour) go see-through too, and strong magenta-purple is taken
out everywhere, not only in the soft rim.
"""
import os
import sys
from collections import deque

import numpy as np
from PIL import Image

LOW, HIGH = 30, 90  # colour distance from the background: under LOW see-through, over HIGH solid
PAD = 6


def label(solid):
    """Each separate shape: a label per pixel (0 = none) and each label's pixel count."""
    h, w = solid.shape
    lab = np.zeros((h, w), np.int32)
    sizes = [0]
    for sy, sx in zip(*np.nonzero(solid)):
        if lab[sy, sx]:
            continue
        sizes.append(0)
        n = len(sizes) - 1
        lab[sy, sx] = n
        todo = deque([(sy, sx)])
        while todo:
            y, x = todo.popleft()
            sizes[n] += 1
            for yy, xx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                if 0 <= yy < h and 0 <= xx < w and solid[yy, xx] and not lab[yy, xx]:
                    lab[yy, xx] = n
                    todo.append((yy, xx))
    return lab, sizes


def main():
    args = sys.argv[1:]
    size = 256
    join = '--join' in args
    if join:
        args.remove('--join')
    clean = '--clean' in args
    if clean:
        args.remove('--clean')
    if '--size' in args:
        i = args.index('--size')
        size = int(args[i + 1])
        del args[i:i + 2]
    src, out, names = args[0], args[1], args[2:]
    os.makedirs(out, exist_ok=True)
    img = Image.open(src).convert('RGB')
    rgb = np.asarray(img).astype(float)
    edge = np.concatenate([rgb[:6].reshape(-1, 3), rgb[-6:].reshape(-1, 3), rgb[:, :6].reshape(-1, 3), rgb[:, -6:].reshape(-1, 3)])
    paper = np.median(edge, axis=0)
    alpha = np.clip((np.sqrt(((rgb - paper) ** 2).sum(-1)) - LOW) / (HIGH - LOW), 0, 1)
    # Inside an icon's outline it's solid, even where it's drawn near the background's colour (a
    # pink scroll on magenta): only what joins the sheet's border through near-magenta is background.
    outside = np.zeros(alpha.shape, bool)
    near = alpha < 1
    todo = deque()
    h, w = alpha.shape
    for y in range(h):
        for x in (0, w - 1):
            if near[y, x] and not outside[y, x]:
                outside[y, x] = True
                todo.append((y, x))
    for x in range(w):
        for y in (0, h - 1):
            if near[y, x] and not outside[y, x]:
                outside[y, x] = True
                todo.append((y, x))
    while todo:
        y, x = todo.popleft()
        for yy, xx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
            if 0 <= yy < h and 0 <= xx < w and near[yy, xx] and not outside[yy, xx]:
                outside[yy, xx] = True
                todo.append((yy, xx))
    inside_alpha = 1.0
    if clean and paper.max() - paper.min() > 100:
        # Patches of the background shut in by the drawing (between curls): only what is
        # almost exactly its colour, in patches big enough not to be a highlight.
        dist = np.sqrt(((rgb - paper) ** 2).sum(-1))
        pocket = ~outside & (dist < 36)
        lab, sizes = label(pocket)
        big = np.isin(lab, [i for i, n in enumerate(sizes) if i and n >= 12])
        inside_alpha = np.where(big, alpha, 1.0)
    alpha = np.where(outside, alpha, inside_alpha)
    fg = np.clip(paper + (rgb - paper) / np.maximum(alpha, 0.2)[..., None], 0, 255)
    # The magenta left in the rim (outline, soft edges): out of magenta-purple pixels only.
    hue = np.asarray(Image.fromarray(fg.astype(np.uint8)).convert('HSV'))[..., 0] * (360 / 255)
    spill = np.minimum(fg[..., 0], fg[..., 2]) - fg[..., 1]
    # With --clean, anywhere: strong magenta-purple in a face is the background showing through.
    near_edge = (alpha < 1) | (clean & (spill > 25))
    fix = near_edge & (spill > 0) & (hue >= 285) & (hue <= 335)
    fg[..., 0] = np.where(fix, fg[..., 0] - spill, fg[..., 0])
    fg[..., 2] = np.where(fix, fg[..., 2] - spill, fg[..., 2])

    step = 2
    small = alpha[::step, ::step] > 0.5
    lab, sizes = label(small)
    big_n = max(sizes)
    big = [i for i, s in enumerate(sizes) if i and s >= 0.08 * big_n]
    bits = [i for i, s in enumerate(sizes) if i and 6 <= s < 0.08 * big_n]
    # With --join, big shapes close together are one icon (a letter torn in two): joined when
    # their boxes come within 2% of the sheet of each other.
    box = {i: (lambda p: (p[:, 0].min(), p[:, 1].min(), p[:, 0].max(), p[:, 1].max()))(np.argwhere(lab == i)) for i in big}
    near = 0.02 * max(lab.shape)
    root = {i: i for i in big}
    find = lambda i: i if root[i] == i else find(root[i])
    for a in big:
        for b in big:
            if join and a < b and max(box[a][0] - box[b][2], box[b][0] - box[a][2], box[a][1] - box[b][3], box[b][1] - box[a][3]) < near:
                root[find(b)] = find(a)
    for i in big:
        if find(i) != i:
            lab[lab == i] = find(i)
            sizes[find(i)] += sizes[i]
    big = [i for i in big if find(i) == i]
    mid = {i: np.argwhere(lab == i).mean(0) for i in big + bits}
    owner = {i: i for i in big}
    for b in bits:  # each bit goes with the nearest big shape (by their nearest pixels)
        pts = np.argwhere(lab == b)
        owner[b] = min(big, key=lambda i: np.min(np.abs(np.argwhere(lab == i)[::7, None, :] - pts[None, ::3, :]).sum(-1)))
    # Reading order: rows by the shapes' middles, then left to right.
    big.sort(key=lambda i: mid[i][0])
    rows, row = [], [big[0]]
    for i in big[1:]:
        if mid[i][0] - np.mean([mid[j][0] for j in row]) > 0.5 * np.sqrt(sizes[i]):
            rows.append(row)
            row = [i]
        else:
            row.append(i)
    rows.append(row)
    order = [i for r in rows for i in sorted(r, key=lambda j: mid[j][1])]
    if len(order) != len(names):
        sys.exit(f'{src}: {len(order)} icons found, {len(names)} names given')
    for name, i in zip(names, order):
        if name == '-':
            continue
        mine = np.isin(lab, [k for k, o in owner.items() if o == i])
        for _ in range(2):  # a little grown, to keep the soft edge
            p = np.pad(mine, 1)
            mine = p[1:-1, 1:-1] | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
        mask = np.repeat(np.repeat(mine, step, 0), step, 1)[:alpha.shape[0], :alpha.shape[1]]
        a = alpha * mask
        ys, xs = np.nonzero(a > 0.15)
        y0, y1, x0, x1 = max(0, ys.min() - PAD), min(a.shape[0], ys.max() + PAD + 1), max(0, xs.min() - PAD), min(a.shape[1], xs.max() + PAD + 1)
        icon = Image.fromarray(np.dstack([fg, a * 255])[y0:y1, x0:x1].round().astype(np.uint8), 'RGBA')
        k = size / max(icon.size)
        if k < 1:
            icon = icon.resize((round(icon.width * k), round(icon.height * k)), Image.LANCZOS)
        path = os.path.join(out, name + '.webp')
        icon.save(path, 'WEBP', quality=88, method=6)
        print(f'  {path} {icon.size[0]}x{icon.size[1]} {os.path.getsize(path) // 1024} KB')


if __name__ == '__main__':
    main()
