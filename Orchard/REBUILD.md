# Merge Keeper Bloom rebuild

Checkpoint 5 · 25 December 2026 · All 19 areas + Market rebuilt (0 generic placements)

Open Orchard/project.godot in Godot 4.8 and choose Garden Tour, then explore any of the 20 scenes. Toggle the starting and restored scenes or play the rebuild. This checkpoint preserves the original game identity, campaign rules, 504-job progression and save structure while completing all remaining bespoke 3D restoration scenes and upgrading lighting, shaders, living atmosphere, merge board feel and sound design.

## What changed in Checkpoint 5

- **All 9 remaining restoration areas hand-crafted in 3D (205 generic border placements -> 0)**:
  - `woodland_repairs.gd`: Leaf Piles (27 jobs), Compost Bins (27 jobs), Mushroom Corner (27 jobs).
  - `waterside_repairs.gd`: Muddy Shore (27 jobs), Lily Pond (27 jobs), Boat Dock (27 jobs).
  - `garden_repairs.gd`: Garden Gate (27 jobs), Rose Arch (27 jobs), Greenhouse (27 jobs).
  - Removed the legacy fallback builders (`woodland`, `waterside`, `arbor`, `conservatory`) from `homestead.gd`. All 494 farm & town jobs plus all 5 Market deeds (499 total) now have dedicated 3D props and order-independent upgrades.
- **3D atmosphere, biome shaders & living ecosystem**:
  - `terrace.gdshader`: biome-specific meadow and footpath palettes across autumn woodland, mossy forest, coastal shore, koi garden, rose promenade and village; dappled sunlight, gravel verge shading, pebble speckle and wet rain roughness/sheen.
  - `brook.gdshader`: animated sunlit caustics, bank/shoreline foam, sunset & moonlight reflection tinting, and animated concentric raindrop ripples.
  - `homestead.gd` & `weather.gd`: dynamic time-of-day sky backdrop, golden-hour directional sun arc, shadow-free sky/honey bounce fill light, subtle warm bloom (`env.glow_enabled`, automatically disabled in Light graphics mode), twilight fireflies, biome-matched floating motes (falling autumn leaves, drifting blossom petals, rising woodland spores, indoor sunbeam dust), curling chimney smoke puffs, two-layer parallax rain and animated ground splash rings.
  - `valley.gd`: multi-layered repair celebrations (stars, confetti, golden shockwave ring, floating `+XP / +coins` reward popups), gentle hammer-strike camera micro-shake and boot dust / rain-splash footstep puffs (all honoring Reduce Motion).
- **Merge board tactility, audio & UI craft (`main.gd`, `main.tscn`)**:
  - Hand-painted themed board backdrops (`art.boards`) framed behind the 6×8 worktable.
  - Active-job **Needed** badges (glowing green frame + checkmark on board items needed for tracked/active jobs), live drag-target highlighting with magnetic hover pop, lifted drag ghost with drop shadow & dimmed source tile, parabolic spawn flight arcs from producers, producer breathing pulse, locked-tile shake, merge sparkle bursts + floating item/combo popups, idle merge-pair pulse hint and ready-to-repair button pulse.
  - Expanded audio (`Effects` polyphony 8): tier- and chain-aware merge sounds (`merge_mid`, `merge_big`, `merge_level`, `merge_tools`/`merge_wood`/etc.), pitch-escalating rapid merge combos, `pop` on crate opens & bubble pops, `sparkle` on cobweb clears, `nope` on locked/insufficient actions, `levelup` + banner burst on level ups, `unlock` on deed purchases, and organic pitch jitter on repeated clicks/taps/knocks/coins.
  - Zone header visual restoration progress bar, Jobs sidebar alert badge when a repair is ready, modal & story card entrance polish, button hover highlights, and Space/Enter advance on single-choice story cards.

## Barnyard · 29 jobs

All 29 Barnyard jobs use dedicated scene elements. Repairs change the feed bin, wheelbarrow, pump and trough. The weeds, fallen limb, junk and loose leaves disappear on cleanup. The ewe stays in the scene when shorn. The pump cover, tyre patch and painted posts attach to the same objects as their earlier repairs.

