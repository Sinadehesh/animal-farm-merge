extends "res://farm_repairs.gd"
## Banks are at y=0, water at -.209, walking surface at .136.
const BLUE="285e80"
const WATER="6bdde8"
const MOSS="639531"
const STONE="b6a48a"

func install(owner):
    k=owner
    world=k.world
    batches=k.batches
    seedling.seed=hash(k.zone)
    crossing()
    match k.zone:
        "muddyshore":shore()
        "lilypond":pond()
        "boatdock":harbor()
    k.count+=count

func crossing():
    var stone=k.zone=="lilypond"
    var harbor_side=k.zone=="boatdock"
    var id="aqua15" if stone else ("aqua23" if harbor_side else "aqua30")
    var deck=site(id,-2,0)
    var broken=site(id,-2,0,false)
    var length=8.93 if stone else 5.57
    var tone=STONE if stone else HONEY
    var num=22 if stone else 16
    for i in num:
        var z=.27-length*(i+.5)/num
        var width=length/num-.01
        box(deck,Vector3(0,.032,z),Vector3(1.95,.208,width),Color(tone).lightened(rand(0,.18)))
        if i<2 or i>num-4 or (harbor_side and i%3==0):
            box(broken,Vector3(0,-.041,z),Vector3(1.89,.2,width),"85725e",Vector3(.05,.037,.13*sin(i)))
    for s in [-1,1]:
        var x=s*.93
        for i in 6:
            var z=.17-(length-.24)*i/5.
            cyl(world,Vector3(x-2,-.18,z),.14,.704,STONE if stone else INK)
            cyl(deck,Vector3(x,.34,z),.117,.537,tone)
            if stone:cyl(broken,Vector3(x,.251,z),.104,.356,"8b805b")
            cyl(deck,Vector3(x,.63,z),.154,.093,IVORY)
        box(deck,Vector3(x,.49,.27-length/2),Vector3(.124,.151,length),tone)
        if stone:box(broken,Vector3(x,.333,.27-length/2),Vector3(.103,.109,length),"8b805b")
    k.marks[id]=Vector3(-2,0,-1.23)
    # The upgrades also have their own physical state before the crossing opens.
    if stone:
        var moss=site("aqua49",-2,-2.61,false)
        for i in 27:ball(moss,Vector3(.937*(1 if i%2 else -1),.572,rand(-3.9,2.4)),Vector3(.12,.068,.258),MOSS)
        for s in [-1,1]:
            box(site("aqua50",-2,.36),Vector3(s*.451,.052,0),Vector3(.889,.114,.29),IVORY)
            for i in 3:
                var lamp=site("aqua19",-2+s*.93,.17-i*3.47)
                k.lantern(lamp,Vector3(0,.68,0),false)
        var paint=site("aqua56",-2,-.68)
        for s in [-1,1]:
            for i in 3:
                cyl(paint,Vector3(s*.93,1.14,.85-i*3.47),.249,.243,RED,Vector3.ZERO,"cone")
                ring(paint,Vector3(s*.93,.687,.85-i*3.47),.211,BRASS)
        k.moves.append([moss,id,Vector3(-2,-.16,-2.61),moss.position])
        k.moves.append([paint,"aqua19",Vector3(-2,-.81,-.68),paint.position])
        k.marks.aqua49=Vector3(-2,0,-1.24)
    elif harbor_side:
        var varnish=site("aqua75",-2,-2.51)
        for i in num:box(varnish,Vector3(0,.14,2.78-length*(i+.5)/num),Vector3(1.75,.014,length/num-.023),"b26532" if i%2 else "c57838")
        for s in [-1,1]:
            for j in [0,2,4]:k.lantern(site("aqua28",-2+s*.93,.17-(length-.24)*j/5.),Vector3.UP*.68,false)
        # A player can varnish the deck boards before replacing missing planks.
        k.moves.append([varnish,id,Vector3(3.043,.031,3.535),varnish.position])
        k.pivots.append([varnish,id,Vector3(0,PI/2,0),Vector3.ZERO])
        var stack=node(varnish,"Varnish_rack")
        for s in [-1,1]:box(stack,Vector3(0,.044,s*1.791),Vector3(1.773,.164,.157),OAK)
    else:
        var paint=site("aqua43",-2,-2.5)
        for s in [-1,1]:box(paint,Vector3(.93*s,.492,-.015),Vector3(.142,.179,length),TEAL)
        k.moves.append([paint,id,Vector3(3.019,-.322,3.664),paint.position])
        k.pivots.append([paint,id,Vector3(0,PI/2,0),Vector3.ZERO])

