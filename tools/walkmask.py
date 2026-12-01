"""Find where the farmer can stand on each plot picture: paths, grass and floor,
not water, buildings, trees, fences or bales.

Usage:
    python tools/walkmask.py [preview_dir] [--only plot,plot] [--ways ways.json]

--only: just those plots (their lines only). --ways: a JSON file {plot: [ways]} used
in place of WAYS below for those plots, to try ways out before writing them in.

Prints the PLOT_WALK table to paste into game.js. Each plot becomes a 100 x 100
grid over its picture (1% across by 1% down), each cell one of:
    0 blocked, 1 grass, 2 path or floor, 3 not part of the picture (the meadow).
The cells are packed four to a byte, first cell in the top bits, and the bytes
are base64-encoded. With a preview_dir, the cells she can stand on are tinted
pink on a copy of each picture there (wm_<plot>.png), to check by eye.

The colours pick out the ground (never water, which can read as path); BLOCK
lists, in % of the picture, the bits the colours get wrong (a fenced run, sacks
on a barn floor, benches and barrels on a square). Add a new plot's
PLOT_SHAPE (from game.js) to SHAPE, run it, and look at its preview. WAYS adds
the ways she walks that the colours miss (in from the meadow, between two patches
of ground); they show cyan on the preview. The
pictures are the ones assets.js names, brightened (tools/brighten.py); their
colours are judged as they were before that.
"""
import base64
import json
import re
import sys
from collections import deque

import numpy as np
from PIL import Image, ImageDraw

from brighten import ungrade

