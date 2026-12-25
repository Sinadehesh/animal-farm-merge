# Merge Keeper Bloom rebuild

Checkpoint 4 · 25 December 2026 · In progress

Open Orchard/project.godot in Godot 4.8 and choose Garden Tour, then Barnyard. Toggle the starting and restored scenes or play the rebuild. The original source is version 0.8. This checkpoint keeps the original game identity, campaign data and save structure. The 19-area scope currently counts 18 farm plots and Town Square. Market remains a separate shop with five additional deed changes.

## Next run

Ten of 19 restoration areas reviewed in Godot, plus Market. Next, split Leaf Piles from woodland() in homestead.gd and build the 27-job autumn clearing. Begin with fert6 through fert11. Clear the rocks, broken rakes, puddles, wheelbarrow loads and big leaf piles independently, then install the bins. Check that raking removes leaves. Add the scene to rebuild_test.gd, render with review.gd and run the README tests. Continue with Compost Bins and Mushroom Corner.

Use homestead.gd and yard_repairs.gd for examples of attaching a change to an existing object. Keep each work point accessible. Avoid double models when jobs share one prop. Check the starting, intermediate and restored compositions, character routes, weather, low graphics, reduced motion and saves. Retain the original version separately. Update this file and the saved source checkpoint after testing each batch. Only mark an area complete after checking the scene in the game. Stop when the whole rebuild is tested and delivered.

## Barnyard

All 29 Barnyard jobs now use dedicated scene elements. Repairs change the feed bin, wheelbarrow, pump and trough. The weeds, fallen limb, junk and loose leaves disappear on cleanup. The ewe stays in the scene when shorn. The pump cover, tyre patch and painted posts attach to the same objects as their earlier repairs. New details include a calf with a blanket, a scarecrow with a scarf, a bench, a bird feeder, firewood, tulips, marigolds, yarn and fillable buckets. Some work keeps the existing 0.8 landmarks. Progress and the chapter sequence remain unchanged.

## Hen House · 28 jobs
Straw, sacks, walls, a latch, painted trim, chicken wire, trough, perch, feeder, ramp and vegetable fence now have local work sites. The small coop, nest boxes, wool, feed, dust bath, roost and chick run grow separately. Jumpers follow the hens. The eggs, baskets, tea cozy, hedge, vane, lamp and party flags have separate changes.

## Barn Storeroom · 26 jobs
Restoring the boarded room now collects scrolls on a shelf, removes cobwebs, fixes flooring and furniture, and adds curtains and window hardware. Sorting, labelling, baskets, scales, notice board, twine, textiles, brass and lamplight operate independently. Jar labels and sack tags follow their containers. Secondary shelf labels and sorting markers also appear if those tasks are completed first.

## Field Gate · 27 jobs
A closed or damaged gate blocks the spur until farm6. Its two leaves stand open in the restored state. Rocks, brush, weeds, track, drainage, hinges, plow, cart, grain, shed rafters, door, paint, birdhouse, scarecrow, hat, rows, hedge, gauge, signs and pumpkins have individual changes.

## Strawberry Rows · 26 jobs
The counter stays accessible to independent shade, awning, jam, harvesting and trading changes. Plants recover, rows are dug, planted, netted, mulched and protected by a cold frame. The pipe and barrel can each be repaired. The tasting spreads a picnic blanket beside the path.

## Orchard · 28 jobs
Stonework, gate, ladder and ladder rungs, fruit, pruning, graft, tree wraps, mulch, swing, bird box, stump table, lanterns and fruit store are local repairs. The occupied hive appears on the ground or the stand according to saved work. Fresh fruit, pressing, bottling and picnic jobs have separate placements.

## Town Square · 7 jobs and Market · 5 linked deeds
Fog and ruined foundations yield to lamps, a workshop and bench, a ranch with hay, a fishmonger, flower shop, Town Hall and a bell festival. Market uses covered stalls and a boarded well. Produce, baked goods and plants have separate displays. The fifth deed adds the fair decorations.

