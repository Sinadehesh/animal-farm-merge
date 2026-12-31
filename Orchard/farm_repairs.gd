extends "res://workshop.gd"
## Individual sets share the active location's mesh batches. Coordinates are
## local to each work site unless the prop attaches to a moving body.
var k
var world
const OAK="97522f"
const HONEY="df9145"
const IVORY="fff0c7"
const RED="cf4835"
const TEAL="237d78"
const INK="56342c"
const BRASS="fbb13e"

func install(owner):
    k=owner
    world=k.world
    batches=k.batches
    seedling.seed=hash(k.zone)
    if k.zone=="henhouse":poultry()
    if k.zone=="bigbarn":loft()
    if k.zone=="fieldgate":gateway()
    if k.zone=="berryrows":berries()
    if k.zone=="orchard":orchard()
    if k.zone=="windmill":grist()
    if k.zone=="meadow":pasture()
    if k.zone=="stables":paddock()
    if k.zone=="town":municipal()
    if k.zone=="market":closed_market()
    k.count+=count

func site(id,x,z,after=true):
    var at=Vector3(x,0,z)
    k.marks[id]=at
    return k.select(world,id,at,after)

func attached(parent,id,at,after=true):
    k.marks[id]=parent.to_global(at)
    return k.select(parent,id,at,after)

func sack(n,p,c):
    ball(n,p+Vector3.UP*.39,Vector3(.367,.449,.324),c)
    cyl(n,p+Vector3.UP*.785,.173,.172,c,Vector3(PI,0,0),"pot")
    ring(n,p+Vector3.UP*.701,.149,INK)

func eggs(n,p):
    for j in 5:ball(n,p+Vector3(.182*sin(j*1.257),.082,.159*cos(j*1.257)),Vector3(.093,.131,.091),IVORY)

func nest(n,p):
    for i in 3:ring(n,p+Vector3.UP*(.085+i*.082),.417+.034*i,[OAK,HONEY,BRASS][i])

func pennants(n,x1,x2,y,z):
    for s in [x1,x2]:cyl(n,Vector3(s,y*.5,z),.046,y,TEAL)
    var last=Vector3(x1,y,z)
    for i in 10:
        var u=(i+1)*.1
        var tip=Vector3(lerpf(x1,x2,u),y-.41*sin(PI*u),z)
        bar(n,last,tip,.016,INK)
        k.cloth_sail(n,[last,tip,(last+tip)*.5-Vector3.UP*.396],k.COLS[i%5])
        last=tip

func poultry():
    var house=k.house(world,-3.36,-4.47,.152,.807,"ffb43f","b54334","coop")
    k.tree(world,7.89,-5.61,.91,true)
    var straw=site("hen1",-2.01,-.44,false)
    for i in 49:
        var p=Vector3(rand(-1.26,1.02),.085,rand(-.447,.533))
        box(straw,p,Vector3(.43,.043,.066),pick(["c18e35","ae7135","dab550"]),Vector3(.03,rand(-3,3),.12))
    var sacks=site("hen2",-5.99,-1.64,false)
    for s in [-1,1]:sack(sacks,Vector3(s*.36,0,0),"a38a65")
    var grime=attached(house,"barn31",Vector3(0,0,1.867),false)
    for i in 32:
        ball(grime,Vector3(rand(1.,2.46)*pick([-1,1]),rand(.19,.85),0),Vector3(.19,.18,.042),"966333")
    for fixed in [false,true]:
        var latch=attached(house,"barn32",Vector3(.631,.799,2.246),fixed)
        box(latch,Vector3.ZERO,Vector3(.702,.125,.11),BRASS if fixed else INK,Vector3(0,0,0 if fixed else 1.18))
        ball(latch,Vector3(0,0,.086),.088,INK)
        var rail=site("hen6",.644,-4.11,fixed)
        for s in [-1,1]:cyl(rail,Vector3(.76*s,.56,0),.097,1.122,OAK)
        bar(rail,Vector3(-.84,1.11,0),Vector3(.84,1.11 if fixed else .35,0),.084,HONEY)
    var trim=attached(house,"barn36",Vector3(0,0,2.152))
    for s in [-1,1]:
        box(trim,Vector3(.82*s,1.123,0),Vector3(.151,2.279,.122),TEAL)
        box(trim,Vector3(s*1.804,.879,-.108),Vector3(1.13,.207,.376),TEAL)
        k.flowers(trim,s*1.804,-.089,.78,"ed4463",.982)
    box(trim,Vector3(0,2.212,0),Vector3(1.971,.158,.177),TEAL)
    var wire=site("hen4",2.99,-2.31)
    k.fence(world,3.187,-5.846,7.935)
    for x in [.514,5.572]:
        k.fence(world,x,-2.31,2.814,0,false)
        for i in 15:
            var u=x-4.25+.174*i
            for s in [-1,1]:bar(wire,Vector3(u,.13,0),Vector3(u+s*.175,.76,0),.015,"c8ceac")
    var trough=node(world,"Cedar_trough",Vector3(2.77,0,-1.33))
    box(trough,Vector3(0,.248,0),Vector3(1.65,.43,.814),OAK)
    for s in [-1,1]:box(trough,Vector3(0,.514,.36*s),Vector3(1.73,.14,.12),HONEY)
    box(attached(trough,"hen5",Vector3(0,.509,0)),Vector3.ZERO,Vector3(1.61,.075,.607),"53c8da")
    var feeder=site("hen7",4.48,-1.45)
    cyl(feeder,Vector3.UP*.134,.435,.194,RED)
    cyl(feeder,Vector3.UP*.566,.29,.734,IVORY)
    cyl(feeder,Vector3.UP*.994,.427,.261,RED,Vector3.ZERO,"cone")
    for i in 7:
        var plank=world if i%3!=1 else site("barn35",-3.03,-1.665)
        var p=Vector3(-3.03,.256-i*.036,-2.519+i*.231) if plank==world else Vector3(0,.256-i*.036,-.854+i*.231)
        box(plank,p,Vector3(1.167,.106,.227),HONEY,Vector3(.156,0,0))
    k.bed(world,5.28,3.23,"veg",5)
    k.fence(site("barn42",5.28,3.99),0,0,3.667)
    var nest_at=site("hen3",-1.023,-1.948)
    nest(nest_at,Vector3.ZERO)
    for j in 4:
        k.animal(nest_at,Vector3(1.164+j*1.303,.042,-1.27-j%2*.516),"hen",.311)
        var body=k.critters[-1][1]
        var coat=k.select(body,"barn34")
        ball(coat,Vector3(0,.333,0),Vector3(.274,.274,.251),[TEAL,RED,"966abe",BRASS][j])
        for s in [-1,1]:ball(coat,Vector3(s*.241,.361,0),Vector3(.096,.168,.192),IVORY)
    k.marks.barn34=Vector3(1.5,0,-3.66)
    var basket=node(world,"Gathering",Vector3(-4.68,0,-1.643))
    nest(basket,Vector3.ZERO)
    eggs(attached(basket,"hen8",Vector3.UP*.269),Vector3.ZERO)
    var coop=site("hen9",3.41,-4.957)
    box(coop,Vector3(0,.688,0),Vector3(1.81,1.412,1.322),"dd6045")
    k.roof(coop,1.34,2.18,1.52,.826,"337a78")
    box(coop,Vector3(0,.476,.684),Vector3(.721,.941,.105),INK)
    var boxes=site("hen10",-5.964,-2.825)
    box(boxes,Vector3(0,.481,0),Vector3(1.912,.931,1.117),OAK)
    for s in [-1,1]:
        box(boxes,Vector3(s*.45,.491,.55),Vector3(.812,.735,.073),INK)
        nest(boxes,Vector3(.45*s,.108,.69))
    var wool=site("barn30",-1.023,-1.948)
    for i in 10:ball(wool,Vector3(.348*cos(i*.628),.303,.348*sin(i*.628)),.112,IVORY)
    var spare=site("barn34",-1.659,-2.68)
    box(spare,Vector3(0,.18,0),Vector3(.698,.352,.429),TEAL)
    for j in 3:box(spare,Vector3(0,.398+j*.089,0),Vector3(.562,.092,.424),[RED,IVORY,BRASS][j])
    var grain=site("barn33",.184,-1.118)
    for i in 43:ball(grain,Vector3(rand(-.71,.671),.072,rand(-.413,.35)),.046,BRASS)
    cyl(site("barn37",6.13,-1.61),Vector3.UP*.067,.771,.133,"ecba71")
    var roost=site("barn39",5.794,-4.604)
    for s in [-1,1]:cyl(roost,Vector3(.565*s,.686,0),.072,1.372,OAK)
    box(roost,Vector3.UP*1.377,Vector3(1.486,.136,.178),TEAL)
    var nursery=site("barn45",-5.023,2.805)
    for j in 3:
        k.animal(nursery,Vector3(.712*(j-1),.015,.057),"hen",.149)
        k.critters[-1][0].scale=Vector3.ONE*.61
    k.hedge(site("barn43",-6.747,-.802),0,0,1.343)
    var vane=attached(house,"barn46",Vector3(0,6.514,-.41))
    cyl(vane,Vector3.UP*.44,.054,.89,INK)
    bar(vane,Vector3(-.672,.739,0),Vector3(.682,.739,0),.047,BRASS)
    cyl(vane,Vector3(.592,.733,0),.182,.372,BRASS,Vector3(0,0,-PI/2),"cone")
    pennants(site("barn47",2.984,-2.294),-3.49,3.49,2.72,0)
    k.lantern(attached(house,"barn38",Vector3(1.122,1.74,2.238)),Vector3.ZERO,false)
    eggs(site("barn40",-1.023,-1.948,false),Vector3.UP*.254)
    eggs(site("barn40",-1.976,3.617),Vector3.UP*.177)
    nest(site("barn41",-1.976,3.617),Vector3.ZERO)
    var tea=site("barn44",1.922,3.341)
    cyl(tea,Vector3.UP*.331,.338,.604,OAK)
    ball(tea,Vector3.UP*.862,Vector3(.348,.349,.32),RED)
    ring(tea,Vector3.UP*.831,.379,IVORY)
    ball(tea,Vector3.UP*1.21,.097,BRASS)