func hull(parent,at,scale_factor,color,angle):
    var boat=node(parent,"Hull",at,angle)
    boat.scale=Vector3.ONE*scale_factor
    for j in range(-6,7):
        var x=j*.25
        var w=.677-.014*j*j
        var h=.402+.082*x*x
        box(boat,Vector3(x,0,0),Vector3(.26,.17,w*2),OAK)
        for s in [-1,1]:
            box(boat,Vector3(x,h*.5-.05,s*w),Vector3(.261,h,.094),color,Vector3(.13*s,0,0))
            box(boat,Vector3(x,h-.04,s*(w+.025)),Vector3(.277,.076,.114),IVORY)
    for s in [-1,1]:box(boat,Vector3(s*.69,.267,0),Vector3(.267,.083,1.08),HONEY)
    k.sway.append([boat,.31,.033])
    return boat

func oar(n,p,angle):
    var stick=node(n,"Paddle",p,angle)
    bar(stick,Vector3(-1.07,0,0),Vector3(.73,0,0),.043,HONEY)
    ball(stick,Vector3(.89,0,0),Vector3(.363,.051,.157),IVORY)
    ball(stick,Vector3(-1.09,0,0),Vector3(.061,.061,.118),OAK)

func net(n,p):
    var mesh=node(n,"Net",p)
    for i in 7:
        var a=i*.194-.582
        bar(mesh,Vector3(a,0,-.58),Vector3(a,0,.58),.022,IVORY)
        bar(mesh,Vector3(-.58,0,a),Vector3(.58,0,a),.022,IVORY)
        if i%2==0:ball(mesh,Vector3(a,0,.58),.078,RED)
    return mesh

func rescue(n,p):
    ring(n,p,.403,RED,Vector3(PI/2,0,0))
    for j in 4:
        var a=PI*.5*j
        box(n,p+Vector3(.353*sin(a),.353*cos(a),0),Vector3(.169,.117,.127),IVORY,Vector3(0,0,-a))