# From game.js: the ground diamond's middle (% across, % down), its width (% of
# the picture's) and the picture's height over width.
SHAPE = {
    'barnyard': [50, 53, 97.5, 0.759], 'henhouse': [50, 54, 97.5, 0.72],
    'bigbarn': [50, 58, 97.2, 0.852], 'fieldgate': [50, 52, 97.8, 0.609],
    'town': [50, 50, 95, 0.614], 'market': [50, 52, 117, 1.558],
    'berryrows': [50, 50.8, 97.7, 0.606], 'orchard': [49.8, 50.4, 97.4, 0.599], 'meadow': [49.8, 50.9, 97.7, 0.611],
    'stables': [49.9, 51.5, 97.8, 0.617], 'windmill': [50, 51.3, 97.7, 0.615], 'leafpiles': [50, 51.4, 97.7, 0.617],
    'mushrooms': [50.2, 51.8, 90.8, 0.573], 'muddyshore': [50, 50.8, 97.7, 0.607], 'lilypond': [50, 51.7, 97.7, 0.615],
    'boatdock': [50.2, 50.4, 98.2, 0.604], 'gardengate': [50, 51.8, 97.6, 0.616], 'compostbins': [50, 51.3, 96.7, 0.613],
    'rosearch': [50, 51.9, 96.4, 0.609], 'greenhouse': [50, 51.8, 96.4, 0.609],
}
NO_DIAMOND = {'market'}  # not a square plot: its whole picture is ground
INDOORS = {'bigbarn'}
ALL_GROUND = {'town'}  # its cobbles are too busy for the colour test: all its ground counts, less BLOCK
BRICK = {'rosearch'}  # red brick paths count as path too
BLOCK = {
    'barnyard': [[[15, 46], [26, 46], [26, 57], [15, 57]], [[43, 28], [49, 28], [49, 39], [43, 39]]],  # a hay bale, the barn door
    'henhouse': [[[46, 30], [62, 18], [98, 52], [86, 58], [70, 57], [58, 52], [46, 44]]],  # the chicken run
    'bigbarn': [[[40, 24], [52, 22], [56, 35], [50, 48], [40, 44]],  # the grain sacks
                [[29, 66], [53, 66], [53, 92], [29, 92]], [[50, 70], [61, 70], [61, 86], [50, 86]],  # the workbench, a barrel
                [[15, 61], [20, 61], [20, 71], [15, 71]], [[60, 66], [66, 66], [66, 78], [60, 78]], [[63, 51], [69, 51], [69, 59], [63, 59]],  # lanterns
                [[72, 44], [80, 44], [75.5, 71.5], [69.5, 68.5]]],  # the right-hand ladder (its floor between the rails reads as floor)
    'market': [  # the store, stalls, fountain and well (pale stone and canvas read as path)
        [[36, 0], [64, 0], [66, 22], [56, 27], [42, 27], [34, 20]], [[8, 13], [30, 15], [31, 34], [20, 37], [9, 30]],
        [[69, 14], [90, 18], [91, 34], [80, 37], [70, 30]], [[33, 39], [50, 34], [67, 41], [67, 55], [50, 61], [33, 55]],
        [[5, 40], [30, 42], [32, 58], [18, 60], [6, 55]], [[70, 40], [95, 43], [95, 57], [80, 60], [70, 54]],
        [[26, 63], [42, 65], [42, 82], [34, 84], [26, 80]], [[55, 60], [84, 63], [84, 79], [68, 82], [55, 78]],
        [[29, 23], [39, 23], [39, 34], [29, 34]], [[25, 66], [43, 66], [43, 85], [25, 85]],  # the telescope, the well
        [[74, 69], [84, 69], [84, 80], [74, 80]], [[67, 49], [79, 49], [79, 58], [67, 58]],  # the sign board, the chest
    ],
    # The new plots: where white or pale things read as path.
    'windmill': [[[40, 21], [59, 21], [59, 58], [40, 58]], [[53, 33], [67, 33], [67, 60], [53, 60]]],  # the mill, its bakery
    'gardengate': [[[15, 48], [36, 36], [37, 45], [17, 63]], [[40, 20], [67, 6], [67, 20], [48, 40]],  # the picket fence
                   [[69, 24], [78, 24], [78, 40], [69, 40]], [[61, 41], [68, 41], [68, 55], [61, 55]]],  # the beehive, the bird bath
    'berryrows': [[[13, 32], [25, 32], [25, 46], [13, 46]], [[57, 47], [72, 47], [72, 72], [57, 72]],  # the cold frame, the stand
                  [[55, 63], [67, 63], [67, 77], [55, 77]]],  # its baskets
    'orchard': [[[75, 37], [94, 37], [94, 56], [75, 56]],  # the beehives
                [[8, 15], [28, 15], [28, 48], [8, 48]], [[30, 10], [44, 10], [44, 32], [30, 32]], [[41, 2], [56, 2], [56, 24], [41, 24]],
                [[54, 14], [67, 14], [67, 40], [54, 40]], [[42, 27], [56, 27], [56, 48], [42, 48]], [[29, 44], [44, 44], [44, 68], [29, 68]],
                [[42, 57], [56, 57], [56, 82], [42, 82]]],  # the trees
    'meadow': [[[14, 35], [34, 18], [51, 33], [33, 55]], [[64, 42], [80, 32], [96, 46], [80, 60]]],  # the sheep pen, the vegetable beds
    'stables': [[[59, 48], [77, 30], [99, 49], [76, 69]], [[57, 27], [69, 27], [69, 38], [57, 38]],  # the paddock, the trough
                [[49, 36], [60, 36], [60, 49], [49, 49]], [[24, 54], [33, 54], [33, 64], [24, 64]]],  # the tack rack, the mounting block
    'muddyshore': [[[26, 46], [37, 46], [37, 64], [26, 64]]],  # the canoe
    'greenhouse': [[[14, 30], [24, 20], [45, 3], [56, 17], [56, 55], [48, 56], [40, 63], [30, 66], [14, 56]]],  # its glass reads as path
    'rosearch': [[[2, 46], [25, 22], [30, 26], [30, 31], [20, 33], [8, 47], [5, 52], [2, 52]],  # the hedges (green, like the lawn)
                 [[4, 44], [10, 42], [21, 52], [21, 62], [17, 62], [4, 52]], [[28, 46], [38, 40], [46, 44], [47, 58], [40, 63], [28, 56]],
                 [[35, 8], [42, 3], [44, 10], [38, 20], [35, 17]], [[52, 22], [62, 12], [75, 18], [75, 30], [62, 38], [52, 34]],
                 [[74, 40], [82, 33], [87, 36], [86, 48], [83, 62], [74, 58]], [[47, 66], [56, 58], [64, 60], [75, 58], [75, 68], [60, 76], [47, 74]],
                 [[53, 38], [67, 38], [67, 56], [53, 56]], [[16, 34], [26, 34], [26, 47], [16, 47]],  # the fountain, the bench
                 [[37, 22], [37, 6], [45, 2], [53, 6], [53, 24], [46, 27]]],  # the rose arch
    'town': [  # the houses, the fountain, the stage, the notice board, the dock and canal
        [[26, 6], [45, 6], [46, 40], [36, 42], [26, 36]], [[44, 41], [56, 41], [56, 57.5], [44, 57.5]],
        [[51, 15], [61, 15], [61, 30], [51, 30]], [[53, 33], [61, 33], [61, 48], [53, 48]],
        [[57, 52], [78, 52], [78, 76], [62, 78], [57, 70]], [[24, 47], [42, 47], [42, 66], [24, 66]],
        [[22, 64], [47, 72], [47, 88], [22, 78]], [[9, 23], [28, 23], [29, 50], [9, 50]], [[67, 22], [88, 22], [88, 50], [67, 50]],
        # and the things standing on the square: benches, flower barrels, poles, lamps, troughs, sawhorses, the fences
        [[40.5, 45.5], [46, 45.5], [46, 50.5], [40.5, 50.5]], [[39.5, 52.5], [45, 52.5], [45, 59], [39.5, 59]],
        [[44.5, 57], [50, 57], [50, 63], [44.5, 63]], [[39, 48], [42.5, 48], [42.5, 54], [39, 54]],
        [[46, 41], [49, 41], [49, 47], [46, 47]], [[49, 59], [52, 59], [52, 64.5], [49, 64.5]],
        [[38, 42], [40, 42], [40, 56], [38, 56]], [[49, 32], [51, 32], [51, 45], [49, 45]], [[49.5, 19], [53, 19], [53, 32], [49.5, 32]],
        [[60.5, 40.5], [63.5, 40.5], [63.5, 54.5], [60.5, 54.5]], [[57.5, 51.5], [61, 51.5], [61, 57.5], [57.5, 57.5]],
        [[63.5, 34], [69.5, 34], [69.5, 46], [63.5, 46]], [[75, 48], [79.5, 48], [79.5, 54], [75, 54]], [[87.5, 45], [93, 45], [93, 51], [87.5, 51]],
        [[84.5, 61], [84.5, 52], [96, 44], [97, 46], [97, 53], [87, 61.5]],
        [[14.5, 52], [18, 52], [18, 59.5], [14.5, 59.5]], [[18.5, 50.5], [22.5, 50.5], [22.5, 57], [18.5, 57]],
        [[25.5, 62], [30, 62], [30, 70], [25.5, 70]], [[38.8, 64.5], [44.5, 64.5], [44.5, 72.5], [38.8, 72.5]],
        [[55.8, 65.5], [60.5, 65.5], [60.5, 74], [55.8, 74]], [[61.5, 68], [72.5, 68], [72.5, 79], [61.5, 79]],
        [[42, 4], [54, 4], [54, 27], [42, 27]], [[45, 74], [57, 74], [57, 92], [45, 92]], [[1, 37], [8, 37], [8, 52], [1, 52]], [[92, 36], [99, 36], [99, 53], [92, 53]],  # trees
        [[6, 46], [13, 46], [13, 55], [6, 55]], [[59, 23], [62, 23], [62, 30], [59, 30]], [[51, 15], [61, 15], [61, 33], [51, 33]],  # logs, a pot, the stage's step
    ],
}
# The town's square is too crowded (benches, lamps, barrels, a fountain) for the colours: there,
# only these lanes over its cobbles count, each [width, points] in % of the picture. The lanes
# run out past the picture's edge, onto the meadow, so the townsfolk can walk round between them.
LANES = {
    'town': [
        [4, [(0.5, 53), (5, 56), (13, 61.5), (20, 60), (25, 55.5), (31, 48), (36, 44), (41, 40)]],  # the west road, past the carpenter's
        [3, [(41, 40), (45, 36.5), (49, 34), (55, 33), (61, 31.5), (66, 27.5), (72, 23), (75, 20)]],  # under the town hall and the stage, out north-east
        [3.5, [(41, 63), (47, 64.5), (53, 66), (55, 70), (55.5, 74), (56.5, 79), (58.5, 84), (61, 90)]],  # the south road, past the flower shop
        [3, [(47, 64.5), (45.5, 69)]],  # the fish shop's door
        [3.5, [(64, 50), (66, 51), (72, 54.5), (79, 57), (84, 60.5), (88, 65), (92, 69)]],  # the east road, under the ranch
        [3, [(72, 54.5), (71, 50)]],  # the ranch's door
        # (at first the meadow round the square is fog, so the roads join up on it: they brush a lamp and a flower barrel)
        [2.5, [(61, 31.5), (63, 37), (63.5, 44), (64, 50)]],  # past the ranch's fence, from the north lane to the east road
        [2.5, [(53, 66), (56.5, 60.5), (60.5, 57.5), (64, 50)]],  # past the flower shop's corner, from the south road to the east road
    ],
}
# Ways she walks that the colours miss, so each plot's ground joins up with the meadow and the
# dirt paths round it, and its patches with each other: each [width, points, kind] in % of the
# picture (kind 2 path, 1 grass), run out past the picture's edge where it meets the meadow.
# Never through a fence, wall, hedge, building, tree, water or anything standing up.
WAYS = {
    'barnyard': [
        [4.5, [(31, 61), (27.5, 65.5), (25.7, 69.5), (22, 77)], 2],  # the cobbled path out between the two fences, to the meadow
        [4, [(38, 51.5), (44, 53.6), (48, 58.2), (53, 59.2), (57.5, 56)], 2],  # across the yard below the pump: its two halves
        [5.2, [(61.5, 57.5), (62.1, 62.2), (72.05, 70.7)], 2],  # onto the bridge's head, between its railings, along its deck
        [4, [(72.05, 70.7), (74.4, 74.9), (76, 78.2)], 2],  # off the bridge, down the dirt path to the meadow
        [4.5, [(33.5, 86.5), (38.5, 90.5), (43, 94)], 1],  # the grass outside the stream's bank, where three jobs are done
    ],
    'henhouse': [
        [4.5, [(13, 51.5), (8.5, 47.5), (4, 44)], 2],  # the lower-left cobbled path, on out over the edge to the meadow, below the berry bush
        [4, [(30.6, 75), (29.4, 81.5)], 1],  # a short step over the grass edge to the meadow strip where the perch is fixed
        [4.5, [(47.5, 85), (44.5, 90.5), (44.5, 95)], 2],  # the bottom cobbles, on out onto the meadow below
    ],
    'bigbarn': [
        [4.5, [(29.5, 62.5), (28.5, 68.5), (24.5, 74), (22, 79)], 2],  # out of the barn's open front, left: the floorboards between the lantern and the workbench, onto the grass
        [4, [(-1, 38), (-1, 49)], 1],  # just outside the barn's back-left corner post: the hen-house lawn on to the meadow
        [3.5, [(59.5, 64.8), (67.45, 65.6), (67.65, 71.5), (73.5, 74.3), (77.5, 76.8), (79, 79)], 2],  # out of the open front, right: from the rug, between the two lanterns and the ladder's foot, under neither, onto the meadow
        [4.5, [(31, 59.5), (36, 58), (48, 58), (60.5, 61.5)], 2],  # across the upper half of the rug, between the two ways out
    ],
    'orchard': [
        [5, [(76.5, 55.5), (80, 60.5), (83, 64)], 2],  # the bottom-right dirt path's way out: down its stepping stones over the edge to the meadow
        [4.5, [(19.5, 70), (23.5, 66.3), (27.3, 61.8)], 2],  # the bottom-left dirt path with stepping stones, from the meadow up into the orchard (short of the apple tree's leaves)
    ],
    'leafpiles': [
        [4, [(26.5, 75.5), (31, 71), (35.5, 68), (41, 67), (46, 67.5), (50, 69.5), (55, 73), (59.5, 76.5), (62.5, 78.8)], 2],  # the plot's dirt path with its stepping stones (the colours missed it), from the meadow at the lower left to the stones at its lower-right end
    ],
    'meadow': [
        [4, [(51.5, 30.5), (56.2, 37)], 1],  # across the strip of long grass between the top lawn's dirt patch and the road down from the gate
    ],
    'berryrows': [
        [4, [(58.5, 79.5), (57.5, 86), (53.5, 91.5), (48.5, 97)], 1],  # from the stepping stones below the stand's basket, over the grass verge and out onto the meadow at the bottom corner
    ],
    'mushrooms': [
        [4.5, [(34.5, 67.5), (30.5, 74), (27, 80)], 2],  # the front dirt path's own way out, over its three stepping stones onto the meadow
        [4, [(48.5, 68), (53, 71.5), (57.5, 75)], 2],  # over the flat stepping stones joining the front dirt path's two halves
        [4, [(52, 66.5), (54.5, 61.5), (55.5, 55.5), (58, 50)], 2],  # up the stepping stones and the flat slab, between the mossy log and the fungus log, into the clearing
        [4, [(50.5, 35.5), (51.5, 38.5), (53.5, 41)], 2],  # up the stepping stones to the fairy door's doorstep (not the door)
    ],
    'muddyshore': [
        [4, [(50.5, 52.5), (53.5, 48.5), (55, 44.5)], 2],  # from the mud below the dock up the pebble beach onto the dock's last planks (the colours took the beach for water)
    ],
    'windmill': [
        [3.5, [(36.8, 49.5), (38.3, 52.3), (38.95, 53.7), (39.7, 56), (40.6, 59.5)], 2],  # through the grass gap between the last lavender bush and the flower pot at the mill's base, onto the dirt path at the door (narrow: it brushes the lavender's tips; the only way between the left yard and the front)
        [3.5, [(70.45, 61), (70.6, 63.8), (70.65, 66.2), (70.8, 68.4)], 2],  # down the painted dirt path between the hay cart's back and the lavender bush, to the grass at the lower-right edge
    ],
    'lilypond': [
        [4.5, [(22.5, 40), (16, 37)], 1],  # left way out: from the sandy patch by the irises over the open lawn and the plain grass edge to the meadow
        [4.5, [(85, 47.5), (91, 41.5)], 1],  # right way out: from below the bridge's right end over the lawn verge to the meadow
        [4.5, [(85, 50), (84.5, 55.5), (81.5, 61)], 2],  # the dirt ring path's bend from its right arm into its lower arm (the colours broke it there)
        [4, [(45, 86), (44.5, 93)], 1],  # from the bottom dirt path, a step over the grass verge to the meadow below
    ],
    'boatdock': [
        [3.5, [(21, 10.5), (23.5, 4.5), (25.2, 1.5)], 1],  # beside the boathouse: from the grassy pocket left of it past the roof's eave to the open meadow (grass the lily pond's colours missed)
        [3.5, [(21, 60.3), (15.8, 60.5)], 1],  # the grass strip between the sand patch and the stepping stones, round the rowboat once it's down
        [3.5, [(11.5, 58.8), (8.5, 59.9), (5.5, 60.5)], 1],  # the beach's bottom-left grass rim, below the canoe rack's leg, out to the meadow
        [4, [(56.5, 80.5), (62, 82.5), (67, 84.5)], 2],  # the stepping-stone path's own way out over the bottom-right edge to the meadow
    ],
    'gardengate': [
        [4.5, [(35.5, 65.2), (29.5, 69), (25.5, 71.9), (21, 75)], 2],  # the main dirt path's own way out at the lower left, kept clear of the fence's flower bed, to the meadow
        [3.5, [(57, 56.8), (62.5, 60.3), (67.05, 57.75), (70.5, 56), (72.5, 49)], 1],  # across the lawn below the birdbath, between its base and the bench's back, to the bare earth before the tulips
    ],
    'greenhouse': [
        [3.5, [(62.29, 63.8), (66, 60.55)], 2],  # the strip of yard floor between the small raised bed and the long brick bed: the only gap between the walled yard and the front (narrow: she passes close to both beds)
    ],
    'rosearch': [
        [4, [(72.6, 38.2), (77.7, 33.9), (81.2, 31)], 2],  # the upper-right brick path's way out, between the top hedge's end and the small right hedge, to the meadow
        [3.5, [(66.6, 77.95), (72.41, 77.95), (76.92, 73.33), (77.9, 69)], 1],  # from the love seat's dirt patch along the lawn rim under the lower hedge's end, up onto the lower-right bricks
        [4, [(70.1, 57.2), (74.85, 62.05), (77.1, 64.2)], 2],  # down the lower-right brick path from the fountain plaza (the colours and the hedge's BLOCK had cut it off)
        [4, [(47.6, 96.7), (50.5, 97), (53.4, 96.7)], 1],  # on the meadow just below the bottom corner, joining the two strips of meadow outside it
    ],
}
W = 400  # the size the colours are judged at