## Meadow · 26 jobs
Five sheep remain after shearing. Fleece follows each body and disappears on hay9. The paddock, beds, rack, water, scarecrow, harvested apples, pathways, tied hay, baking and picnic each reflect the saved work.

## Stables · 27 jobs
Ponies keep moving through repairs. Brushing clears mud. Saddles ride on the body and bridles follow the head. Stall, barn door, hay, trough, railings, tack, treats and show decorations change separately.

## Windmill · 27 jobs
Patched walls, windows, stairs, chute, millstones, store and bakery progress independently. Four spars and four canvas panels share the moving shaft. The final job starts rotation. Pulled back the tour camera to fit the sails.

## Verification

Godot 4.8 imported this checkout. All nine README test scripts passed, including 504 jobs to the ending and all 81 replay stages. Tests cover two early Barnyard reloads, 227 isolated transitions across the other nine areas and Market, four reloads per area and five for Market. Extra assertions cover opening and passing the field gate, a single loaded cart, a single hive, tagged sacks, labelled jars, worn jumpers, fog, independent deeds, the shorn flock, mounted tack and the four spars and canvas panels on the rotor. Light graphics, reduced motion, resident interactions, navigation and save restoration use the existing suites. The saved data format and campaign rules remain unchanged.

Reviewed Godot OpenGL frames for all ten reviewed areas and Market, including original, intermediate, restored and night views. The capture script requests rain at night, with the storeroom kept dry. Use a graphical process from Orchard with `godot --fixed-fps 8 --script res://review.gd -- barnyard henhouse bigbarn fieldgate berryrows orchard meadow stables windmill town market`. Images go into a sibling review folder. The dummy audio shutdown warning was traced to an active soundtrack. The review script now uses silent audio and releases the scene. The town fog is intentionally heavy in its initial state. The silhouettes of some details overlap from certain camera angles. The Chromebook Linux export launched headlessly for 80 frames. The first export logged an editor snapshot directory error. The repeat export with absolute data paths and the directory created passed. No physical device testing, release, spending or publishing. No current blocker.

## Area ledger

The shared column counts jobs still using the generic border placement code in garden_jobs(). It measures one implementation detail. A zero in this column alone does not establish completion. The individual jobs still using that code are listed below.

| Area | Scene | Jobs | Shared | Status |
| --- | --- | ---: | ---: | --- |
| Barnyard | barnyard | 29 | 0 | Tested and reviewed in Godot. |
| Hen House | henhouse | 28 | 0 | Tested and reviewed in Godot. |
| Barn Storeroom | bigbarn | 26 | 0 | Tested and reviewed in Godot. |
| Field Gate | fieldgate | 27 | 0 | Tested and reviewed in Godot. |
| Strawberry Rows | berryrows | 26 | 0 | Tested and reviewed in Godot. |
| Orchard | orchard | 28 | 0 | Tested and reviewed in Godot. |
| Meadow | meadow | 26 | 0 | Tested and reviewed in Godot. |
| Stables | stables | 27 | 0 | Tested and reviewed in Godot. |
| Windmill | windmill | 27 | 0 | Tested and reviewed in Godot. |
| Leaf Piles | leafpiles | 27 | 23 | Next |
| Compost Bins | compostbins | 27 | 23 | Pending |
| Mushroom Corner | mushrooms | 27 | 23 | Pending |
| Muddy Shore | muddyshore | 27 | 22 | Pending |
| Lily Pond | lilypond | 27 | 23 | Pending |
| Boat Dock | boatdock | 27 | 23 | Pending |
| Garden Gate | gardengate | 27 | 23 | Pending |
| Rose Arch | rosearch | 27 | 23 | Pending |
| Greenhouse | greenhouse | 27 | 22 | Pending |
| Town Square | town | 7 | 0 | Tested and reviewed in Godot. |

Market remains the linked shop. Its five deeds are regression tested separately from the 494 restoration jobs. 205 jobs still use generic placements.

## Leaf Piles