func shore():
    k.tree(world,-7.41,-5.43,1.05)
    k.tree(world,7.36,-4.88,.97)
    for entry in [["aqua2",.05,-2.055,.544],["aqua8",3.42,-2.1,.826]]:
        var tyre=site(entry[0],entry[1],entry[2],false)
        var rim=node(tyre,"Rubber",Vector3(0,-.082,0))
        rim.rotation.x=.472
        ring(rim,Vector3.ZERO,entry[3],"363744")
        for i in 16:
            var a=i*TAU/16
            box(rim,Vector3(sin(a),0,cos(a))*entry[3]*.964,Vector3(.105,.191,.081),"474752",Vector3(0,a,0))
    var cans=site("aqua6",-4.16,.125,false)
    for i in 6:
        var bottle=node(cans,"Litter",Vector3(rand(-.755,.73),.128,rand(-.21,.31)),i)
        bottle.rotation.x=1.46
        cyl(bottle,Vector3.ZERO,.114,.38,["569676","b94432","b8b2a1"][i%3])
        if i%3==0:cyl(bottle,Vector3.UP*.241,.057,.169,"37845c")
    var sticks=site("aqua7",1.58,-3.15,false)
    for i in 9:
        cyl(sticks,Vector3(rand(-.914,.91),-.127,rand(-.47,.47)),.056,rand(.674,1.34),OAK,Vector3(1.52,i,0))
    for row in [["aqua9",5.09,-1.6],["aqua31",-5.,-2.24]]:
        var clump=site(row[0],row[1],row[2],false)
        for i in 29:
            var p=Vector3(rand(-.63,.66),-.26,rand(-.437,.409))
            var top=p+Vector3(.18,rand(.89,1.79),0)
            bar(clump,p,top,.035,"818a2f")
            if i%2:ball(clump,top,Vector3(.068,.206,.068),INK)
    var slime=site("aqua10",2.84,-.355,false)
    for i in 6:
        var p=Vector3(i*.326-.815,.064,0)
        ball(world,p+slime.position,Vector3(.277,.179,.256),STONE)
        ball(slime,p+Vector3.UP*.109,Vector3(.283,.099,.272),MOSS)
    clear_floor("aqua11",4.4,.46,"stone")
    var chips=site("aqua34",3.82,.149)
    for i in 12:ball(chips,Vector3(i*.32-1.76,.054,sin(i)*.089),Vector3(.162,.11,.14),pick([IVORY,STONE,HONEY]))
    var debris=site("aqua41",-4.59,-1.05,false)
    for i in 11:ball(debris,Vector3(rand(-.66,.68),-.194,rand(-.334,.317)),Vector3(.346,.046,.164),"6e792e")
    var stack=site("aqua29",-4.04,3.98)
    for j in 5:box(stack,Vector3(0,.076+j*.133,0),Vector3(2.07,.125,.51),HONEY,Vector3(0,j*.05,0))
    var raft=site("aqua33",-4.42,-5.01)
    for j in 6:cyl(raft,Vector3((j-2.5)*.303,-.115,0),.16,2.27,OAK,Vector3(PI/2,0,0))
    for s in [-1,1]:box(raft,Vector3(0,.052,s*.66),Vector3(1.94,.075,.13),HONEY)
    bar(raft,Vector3(.81,.106,0),Vector3(1.48,.481,.526),.038,IVORY)
    for fixed in [false,true]:
        var stool=site("aqua32",-.58,.179,fixed)
        var seat=node(stool,"Stool",Vector3.ZERO if fixed else Vector3(.21,.141,0))
        if not fixed:seat.rotation.z=1.16
        cyl(seat,Vector3.UP*.52,.381,.13,RED)
        for j in 3:cyl(seat,Vector3(.234*cos(2.094*j),.251,.234*sin(2.094*j)),.047,.504,OAK)
    var rod=site("aqua12",-.819,-.34)
    bar(rod,Vector3.ZERO,Vector3(1.26,1.78,-1.18),.045,OAK)
    bar(rod,Vector3(1.26,1.78,-1.18),Vector3(1.26,-.097,-1.18),.016,IVORY)
    ball(rod,Vector3(1.26,-.089,-1.18),.113,RED)
    crate(site("aqua35",-3.49,.136),Vector3.ZERO,TEAL)
    var canoe=hull(world,Vector3(2.04,-.126,-5.77),.926,RED,.129)
    for patched in [false,true]:
        var patch=attached(canoe,"aqua36",Vector3(0,.187,.736),patched)
        box(patch,Vector3.ZERO,Vector3(.87,.317,.055),HONEY if patched else INK)
        if patched:
            for x in [-.323,.323]:ball(patch,Vector3(x,0,.042),.044,INK)
    var row=hull(site("aqua45",2.52,-2.72),Vector3(0,-.113,0),.797,TEAL,-.282)
    oar(row,Vector3.UP*.56,.35)
    var reel=site("aqua38",-6.39,-.751)
    for s in [-1,1]:cyl(reel,Vector3(.6*s,.701,0),.055,1.432,OAK)
    net(reel,Vector3.UP*.806).rotation.x=PI/2
    var buoy=site("aqua40",1.52,3.44)
    box(buoy,Vector3.UP*.698,Vector3(.117,1.39,.12),OAK)
    rescue(buoy,Vector3(0,.957,.116))
    var hide=site("aqua42",6.38,-1.69)
    for j in 6:box(hide,Vector3(0,.11+j*.21,0),Vector3(1.93,.19,.998),OAK)
    for s in [-1,1]:box(hide,Vector3(.83*s,1.48,0),Vector3(.221,.651,.987),HONEY)
    k.roof(hide,1.744,2.29,1.62,.66,"35776a")
    signboard("aqua44",-6.76,3.862,TEAL,false)
    var log_node=site("aqua39",.97,-1.346)
    cyl(log_node,Vector3(0,-.12,0),.214,1.788,OAK,Vector3(0,0,PI/2))
    var frogs=site("aqua3",3.21,-1.234)
    for j in 3:
        var p=Vector3(j*1.41-1.36,-.135,-.168*(j%2))
        cyl(frogs,p,.426,.068,"4b955a")
        ball(frogs,p+Vector3.UP*.186,Vector3(.25,.234,.266),"78b33a")
        for s in [-1,1]:
            ball(frogs,p+Vector3(s*.127,.345,.115),.102,"aace46")
            ball(frogs,p+Vector3(s*.127,.378,.199),.05,INK)
    var marsh=site("aqua37",5.08,3.16)
    for j in 4:k.flowers(marsh,j*.454-.7,0,1.271,"fff2aa")
    pennants(site("aqua46",3.858,3.678),-1.32,1.32,1.856,0)

