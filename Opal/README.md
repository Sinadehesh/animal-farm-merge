# Opal preview downloads

Keep the entire Opal folder together, including the parts directory. Open a terminal in this folder and run the command for the file you want. The script joins the parts, checks the SHA-256 digest and leaves the original parts in place. It needs Python 3.8 or newer with no extra packages.

| Download | Command | What to open |
| --- | --- | --- |
| Android preview | `python3 restore.py android` | `Merge-Keeper-Bloom-Opal.apk` |
| Linux x86-64 preview | `python3 restore.py linux` | Extract `Merge-Keeper-Bloom-Opal-Linux.zip` and run `./Preview.sh` inside the extracted folder |
| Original source archive | `python3 restore.py source` | Extract `Merge-Keeper-Bloom-Opal-Source.zip` and open `Orchard/project.godot` in Godot 4.8 |
| Offline gallery | `python3 restore.py gallery` | Open `Merge-Keeper-Bloom-Opal-Gallery.html` in a browser |

Run `python3 restore.py` to restore and verify all seven files. The [video](Merge-Keeper-Bloom-Opal.mp4), [cast image](Merge-Keeper-Bloom-Opal.jpg) and [story image](Merge-Keeper-Bloom-Opal-Story.jpg) are available directly. The individual numbered parts are chunks of the original files. Use the complete restored files for installation or extraction.

The Android app is a test version of Bloom Valley. Back up existing progress before installing. The Linux preview launcher uses a separate save profile. See the [game guide](../Orchard/README.md) for details.