func crate(n,p,c):
    box(n,p+Vector3.UP*.413,Vector3(.925,.796,.842),OAK)
    for i in 4:
        box(n,p+Vector3(0,.122+i*.19,.423),Vector3(.914,.165,.058),c)
    for s in [-1,1]:
        box(n,p+Vector3(.425*s,.405,.46),Vector3(.098,.835,.082),HONEY)
    box(n,p+Vector3(0,.42,.487),Vector3(1.116,.097,.068),HONEY,Vector3(0,0,.678))

func loft():
    # Keep the timber shell and shelf supports intact even on a fresh save.
    for i in 35:
        if i!=12:board(world,Vector3((i-17)*.521,-.011,0),Vector3(.512,.064,14.4),pick(["ab6236","c1854b","b67749"]))
        # Stagger the end joints, with dark peg holes on each board.
        for j in 3:
            var x=(i-17)*.521
            var z=-4.224+j*3.721+((i*5)%7)*.422
            board(world,Vector3(x,.023,z),Vector3(.504,.005,.022),"784328")
            for sign_x in [-1,1]:
                cyl(world,Vector3(x+sign_x*.149,.026,z+.089),.021,.008,"794127")
        board(world,Vector3((i-17)*.521,2.4,-5.168),Vector3(.511,4.804,.174),pick(["914527","995435","834836"]))
    for fixed in [false,true]:
        var strip=site("barn52",-2.605,.45,fixed)
        board(strip,Vector3(0,-.011,-.45),Vector3(.512,.064,14.4),"cd9051" if fixed else "714234")
        for z in [-.84,.77]:
            for x in [-.142,.142]:
                cyl(strip,Vector3(x,.041,z),.048,.024 if fixed else .171,INK)
        var scrolls=site("big2",-4.729 if fixed else -1.142,-4.289 if fixed else -.126,fixed)
        for j in 6:
            var at=Vector3(-.61+j*.249,1.743,0) if fixed else Vector3(.61*cos(j),.193,.48*sin(j))
            var rot=Vector3.ZERO if fixed else Vector3(PI/2,j*2.7,0)
            cyl(scrolls,at,.122,.704,IVORY,rot)
            cyl(scrolls,at,.134,.119,RED,rot)
    var dust=site("barn48",-4.61,-4.04,false)
    var webs=site("barn60",0,-4.421,false)
    for s in [-1,1]:
        for i in 3:box(world,Vector3(s*(2.58+2.94*i),2.394,-4.97),Vector3(.256,4.81,.256),INK)
        box(world,Vector3(8.34*s,.863,-1),Vector3(.362,1.74,8.231),OAK)
        k.pane(world,Vector3(s*1.123,2.684,-5.02),1.661,2.13)
        var drape=site("barn55",s*2.073,-4.747)
        for i in 5:ball(drape,Vector3(.096*i*s,2.688,.016*(i%2)),Vector3(.132,1.39,.159),[TEAL,"46a99a"][i%2])
        box(drape,Vector3(.218*s,2.333,.071),Vector3(.656,.201,.292),BRASS)
        var clasp=site("barn61",s*1.121,-4.788)
        box(clasp,Vector3(0,2.701,0),Vector3(.586,.155,.156),BRASS)
        ball(clasp,Vector3(0,2.699,.127),.118,INK)
        var corner=Vector3(s*6.568,3.98,.253)
        for i in 7:
            var u=Vector3(-s*sin(i*.2618),-cos(i*.2618),0)
            bar(webs,corner,corner+u*1.822,.018,IVORY)
            if i:
                var v=Vector3(-s*sin((i-1)*.2618),-cos((i-1)*.2618),0)
                for j in 4:bar(webs,corner+u*(.46+j*.398),corner+v*(.46+j*.398),.017,IVORY)
        for x in [2.83,6.42]:
            box(world,Vector3(x*s,1.942,-4.311),Vector3(.156,3.883,.774),INK)
        for i in 4:
            var h=.446+.858*i
            if i in [0,1,2]:box(world,Vector3(4.62*s,h,-4.37),Vector3(3.55,.137,.932),HONEY)
            else:
                for fixed in [true,false]:
                    var board_at=site("big3",4.62*s,-4.37,fixed)
                    box(board_at,Vector3(0,h if fixed else h-.312,0),Vector3(3.55,.137,.932),HONEY if fixed else OAK,Vector3(0,0,0 if fixed else .184*s))
            for j in 8:ball(dust,Vector3(4.61+4.62*s+rand(-1.576,1.56),h+.022,.146),Vector3(.132,.061,.084),"795136")
        for j in 4:
            var x=s*(3.377+j*.809)
            var jar=site("big5",x,-4.241)
            var h=2.267
            cyl(jar,Vector3(0,h+.281,0),.267,.579,[TEAL,RED,"8eb43b","f0b326"][j])
            cyl(jar,Vector3(0,h+.602,0),.238,.131,INK)
            var label=attached(jar,"barn49",Vector3(0,h+.312,.267))
            box(label,Vector3.ZERO,Vector3(.337,.262,.053),IVORY)
            # Hand-painted preserve labels match the fruit inside.
            var fruit_color=["d45068","e84429","9fc844","ff9727"][j]
            ball(label,Vector3(.0,-.013,.037),Vector3(.071,.077,.022),fruit_color)
            ball(label,Vector3(.04,.064,.041),Vector3(.049,.024,.021),"567b34",Vector3(0,0,.45))
            ball(label,Vector3(-.028,.009,.057),.013,IVORY)
            ring(jar,Vector3(0,h+.514,0),.274,BRASS)
        var light=site("barn65",s*2.594,-4.133)
        k.lantern(light,Vector3(0,2.813,0),false)
        var lamp=site("barn57",s*2.594,-4.133)
        ring(lamp,Vector3(0,2.829,0),.337,BRASS)
        bar(lamp,Vector3(0,3.45,0),Vector3(0,3.45,-.804),.049,BRASS)
        bar(world,Vector3(s*2.594,3.49,-4.12),Vector3(s*2.594,4.8,-4.12),.028,INK)
        for i in 3:
            var x=s*(3.331+.744*i)
            var herbs=site("barn53",x,-3.798)
            bar(herbs,Vector3.UP*3.794,Vector3.UP*3.336,.03,HONEY)
            for j in 5:ball(herbs,Vector3(.111*(j-2),3.207,0),Vector3(.102,.321,.104),pick(["508340","84a434","5c953e"]),Vector3(0,0,(j-2)*.28))
            # Sage and lavender tied with a loop of golden twine.
            ring(herbs,Vector3(0,3.456,0),.166,"f0a94d")
            for j in [-1,0,1]:
                var end=Vector3(.182*j,2.898-.074*float(j==0),.13)
                bar(herbs,Vector3(0,3.466,.1),end,.021,"568146")
                for petal in 3:
                    ball(herbs,end+Vector3(.027*float(petal%2),.079*petal,0),Vector3(.052,.073,.049),["8351b2","b172ce","d8a2e8"][petal])
    # Shelves and sorting boxes are useful before the goods arrive.
    for j in 4:
        var bin=site("barn49",3.42+j*.807,-4.019)
        box(bin,Vector3(0,1.308,.179),Vector3(.514,.18,.048),IVORY)
        ball(bin,Vector3(0,1.308,.211),.054,RED)
    for j in 3:
        var tile=site("barn51",-6.741+j*.71,-1.7)
        box(tile,Vector3.UP*.054,Vector3(.631,.074,.27),[RED,TEAL,IVORY][j])
    var table=site("big1",-.79,-2.974)
    k.bench(table,Vector3.ZERO,0,1.237)
    var broken=site("big1",-.79,-2.974,false)
    box(broken,Vector3(0,1.101,0),Vector3(2.84,.18,1.284),OAK,Vector3(0,0,.043))
    for j in [-1,1]:box(broken,Vector3(1.19, .544,.51*j),Vector3(.174,1.088,.161),INK)
    box(broken,Vector3(-.947,.524,0),Vector3(.185,1.211,.219),INK,Vector3(0,0,-.726))
    for i in [-1,1]:
        var stool=site("barn50",-.772+i*1.961,-2.388)
        cyl(world,Vector3(stool.position.x,.299,-2.388),.319,.607,OAK)
        cyl(stool,Vector3.UP*.67,.398,.157,RED)
        ring(stool,Vector3.UP*.739,.327,BRASS)
    var scale=site("barn54",-.179,-2.974)
    scale.position.y=1.202
    cyl(scale,Vector3.UP*.059,.281,.107,INK)
    cyl(scale,Vector3.UP*.477,.047,.971,BRASS)
    box(scale,Vector3.UP*.864,Vector3(1.116,.087,.083),BRASS)
    for s in [-1,1]:
        cyl(scale,Vector3(s*.448,.417,0),.224,.106,BRASS)
        bar(scale,Vector3(s*.448,.417,0),Vector3(s*.448,.885,0),.021,INK)
    var hamper=site("big6",-1.642,-2.911)
    nest(hamper,Vector3.UP*1.189)
    ring(hamper,Vector3.UP*1.527,.367,OAK,Vector3(PI/2,0,0))
    for i in 5:
        var bags=site("big4",-6.677+i%3*.69,-2.611+i/3*.617)
        sack(bags,Vector3.ZERO,"d9b677")
        var tag=attached(bags,"barn51",Vector3(0,.38,.319))
        box(tag,Vector3.ZERO,Vector3(.354,.197,.046),[RED,TEAL,IVORY][i%3])
    for j in 3:
        var x=5.667+j*.973
        crate(world,Vector3(x,.024,-2.481),HONEY)
        var fill=site("big7",x,-2.481)
        for i in 6:ball(fill,Vector3((i%3-1)*.244,.847,-.163+i/3*.292),.171,pick(["d84328","8abb39",BRASS]))
        var stack=site("barn56",3.41+j*.966,-2.998)
        for t in (3-j):crate(stack,Vector3(0,.828*t,0),"c67d44")
    var notes=site("barn62",1.695,-4.285)
    box(notes,Vector3(0,1.871,0),Vector3(1.451,1.119,.141),HONEY)
    for i in 3:
        box(notes,Vector3(.42*(i-1),1.881,.102),Vector3(.404,.752,.046),IVORY,Vector3(0,0,.161*(i-1)))
        ball(notes,Vector3(.42*(i-1),2.189,.137),.063,RED)
    for i in 5:
        var twine=site("barn63",-3.348-.568*i,-4.145)
        for j in 4:ring(twine,Vector3.UP*(.581+j*.118),.273,[RED,TEAL,HONEY][i%3])
    var carpet=site("big8",0,1.055)
    for j in 5:board(carpet,Vector3(0,.028+j*.004,0),Vector3(8.934-.2*j,.012,3.54-.2*j),["b63636",BRASS,"9c2228",IVORY,"a52938"][j])
    for j in 11:box(carpet,Vector3((j-5)*.655,.053,0),Vector3(.407,.013,.407),"ef953b",Vector3(0,PI/4,0))
    var runner=site("barn64",.0,3.967)
    box(runner,Vector3.UP*.041,Vector3(2.31,.048,2.449),TEAL)
    for i in [-1,1]:box(runner,Vector3(i*.973,.074,0),Vector3(.084,.036,2.409),BRASS)
    k.bench(world,Vector3(-4.787,0,3.519),0,.831)
    box(site("barn58",-4.787,3.519),Vector3.UP*.849,Vector3(1.868,.215,.869),TEAL)
    var quilts=site("barn59",5.153,3.45)
    k.bench(world,Vector3(5.153,0,3.45))
    for i in 4:box(quilts,Vector3.UP*(1.027+i*.142),Vector3(1.953,.149,1.013),[IVORY,RED,TEAL,BRASS][i])