def box_mean(a, k):
    r = k // 2
    c = np.pad(np.pad(a, r, mode='edge').cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    h, w = a.shape
    return (c[k:k + h, k:k + w] - c[0:h, k:k + w] - c[k:k + h, 0:w] + c[0:h, 0:w]) / (k * k)


def grow(m, n=1):
    for _ in range(n):
        p = np.pad(m, 1)
        m = p[1:-1, 1:-1] | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    return m


def shrink(m, n=1):
    return ~grow(~m, n)


def big_parts(m, least):
    """Only the patches of at least `least` cells."""
    seen = np.zeros(m.shape, bool)
    keep = np.zeros(m.shape, bool)
    h, w = m.shape
    for y, x in zip(*np.nonzero(m)):
        if seen[y, x]:
            continue
        part, q = [], deque([(y, x)])
        seen[y, x] = True
        while q:
            a, b = q.popleft()
            part.append((a, b))
            for c, d in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                if 0 <= c < h and 0 <= d < w and m[c, d] and not seen[c, d]:
                    seen[c, d] = True
                    q.append((c, d))
        if len(part) >= least:
            for a, b in part:
                keep[a, b] = True
    return keep


def draw_lanes(size, lanes, fill_of=lambda lane: 1):
    """Lanes [width, points, ...] (in % of the picture) drawn on a grid of `size`, each with fill_of(lane)."""
    w, hgt = size
    img = Image.new('L', size, 0)
    d = ImageDraw.Draw(img)
    for lane in lanes:
        width, pts, v = lane[0], lane[1], fill_of(lane)
        d.line([(x / 100 * w, y / 100 * hgt) for x, y in pts], fill=v, width=round(width / 100 * w), joint='curve')
        for x, y in pts:  # round ends
            r = width / 200 * w
            d.ellipse((x / 100 * w - r, y / 100 * hgt - r, x / 100 * w + r, y / 100 * hgt + r), fill=v)
    return np.asarray(img)


def plot_mask(name, ways=None):
    """(colours, where she may stand, the cells, the WAYS); ways: in place of WAYS[name]."""
    ax, ay, aw, _ = SHAPE[name]
    path = re.search(rf"\b{name}: '(assets/map/plots/[^']+)'", open('assets.js').read()).group(1)
    im = Image.open(path).convert('RGBA')
    hgt = round(W * im.height / im.width)
    px = np.asarray(im.resize((W, hgt), Image.LANCZOS))
    rgb, alpha = px[..., :3], px[..., 3] / 255
    drawn = ungrade(rgb.astype(float)).round().astype(np.uint8)  # the colours below were set before tools/brighten.py
    hsv = np.asarray(Image.fromarray(drawn).convert('HSV')).astype(float) / 255
    h, s, v = hsv[..., 0] * 360, hsv[..., 1], hsv[..., 2]
    sd = np.sqrt(np.maximum(box_mean(v * v, 5) - box_mean(v, 5) ** 2, 0))  # how busy it looks
    grass = (h > 60) & (h < 120) & (s > 0.3) & (v > 0.42) & (sd < 0.09)
    path = ((s < 0.28) & (v > 0.5) & (sd < 0.13)) | ((h > 22) & (h < 55) & (s > 0.15) & (s < 0.6) & (v > 0.55) & (sd < 0.1))
    if name in BRICK:
        path |= (h > 6) & (h < 25) & (s > 0.25) & (s < 0.6) & (v > 0.45) & (sd < 0.11)  # not the roses (redder, deeper)
    if name in INDOORS:  # floorboards and the rug
        path |= ((h > 18) & (h < 42) & (s > 0.35) & (v > 0.38) & (sd < 0.12)) | ((((h > 200) & (h < 250)) | (h < 10) | (h > 340)) & (s > 0.3))
    yy, xx = np.mgrid[0:hgt, 0:W]
    hw = aw / 100 * W / 2
    ground = np.abs(xx - ax / 100 * W) / hw + np.abs(yy - ay / 100 * hgt) / (hw * 0.6) <= 0.97
    if name in NO_DIAMOND:
        ground = np.ones_like(ground)
    stand = (np.ones_like(grass) if name in ALL_GROUND else grass | path) & (alpha > 0.9) & ground
    # (the town's pale cobbles read as water: its canal is in BLOCK instead)
    wet = grow((h > 165) & (h < 235) & (s > 0.12) & (v > 0.35), 8) if name not in INDOORS | ALL_GROUND else np.zeros_like(grass)
    stand &= ~wet  # never in water (pale water reads as path), nor at its very edge
    stand = big_parts(shrink(grow(stand), 3), 150)
    no = Image.new('L', (W, hgt), 0)
    for poly in BLOCK.get(name, []):
        ImageDraw.Draw(no).polygon([(x / 100 * W, y / 100 * hgt) for x, y in poly], fill=1)
    no = grow(np.asarray(no, bool), 2)  # with a little room round each
    stand = big_parts(stand & ~no, 30)
    if name in LANES:
        stand = draw_lanes((W, hgt), LANES[name]) > 0
        path = path | stand
    way = draw_lanes((W, hgt), WAYS.get(name, []) if ways is None else ways, lambda lane: lane[2])
    stand = stand | (way > 0)
    path = np.where(way == 2, True, np.where(way == 1, False, path))
    # Off the picture is meadow (3), except right by water or something in the way at its edge,
    # where standing would put her in the water or the thing.
    meadow = (alpha < 0.1) & ~grow(wet | no, 4) & ~stand
    cells = np.where(stand & path, 2, np.where(stand, 1, np.where(meadow, 3, 0))).astype(np.uint8)
    return rgb, stand, cells, way > 0


def grid(cells):
    """The cells at 100 x 100: each the commonest value under it."""
    hgt, w = cells.shape
    out = np.zeros((100, 100), np.uint8)
    for r in range(100):
        for c in range(100):
            patch = cells[r * hgt // 100:max(r * hgt // 100 + 1, (r + 1) * hgt // 100), c * w // 100:max(c * w // 100 + 1, (c + 1) * w // 100)]
            out[r, c] = np.bincount(patch.ravel(), minlength=4).argmax()
    return out


def pack(g):
    flat = g.ravel()
    data = bytes((flat[i] << 6) | (flat[i + 1] << 4) | (flat[i + 2] << 2) | flat[i + 3] for i in range(0, flat.size, 4))
    return base64.b64encode(data).decode()


def main():
    args, only, tried = sys.argv[1:], None, {}
    if '--only' in args:
        i = args.index('--only')
        only = args[i + 1].split(',')
        del args[i:i + 2]
    if '--ways' in args:
        i = args.index('--ways')
        tried = json.load(open(args[i + 1]))
        del args[i:i + 2]
    preview = args[0] if args else None
    lines = []
    for name in SHAPE:
        if only and name not in only:
            continue
        rgb, stand, cells, way = plot_mask(name, tried.get(name))
        lines.append(f"    {name}: '{pack(grid(cells))}',")
        if preview:
            tint = rgb.copy()
            tint[stand] = (tint[stand] * 0.4 + np.array([255, 0, 255]) * 0.6).astype(np.uint8)
            tint[way] = (rgb[way] * 0.4 + np.array([0, 230, 255]) * 0.6).astype(np.uint8)
            Image.fromarray(tint).save(f'{preview}/wm_{name}.png')
    if only:
        print('\n'.join(lines))
    else:
        print('const PLOT_WALK = {\n' + '\n'.join(lines) + '\n};')


if __name__ == '__main__':
    main()
