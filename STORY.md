# The Lost Golden Bell: story bible

The game's story lives in `game.js` (the opening, `CHAPTERS`, `STORY_BEATS`, `LAND_STORY`, `STORY_END`, `CLUES`,
`SUSPECTS`, `GOSSIP`, Marigold's lines). Keep every line at a 2nd–3rd grade reading level: short sentences, easy words.

## The hook

For a hundred years the Golden Bell rang over Sunnyvale every night to call everyone home. The night of the storm it
vanished, and the families left. They say they'll come back when it rings again. Mr. Grimsby of Grimsby Land Co. wants
the whole valley for a parking lot, and the bell. He has until the Harvest Festival.

## The truth (what really happened)

Marigold, the shopkeeper, is the town's secret Bell Keeper, like her red-haired grandma before her. The night of the
storm, Grimsby came for the bell (the Mayor had let him into the tower). Marigold hid it in a secret room at the top of
the tower and ran, dropping its silver key in the hen house. Grimsby watched her shop day and night, so she couldn't tell
anyone. She tore up a map, hid the pieces where only someone fixing the farm would find them, and left notes for the one
person Grimsby didn't know: the new farmer.

## The dark side (the hurt behind it all)

Mr. Grimsby is Reggie Bramble, the Mayor's son. Twenty years ago the Mayor's wife, June, got very sick and died. The bell
called everyone home, but not June. Little Reggie rang it for her, and his dad shouted "You will never be anything!" Reggie
left that night and never came back, until the storm. He wants the bell because it was his mom's: she sang to it every
night ("Ding, dong, the day is done. Come home, come home, everyone."). It is told once, gently, and in the past (town1).

- The Friend's notes grow scared as Grimsby closes in: note 1 adds "Please hurry. He is watching me."; note 2's ink is
  blurred by tears and warns "Someone in Sunnyvale is lying to you" (true: Bram and the Mayor, until both own up); note 3
  is torn and ends mid-word ("He is right behind..."); note 4 is half burnt ("He knows my...").
- The cliffhangers hint at June (the lady in the Mayor's photo) and Reggie sings her song under the empty bell tower.
- At the festival the song calls Reggie home; at the end Reggie and his dad ring the bell together and sing it.
- The story's nights fall on the map too: a storybook line "That night, ..." darkens the map behind the card, and
  "In the morning" brings the day back (`setNight` in `game.js`).

## The baddies behind it

Behind Grimsby Land Co. is **Mr. Crane**, a charming, handsome neighbour in his forties (navy jacket, a gold bird pin):
Reggie works for him, and he wants the bell for its gold. **Rook**, his driver (a lady in goggles), watches the farm from
the black car. They look as nice as everyone else and come early as friends, so the reveals hit home:
- Chapter 1, just before their first job: the welcome visit. "A shiny black car stops at the gate." Mr. Crane: "Hello,
  neighbor! I love this valley so much." Rook: "We brought you a welcome gift!": your first Growth Guide (or its price
  in coins, if you have it). "Mr. Crane helps everyone here. Need anything? Just ask!" (`welcomeScene` in `game.js`;
  `story.met` once it has played. A save already past chapter 4 never meets them, and hears the old lines.)