func bramble(id,x,z,dead=false):
    var weeds=site(id,x,z,false)
    for i in 14:
        var p=Vector3(rand(-.66,.66),0,rand(-.34,.34))
        var tip=p+Vector3(rand(-.3,.32),rand(.293,.793),0)
        bar(weeds,p,tip,.031,INK if dead else "556728")
        bar(weeds,p.lerp(tip,.5),tip+Vector3(.117,-.131,.062),.025,OAK)
        if not dead:ball(weeds,tip,Vector3(.087,.237,.066),"758133",Vector3(.21,i,-.594))

func cart(id,x,z,up=true):
    var body=site(id,x,z,up)
    if not up:body.rotation.z=.666
    box(body,Vector3.UP*.553,Vector3(1.754,.155,.97),OAK)
    for s in [-1,1]:
        ring(body,Vector3(.0,.498,.625*s),.49,INK,Vector3(PI/2,0,0))
        for j in 4:box(body,Vector3(0,.485,.627*s),Vector3(.812,.06,.073),HONEY,Vector3(0,0,j*.785))
        for j in 2:
            box(body,Vector3(0,.706+j*.17,s*.485),Vector3(1.811,.146,.086),RED)
            box(body,Vector3(s*.858,.706+j*.17,0),Vector3(.084,.146,.994),HONEY)
        box(body,Vector3(1.238,.506,s*.363),Vector3(.904,.098,.099),INK,Vector3(0,0,-.249))
    return body

func signboard(id,x,z,c,fruit):
    var post=site(id,x,z)
    box(post,Vector3.UP*.697,Vector3(.133,1.399,.143),OAK)
    box(post,Vector3.UP*1.272,Vector3(1.29,.741,.153),IVORY)
    box(post,Vector3(0,1.277,.081),Vector3(1.182,.625,.056),c)
    if fruit:
        for i in 3:ball(post,Vector3((i-1)*.243,1.244,.154),.154,[BRASS,RED,"a5c43e"][i])
        for i in [-1,1]:ball(post,Vector3(.129*i,1.443,.176),Vector3(.16,.049,.048),"9ac639",Vector3(0,0,.4*i))
    else:
        bar(post,Vector3(-.371,1.28,.148),Vector3(.37,1.28,.148),.051,IVORY)
        for i in [-1,1]:bar(post,Vector3(.128,1.28+.186*i,.148),Vector3(.37,1.28,.148),.051,IVORY)

