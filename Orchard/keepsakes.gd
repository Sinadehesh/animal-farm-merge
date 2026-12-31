extends RefCounted
## Small, optional scenes. First, the two names in stable stage order.
## Each line gives the speaker, the words, and both performers' intentions.
const MOMENTS={
    "clara":["Seven nights","clara","mayor",[
        [0,"I brought seven pairs of socks.","calm","think"],
        [1,"Planning to leave on Sunday?","think","shy"],
        [0,"I was.","shy","calm"],
        [0,"Where do you hang the washing?","happy","happy"]]],
    "hattie":["The roll call","hattie","clara",[
        [0,"Daisy. Violet. Pearl. Violet.","think","calm"],
        [1,"That’s Violet twice.","sly","surprised"],
        [0,"One of them only comes when I call her sister.","shy","think"],
        [1,"Try whispering it.","happy","sly"]]],
    "ruby":["The mark","clara","ruby",[
        [0,"Should I sand this nick out?","think","surprised"],
        [1,"That’s how tall I was the day Dad let me use the saw.","calm","shy"],
        [0,"Then come stand against the door.","happy","think"],
        [1,"I’ll get the pencil.","happy","happy"]]],
    "poppy":["For the kitchen","poppy","clara",[
        [0,"You can take any flower in the garden.","happy","think"],
        [1,"That one. With the crooked stem.","calm","surprised"],
        [0,"It won’t stand up straight in a vase.","think","sly"],
        [1,"Neither does my vase.","sly","happy"]]],
    "finn":["Two knocks","finn","clara",[
        [0,"Two knocks on the hull. Every morning.","think","surprised"],
        [1,"Someone in there?","scared","sly"],
        [0,"A duck. She brings a pebble.","happy","think"],
        [1,"How much is a trip across?","sly","happy"]]],
    "shopkeeper":["The last loaf","clara","shopkeeper",[
        [0,"You saved the end piece for me.","surprised","happy"],
        [1,"You always came in asking for it.","calm","shy"],
        [0,"Marigold, I was eight.","shy","think"],
        [1,"Oh. Do you want the middle now?","sly","happy"]]],
    "rook":["A shorter route","rook","clara",[
        [0,"I marked a shortcut on your map.","happy","think"],
        [1,"It goes the long way round.","think","sly"],
        [0,"It goes past the bakery.","sly","surprised"],
        [1,"Give me a minute. I’ll get my coat.","happy","happy"]]],
    "mayor":["At the window","mayor","clara",[
        [0,"I used to count lit windows on my way home.","calm","think"],
        [1,"How many tonight?","think","sad"],
        [0,"Six. Same as yesterday.","sad","shy"],
        [1,"Seven. I just bought a lamp.","happy","happy"]]],
    "crane":["An appraisal","clara","crane",[
        [1,"Do you know what an acre here is worth?","sly","think"],
        [0,"Three hundred jars of jam. In a bad year.","calm","surprised"],
        [1,"In a good year?","think","happy"],
        [0,"We run out of jars.","sly","happy"]]]
}

# Stage-left and stage-right owners on each beat. Read backwards for Previous.
const PROPS={
    "clara":["HouseKey",1,1,0,0],
    "hattie":["Sparrow",0,0,0,1],
    "ruby":["Pencil",1,1,1,0],
    "poppy":["Daisy",0,0,1,1],
    "finn":["Feather",0,0,0,1],
    "shopkeeper":["Loaf",1,0,0,0],
    "rook":["Route",0,1,1,1],
    "mayor":["Lantern",1,1,1,0],
    "crane":["Preserves",0,0,1,1]
}