- fert6 · Roll away the rocks
- fert7 · Pick up the broken rakes
- fert8 · Mop up the puddles
- fert9 · Empty the wheelbarrows
- fert10 · Rake the big leaf heaps
- fert11 · Set out leaf bins
- fert12 · Sweep the path
- fert29 · Start a worm bin
- fert30 · Sift the leaf mold
- fert31 · Bag the leaves
- fert32 · Rake the far corner
- fert33 · Pot up seedlings
- fert34 · Build a leaf cage
- fert35 · Turn the leaf pile
- fert36 · Mend the rake handles
- fert37 · Sweep the stepping stones
- fert38 · Plant bulbs for spring
- fert39 · Lay a bark path
- fert40 · Fill the planters
- fert42 · Plant ferns under the trees
- fert43 · Build a bug hotel
- fert44 · Sort the pots
- fert46 · Hang wind chimes

## Compost Bins

- fert14 · Pick up the scattered tools
- fert15 · Hang the tools on the wall
- fert17 · Fill the wheelbarrow
- fert4 · Turn the compost
- fert18 · Put lids on the bins
- fert47 · Feed the worms
- fert48 · Sort the scraps
- fert49 · Shred the cardboard
- fert50 · Build a worm tower
- fert51 · Fill the sieve
- fert52 · Bag the compost
- fert53 · Label the bins
- fert54 · Fix the bin hinges
- fert55 · Pot up herbs
- fert56 · Mix potting soil
- fert57 · Clean the tool wall
- fert58 · Oil the shears
- fert59 · Build a seed tray rack
- fert60 · Water the seedlings
- fert61 · Stack the pots
- fert62 · Plant a herb garden
- fert63 · Brew compost tea
- fert64 · Share the compost

## Mushroom Corner

- fert22 · Untangle the roots
- fert23 · Trim the branches
- fert25 · Build a log bench
- fert26 · Plant ferns
- fert27 · Scrub the stepping stones
- fert28 · Grow a giant toadstool
- fert65 · Spread worm castings
- fert66 · Plant moss
- fert67 · Water the mushroom logs
- fert68 · Plant shade flowers
- fert69 · Build a log path
- fert70 · Fix the bench legs
- fert71 · Hang bird boxes
- fert72 · Clear the stream bed
- fert73 · Plant a tiny tree
- fert74 · Make a toadstool ring
- fert75 · Lay mossy stepping stones
- fert76 · Hang tree lanterns
- fert77 · Build a hedgehog house
- fert78 · Plant bluebells
- fert79 · Weave a willow arch
- fert81 · Hold a midnight picnic
- fert82 · Light the glow path

## Muddy Shore

- aqua6 · Pick up the bottles and cans
- aqua7 · Clear the floating sticks
- aqua8 · Haul out the big tyre
- aqua9 · Trim the reeds
- aqua10 · Scrub the slimy rocks
- aqua11 · Rake the pebble shore
- aqua12 · Set up a fishing spot
- aqua31 · Rake out the reeds
- aqua32 · Fix the fishing stool
- aqua33 · Tie up the old raft
- aqua34 · Lay new pebbles
- aqua35 · Build a bait box
- aqua36 · Patch the old canoe
- aqua37 · Plant marsh flowers
- aqua38 · Mend the fishing nets
- aqua39 · Build a frog log
- aqua40 · Hang a life ring
- aqua41 · Clear the shallows
- aqua42 · Build a bird hide
- aqua43 · Paint the jetty
- aqua44 · Put up a fishing sign
- aqua46 · Hold a fishing contest

## Lily Pond