func gateway():
    bramble("farm2",-4.695,-1.233)
    bramble("farm4",.657,-1.664,true)
    bramble("farm41",-5.577,2.669)
    var rock=site("farm3",-2.973,-1.719,false)
    for j in 4:k.rock(rock,rand(-.434,.414),rand(-.27,.271),.14,.596-j*.075)
    var mud=site("farm35",-2.851,-.312,false)
    for j in 22:ball(mud,Vector3(rand(-.732,.721),.053,rand(-.913,.474)),Vector3(.131,.048,.193),"9c6236")
    for clean in [false,true]:
        var ditch=site("farm30",-5.91,-2.116,clean)
        box(ditch,Vector3.UP*.044,Vector3(2.863,.093,.422),"54b2ca" if clean else "725630")
        for i in 8:k.rock(ditch,-1.25+i*.36,.239,.04,.173)
        var gate=site("farm6",-2.98,-2.489,clean)
        for s in [-1,1]:
            var door=node(gate,"Leaf",Vector3(s*1.394,0,0),s*.0 if not clean else -s*1.47)
            if not clean:door.rotation.z=.213*s
            for j in 6:
                var pos=Vector3(-s*(.138+j*.215),.74,0)
                box(door,pos,Vector3(.17,1.411,.118),TEAL if clean else OAK)
                ball(door,pos+Vector3.UP*.704,Vector3(.084,.123,.064),BRASS if clean else HONEY)
            for h in [.476,1.12]:box(door,Vector3(-s*.676,h,.076),Vector3(1.354,.134,.127),IVORY if clean else INK)
        var tool=site("farm8",-6.387,-.575,clean)
        for s in [-1,1]:
            bar(tool,Vector3(.48,.204,.129*s),Vector3(-.588,1.187,.263*s),.063,OAK)
            box(tool,Vector3(.325,.294,.174*s),Vector3(.746,.353,.128),"96acc4" if clean else "944331",Vector3(0,.376*s,.172))
    for x in [-4.443,-1.51]:
        box(world,Vector3(x,1.063,-2.484),Vector3(.326,2.136,.316),IVORY)
        ball(world,Vector3(x,2.19,-2.484),.214,BRASS)
        var hinge=site("farm33",x,-2.319)
        for y in [.397,1.241]:box(hinge,Vector3.UP*y,Vector3(.392,.192,.078),BRASS)
    k.fence(world,-6.226,-2.675,3.257)
    k.fence(world,.174,-2.675,2.98)
    var shed=node(world,"Tool_shed",Vector3(5.193,0,-4.413),-.228)
    box(shed,Vector3(0,1.127,0),Vector3(3.809,2.254,2.666),OAK)
    for j in 15:
        var x=(j-7)*.247
        var h=2.16+1.235*(1-absf(x)/1.85)
        board(shed,Vector3(x,h*.5,1.356),Vector3(.236,h,.162),"c88645")
    var paint=attached(shed,"farm43",Vector3(0,0,1.458))
    for j in 15:
        var x=(j-7)*.247
        var h=2.16+1.235*(1-absf(x)/1.85)
        board(paint,Vector3(x,h*.5,0),Vector3(.235,h,.06),"408471" if j%2 else "358675")
    for s in [-1,1]:
        k.pane(shed,Vector3(s*1.207,1.149,1.499),.633,.835)
        box(shed,Vector3(s*1.838,1.11,1.517),Vector3(.112,2.23,.118),IVORY)
    k.roof(attached(shed,"farm37",Vector3.ZERO),2.139,4.2,2.891,1.398,"436d86")
    var rafters=attached(shed,"farm37",Vector3.ZERO,false)
    for j in 5:
        for s in [-1,1]:bar(rafters,Vector3(0,3.487,j*.629-1.266),Vector3(s*2.08,2.131,j*.629-1.266),.079,INK)
    box(shed,Vector3(0,.951,1.516),Vector3(1.193,1.921,.083),INK)
    var door=attached(shed,"farm38",Vector3(0,0,1.624))
    box(door,Vector3.UP*.934,Vector3(1.115,1.859,.126),RED)
    for s in [-1,1]:box(door,Vector3(0,.901,.074),Vector3(.088,1.916,.118),IVORY,Vector3(0,0,s*.508))
    ball(door,Vector3(.426,1,.161),.093,BRASS)
    for up in [false,true]:
        var wagon=cart("farm7",2.021,-2.131,up)
        if not up:wagon.position.y=.517
        var grain=attached(wagon,"farm34",Vector3.UP*.64)
        for s in [-1,1]:sack(grain,Vector3(.353*s,0,0),"e0ba78")
    var bird=site("farm9",6.903,-1.928)
    cyl(bird,Vector3.UP*1.071,.063,2.141,OAK)
    box(bird,Vector3.UP*2.106,Vector3(.674,.69,.664),BRASS)
    k.roof(bird,2.438,.849,.763,.389,RED)
    ball(bird,Vector3(0,2.104,.335),Vector3(.133,.133,.029),INK)
    signboard("farm10",-1.226,-.706,TEAL,false)
    signboard("farm46",3.531,-1.295,RED,true)
    var pole=node(world,"Crow_keeper",Vector3(.396,0,-3.399))
    cyl(pole,Vector3.UP*1.259,.086,2.519,OAK)
    var coat=attached(pole,"farm5",Vector3.ZERO)
    box(coat,Vector3.UP*1.995,Vector3(1.763,.285,.307),TEAL,Vector3(0,0,.072))
    box(coat,Vector3.UP*1.713,Vector3(.693,.838,.432),"388693")
    ball(pole,Vector3.UP*2.459,.461,"eb9433")
    for s in [-1,1]:ball(pole,Vector3(.173*s,2.487,.414),.062,INK)
    var hat=attached(pole,"farm32",Vector3.UP*2.771)
    cyl(hat,Vector3.ZERO,.668,.127,BRASS)
    cyl(hat,Vector3.UP*.227,.411,.39,"c98029",Vector3.ZERO,"pot")
    cyl(hat,Vector3.UP*.104,.407,.088,RED)
    for j in 2:
        var bed=site("farm29",-5.247,-4.91-j*1.41)
        box(bed,Vector3.UP*.105,Vector3(4.32,.204,1.043),"75462b")
        var shoots=site("farm40",-5.247,-4.91-j*1.41)
        for i in 8:
            var x=(i-3.5)*.51
            ball(bed,Vector3(x,.21,0),Vector3(.121,.079,.087),BRASS)
            for s in [-1,1]:ball(shoots,Vector3(x+s*.11,.367,0),Vector3(.098,.244,.092),"78b92f",Vector3(0,0,-s*.826))
    var hedge=site("farm31",-5.517,-3.462)
    for i in 4:k.hedge(hedge,(i-1.5)*.888,0,.843)
    for x in [-4.977,-.94]:
        var gold=site("farm36",x,-2.849)
        for i in 3:
            var top=Vector3((i-1)*.453,1.482+.463*(i%2),0)
            bar(gold,top*Vector3(1,0,1),top,.043,"5e9526")
            k.blossom(gold,top,.298,BRASS,true)
            ball(gold,top+Vector3(0,0,.087),.129,INK)
    var packets=site("farm39",1.799,3.362)
    box(packets,Vector3.UP*.26,Vector3(1.693,.513,.686),OAK)
    for j in 5:
        box(packets,Vector3((j-2)*.311,.658,0),Vector3(.284,.518,.119),IVORY)
        ball(packets,Vector3((j-2)*.311,.689,.077),.109,k.COLS[j])
    var heap=site("farm42",2.11,-4.553)
    for j in 5:ball(heap,Vector3(.477*cos(j),.433,.448*sin(j)),.529,pick(["95612c","855132","89a83a"]))
    var gauge=site("farm44",6.306,-.571)
    cyl(gauge,Vector3.UP*.616,.057,1.23,INK)
    cyl(gauge,Vector3.UP*1.457,.162,.721,"63c6df")
    for i in 4:ring(gauge,Vector3.UP*(1.231+i*.161),.191,IVORY)
    k.bed(site("farm45",4.92,3.594),0,0,"veg",6)


func fruit(n,p,jam=false):
    if jam:
        cyl(n,p+Vector3.UP*.174,.148,.348,"ab203f")
        cyl(n,p+Vector3.UP*.214,.153,.117,IVORY)
        cyl(n,p+Vector3.UP*.377,.167,.077,RED)
        ball(n,p+Vector3(0,.224,.151),.049,"bf2858")
    else:
        ball(n,p,Vector3(.116,.155,.118),"eb2641")
        for i in 3:ball(n,p+Vector3.UP*.123,Vector3(.137,.033,.036),"549c38",Vector3(0,i*1.05,0))

func punnet(n,p,filled):
    box(n,p+Vector3.UP*.116,Vector3(.509,.231,.464),HONEY)
    for i in 3:box(n,p+Vector3((i-1)*.142,.094,.237),Vector3(.038,.148,.015),OAK)
    if filled:
        for i in 4:fruit(n,p+Vector3((i%2-.5)*.212,.271,(i/2-.5)*.221))

