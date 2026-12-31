# Merge Keeper Bloom · Opal · Godot 4.8

## Play the new scenes

Open **Garden Tour → Cast**, select **Mae** and choose **My story**. Tap Next twice to watch her hand Clara the flowers. The other eight faces each have a separate four-line scene. Try a rewind just as a gift changes hands. In Cast press S for the story. In a scene press Left to rewind, Right, Space or Enter to advance and Escape to go back. Replay repeats the current line.

For a local exchange, leave Cast, visit a destination and choose **Story**. Compare the dialogue before and after the area's featured repair. The Garden Tour does not change your campaign. Story stops the garden simulation while the two actors perform. The close-up characters share a real 3D camera. Normal graphics soften the visible garden behind them. Light uses a simpler tint and smaller viewport. Reduce Motion freezes poses and moves objects immediately.

## See the cast

Choose **Garden Tour → Cast → Walk** to inspect the stride. Switch back to **Pose** for a gesture. Tap any of the nine portraits, drag the character to turn, choose **Close-up** and cycle through nine expressions using the bottom arrows. On a keyboard use Left and Right for residents, Up and Down for moods and Escape to return. Story dialogue for these residents also uses the live models. Reduce Motion preserves expression choices and manual rotation.

Each walk has a distinct step length, lift and tempo. A two-segment solver positions each ankle along the path and tilts the soles on the bridge. Try the talking portraits by advancing the opening story. Five shapes blend over a single animated mouth. The rhythm comes from letter groups and punctuation. It does not use a recording or speech recognition. Reduce Motion freezes poses. Light switches off portrait oversampling.

The original resident IDs remain intact. Clara, Bram, Ellis, Mae, Mira, Marigold, Rook, Mayor Bramble and Mr. Crane correspond to clara, hattie, ruby, poppy, finn, shopkeeper, rook, mayor and crane.

The private **Bloom Valley** Android test build 0.12-opal has version code 12 and the same package and preview certificate as Marlow 0.11. Back up your progress and keep the previous app installed to try the update. A different signing certificate cannot install as its update. The older original Bloom app uses a different package. Keep it installed if it contains your progress. No store publication, credentials or signing key are included.

Nine prebuilt resident models and a tenth GLB with the nine gifts live in Orchard/cast. To regenerate in a working copy on a Linux desktop, from the parent of Orchard, use Blender 4.3.2 and Godot 4.8. The images here are game camera renders. The final six commands need a display.

```sh
blender -b -t 4 --factory-startup --python-exit-code 1 --python Atelier/tailor.py
blender -b -t 4 --factory-startup --python-exit-code 1 --python Atelier/souvenirs.py
godot --headless --path Orchard --import
godot --path Orchard --audio-driver Dummy --resolution 256x256 --script "$PWD/Atelier/sitting.gd" -- "$PWD/Orchard/cast" icon_happy
godot --path Orchard --audio-driver Dummy --resolution 2640x1040 --script "$PWD/Atelier/lineup.gd" -- "$PWD/clara.jpg" clara
godot --path Orchard --audio-driver Dummy --resolution 660x660 --script "$PWD/Atelier/sampler.gd" -- "$PWD/sample.jpg"
godot --path Orchard --audio-driver Dummy --fixed-fps 16 --resolution 960x600 --script "$PWD/Atelier/acting_reel.gd" -- "$PWD/frames"
godot --path Orchard --audio-driver Dummy --fixed-fps 16 --resolution 960x600 --script "$PWD/Atelier/nearby.gd" -- "$PWD/nearbyshots"
godot --path Orchard --audio-driver Dummy --fixed-fps 5 --resolution 960x600 --script "$PWD/Atelier/storyboard.gd" -- "$PWD/dialogues"
```

## Exploring the game

Opal includes all 18 farm plots and Town Square, plus the linked Market. Open Orchard/project.godot in Godot 4.8, press F5 and choose **Garden Tour**. Use **Previous**, **Next**, **Show before**, **Play rebuild** and the sky and rain buttons to explore without changing campaign progress. Drag to orbit, tap paths to walk and use Closer to follow Clara. In the desktop tour H toggles the interface. Escape or a double click restores it.

The preview retains the landscape interface and merge pieces. New job-linked architecture runs from the Hen House lantern to the festival arcade. The Barnyard bridge has flower baskets and pierced brass panels. On a Chromebook start with **Settings → 3D graphics → Light**. It switches to simpler foliage, reduces rendering resolution and disables real-time shadows and antialiasing. Physical device performance is unverified.

## Install the preview