func pad(n,p,c):
    cyl(n,p,.381,.042,MOSS)
    if c=="":return
    for j in 8:
        var a=j*PI/4
        ball(n,p+Vector3(.126*cos(a),.11,.126*sin(a)),Vector3(.092,.188,.079),c,Vector3(0,-a,-.774))
    ball(n,p+Vector3.UP*.174,.108,BRASS)

func pond():
    var refuse=site("aqua13",-4.23,-2.16,false)
    for i in 4:box(refuse,Vector3(i*.412-.613,-.125,sin(i)*.56),Vector3(.811,.224,.267),OAK,Vector3(0,i,.13))
    var old=site("aqua14",2.45,-2.18,false)
    for i in 12:
        var p=Vector3((i%4-1.5)*.696,-.162+.003*i,(i/4-1)*.52+rand(-.13,.13))
        cyl(old,p,rand(.237,.313),.044,pick(["985538","af8135"]))
    for fixed in [false,true]:
        var bank=site("aqua16",3.41,-.49,fixed)
        for i in 8:
            var offset=0 if fixed else .35*sin(i*1.72)
            box(bank,Vector3((i-3.5)*.49,.045,offset),Vector3(.462,.299,.441),STONE,Vector3(0,offset,offset))
    var water=site("aqua17",1.33,-4.73,false)
    for i in 12:ball(water,Vector3(rand(-1.55,1.48),-.19,rand(-1.402,1.395)),Vector3(.76,.029,.44),"828341")
    var algae=site("aqua54",-4.67,-4.07,false)
    for i in 16:ball(algae,Vector3(rand(-.953,.786),-.173,rand(-.76,.86)),Vector3(.372,.042,.192),"6a922f",Vector3(0,i,0))
    for row in [["aqua18",.22,-2.785,"ff7498"],["aqua48",4.34,-4.4,""],["aqua58",-4.28,-2.071,"ffeecd"]]:
        var group=site(row[0],row[1],row[2])
        for j in 5:pad(group,Vector3(.65*sin(j*2.4),-.131,.97*cos(j*2.4)),row[3])
    for gold in [true,false]:
        var school=site("aqua4" if gold else "aqua20",1.93,-3.22)
        for i in 4:
            var fish=node(school,"Goldfish" if gold else "Koi",Vector3(0,-.209,0))
            var x=(.54 if gold else 1.65)+i*.214
            var hue=BRASS if gold else IVORY
            ball(fish,Vector3(x,0,0),Vector3(.167,.121,.38),hue)
            ball(fish,Vector3(x,.045,-.075),Vector3(.145,.097,.113),RED)
            for s in [-1,1]:ball(fish,Vector3(x+s*.084,.02,-.422),Vector3(.056,.067,.144),hue,Vector3(0,-s*.54,0))
            k.flags.append([fish,.884-i*.113 if gold else .494-i*.05,i*1.57])
    var food=site("aqua51",1.98,-1.89)
    for i in 23:ball(food,Vector3(rand(-.643,.64),-.126,rand(-.459,.497)),.049,HONEY)
    var punt=hull(site("aqua47",-4.54,-5.263),Vector3(0,-.14,0),.834,TEAL,-1.168)
    oar(punt,Vector3.UP*.642,-.31)
    var hut=site("aqua52",4.63,-5.39)
    box(hut,Vector3.ZERO,Vector3(1.988,.405,1.676),OAK)
    box(hut,Vector3.UP*.708,Vector3(1.427,1.035,1.23),HONEY)
    box(hut,Vector3(0,.582,.628),Vector3(.647,.832,.083),INK)
    k.roof(hut,1.152,1.79,1.63,.66,RED)
    k.animal(hut,Vector3(-.12,-.534,1.88),"duck",.644)
    var shelter=site("aqua55",4.809,-1.861)
    for j in 5:cyl(shelter,Vector3(.246*j-.492,-.228,0),.149,1.472,HONEY,Vector3(PI/2,0,0))
    for s in [-1,1]:cyl(shelter,Vector3(.546*s,-.013,.544),.075,.657,OAK)
    var edge=site("aqua57",-4.711,-.471)
    for j in 5:box(edge,Vector3(.512*j-.973,.032,0),Vector3(.493,.295,.461),IVORY)
    var path=site("aqua62",-.349,1.12)
    for j in 9:ball(path,Vector3(sin(j*.95)*.11,.038,j*.394-.35),Vector3(.462,.052,.192),"e2c6a9")
    var iris=site("aqua53",-5.346,3.126)
    for j in 5:k.flowers(iris,.462*j-.923,0,1.486,"8463d5")
    var spray=site("aqua59",1.67,-5.275)
    cyl(spray,Vector3.UP*.072,.446,.559,STONE)
    cyl(spray,Vector3.UP*.384,.651,.194,IVORY)
    cyl(spray,Vector3.UP*.898,.137,.961,STONE)
    cyl(spray,Vector3.UP*1.41,.349,.22,IVORY)
    for j in 7:
        var a=j*TAU/7.
        for i in 6:
            var drop=node(spray,"Jet")
            ball(drop,Vector3(0,-.27,0),Vector3(.074,.141,.074),WATER)
            k.splashes.append([drop,Vector3(.92*cos(a),0,.92*sin(a)),i/6.+j*.216])
    k.tree(world,-6.96,-3.81,1.18)
    var swing=site("aqua60",-6.576,-2.218)
    bar(swing,Vector3(-.49,2.44,-1.586),Vector3(.282,2.499,.121),.095,OAK)
    var seat=node(swing,"Swing",Vector3.UP*2.444)
    k.sway.append([seat,0,.148])
    for s in [-1,1]:cyl(seat,Vector3(s*.497,-.917,0),.029,1.853,HONEY)
    box(seat,Vector3(0,-1.827,0),Vector3(1.233,.134,.443),RED)
    var bench=k.bench(site("aqua61",3.81,3.387),Vector3.ZERO,.066,.719)
    for j in 2:box(bench,Vector3(0,1.132+j*.275,-.513),Vector3(2.324,.257,.122),TEAL)
    var lights=site("aqua63",.88,-1.518)
    for j in 5:
        var p=Vector3(j*.663-.787,-.095,.252*sin(j))
        ball(lights,p,Vector3(.242,.118,.145),HONEY)
        cyl(lights,p+Vector3.UP*.155,.086,.205,IVORY)
        piece(lights,"shine",p+Vector3.UP*.347,Vector3(.056,.117,.056),"ffb955")
    var fest=site("aqua64",6.534,-1.353)
    for s in [-1,1]:
        k.lantern(fest,Vector3(s*.332,0,s*.899))
        for j in 4:k.flowers(fest,.466*s,j*.54-.91,.777,"e26585")