func berries():
    k.tree(world,7.44,-5.27,1.076,false,true)
    var soil=site("farm11",-3.667,-2.337)
    box(soil,Vector3.UP*.125,Vector3(5.012,.259,.999),"77432c")
    for s in [-1,1]:box(soil,Vector3(0,.181,s*.476),Vector3(5.108,.277,.073),HONEY)
    for watered in [false,true]:
        var plants=site("farm12",-3.655,-5.981,watered)
        for j in 9:
            var x=(j-4)*.624
            for s in [-1,1]:
                var top=Vector3(x+.122*s,.355 if watered else .147,.034)
                ball(plants,top,Vector3(.156,.345,.098),"6ab137" if watered else "a47928",Vector3(0,0,s*(.63 if watered else 1.292)))
            if watered:k.blossom(plants,Vector3(x,.58,0),.154,IVORY,true)
        var barrel=site("farm13",-6.992,-1.815,watered)
        if not watered:barrel.rotation.z=-.42
        cyl(barrel,Vector3.UP*.572,.501,1.1,OAK)
        for h in [.231,.945]:ring(barrel,Vector3.UP*h,.556,TEAL if watered else INK)
        cyl(barrel,Vector3.UP*1.13,.436,.059,"67cfee" if watered else INK)
        var mesh=site("farm14",-4.072,-6.59,watered)
        for j in 13:
            var p=Vector3(.428*(j-6),0,0)
            bar(mesh,p,p+Vector3(0,1.239,0) if watered else Vector3(rand(-.43,.43),.227,.572),.019,IVORY)
        if watered:
            for j in 5:bar(mesh,Vector3(-2.569,.207*j,0),Vector3(2.569,.207*j,0),.018,IVORY)
    var hole=site("farm15",-5.853,-.695,false)
    ball(hole,Vector3.ZERO,Vector3(.54,.136,.384),INK)
    for j in 9:ball(hole,Vector3(.486*cos(j*.698),.113,.36*sin(j*.698)),.137,OAK)
    var straw=site("farm16",-4.014,-4.909)
    for j in 51:box(straw,Vector3(rand(-2.57,2.44),.083,rand(-.314,.314)),Vector3(.31,.039,.061),BRASS,Vector3(0,j,0))
    var runners=site("farm47",-3.681,-2.351)
    for j in 8:
        var x=(j-3.5)*.606
        for i in 4:
            ball(runners,Vector3(x+.186*cos(i*1.571),.392,.177*sin(i*1.571)),Vector3(.213,.087,.124),"67ab29",Vector3(0,-i*1.571,.456))
        fruit(runners,Vector3(x,.554,0))
    var pipe=site("farm50",-6.562,-3.608)
    bar(pipe,Vector3(0,.286,-1.929),Vector3(0,.286,1.56),.078,TEAL)
    for j in 4:bar(pipe,Vector3(0,.287,j-1.6),Vector3(.401,.287,j-1.6),.065,BRASS)
    # A trading table is present before the shop opens. Each improvement
    # attaches separately so the campaign can finish the awning first.
    var counter=k.bench(world,Vector3(1.754,0,-3.147),0,1.443)
    for s in [-1,1]:box(counter,Vector3(s*1.089,1.24,0),Vector3(.097,2.48,.112),OAK)
    var canopy=attached(counter,"farm55",Vector3.UP*2.345)
    for i in 11:
        var x=(i-5)*.239
        var fabric="bf2344" if i%2==0 else IVORY
        box(canopy,Vector3(x,0,0),Vector3(.241,.093,1.429),fabric,Vector3(.261,0,0))
        ball(canopy,Vector3(x,-.232,.677),Vector3(.119,.177,.055),fabric)
    var shade=attached(counter,"farm61",Vector3(0,2.4,-.54))
    for j in 2:box(shade,Vector3(0,-.224-j*.252,0),Vector3(2.191,.247,.053),TEAL)
    var sign=attached(counter,"farm18",Vector3(0,.563,.569))
    box(sign,Vector3.ZERO,Vector3(1.614,.551,.113),TEAL)
    for j in 5:fruit(sign,Vector3((j-2)*.289,0,.108))
    k.lantern(sign,Vector3(1.052,.508,0),false)
    var path=site("farm48",-3.346,-3.282)
    for i in 10:box(path,Vector3(.527*(i-4.5),.045,0),Vector3(.506,.086,.525),"ebbd65")
    var cold=site("farm49",-1.293,-5.116)
    box(cold,Vector3.UP*.435,Vector3(1.824,.827,1.223),TEAL)
    for j in 4:
        box(cold,Vector3((j-1.5)*.445,.934,0),Vector3(.411,.085,1.339),"94dfdc",Vector3(.268,0,0))
        box(cold,Vector3((j-1.5)*.445,.879,.645),Vector3(.447,.096,.073),IVORY)
    var trolley=cart("farm58",5.34,-2.81)
    for i in 3:punnet(trolley,Vector3((i-1)*.534,1.006,0),true)
    for j in 3:
        var x=-.121+j*.868
        nest(world,Vector3(x,0,-1.484))
        var fresh=site("farm17",x,-1.484)
        for i in 6:fruit(fresh,Vector3(.227*cos(i*1.047),.338,.227*sin(i*1.047)))
    var gather=site("farm52",-4.451,-1.42)
    nest(gather,Vector3.ZERO)
    for i in 5:fruit(gather,Vector3(.21*sin(i*1.257),.351,.21*cos(i*1.257)))
    for i in 3:punnet(attached(counter,"farm53",Vector3((i-1)*.589,.959,0)),Vector3.ZERO,true)
    for i in 5:fruit(site("farm54",2.63+i*.336,-1.678),Vector3.ZERO,true)
    for i in 3:
        var pile=site("farm59",4.292+.529*i,-1.586)
        for j in (3-i):punnet(pile,Vector3.UP*(j*.246),false)
    var feed=site("farm60",-6.98,-4.12)
    sack(feed,Vector3.ZERO,"f2cd88")
    box(feed,Vector3(0,.423,.314),Vector3(.327,.184,.078),TEAL)
    bramble("farm56",-3.764,-3.779)
    k.bed(site("farm57",4.726,3.546),0,0,"8573c3",7)
    k.bed(site("farm62",-4.504,-4.141),0,0,"berry",6)
    var tape=site("farm63",-3.532,-2.713)
    for s in [-1,1]:cyl(tape,Vector3(s*2.592,.638,0),.036,1.276,OAK)
    for j in 13:
        var foil=node(tape,"Ribbon",Vector3((j-6)*.431,1.226,0))
        box(foil,Vector3(0,-.122,0),Vector3(.089,.248,.041),"b3f7ff")
        k.sway.append([foil,j,.473])
    bar(tape,Vector3(-2.586,1.238,0),Vector3(2.586,1.238,0),.017,IVORY)
    var tasting=site("farm64",1.922,3.66)
    k.picnic(tasting,Vector3.ZERO)
    for j in 3:fruit(tasting,Vector3(-.326+j*.341,.076,-.561),true)
    var netting=site("farm51",-3.644,-2.281)
    for j in 13:
        var x=(j-6)*.391
        for s in [-1,1]:bar(netting,Vector3(x,.219,.432*s),Vector3(x,.911,0),.012,IVORY)
    for s in [-1,0,1]:bar(netting,Vector3(-2.389,.884-abs(s)*.291,s*.191),Vector3(2.389,.884-abs(s)*.291,s*.191),.014,IVORY)