- On Linux x86-64, extract the entire Opal folder. The preview launcher stores its test save in a new Opal profile and leaves Marlow’s preview untouched. In a terminal in that folder run `./Preview.sh` for an isolated save. If necessary, first run `chmod +x Preview.sh Play.sh godot`. The editor and `./Play.sh` use the standard Linux save. Back it up first.
- On Android the test app is called **Bloom Valley**. It is a separate install with separate progress. Keep the old Bloom app installed. This test build targets ARM64 and x86-64, minimum SDK 24. The Valley Preview preset exports unsigned files for local signing. Use your own key for future builds. No key is included. This is a private test build and no update to the original Android package was attempted.

## Work on the assets

The 26 GLB files in Orchard/atelier are ready to use. Blender is optional. Atelier/mill.py generates the swallows’ loft and four landscape assets. Atelier/districts.py generates the 21 additional architectural models. Both scripts use Blender 4.3.2 and take coordinates in metres. From the parent of Orchard, in a development copy, run

```sh
blender -b -t 4 --factory-startup --python-exit-code 1 --python Atelier/mill.py
blender -b -t 4 --factory-startup --python-exit-code 1 --python Atelier/districts.py
godot --headless --path Orchard --import
```

The file estates.gd connects each architectural model to an existing repair. The earlier structures, borders, new lamps and bridge details live in heirlooms.gd. The bird rigs in swifts.gd share the day, weather and reduced-motion controls. See REBUILD.md for the ledger.

## Render and compare locations

From the same parent folder, with a display available, the following commands capture 80 full-quality images and 20 Light views. The gallery builder optionally compares them with the original 640 × 400 restored renders in originals/ from the Swallow Loft checkpoint. To recreate originals/, run the last Godot capture command against a separate, imported copy of that old source, passing its absolute project path in place of SWALLOW_PROJECT. The gallery uses only the four full-quality states and the historical capture per location.

```sh
godot --path Orchard --audio-driver Dummy --fixed-fps 4 --resolution 960x600 --script "$PWD/Atelier/fieldbook.gd" -- "$PWD/book" arrival,mid,done,rain
godot --path Orchard --audio-driver Dummy --fixed-fps 4 --resolution 800x500 --script "$PWD/Atelier/fieldbook.gd" -- "$PWD/lite" lite --hud
godot --path SWALLOW_PROJECT --audio-driver Dummy --fixed-fps 4 --resolution 640x400 --script "$PWD/Atelier/fieldbook.gd" -- "$PWD/originals" wide
python3 Atelier/album.py Gallery.html
```

## Record the walk

The following command needs a graphical desktop. From the directory containing Orchard and Atelier, after importing, choose a fresh empty output folder. The script runs the camera, walks Clara across the arch and switches sky and rain. It records 144 images and checks deck height and arrival on the east bank. The capture uses a fixed simulation step. It does not measure live device performance.

```sh
mkdir reel
godot --path Orchard --audio-driver Dummy --fixed-fps 18 --resolution 960x600 --script "$PWD/Atelier/walk.gd" -- "$PWD/reel"
```

## Background

Bloom is an offline landscape edition of the Sunnyvale campaign from Sinadehesh/animal-farm-merge. It keeps the original merge pieces and most of the familiar interface art. The 18 farm locations, town and market are real-time 3D scenes. The item board and menus retain the original 2D format. Cast and speaking portraits are live 3D views.

## See the depth

Open **Garden Tour**. In the barnyard, tap the path on the far side of the water. As Clara starts walking, tap **Closer**. Drag across the scenery to rotate the view or up and down to change the angle. A mouse wheel adjusts the zoom. **Center** returns to the location's opening view. Watch how the two rails frame Clara as her feet follow the curved deck. Use **Show before** to try the same path while the bridge is out.

If the game stutters on a Chromebook, choose **Settings → 3D graphics → Light**. It disables real-time sun shadows and multisample anti-aliasing and requests reduced 3D rendering resolution. The interface stays at the same size. This setting is independent of **Reduce motion**, which stops most movement.

## Explore first

On the opening screen tap **Garden Tour**, or tap **Map** and then **Garden Tour** during play. Use Previous and Next or the arrow keys to visit all 18 farm areas, Town Square and the Market. Tap a path to move Clara. Use the center buttons to cycle through day, dusk and night, switch rain on or off outdoors and compare the starting and restored scenes. Choose **Play rebuild** to see a short sequence of repairs. Pause holds between steps. Resume continues. Selecting another location or a before/after view cancels the replay. The 81 stages group the actual jobs into short demonstrations. It leaves locks, inventory, dialogue, weather settings and campaign progress alone. Back to game or Escape returns you to the screen you left.