- Their jobs: Rook's lantern ("Now I can see your farm from the road."), Mr. Crane's mailbox ("Now I can write you
  letters.": Grimsby's first letter comes in it) and the old sacks ("Money fixes everything!").
- Chapter 2's cliffhanger: a lady in goggles stays at the wheel of the black car, staring at your farm.
- Chapter 3: she writes in a little black book. That night, from the windmill, a pair of goggles shines behind the
  wheel as the car follows the Friend's lantern ("That car is following our Friend!").
- Chapter 4's cliffhanger, at the Mayor's door: Rook: "Hurry up, Grimsby. The boss does not like to wait." "Wait...
  that's Rook! Mr. Crane's kind driver?!" Who is the boss?
- Chapter 5 opens on a new letter, signed Mr. Crane, boss of Grimsby Land Co.: "Mr. Crane? Our kind Mr. Crane?! Reggie
  works for HIM?"
- The festival: "The black car opens. Out steps our kind neighbor, Mr. Crane!" (for a save that never met him: "Out
  steps Mr. Crane, Reggie's boss!", and he's introduced there too: a chapter whose
  jobs are all done before it opens is skipped, its scenes with it). "Sign the papers, Reggie. You work for ME."; Reggie
  quits; "Remember my gift, farmer? Every gift has a price."; Crane goes for the bell's gold, and you answer "Never!"; the whole town steps in front of the tower; Rook:
  "There are too many of them, Mr. Crane."; Crane: "This is not over, farmer. I always come back." ("We'll be ready!").
  The car speeds away and everyone cheers. The ending itself stays warm.

## The cast and their voices

Their art is in the Drive folder "characters for merge keeper" (see ASSET_LIST.md, 4). In the code the townsfolk
keep the first cast's ids (saves and story lines use them): `ruby` is Ellis, `hattie` Bram, `finn` Mira, `poppy` Mae.

| Who | Look | Voice | Wants / arc |
|---|---|---|---|
| Clara Everhart (you, the new farmer) | blonde braid with a red bow, red vest, green trousers, toolbox, blueprints, an old key | (you don't speak) | fixes the farm, follows the notes |
| Mayor Bramble | dark curly hair, green vest, red tie, pocket watch, a pile of letters, always a cup of tea | grand, a bit vain: "Splendid!", "My dear farmer" | hides his guilt (he let Grimsby in), confesses, makes it right |
| Ellis Spokewell (carpenter) | brown hair, blue shirt, leather apron full of tools | blunt, quick, teasing: "Boom!", calls you "newbie", later "boss" | trusts nobody at first, learns to trust |
| Bram Goodbarrel (rancher) | big and bearded, red plaid shirt, braces, hammer on his belt | loud and warm: "Howdy, partner!", "Yee-haw!" | reads his animals like clues |
| Mira Quayle (fisher) | long black hair, striped shirt, mustard vest, a compass and a coil of rope | calm, jokey, fish puns, tells old stories | the keeper of the legend |
| Mae Bloombarrow (florist) | small, red curls, pink headscarf, flowery apron, watering can, rain boots | dreamy, kind, notices small things (smells cinnamon) | talks to plants |
| Marigold (shopkeeper) | red hair, green dress, apron | sweet, chatty, "dear", "Hee hee!" | the Friend; slips once ("silver" key) |
| Mr. Grimsby (Reggie Bramble, the Mayor's son) | never seen: grey coat, city shoes, black car | grey typed letters, cold and pushy; in person a quiet voice that sings his mom's song | wants the land, and his mom's bell; works for Mr. Crane; quits and comes home at the festival |
| Mr. Crane (the boss) | a handsome man in his forties: dark hair grey at the sides, navy jacket, white open-collar shirt, a gold bird pin | warm and charming as a neighbour; soft and cold when it shows: "You work for ME." | befriends you with a gift; wants the bell's gold; driven off at the festival; "I always come back" |
| Rook (his driver) | a pretty young woman in a leather aviator cap with brass goggles, a black bob, a dark-red scarf | bright and friendly, then short and sharp: "The boss does not like to wait." | watches the farm from the black car, follows the Friend's lantern |

## Fair-play clues (all point to Marigold)

Green wax seals (she sells "candles, green wax and string"), little gold lanterns ("two for a coin" at her shop),
cinnamon on the notes (her cinnamon buns), small boots with flour, the red-haired Keeper in Mira's story, and her slip
at the Market after the key turns up: "Keep that silver key safe" (nobody told her it was silver).

## Red herrings, each cleared

| Suspect | Why | Cleared |
|---|---|---|
| Mira | a lantern by the fence at night | her lantern is big and green (aqua1) |
| Mayor | sweats about the footprints | confesses he let Grimsby in (farm28) |
| Mae | tiniest feet, out at midnight | her boots have flowers, not flour (town5) |
| Ellis | the bell's rope is in his shed | he found it in the river, to fix it (town6) |

## Chapters (each opens on a cliffhanger)

1. **A Note in the Planks** (Barnyard): the first note, the night lantern, two sets of footprints, Grimsby's first letter.
2. **The Silver Key** (Hen House, Storeroom): the hens scream at night; the key in the nest; map piece; note 2 warns of the grey coat.
3. **The Big Wheel** (fields, Hay Field): Grimsby's car watches; Mae smells cinnamon; the Mayor confesses; the windmill's note sends you to Mira; the car follows the Friend's lantern into town.
4. **Fog Over Town** (town, Compost Yard, Fish Pond): first guess; Ellis's rope; Mira's legend and alibi; note 4; the map shows an X on the tower.
5. **The Golden Bell** (town, Flower Garden): Mr. Crane's letter (the festival deadline); last guess; the reveal in the tower; the bell rings and the families come home; the carving inside the bell teases **the Silver Bell** (season 2).

## What keeps players coming back

- Cliffhangers at every chapter start and a 🔍 on every job that hides a clue.
- The case file in the job list: clues found, suspects with notes, your guess, and where the next clue hides.
- Two "Who is the Friend?" guesses; a right guess pays 💎25 at the reveal.
- Small choices in scenes, each with its own reply.
- "The story so far" when you come back after 8 hours.
- A line of town talk on the daily gift card, from the chapter you're in.
- Grimsby's letters raise the stakes as you get closer.