func orchard():
    for x in [-6.024,-1.152]:
        k.tree(world,x,-4.779,.966,true)
        var mulch=site("farm66",x,-4.779)
        ring(mulch,Vector3.UP*.032,1.176,"966035")
        var over=site("farm65",x,-4.779,false)
        for i in [-1,1]:
            bar(over,Vector3(0,1.67,.2),Vector3(i*1.251,1.511,1.226),.073,OAK)
            ball(over,Vector3(i*1.222,1.569,1.239),Vector3(.666,.541,.55),"739326")
        var lantern=site("farm81",x-.686,-3.509)
        bar(lantern,Vector3.UP*1.798,Vector3.UP*2.961,.026,INK)
        k.lantern(lantern,Vector3.UP*1.291,false)
    var limb=site("farm19",-3.183,-.396,false)
    bar(limb,Vector3(-.855,.17,.128),Vector3(.891,.13,-.29),.14,OAK)
    for i in [-1,1]:bar(limb,Vector3.ZERO,Vector3(.337*i,.478,.264),.062,INK)
    var fallen=site("farm20",-5.428,-.941,false)
    var leaves=site("farm80",1.923,.063,false)
    for j in 17:
        ball(fallen,Vector3(rand(-1.27,1.16),.15,rand(-.441,.434)),.139,pick(["95512d","c74322","bb6a34"]))
        ball(leaves,Vector3(rand(-2,2),.067,rand(-.713,.423)),Vector3(.132,.029,.081),pick([HONEY,"bd4b2b","9bb42c"]),Vector3(0,j,0))
    bramble("farm25",.057,-1.616)
    for fixed in [false,true]:
        var wall=site("farm21",-3.593,-3.224,fixed)
        for i in 12:
            if i in [5,6]:continue
            for j in 3:
                if not fixed and (j>0 or i%3==0):continue

                box(wall,Vector3((i-5.5)*.686,.163+j*.296,0),Vector3(.662,.277,.406),"b7a089" if fixed else "8c7961")
        var ladder=site("farm71",-4.843,-2.116,fixed)
        if not fixed:ladder.rotation.z=.347
        for s in [-1,1]:bar(ladder,Vector3(.414*s,0,0),Vector3(.414*s,3.456,-1.892),.064,OAK)
        for i in 7:
            if fixed or i%2:box(ladder,Vector3(0,.348+i*.441,-.193-i*.243),Vector3(.894,.098,.117),HONEY)
        var gate=site("farm74",-3.591,-3.229,fixed)
        for s in [-1,1]:
            box(gate,Vector3(.642*s,.67,0),Vector3(.141,1.36,.138),IVORY)
            box(gate,Vector3(0,.668+.271*s,0),Vector3(1.256,.144,.146),TEAL if fixed else OAK,Vector3(0,0,.0 if fixed else -.397))
    var boxes=site("farm22",-6.697,-2.226)
    crate(boxes,Vector3.ZERO,"c58542")
    crate(boxes,Vector3(.762,0,-.344),"b77b38")
    var stump=Vector3(-1.231,0,-1.851)
    cyl(world,stump+Vector3.UP*.391,.42,.807,OAK)
    cyl(site("farm23",stump.x,stump.z),Vector3.UP*.896,.841,.191,HONEY)
    var rope=site("farm26",-2.461,-2.91)
    var swing=node(rope,"Swing",Vector3(0,2.964,0))
    k.sway.append([swing,.6,.129])
    for s in [-1,1]:bar(swing,Vector3(.433*s,0,0),Vector3(.433*s,-2.261,0),.031,HONEY)
    box(swing,Vector3(0,-2.261,0),Vector3(1.091,.142,.528),TEAL)
    k.tree(site("farm27",1.463,-4.689),0,0,.701,true)
    var wrap=site("farm78",1.463,-4.689)
    for j in 4:ring(wrap,Vector3.UP*(.228+j*.179),.318,IVORY)
    var branch=site("farm67",-1.192,-4.801)
    bar(branch,Vector3.UP*1.26,Vector3(.981,1.933,1.431),.071,OAK)
    for j in 4:ball(branch,Vector3(.821+.114*j,1.934,1.391),Vector3(.252,.117,.199),"79be36")
    var boxhome=site("farm72",-6.579,-3.624)
    box(boxhome,Vector3.UP*1.731,Vector3(.556,.629,.596),RED)
    k.roof(boxhome,2.024,.629,.679,.23,TEAL)
    ball(boxhome,Vector3(0,1.748,.299),Vector3(.111,.111,.032),INK)
    var support=site("farm79",2.216,-2.316)
    for s in [-1,1]:box(support,Vector3(.494*s,.24,0),Vector3(.093,.489,.937),OAK)
    box(support,Vector3.UP*.396,Vector3(1.261,.113,1.191),HONEY)
    for raised in [false,true]:
        var mount=site("farm79",2.216,-2.316,raised)
        var bees=attached(mount,"farm24",Vector3.UP*(.445 if raised else .0))
        k.hive(bees,0,0)
    k.basket(site("farm68",-.287,-2.121),Vector3.ZERO)
    var press=site("farm69",3.662,-2.689)
    cyl(press,Vector3.UP*.511,.519,.955,HONEY)
    for s in [-1,1]:
        ring(press,Vector3.UP*(.55+s*.301),.575,INK)
        box(press,Vector3(.549*s,.895,0),Vector3(.091,1.772,.125),OAK)
    box(press,Vector3.UP*1.621,Vector3(1.32,.154,.174),OAK)
    cyl(press,Vector3.UP*1.466,.084,.962,INK)
    box(press,Vector3.UP*1.989,Vector3(.797,.088,.079),BRASS)
    for i in 4:
        var juice=site("farm70",3.674+.321*i,-1.784)
        cyl(juice,Vector3.UP*.232,.148,.44,BRASS)
        cyl(juice,Vector3.UP*.519,.073,.193,TEAL)
    for j in 5:k.flowers(site("farm73",-5.554+j*.617,2.781),0,0,1.166,k.COLS[j])
    var clover=site("farm75",1.353,2.571)
    for j in 17:
        var pt=Vector3(rand(-.52,.493),.119,rand(-.331,.421))
        for i in 3:ball(clover,pt+Vector3(.066*cos(i*2.094),0,.066*sin(i*2.094)),Vector3(.073,.036,.063),"479640")
    k.picnic(site("farm28",4.216,3.343),Vector3.ZERO)
    var pie=site("farm76",2.688,3.267)
    cyl(pie,Vector3.UP*.15,.439,.159,"b44629")
    for j in 5:box(pie,Vector3((j-2)*.14,.244,0),Vector3(.071,.061,.814-.074*abs(j-2)),BRASS)
    k.house(site("farm77",5.478,-5.652),0,0,-.196,.722,"cd6747","297467","coop")
    var pears=site("farm82",7.895,-2.326)
    k.tree(pears,0,0,.657)
    for i in 9:
        var pt=Vector3(1.183*cos(i*.698),1.506+.102*(i%3),1.18*sin(i*.698))
        ball(pears,pt,Vector3(.144,.178,.133),BRASS)
        ball(pears,pt+Vector3.UP*.167,.097,BRASS)


func municipal():
    # Preserve the footprints as the dust clears, even when shops are
    # restored in a different order.
    for entry in [["town2",-5.638,-4.372,.227],["town3",5.319,-4.476,-.238],["town6",-.126,-5.113,0.]]:
        var ruin=site(entry[0],entry[1],entry[2],false)
        ruin.rotation.y=entry[3]
        box(ruin,Vector3(0,.086,0),Vector3(4.277,.22,3.246),"ae8c74")
        for s in [-1,1]:
            for j in 4:
                box(ruin,Vector3(s*1.939,.415,-1.23+j*.801),Vector3(.424,.557,.745),"8f7a6a")
                if j<2:box(ruin,Vector3(s*1.939,.949,-1.226+j*.807),Vector3(.424,.478,.747),"b5987e")
            box(ruin,Vector3(s*1.826,1.31,-1.36),Vector3(.18,2.569,.161),INK,Vector3(0,0,.074*s))
            for j in 3:box(ruin,Vector3(.488*s,.268+.17*j,0),Vector3(2.789,.13,.253),OAK,Vector3(0,.274*s,.066))
            k.hedge(ruin,1.683*s,1.261,.867,"639042")
        box(ruin,Vector3(0,2.216,-1.383),Vector3(3.981,.163,.189),INK,Vector3(0,0,.079))
    var bench=site("town2",-3.883,-1.739)
    var work=k.bench(bench,Vector3.ZERO,.069,.691)
    box(work,Vector3(0,1.04,0),Vector3(1.834,.185,.468),HONEY)
    bar(work,Vector3(-.493,1.152,-.23),Vector3(.392,1.152,.282),.061,INK)
    box(work,Vector3(.392,1.169,.282),Vector3(.217,.233,.519),"536881",Vector3(0,.44,0))
    var ranch=site("town3",3.807,-1.709)
    k.fence(ranch,0,0,1.517)
    k.hay(ranch,Vector3(0,0,.476))
    var flowers=site("town5",5.927,-1.644)
    k.stall(flowers,Vector3.ZERO,"cb416c",-.219,"flowers")
    for s in [-1,1]:k.pot(flowers,Vector3(1.17*s,0,.823),.813,"fe9635")
    for j in 2:
        var shutter=site("town4" if j==0 else "town5",-6.43 if j==0 else 5.927,-1.679,false)
        box(shutter,Vector3(0,.421,0),Vector3(2.287,.813,1.014),OAK)
        for t in 5:box(shutter,Vector3((t-2)*.455,.854,0),Vector3(.416,.118,1.063),"be7b4a")
        for s in [-1,1]:box(shutter,Vector3(1.054*s,1.07,-.412),Vector3(.114,2.146,.121),INK)
    var square=site("town1",0,-1.341)
    for i in 12:
        var angle=i*TAU/12
        box(square,Vector3(.879*cos(angle),.042,.879*sin(angle)),Vector3(.421,.062,.293),"d3a478",Vector3(0,-angle+PI/2,0))
    for j in 3:
        var lantern=site("town7",-1.491+j*1.485,-2.163)
        ring(lantern,Vector3.UP*2.091,.331,"509234",Vector3(PI/2,0,0))
        for t in 5:k.blossom(lantern,Vector3(.273*cos(t*1.257),2.085+.273*sin(t*1.257),.086),.117,k.COLS[t],true)

func closed_market():
    for info in [["farm1",-4.955,-2.737,.283],["hay1",-1.343,-3.523,.047],["fert1",2.124,-3.464,-.155]]:
        var counter=site(info[0],info[1],info[2],false)
        counter.rotation.y=info[3]
        box(counter,Vector3.UP*.453,Vector3(2.57,.871,1.018),OAK)
        for i in 8:box(counter,Vector3((i-3.5)*.303,.482,.515),Vector3(.283,.738,.064),HONEY)
        for s in [-1,1]:box(counter,Vector3(1.172*s,1.041,0),Vector3(.124,2.079,.121),OAK)
        box(counter,Vector3.UP*2.099,Vector3(2.566,.139,.267),INK)
        box(counter,Vector3.UP*1.226,Vector3(2.625,.671,1.206),"877462")
        for s in [-1,1]:box(counter,Vector3(.789*s,1.209,0),Vector3(.085,.724,1.24),INK)
    var pit=site("aqua1",5.889,-3.144,false)
    cyl(pit,Vector3.UP*.052,.91,.129,"735742")
    for i in 6:box(pit,Vector3((i-2.5)*.273,.164,0),Vector3(.245,.094,1.55),OAK)


func clear_floor(id,x,z,kind):
    var dirt=site(id,x,z,false)
    for i in 19:
        var pt=Vector3(rand(-1.06,1.022),.078,rand(-.48,.503))
        match kind:
            "straw":box(dirt,pt,Vector3(.557,.051,.062),"cf9a43",Vector3(.124,i*.341,.038))
            "stone":k.rock(dirt,pt.x,pt.z,.023,rand(.126,.339))
            "mud":ball(dirt,pt,Vector3(.248,.038,.171),"874825")
            _:ball(dirt,pt,Vector3(.137,.042,.08),pick(["8c733a","dd7727",HONEY]),Vector3(0,i,0))