## Meet your neighbors

- Try **Meet locals** in the Barnyard. Watch Bram and Ellis meet, then switch to **Show before** and try again. Each area has two short conversations, one from each side of a particular repair. Tap the speech balloon to advance or wait for the next line.
- Tap a villager in Garden Tour or while exploring the full farm with the merge board closed. Clara approaches and answers them. Try a second visit at night or in the rain. Conversations are optional. They never use energy, interrupt the story or add an entry to your Story book.
- **Help out** previews a chore. Tap it again after the celebration to rotate through sweeping, planting, watering and carpentry. This demo leaves the plot and inventory as they were. To restore a building for good, return to your campaign and finish its job.
- During the campaign, Clara and the neighbors react when work is finished. Clara’s footsteps vary between stone, wooden boards, wet paths and soil. Sound follows the existing audio setting. Reduce motion keeps conversations readable and skips walking and most animated effects.

## Play

Tap the red Feed Bin twice. Drag the two Feed pieces together, then drag the Egg onto the webbed Egg in row three. Tap Repair. You can also tap the two pieces in sequence.

Use Jobs to select a repair. Open the board for an item and tap How to make for its full chain. The Market sells land and upgrades. Select a piece to sell it or put it in your bag. Deliveries and jobs spend the requested pieces, including matching ones in your bag. The Story book remembers recent conversations. Use Settings for local time, day, dusk, night, rain, sound and reduced motion.

## How restoration works

- The houses, trees, villagers, animals, furniture, bridges and other objects use Blender meshes and geometry generated by GDScript. Godot draws their surfaces in depth order. Clara and eight residents use articulated limbs, foot placement, tool poses and passing movements. They use a network of connected paths with height offsets. Travel is limited to the paths.
- The 487 farm jobs, seven town jobs and five land purchases control 499 changes in the 3D scenes. The other five requests are deliveries. Landmark repairs affect structures and route access. Each job has a dedicated scene change, including the smaller repairs. The replay shows a curated progression while the campaign follows each saved repair.
- Watch for the jetty to open, the market stalls to reopen as you buy deeds and the mill sails to start turning. Water ripples, koi circle the pond, and the fountain has a moving spray. Night lights the villagers’ lamps. The Barn Storeroom stays dry.
- Six main boards, five chapters, 504 jobs and 87 job-linked scenes. The Country Fair uses a rotating seventh board. Progress, rewards, temporary offers and the layout differ from the live game. Some tower jobs wait until the appropriate chapter so the two guesses can happen.

## Project

Open project.godot in Godot 4.8. The game uses GL Compatibility, local saves and a 40 fps cap. The window starts at 960 by 600. Only the current plot is constructed. Start the project with F5. The farm is assembled at runtime, so use the Remote scene tree during play to inspect Valley/Sunnyvale3D.

- main.tscn and main.gd own the interface, input, audio, story cards and tour controls. campaign.gd runs the rules, clocks, inventory, jobs and progress. campaign.json contains the original data, revised text, artwork references and conditional scenes.
- homestead.gd assembles and animates the landscape. workshop.gd batches repeated shapes with MultiMesh. terrace.gdshader shades the ground using the actual path segments. brook.gdshader shades the water.
- valley.gd defines the routes, availability checks, camera and screen picking. walker.gd handles speed and turns. citizen.gd controls the nine character models and their poses. neighbors.gd handles passing, tasks and conversations. neighborhood.gd holds dialogue and routes. ground.gd supplies footstep sounds.
- gardens.json identifies local repairs and fallback positions. landmarks.json defines the guided tour. sections.gd groups the jobs for that tour. Change the matching 3D feature in homestead.gd to modify the result of a repair.
- The native builds have no connected purchases, ad networks, cloud services, analytics, push notifications, forced updates or legacy save migration. Store credentials and signing keys are excluded. Android export in export_presets.cfg produces an unsigned build which must be signed for testing or release.
- The project includes audio credits under assets/sounds and the Godot license. This source package does not transfer rights to artwork or the game.

## Verification

Run the following from the project directory with Godot 4.8. Tests do not write to the real save.