func harbor():
    k.tree(world,-7.16,-4.09,1.141)
    var snag=site("aqua21",-4.168,.252,false)
    for j in 3:net(snag,Vector3(j*.312,.097+j*.077,.147)).rotation.y=j*.63
    var sink=site("aqua24",.071,-1.885,false)
    net(sink,Vector3(0,-.135,0)).rotation.y=.396
    signboard("aqua22",-6.261,.114,BLUE,false)
    box(site("aqua22",-6.261,.114,false),Vector3.UP*.128,Vector3(1.31,.221,.633),BLUE,Vector3(0,.411,0))
    # Common hull and rig transform, so paint and mast follow launches in any order.
    var row_root=node(world,"Rowboat")
    var row=hull(row_root,Vector3.ZERO,.78,OAK,.282)
    k.moves.append([row_root,"aqua25",Vector3(-4.433,-.393,-2.44),Vector3(-4.433,-.115,-2.44)])
    var excursion=node(world,"Excursion")
    row_root.reparent(excursion,false)
    k.moves.append([excursion,"aqua5",Vector3.ZERO,Vector3(.11,0,-2.752)])
    var bail=site("aqua25",-4.64,-2.397,false)
    for i in 6:ball(bail,Vector3(rand(-.62,.65),-.134,rand(-.16,.16)),.123,WATER)
    var wake=site("aqua5",-4.416,-3.456)
    for i in 8:ball(wake,Vector3((1 if i%2 else -1)*(.64+.095*i),-.154,-1.01+.28*i),Vector3(.241,.044,.127),IVORY)
    for data in [["aqua65",.067,INK,.078],["aqua67",.212,TEAL,.177]]:
        var band=attached(row,data[0],Vector3.ZERO)
        for i in range(-6,7):
            for s in [-1,1]:
                box(band,Vector3(i*.25,data[1],s*(.746-.014*i*i)),Vector3(.265,data[3],.056),data[2])
        k.marks[data[0]]=Vector3(-4.43,0,-2.44)
    var shed=node(world,"Boathouse",Vector3(3.924,0,-5.25),-.166)
    for s in [-1,1]:
        for side in [-1,1]:cyl(shed,Vector3(1.49*s,-.328,1.06*side),.133,1.067,INK)
    box(shed,Vector3.ZERO,Vector3(3.92,.261,2.651),OAK)
    box(shed,Vector3.UP*1.12,Vector3(3.47,2.07,2.19),"90765a")
    var facade=attached(shed,"aqua26",Vector3.ZERO)
    for i in 16:box(facade,Vector3((i-7.5)*.216,1.14,1.124),Vector3(.208,2.068,.064),BLUE if i%2 else "3b809b")
    for s in [-1,1]:
        box(facade,Vector3(1.76*s,1.14,0),Vector3(.072,2.09,2.281),BLUE)
        k.pane(shed,Vector3(1.199*s,1.331,1.161),.684,.787)
    for fixed in [false,true]:
        var door=attached(shed,"aqua70",Vector3(0,.914,1.222),fixed)
        door.rotation.z=0 if fixed else -.224
        box(door,Vector3.ZERO,Vector3(1.155,1.611,.118),TEAL if fixed else OAK)
        for s in [-1,1]:box(door,Vector3(0,.704*s,.064),Vector3(1.12,.128,.082),IVORY)
        box(door,Vector3.ZERO+Vector3.BACK*.103,Vector3(.121,1.735,.081),IVORY,Vector3(0,0,.618))
        var roof=attached(shed,"aqua76",Vector3.UP*2.12,fixed)
        if fixed:k.roof(roof,0,3.97,2.87,.93,RED)
        else:
            for i in [0,1,3,4,6]:box(roof,Vector3((i-3)*.527,.065,0),Vector3(.49,.136,2.614),OAK,Vector3(.071,i*.01,.092))
    rescue(attached(shed,"aqua27",Vector3(-1.244,.644,1.424)),Vector3.ZERO)
    var ropes=site("aqua69",-3.784,3.995)
    for j in 5:ring(ropes,Vector3.UP*(.077+j*.106),.53,HONEY)
    var rack=site("aqua71",-5.606,3.998)
    for s in [-1,1]:
        box(rack,Vector3(.926*s,.641,0),Vector3(.11,1.294,.134),INK)
        box(rack,Vector3(.926*s,.981,0),Vector3(.138,.11,.867),OAK)
    var canoe=hull(site("aqua74",4.411,-1.647),Vector3(0,-.143,0),.739,RED,.328)
    oar(canoe,Vector3.UP*.618,-.25)
    for s in [-1,1]:
        oar(site("aqua66",4.557,3.371),Vector3(0,.134,s*.204),s*.13)
        var anchor=site("aqua72",6.46,-1.678+s*.744)
        bar(anchor,Vector3.ZERO,Vector3.UP*1.02,.067,BLUE)
        ring(anchor,Vector3.UP*1.113,.151,BLUE,Vector3(PI/2,0,0))
        for side in [-1,1]:bar(anchor,Vector3.UP*.139,Vector3(.351*side,.433,0),.069,BLUE)
    var cradle=site("aqua80",.693,-4.613,false)
    box(cradle,Vector3(0,-.115,0),Vector3(2.42,.155,1.521),OAK)
    for x in [-.96,.96]:
        box(cradle,Vector3(x,-.103,0),Vector3(.256,.179,2.075),OAK)
        for side in [-1,1]:cyl(cradle,Vector3(x,.036,.837*side),.073,.552,INK)
    var slip=node(world,"Slipway")
    k.moves.append([slip,"aqua80",Vector3(.693,-.062,-4.613),Vector3(.986,-.103,-2.59)])
    var keel=attached(slip,"aqua78",Vector3.ZERO)
    hull(keel,Vector3.ZERO,1.018,BLUE,-.075)
    var mast=attached(slip,"aqua79",Vector3.ZERO)
    cyl(mast,Vector3(-.324,1.902,0),.059,3.771,INK)
    box(mast,Vector3(.501,.77,0),Vector3(1.953,.093,.092),OAK)
    var rig=attached(slip,"aqua68",Vector3.ZERO)
    # A spar laid on the slipway becomes a standing rig once the mast is fitted.
    k.pivots.append([rig,"aqua79",Vector3(-1.43,0,0),Vector3.ZERO])
    for s in [-1,1]:bar(rig,Vector3(-.324,3.326,0),Vector3(1.443*s,.45,0),.018,HONEY)
    var cloth=attached(slip,"aqua73",Vector3.ZERO)
    k.cloth_sail(cloth,[Vector3(-.28,.813,0),Vector3(1.443,.813,0),Vector3(-.28,3.35,0)],IVORY)
    k.cloth_sail(cloth,[Vector3(-.41,.717,0),Vector3(-1.619,.717,0),Vector3(-.41,3.095,0)],RED)
    k.pivots.append([cloth,"aqua79",Vector3(-1.43,0,0),Vector3.ZERO])
    var launch=attached(slip,"aqua80",Vector3.ZERO)
    k.moves.append([launch,"aqua79",Vector3(0,-3.114,0),Vector3.ZERO])
    k.cloth_sail(launch,[Vector3(-.324,3.77,0),Vector3(-.324,3.401,0),Vector3(.527,3.565,0)],RED)
    for id in ["aqua78","aqua79","aqua68","aqua73","aqua80"]:k.marks[id]=Vector3(.66,0,-3.226)
    var lamp=site("aqua81",6.726,-3.93)
    cyl(lamp,Vector3.UP*.972,.535,1.96,IVORY,Vector3.ZERO,"pot")
    for j in 2:cyl(lamp,Vector3.UP*(.64+.924*j),.502-j*.069,.334,RED)
    cyl(lamp,Vector3.UP*1.977,.635,.157,BLUE)
    k.lantern(lamp,Vector3.UP*2.059,false)
    pennants(site("aqua77",-4.855,-6.58),-1.6,1.611,1.889,0)
    var race=site("aqua82",2.267,-1.376)
    for j in 4:
        var p=Vector3(j*.817-2.24,-.016,sin(j)*.24)
        ball(race,p,Vector3(.177,.224,.177),RED)
        ring(race,p,.194,IVORY)