func trough(id,x,z):
    box(world,Vector3(x,.241,z),Vector3(1.81,.474,.882),OAK)
    for s in [-1,1]:
        box(world,Vector3(x,.523,z+.406*s),Vector3(1.861,.16,.102),HONEY)
        box(world,Vector3(x+.879*s,.523,z),Vector3(.11,.16,.861),HONEY)
    box(site(id,x,z),Vector3.UP*.524,Vector3(1.672,.037,.692),"57c7d7")

func baked(n,p,kind):
    cyl(n,p,.357,.066,IVORY)
    if kind=="biscuits":
        for j in 6:
            var pos=p+Vector3(.192*cos(j*1.047),.071,.192*sin(j*1.047))
            cyl(n,pos,.091,.081,HONEY)
            ball(n,pos+Vector3.UP*.045,.028,INK)
    if kind=="loaf":
        ball(n,p+Vector3.UP*.146,Vector3(.361,.179,.231),HONEY)
        for j in 3:ball(n,p+Vector3((j-1)*.142,.289,.0),Vector3(.031,.024,.115),IVORY,Vector3(0,-.441,0))
    if kind=="pie":
        cyl(n,p+Vector3.UP*.127,.316,.171,RED)
        ring(n,p+Vector3.UP*.212,.342,HONEY)
        for j in 5:box(n,p+Vector3((j-2)*.111,.222,0),Vector3(.057,.038,.598-.102*abs(j-2)),BRASS)
    if kind=="cake":
        for j in 3:cyl(n,p+Vector3.UP*(.121+j*.134),.272,.133,[HONEY,IVORY,HONEY][j])
        cyl(n,p+Vector3.UP*.493,.29,.098,IVORY)
        fruit(n,p+Vector3.UP*.649)

func pasture():
    k.tree(world,-6.322,-5.831,.962,true)
    k.tree(world,6.353,-6.816,.94,false,true)
    clear_floor("hay2",-4.46,-.543,"straw")
    clear_floor("hay7",.588,.786,"leaves")
    clear_floor("hay36",-2.744,-.046,"stone")
    bramble("hay30",-5.93,.155)
    for j in 3:
        var bundle=site("hay3",-6.648+.684*j,-1.944)
        cyl(bundle,Vector3.UP*.434,.316,.858,"f3b84c",Vector3.ZERO,"pot")
        ring(bundle,Vector3.UP*.36,.312,INK)
    for j in 3:k.hay(site("hay31",-6.51+j*.758,-2.712),Vector3.ZERO)
    var beds=site("hay10",-3.885,-4.513)
    for j in 2:k.bed(beds,.0,-1.241*j,"veg",5)
    k.fence(site("hay8",-3.883,-3.678),0,0,3.588,.016)
    var scare=Vector3(-1.857,0,-3.514)
    cyl(world,scare+Vector3.UP*1.32,.08,2.664,OAK)
    box(world,scare+Vector3.UP*1.785,Vector3(1.408,.123,.14),OAK)
    ball(world,scare+Vector3.UP*2.311,.392,BRASS)
    for s in [-1,1]:ball(world,scare+Vector3(.146*s,2.384,.34),.062,INK)
    var clothes=site("hay11",scare.x,scare.z)
    box(clothes,Vector3.UP*1.59,Vector3(.718,.747,.407),TEAL)
    box(clothes,Vector3.UP*1.817,Vector3(1.318,.291,.316),TEAL)
    var paint=site("hay42",scare.x,scare.z)
    for s in [-1,1]:ball(paint,Vector3(.223*s,2.224,.327),.079,RED)
    cyl(paint,Vector3.UP*2.622,.633,.097,RED)
    cyl(paint,Vector3.UP*2.776,.344,.276,IVORY,Vector3.ZERO,"pot")
    k.fence(world,3.031,-5.713,7.877)
    k.fence(world,4.372,-1.827,4.39)
    k.fence(world,-.381,-1.827,1.429)
    for repaired in [false,true]:
        var gate=site("hay33",1.244,-1.827,repaired)
        for j in 2:box(gate,Vector3(0,.271+j*.41,0),Vector3(1.834,.144,.158),IVORY if repaired else OAK,Vector3(0,0,0 if repaired else .284))
        if repaired:box(gate,Vector3(0,.477,.076),Vector3(1.801,.123,.091),TEAL,Vector3(0,0,.314))
    var rack=site("hay34",5.716,-4.911)
    for i in 6:box(rack,Vector3((i-2.5)*.238,.557,.23),Vector3(.118,.938,.104),HONEY,Vector3(.365,0,0))
    k.hay(rack,Vector3(0,.222,-.21))
    k.hedge(site("hay37",-6.882,-3.641),0,0,1.16)
    trough("hay38",3.494,-1.169)
    var pen=site("hay43",6.43,-3.187)
    k.fence(pen,.0,1.169,1.91)
    k.fence(pen,.935,0,2.417,PI/2)
    k.animal(pen,Vector3(0,.038,0),"sheep",.231)
    k.critters[-1][0].scale=Vector3.ONE*.61
    for j in 4:
        k.animal(world,Vector3(-.256+j*1.514,.045,-3.121-(j%2)*1.116),"sheep",.413)
        var body=k.critters[-1][1]
        var bell=k.select(body,"hay41")
        ball(bell,Vector3(.0,.879,.606),.107,BRASS)
        for s in [-1,1]:ball(bell,Vector3(.176*s,.889,.55),Vector3(.119,.076,.085),RED)
    k.marks.hay9=Vector3(2.8,0,-3.14)
    k.marks.hay41=Vector3(1.283,0,-3.724)
    var fleece=site("hay9",-1.673,-1.727)
    for j in 9:ball(fleece,Vector3(.354*cos(j),.197+.188*(j%3),.348*sin(j)),.243,IVORY)
    k.basket(site("hay12",-5.927,-1.136),Vector3.ZERO)
    k.pot(site("hay32",-2.141,2.738),Vector3.ZERO,1.121,"e9558b")
    var seat=site("hay40",-4.279,2.687)
    k.bench(seat,Vector3.ZERO,0,.843)
    box(seat,Vector3(0,1.037,-.406),Vector3(1.863,.43,.128),TEAL)
    var buffet=k.bench(world,Vector3(.226,0,-4.912))
    sack(site("hay28",-2.341,-2.628),Vector3.ZERO,"e7d4a0")
    baked(attached(buffet,"hay29",Vector3(-.643,.959,.0)),Vector3.ZERO,"loaf")
    baked(attached(buffet,"hay35",Vector3(.441,.959,.0)),Vector3.ZERO,"biscuits")
    k.picnic(site("hay45",3.748,3.29),Vector3.ZERO)
    baked(site("hay39",3.611,3.858),Vector3.UP*.104,"loaf")
    baked(site("hay44",4.78,3.161),Vector3.UP*.101,"pie")