```sh
godot --headless --import
godot --headless --fixed-fps 30 --script res://check.gd
godot --headless --fixed-fps 30 --script res://world_test.gd
godot --headless --fixed-fps 30 --script res://tour_test.gd
godot --headless --fixed-fps 30 --script res://restoration_test.gd
godot --headless --fixed-fps 30 --script res://people_test.gd
godot --headless --fixed-fps 30 --script res://cast_test.gd
godot --headless --fixed-fps 30 --script res://conversation_test.gd
godot --headless --fixed-fps 30 --script res://rebuild_test.gd
godot --headless --fixed-fps 30 --script res://transitions_test.gd
godot --headless --script res://test_save.gd
godot --headless --script res://test_campaign.gd
godot --headless --script res://runthrough.gd
```

The conversation test covers 116 lines, both versions of each location exchange, every gift, hand contact, interrupted passes, opening choices, the letter display, reduced motion and Light. The cast test checks 81 poses, nine greeting positions, fingers, talking, walking, reduced motion and return to the same campaign. The world test includes stance tracking and sliding on the bridge. The first test uses pointer events, checks the opening repairs, opens the menus and visits each plot. The world test checks camera drags, tap projection, walking across the arch, passing distance, Light mode, model coverage and path access. The tour test checks all 20 locations, path connectivity, restoration sites, lighting, rain and state isolation. The restoration test checks 499 mesh changes, the 81 replay stages, blocked crossings, moving sails and partial saves across all locations. The people test covers both conversations in every location, eight residents, all four chores, rain, lanterns, reduced motion, route barriers, story transitions and returning to play. The save test uses its own file. The campaign test supplies job materials to check fixed and shuffled progressions. The final test uses game production, merges, market upgrades and deliveries with accelerated time. It checks access to the ending. It does not measure real waiting time or certify the balance of every path.

The rebuild test isolates individual repairs. The transition test checks animated and reduced motion gate and boat changes, rewind and safe walking.

## Portable build

On Linux x86_64, extract the package and run ./Preview.sh to use a separate save or ./Play.sh to use the normal profile. To verify the exported game from the parent of the imported Orchard directory, run the following with Godot 4.8. The package test runs outside the game pack.

```sh
godot --headless --path Orchard --export-pack Chromebook "$PWD/Bloom.pck"
godot --headless --main-pack "$PWD/Bloom.pck" --fixed-fps 30 --script "$PWD/Orchard/package_test.gd"
```

## Review the tour controls

Run this from Orchard to check the restore, pause, sky and rain buttons, displayed labels and campaign isolation. Omit --headless on a graphical desktop to capture the game viewport to the sibling review folder. The four images per place show before, partial, restored and night states. The indoor storeroom stays dry.

```sh
godot --headless --fixed-fps 8 --script res://review.gd -- barnyard henhouse bigbarn fieldgate berryrows orchard meadow stables windmill leafpiles compostbins mushrooms muddyshore lilypond boatdock gardengate rosearch greenhouse town market
```

## Cross-version save check

With an exported Marlow game pack and an exported Opal game pack, run the three steps together from the parent of Orchard. Set MARLOW and OPAL to the absolute paths of those packs. The test uses a new directory and a dedicated temporary filename. Run it within two minutes to avoid a natural energy recharge. The first run creates a board and repairs the first crate. The second loads the older save, uses an item and repairs the next crate. The third checks a cold restart. To check a different Opal pack such as extracted Android data, use its absolute path for the last command and run from its assets folder with an absolute script path.

```sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --main-pack "$MARLOW" --script "$PWD/Atelier/upgrade.gd" -- create
godot --headless --main-pack "$OPAL" --script "$PWD/Atelier/upgrade.gd" -- continue
godot --headless --main-pack "$OPAL" --script "$PWD/Atelier/upgrade.gd" -- reopen
```

## Recreate the offline Opal gallery

Use a fresh folder for each set of images. These are native renders including the mist before Town Square's first job. From the parent of Orchard, with a graphical display, run the following in a test profile.

```sh
mkdir -p poses
for actor in poppy clara hattie ruby finn shopkeeper rook mayor crane
do
  godot --path Orchard --display-driver x11 --audio-driver Dummy --fixed-fps 8 --resolution 2640x1040 --script "$PWD/Atelier/lineup.gd" -- "$PWD/poses/$actor.jpg" "$actor"
done
godot --path Orchard --audio-driver Dummy --fixed-fps 4 --resolution 800x500 --script "$PWD/Atelier/fieldbook.gd" -- "$PWD/book" wide
godot --path Orchard --audio-driver Dummy --fixed-fps 4 --resolution 672x420 --script "$PWD/Atelier/fieldbook.gd" -- "$PWD/reviewed" arrival,mid,rain
python3 Atelier/lookbook.py Gallery.html
```