- aqua13 · Fish out the floating junk
- aqua14 · Clear the dead lily pads
- aqua16 · Straighten the pond stones
- aqua4 · Release the goldfish
- aqua20 · Welcome the koi
- aqua47 · Build a little punt
- aqua48 · Plant lily pads
- aqua49 · Clean the bridge rails
- aqua50 · Fix the bridge steps
- aqua51 · Feed the koi
- aqua52 · Build a duck house
- aqua53 · Plant irises
- aqua54 · Clear the algae
- aqua55 · Build a fish shelter
- aqua56 · Paint the lanterns
- aqua57 · Repair the stone edge
- aqua58 · Plant a water lily
- aqua59 · Build a pond fountain
- aqua60 · Hang a swing on the willow
- aqua61 · Set out a bench
- aqua62 · Lay a stepping stone path
- aqua63 · Float little candle boats
- aqua64 · Hold a lantern evening

## Boat Dock

- aqua21 · Untangle the fishing nets
- aqua22 · Put the fallen sign back up
- aqua24 · Pull the nets out of the water
- aqua25 · Raise the sunken rowboat
- aqua27 · Hang a life ring
- aqua5 · Take the rowboat out
- aqua65 · Caulk the boat hulls
- aqua66 · Sand the oars
- aqua67 · Paint the rowboat
- aqua68 · Rig a sail
- aqua69 · Coil the ropes
- aqua70 · Fix the boathouse door
- aqua71 · Build a boat rack
- aqua72 · Hang the anchors
- aqua73 · Sew the sails
- aqua74 · Build a canoe
- aqua75 · Varnish the deck
- aqua76 · Fix the boathouse roof
- aqua77 · Hang flags
- aqua78 · Build a sailboat
- aqua79 · Fit the mast
- aqua81 · Light the harbor lamp
- aqua82 · Hold a regatta

## Garden Gate

- flower6 · Pick up the broken pots
- flower7 · Mend the picket fence
- flower10 · Dig over the beds
- flower2 · Plant a row of daisies
- flower11 · Fill the watering can
- flower12 · Build a welcome bench
- flower31 · Trim the hedges
- flower32 · Paint the gate
- flower33 · Plant lavender
- flower34 · Lay a gravel path
- flower35 · Build a bird bath
- flower36 · Plant roses by the fence
- flower37 · Hang a flower basket
- flower38 · Fix the letterbox
- flower39 · Plant a wildflower strip
- flower40 · Make honey for the Mayor
- flower41 · Build a trellis
- flower42 · Plant sweet peas
- flower43 · Fill the watering cans
- flower44 · Weed the path
- flower45 · Build a garden arch
- flower46 · Put out pots of herbs
- flower47 · Hold an open garden day

## Rose Arch

- flower13 · Cut back the dead stems
- flower14 · Clear the thorny brambles
- flower18 · Sweep the brick path
- flower19 · Fill the fountain
- flower20 · Train roses over the arch
- flower48 · Feed the roses
- flower49 · Tie up the climbers
- flower50 · Plant rose bushes
- flower51 · Collect rose petals
- flower52 · Make rose honey
- flower53 · Clean the fountain basin
- flower54 · Plant lilies
- flower55 · Lay a mosaic
- flower56 · Build a rose pergola
- flower57 · Prune the old roses
- flower58 · Start a hedge maze
- flower59 · Hang fairy lights on the arch
- flower60 · Build a love seat
- flower61 · Plant forget-me-nots
- flower62 · Make rose candles
- flower63 · Paint the fountain
- flower64 · Hang a bird feeder
- flower65 · Hold a rose festival

## Greenhouse

- flower26 · Replace the cracked pots
- flower27 · Hang flower baskets
- flower28 · Grow lilies and orchids
- flower5 · Plant the festival garden
- flower66 · Pot up orchids
- flower67 · Clean the glass
- flower68 · Mend the vents
- flower69 · Build potting shelves
- flower70 · Set up a watering system
- flower71 · Plant cacti
- flower72 · Hang a thermometer
- flower73 · Grow seedlings
- flower74 · Make beeswax polish
- flower75 · Plant a lemon tree
- flower76 · Build hanging baskets
- flower77 · Mist the ferns
- flower78 · Plant rare lilies
- flower79 · Make honey candles
- flower80 · Repaint the frame
- flower81 · Build a seed library
- flower82 · Grow a giant sunflower
- flower83 · Open the flower show