## Hen House · 28 jobs

Straw, sacks, walls, a latch, painted trim, chicken wire, trough, perch, feeder, ramp and vegetable fence have local work sites. The small coop, nest boxes, wool, feed, dust bath, roost and chick run grow separately. Jumpers follow the hens.

## Barn Storeroom · 26 jobs

Restoring the boarded room collects scrolls on a shelf, removes cobwebs, fixes flooring and furniture, and adds curtains and window hardware. Sorting, labelling, baskets, scales, notice board, twine, textiles, brass and lamplight operate independently.

## Field Gate · 27 jobs

A closed or damaged gate blocks the spur until farm6. Its two leaves stand open in the restored state. Rocks, brush, weeds, track, drainage, hinges, plow, cart, grain, shed rafters, door, paint, birdhouse, scarecrow, hat, rows, hedge, gauge, signs and pumpkins have individual changes.

## Strawberry Rows · 26 jobs

The counter stays accessible to independent shade, awning, jam, harvesting and trading changes. Plants recover, rows are dug, planted, netted, mulched and protected by a cold frame.

## Orchard · 28 jobs

Stonework, gate, ladder and ladder rungs, fruit, pruning, graft, tree wraps, mulch, swing, bird box, stump table, lanterns and fruit store are local repairs. The occupied hive appears on the ground or the stand according to saved work.

## Town Square · 7 jobs and Market · 5 linked deeds

Fog and ruined foundations yield to lamps, a workshop and bench, a ranch with hay, a fishmonger, flower shop, Town Hall and a bell festival. Market uses covered stalls and a boarded well.

## Meadow · 26 jobs

Five sheep remain after shearing. Fleece follows each body and disappears on hay9. The paddock, beds, rack, water, scarecrow, harvested apples, pathways, tied hay, baking and picnic each reflect saved work.

## Stables · 27 jobs

Ponies keep moving through repairs. Brushing clears mud. Saddles ride on the body and bridles follow the head. Stall, barn door, hay, trough, railings, tack, treats and show decorations change separately.

## Windmill · 27 jobs

Patched walls, windows, stairs, chute, millstones, store and bakery progress independently. Four spars and four canvas panels share the moving shaft. The final job starts rotation.

## Leaf Piles · 27 jobs

Raking (`fert2`, `fert10`, `fert32`) and clearing (`fert6`, `fert7`, `fert8`, `fert12`, `fert37`) visibly remove leaves, rocks, puddles and broken tools. The orchard cart empties overflowing leaves (`fert9`) and cleans to teal (`fert41`) independently. Leaf bins, leaf cage, turned pile, worm bin, sifter, bags, mended rake rack, bark path, potting bench, seedlings, planters, autumn borders, bulbs, ferns, bug hotel and swaying wind chimes each appear at dedicated sites.

## Compost Bins · 27 jobs

Scattered tools clear on `fert14`. Permanent compost bay posts host independent slatted bins (`fert3`), teal lids (`fert18`), labels (`fert53`), fixed brass hinges (`fert54`) and turned dark humus (`fert4`). The tool wall clears grime (`fert57`), hangs tools (`fert15`) and gleaming shears (`fert58`). Potting table, soil mix, sieve, herb pots, wheelbarrow, worm tower, worm food, scrap sorting, cardboard bin, compost bags, shared compost, compost tea brewer, seed tray rack, watered seedlings, stacked pots, herb garden and path flowers each progress independently.

## Mushroom Corner · 27 jobs

Rotting logs, tangled roots, overhanging branches and stream debris clear cleanly. Carved stone steps, jewel mushroom clusters, a towering giant toadstool house (`fert28`) with glowing arched fairy door (`fert80`), toadstool ring, mushroom logs, worm castings, log bench with sturdy legs, ferns, moss, shade flowers, bluebells, tiny blossoming tree, hedgehog house, woven willow arch, bird boxes, stepping stones, log path, fairy lights, tree lanterns, midnight picnic and a glowing night path (`fert82`) restore the enchanted grove.

