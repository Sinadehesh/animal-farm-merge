# Merge Keeper Bloom · Opal 0.12

![Opal story scene](Opal/Merge-Keeper-Bloom-Opal-Story.jpg)

Open [Orchard/project.godot](Orchard/project.godot) in Godot 4.8 and press **F5**. To see the new character scenes, choose **Garden Tour → Cast → Mae → My story**. Advance twice to watch the handoff.

- [Game guide and build instructions](Orchard/README.md)
- [Android and Linux previews, original source archive, and offline gallery](Opal/)
- [Gameplay video](Opal/Merge-Keeper-Bloom-Opal.mp4) and [character preview](Opal/Merge-Keeper-Bloom-Opal.jpg)
- [Blender and Godot asset tools](Atelier/) and [verification notes](Orchard/REBUILD.md)

## Restore the downloads

From the root of a checkout of this branch, run the following command with Python 3.8 or newer. It works offline and verifies each file against the original SHA-256 checksum.

```sh
python3 Opal/restore.py
```

To restore just one item, append `android`, `linux`, `source` or `gallery`. The files appear inside the Opal folder. The source is also checked in directly under Orchard and Atelier. The checkout retains the Web export preset from the previous branch alongside the Opal presets.

This branch keeps the original web game at the repository root. The Opal project runs from Orchard.