func paddock():
    var barn=k.house(world,-3.946,-4.518,.117,.923,"c67a38","476885")
    for j in 5:ring(site("hay13",-4.372,-.374,false),Vector3(j*.36,.078,.304*sin(j)),.177,INK)
    clear_floor("hay15",4.988,-.217,"mud")
    clear_floor("hay53",-1.114,.621,"leaves")
    clear_floor("hay47",-3.184,-1.883,"straw")
    for j in 3:k.hay(site("hay4",-6.512+j%2*.818,-1.653),Vector3((j/2)*.326,(j/2)*.592,0))
    k.fence(world,3.144,-5.891,7.751)
    k.fence(site("hay14",3.217,-1.771),0,0,7.721)
    trough("hay17",3.361,-1.112)
    for j in [-1,1]:
        var old=attached(barn,"hay16",Vector3(0,0,2.296),false)
        box(old,Vector3(j*.508,1.179,0),Vector3(1.449,.178,.117),OAK,Vector3(0,0,-j*.761))
        var fresh=attached(barn,"hay16",Vector3(0,0,2.278))
        box(fresh,Vector3(j*1.236,1.135,0),Vector3(.135,2.429,.171),IVORY)
        var varnish=attached(barn,"hay56",Vector3(.562*j,1.176,2.321))
        box(varnish,Vector3.ZERO,Vector3(.914,1.956,.096),TEAL)
        for s in [-1,1]:box(varnish,Vector3(0,0,.076),Vector3(.087,2.018,.086),IVORY,Vector3(0,0,.423*s))
        var latch=attached(barn,"hay52",Vector3(j*.253,1.078,2.501))
        box(latch,Vector3.ZERO,Vector3(.465,.147,.171),BRASS)
        var net=attached(barn,"hay48",Vector3(j*1.929,.523,2.263))
        ball(net,Vector3.ZERO,Vector3(.426,.452,.45),BRASS)
        for i in 4:ring(net,Vector3.UP*(i*.168-.241),.477,INK)
    box(attached(barn,"hay5",Vector3(0,2.839,2.196)),Vector3.ZERO,Vector3(3.233,.173,.746),HONEY)
    var annex=site("hay18",1.311,-5.163)
    k.roof(annex,2.166,3.468,1.667,1.086,"446585")
    for s in [-1,1]:box(annex,Vector3(1.44*s,1.111,.669),Vector3(.168,2.222,.156),IVORY)
    box(annex,Vector3(0,1.076,-.835),Vector3(3.172,2.169,.107),OAK)
    for j in 2:
        k.animal(world,Vector3(1.221+j*3.132,.047,-3.337),"pony",.786)
        var body=k.critters[-1][1]
        var neck=k.critters[-1][2]
        var saddle=k.select(body,"hay19")
        ball(saddle,Vector3(0,1.125,-.154),Vector3(.542,.277,.432),INK)
        var polish=k.select(body,"hay49")
        for s in [-1,1]:ring(polish,Vector3(.516*s,.757,-.102),.138,BRASS,Vector3(0,0,PI/2))
        var straps=k.select(neck,"hay50")
        ring(straps,Vector3(0,-.092,.207),.207,"552612",Vector3(PI/2,0,0))
        var dirt=k.select(body,"hay51",Vector3.ZERO,false)
        for s in [-1,1]:
            for i in 5:ball(dirt,Vector3(.478*s,.791+.096*sin(i),-.296+i*.123),.116,"74432b")
    for id in ["hay19","hay49","hay50","hay51"]:k.marks[id]=Vector3(1.331,0,-3.452)
    var rack=site("hay54",6.481,-4.778)
    for s in [-1,1]:cyl(rack,Vector3(s*.588,1.078,0),.069,2.156,OAK)
    box(rack,Vector3.UP*1.853,Vector3(1.414,.183,.141),HONEY)
    for j in 3:ring(rack,Vector3((j-1)*.405,1.513,.11),.239,INK,Vector3(PI/2,0,0))
    var bins=site("hay57",6.566,-2.826)
    for s in [-1,1]:sack(bins,Vector3(s*.381,0,0),HONEY)
    var pump=site("hay58",-.795,-1.665)
    cyl(pump,Vector3.UP*.817,.173,1.634,TEAL)
    bar(pump,Vector3(0,1.332,0),Vector3(.415,1.332,0),.086,BRASS)
    bar(pump,Vector3.UP*1.649,Vector3(-.502,1.027,0),.051,INK)
    for j in 2:box(site("hay60",1.973,-1.003),Vector3(0,.15+j*.051,j*.399),Vector3(.898,.303+.089*j,.404),HONEY)
    k.tree(site("hay59",7.661,-6.664),0,0,.912)
    var display=k.bench(world,Vector3(3.622,0,3.478))
    for j in 3:baked(attached(display,["hay46","hay55","hay61"][j],Vector3((j-1)*.746,.959,0)),Vector3.ZERO,["cake","biscuits","cake"][j])
    for s in [-1,1]:
        var plate=site("hay62",3.113+s*2.169,-1.652)
        box(plate,Vector3.UP*.731,Vector3(.998,.427,.108),TEAL)
        for j in 4:box(plate,Vector3((j-1.5)*.152,.736,.066),Vector3(.078,.179,.051),IVORY,Vector3(0,0,.19*s))
    pennants(site("hay63",3.239,-2.164),-3.68,3.68,3.011,0)


func grist():
    var spills=site("hay20",-5.138,-1.175,false)
    for i in 3:
        var tipped=node(spills,"Spill",Vector3((i-1)*.612,.286,0))
        tipped.rotation.x=1.396
        sack(tipped,Vector3.ZERO,"c9975a")
    bramble("hay21",-1.241,-2.36)
    clear_floor("hay64",-2.765,-.641,"straw")
    for s in [-1,1]:
        var crack=site("hay23",-2.85+s*1.168,-3.3,false)
        for j in 4:
            bar(crack,Vector3(.122*s*(j%2),1.266+j*.263,.315),Vector3(.122*s*(1-j%2),1.529+j*.263,.315),.053,INK)
        var pane=site("hay70",-2.85+1.329*s,-3.586)
        pane.rotation.y=.961*s
        k.pane(pane,Vector3.UP*2.489,.569,.882)
        var windowbox=site("hay26",-2.85+s*1.477,-3.481)
        box(windowbox,Vector3.UP*1.893,Vector3(.884,.215,.381),OAK)
        k.flowers(windowbox,0,0,.849,"f74257",2.029)
    var steps=site("hay69",-2.852,-1.649)
    for j in 3:box(steps,Vector3(0,.034+j*.078,-.256*j),Vector3(1.622,.188,.329),"bf987a")
    var paint=site("hay71",-2.846,-2.242)
    for i in 5:box(paint,Vector3((i-2)*.234,1.128,0),Vector3(.227,1.632,.074),TEAL)
    ball(paint,Vector3(.436,1.113,.105),.094,BRASS)
    var bench=site("hay27",-4.763,2.669)
    k.bench(bench,Vector3.ZERO,0,.866)
    box(bench,Vector3(0,1.062,-.426),Vector3(1.925,.445,.11),TEAL)
    var chute=site("hay66",-1.468,-2.633)
    for s in [-1,1]:beam(chute,Vector3(0,1.622,.264*s),Vector3(1.431,.563,.264*s),.173,.138,HONEY)
    box(chute,Vector3(.729,1.018,0),Vector3(1.869,.139,.528),OAK,Vector3(0,0,-.644))
    var stones=Vector3(-6.092,0,-2.858)
    for i in 2:
        cyl(world,stones+Vector3.UP*(.284+i*.521),.725,.514,"958478")
        ring(world,stones+Vector3.UP*(.374+i*.518),.786,INK)
    var oil=site("hay65",stones.x,stones.z)
    cyl(oil,Vector3.UP*1.132,.293,.156,BRASS)
    bar(oil,Vector3.UP*1.239,Vector3(.641,1.241,0),.059,BRASS)
    for j in 3:sack(site("hay67",-.736+j*.571,-1.861),Vector3.ZERO,IVORY)
    for j in 4:sack(site("hay73",-7.146+j*.699,-4.331),Vector3.ZERO,"d9b677")
    for j in 6:box(site("hay76",5.737,-.773+j*.504),Vector3.UP*.055,Vector3(1.167,.121,.459),"c29b79")
    var store=site("hay77",6.187,-4.827)
    box(store,Vector3.UP*1.081,Vector3(2.117,2.142,1.827),"8c5643")
    k.roof(store,2.006,2.517,2.042,.897,TEAL)
    for j in 4:box(store,Vector3((j-1.5)*.436,1.131,.937),Vector3(.412,1.751,.161),HONEY)
    box(store,Vector3(0,1.104,1.056),Vector3(1.826,.149,.124),INK)
    var vane=site("hay72",-2.85,-4.339)
    cyl(vane,Vector3.UP*6.16,.038,.721,INK)
    bar(vane,Vector3(-.589,6.419,0),Vector3(.587,6.419,0),.052,BRASS)
    cyl(vane,Vector3(.512,6.419,0),.161,.282,BRASS,Vector3(0,0,-PI/2),"cone")
    for j in 6:k.flowers(site("hay75",-1.863+j*.65,2.44),0,0,1.313,"9070df")
    for s in [-1,1]:
        var planter=site("hay79",2.927+s*1.249,-2.366)
        k.pot(planter,Vector3.UP*1.016,.874,RED)
        for j in [-1,1]:bar(planter,Vector3(.193*j,1.24,0),Vector3(0,2.352,0),.021,INK)
    var counter=k.bench(world,Vector3(2.941,0,-1.598),-.108,1.12)
    var bakery=attached(counter,"hay80",Vector3.ZERO)
    for s in [-1,1]:box(bakery,Vector3(1.092*s,1.134,-.426),Vector3(.074,2.27,.086),OAK)
    for j in 9:
        var x=(j-4)*.286
        var fabric=TEAL if j%2 else IVORY
        box(bakery,Vector3(x,2.236,-.126),Vector3(.291,.095,1.354),fabric,Vector3(.264,0,0))
        ball(bakery,Vector3(x,2.022,.506),Vector3(.147,.153,.058),fabric)
    for j in 3:
        var plate=attached(counter,["hay68","hay74","hay78"][j],Vector3((j-1)*.694,.959,.019))
        baked(plate,Vector3.ZERO,["loaf","biscuits","pie"][j])
    var tray=site("hay81",3.41,3.546)
    k.bench(tray,Vector3.ZERO)
    var loaf=node(tray,"Harvest_loaf",Vector3.UP*.973)
    loaf.scale=Vector3.ONE*2.11
    baked(loaf,Vector3.ZERO,"loaf")