## Muddy Shore · 27 jobs

Tyres, bottles, sticks, overgrown reeds, slimy rocks and shallow debris clear out. Sawn planks, the gated timber jetty (`aqua30`), painted jetty trim (`aqua43`), life ring, raked and fresh pebble shores, fishing spot, fixed stool, bait box, fishing sign, mended nets, floating raft, patched canoe, swaying rowing boat, frog log, lily-pad frogs, marsh flowers, wooden bird hide and fishing contest stand all operate independently.

## Lily Pond · 27 jobs

Floating junk, dead lily pads and algae clear while the murky water shader brightens on `aqua17`. The gated stone bridge (`aqua15`), clean rails (`aqua49`), mended steps (`aqua50`), bridge lanterns (`aqua19`) and painted hoods (`aqua56`) assemble independently. Goldfish, jewel koi, koi food, fish shelter, floating duck house, pink lotus, lily pads, prize water lily, irises, wooden punt, animated pond fountain, swaying willow swing, lakeside bench, stepping stones, orbiting candle boats (`aqua63`) and evening lanterns complete the sanctuary.

## Boat Dock · 27 jobs

Tangled shore and water nets clear, the fallen harbor sign rights itself, and the sunken rowboat rises (`aqua25`). The gated dock (`aqua23`), varnished trim (`aqua75`), life ring, dock lanterns and harbor lamp stand ready alongside the boathouse whose seaside paint (`aqua26`), door (`aqua70`) and red roof (`aqua76`) attach independently. Coiled ropes, boat rack, anchors, sanded oars, flags, regatta podium, rowboat (hull, caulking, paint), canoe and a five-stage sailboat (`aqua78` hull, `aqua79` mast, `aqua73` sails, `aqua68` rigging, `aqua80` launch pennant) bring the harbor to life.

## Garden Gate · 27 jobs

Broken pots and weeds clear; the picket fence, hinged garden gate, painted posts, neatly clipped hedges and letterbox transform cleanly. Gravel walk, dug soil beds, daisies, tulips, lavender, fence roses, wildflowers, potted herbs, welcome bench, stone bird bath, watering cans, swaying hanging basket, sweet pea trellis, floral garden arch, animated beehives (`flower30`), Mayor's honey stand and open garden day picnic each have dedicated placements.

## Rose Arch · 27 jobs

Dead stems and brambles clear while the brick path sweeps clean. The ivory rose arch (`flower4`) grows climbing roses (`flower17`, `flower20`), golden ties (`flower49`) and arch fairy lights (`flower59`). The cracked dry fountain repairs (`flower15`), cleans its basin (`flower53`), fills with animated spray (`flower19`) and gains teal/gold trim (`flower63`). Rose bushes, pruned old roses, lilies, forget-me-nots, petal basket and scattered petals, wooden pergola, tile mosaic, hedge maze, love seat, rose honey, glowing candles, bird feeder and rose festival bunting finish the promenade.

## Greenhouse · 27 jobs

Broken glass shards sweep clear and `flower23` removes the boards and indoor weeds blocking entry. Translucent glass panes (`flower24`), spotless glaze (`flower67`), open roof vents (`flower68`), ivory repaint (`flower80`), hanging flower baskets, copper misting pipes, wall thermometer and fairy lights attach cleanly to the permanent conservatory frame. Upright tables, fresh pots, potting shelves, seed library, beeswax bench, honey candles, lilies, orchids, cacti, seedlings, potted lemon tree, misted ferns, giant sunflower, festival garden and flower show pedestal fill the interior and yard.

## Verification

Godot 4.8.stable imported this checkout cleanly and passed all nine README test suites:

- `check.gd` — opening board tutorial, repair, popups, all 6 farm boards + Country Fair, all 20 plots, story guess (`END fatal=false`).
- `world_test.gd` — orbit, ray picking (`ray error < 0.0001`), curved bridge foot placement, passing clearance (`1.20m`), Light graphics toggle & persistence, all 499 3D repairs and all gated routes (`END fatal=false`).
- `tour_test.gd` — all 20 locations, path connectivity, 494 sites & 499 3D jobs, lighting/rain toggles, campaign isolation (`END fatal=false`).
- `restoration_test.gd` — all 81 replay stages, all 499 mesh transitions, moving windmill sails and save round-trips across all 20 areas (`END fatal=false`).
- `people_test.gd` — all 8 neighbors across all 20 locations, before/after meetings, all 4 chores, rain, lanterns, reduced motion, campaign flow (`END fatal=false`).
- `rebuild_test.gd` — expanded to test **all 20 areas** (`AREA JOBS 494 SHARED 0`, 29 Barnyard + 470 across the remaining 18 areas and Market = 499 independent jobs, plus per-area assertions covering leaf removal, bin attachments, fairy door & lamps, gated jetties/bridges/greenhouse, animated fountain sprays, orbiting bees/fish/candle boats and multi-part sailboat).
- `test_save.gd` — round-trip save, energy refill, daily gift guard, corrupt-save `.bak` recovery (`true`).
- `test_campaign.gd` — fixed & shuffled full 504-job progressions, 87 story scenes, both guesses (`errors=0`).
- `runthrough.gd` — automated full 504-job playthrough through the ending (`jobs=504, ending=true, error=`).
- Geometric viewport framing audit — all 499 work markers project inside the camera view (`out_of_view=0`), mesh counts stay within `1239..4290` per plot.

Graphical OpenGL screenshots via `review.gd` can be captured on a machine with OpenGL support using:
`godot --fixed-fps 8 --script res://review.gd -- barnyard henhouse bigbarn fieldgate berryrows orchard meadow stables windmill leafpiles compostbins mushrooms muddyshore lilypond boatdock gardengate rosearch greenhouse town market`.

## Area ledger

| Area | Scene | Jobs | Shared | Status |
| --- | --- | ---: | ---: | --- |
| Barnyard | barnyard | 29 | 0 | Complete · Tested in Godot 4.8 |
| Hen House | henhouse | 28 | 0 | Complete · Tested in Godot 4.8 |
| Barn Storeroom | bigbarn | 26 | 0 | Complete · Tested in Godot 4.8 |
| Field Gate | fieldgate | 27 | 0 | Complete · Tested in Godot 4.8 |
| Strawberry Rows | berryrows | 26 | 0 | Complete · Tested in Godot 4.8 |
| Orchard | orchard | 28 | 0 | Complete · Tested in Godot 4.8 |
| Meadow | meadow | 26 | 0 | Complete · Tested in Godot 4.8 |
| Stables | stables | 27 | 0 | Complete · Tested in Godot 4.8 |
| Windmill | windmill | 27 | 0 | Complete · Tested in Godot 4.8 |
| Leaf Piles | leafpiles | 27 | 0 | Complete · Tested in Godot 4.8 |
| Compost Bins | compostbins | 27 | 0 | Complete · Tested in Godot 4.8 |
| Mushroom Corner | mushrooms | 27 | 0 | Complete · Tested in Godot 4.8 |
| Muddy Shore | muddyshore | 27 | 0 | Complete · Tested in Godot 4.8 |
| Lily Pond | lilypond | 27 | 0 | Complete · Tested in Godot 4.8 |
| Boat Dock | boatdock | 27 | 0 | Complete · Tested in Godot 4.8 |
| Garden Gate | gardengate | 27 | 0 | Complete · Tested in Godot 4.8 |
| Rose Arch | rosearch | 27 | 0 | Complete · Tested in Godot 4.8 |
| Greenhouse | greenhouse | 27 | 0 | Complete · Tested in Godot 4.8 |
| Town Square | town | 7 | 0 | Complete · Tested in Godot 4.8 |

Market remains the linked shop with 5 dedicated deed restorations. **0 jobs use generic placements (499 / 499 bespoke 3D repairs).**
