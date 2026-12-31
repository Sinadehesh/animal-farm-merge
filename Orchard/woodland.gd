extends "res://farm_repairs.gd"
## Keep every job on its own visibility node, including partially repaired tools.
func install(owner):
    k=owner
    world=k.world
    batches=k.batches
    seedling.seed=hash(k.zone)
    for x in [-7.3,-4.18,3.54,7.17]:k.tree(world,x,-5.85,rand(.88,1.14))
    match k.zone:
        "leafpiles":autumn()
        "compostbins":nursery()
        "mushrooms":grove()
    k.count+=count

func heap(n,p,s,colours):
    ball(n,p+Vector3.UP*.16*s,Vector3(.84,.427,.598)*s,colours[0])
    for i in 45:
        var a=i*2.4
        var r=sqrt(i/45.)
        var v=Vector3(cos(a)*r,.096+.547*(1.-r*r),.71*sin(a)*r)
        ball(n,p+v*s,Vector3(.227,.073,.12)*s,pick(colours),Vector3(rand(-.55,.55),a,.31))

func barrow(x,z,load_id,full,colors):
    var frame=node(world,"Wheelbarrow",Vector3(x,0,z),-.23)
    ring(frame,Vector3(-.612,.39,0),.391,INK,Vector3(PI/2,0,0))
    for j in 4:box(frame,Vector3(-.612,.39,0),Vector3(.734,.054,.084),HONEY,Vector3(0,0,j*.785))
    for s in [-1,1]:
        bar(frame,Vector3(-.63,.387,s*.141),Vector3(1.47,1.026,s*.416),.063,OAK)
        bar(frame,Vector3(.464,.642,s*.317),Vector3(.64,0,s*.369),.06,INK)
        box(frame,Vector3(0,.841,s*.472),Vector3(1.664,.504,.098),TEAL,Vector3(s*.23,0,0))
        box(frame,Vector3(s*.788,.848,0),Vector3(.087,.491,.947),TEAL,Vector3(0,0,-s*.22))
        box(frame,Vector3(0,1.092,s*.536),Vector3(1.774,.058,.071),BRASS)
    box(frame,Vector3.UP*.626,Vector3(1.515,.113,.881),TEAL)
    heap(attached(frame,load_id,Vector3.UP*.945,full),Vector3.ZERO,.816,colors)
    return frame

func fern(n,p):
    for i in 9:
        var a=i*2.4
        ball(n,p+Vector3(sin(a)*.268,.3,cos(a)*.268),Vector3(.135,.423,.082),pick(["307d45","6faa28","94c83f"]),Vector3(.56+i*.054,a,0))

func pots(n):
    for j in 3:
        for i in range(3-j):
            var p=Vector3((j-1)*.52,.194+i*.145,0)
            cyl(n,p,.241,.374,"c95838",Vector3(PI,0,0),"pot")
            ring(n,p+Vector3.UP*.172,.255,"ff9962")
            cyl(n,p+Vector3.UP*.19,.211,.024,INK)

func rake(n,p,broken):
    var tool=node(n,"Rake",p)
    if broken:tool.rotation=Vector3(PI/2,.529,0)
    box(tool,Vector3.UP*.22,Vector3(.86,.111,.095),TEAL)
    for i in 7:box(tool,Vector3((i-3)*.125,.114,.05),Vector3(.063,.22,.059),TEAL)
    var end=.779 if broken else 1.94
    bar(tool,Vector3.UP*.239,Vector3.UP*end,.062,HONEY)
    if broken:bar(tool,Vector3(.32,.844,0),Vector3(.722,1.748,0),.062,OAK)
    else:cyl(tool,Vector3.UP*1.893,.077,.321,RED)

func autumn():
    var gold=["bf4721","ef6424","ffa129","ffce42"]
    for row in [["fert2",-1.56,1.39,1.21],["fert10",1.94,-2.14,1.49],["fert10",-5.85,-1.62,1.18],["fert32",5.92,-3.89,.927]]:
        heap(site(row[0],row[1],row[2],false),Vector3.ZERO,row[3],gold)
    clear_floor("fert6",-3.915,1.144,"stone")
    var snapped=site("fert7",.088,-1.923,false)
    for i in 2:rake(snapped,Vector3(i*1.132-.85,.125,0),true)
    var wet=site("fert8",3.88,1.104,false)
    for i in 4:
        var p=Vector3(rand(-.883,.772),.073,rand(-.304,.322))
        ball(wet,p,Vector3(.581,.027,.328),"64bad1")
        ball(wet,p+Vector3(.113,.029,.087),Vector3(.192,.015,.037),"b5e9f1")
    var cart_body=barrow(-3.21,-1.82,"fert9",false,gold)
    var mud=attached(cart_body,"fert41",Vector3.ZERO,false)
    for i in 15:
        var h=rand(.665,1.036)
        ball(mud,Vector3(rand(-.754,.708),h,.536+(h-.84)*.235),Vector3(.119,.09,.047),"724129")
    var bins=site("fert11",-5.93,-3.68)
    for j in 2:crate(bins,Vector3(j*1.06,0,0),TEAL)
    clear_floor("fert12",.95,1.66,"leaves")
    k.bed(site("fert13",-5.9,-1.43),0,0,"ff7951",4)
    var worms=site("fert29",.22,-3.81)
    crate(worms,Vector3.ZERO,RED)
    for i in 5:ball(worms,Vector3(rand(-.3,.3),.832,rand(-.31,.31)),Vector3(.151,.04,.044),"ff9480",Vector3(0,i,0))
    var sieve=site("fert30",-1.08,-3.68)
    cyl(sieve,Vector3.UP*.176,.61,.364,INK)
    ring(sieve,Vector3.UP*.378,.61,HONEY)
    for i in 7:box(sieve,Vector3((i-3)*.14,.391,0),Vector3(.037,.038,.858),"d6bf98")
    var bags=site("fert31",-3.033,-3.82)
    for i in 3:sack(bags,Vector3((i-1)*.648,0,i%2*.31),IVORY)
    var seedlings=site("fert33",1.854,-1.215)
    for i in 3:k.pot(seedlings,Vector3((i-1)*.59,0,0),.861,"ffd449")
    var cage=site("fert34",5.859,-3.782)
    for s in [-1,1]:
        for t in [-1,1]:box(cage,Vector3(s*.86,.74,t*.663),Vector3(.118,1.48,.117),OAK)
        for i in 5:
            box(cage,Vector3(0,.129+i*.296,s*.661),Vector3(1.748,.076,.068),HONEY)
            box(cage,Vector3(s*.861,.129+i*.296,0),Vector3(.066,.076,1.317),HONEY)
    for after in [false,true]:
        heap(site("fert35",.206,3.137,after),Vector3.ZERO,.891,["654430","89602f","563d2e"] if after else gold)
    var rack=site("fert36",-6.916,-2.97)
    rake(rack,Vector3.ZERO,false)
    rake(rack,Vector3(.853,0,0),false)
    for j in 4:cyl(world,Vector3(-1.85+j*.564,.054,.42),.273,.105,"dcb793")
    clear_floor("fert37",-.93,.423,"leaves")
    var bulbs=site("fert38",4.17,3.16)
    for i in 6:
        var root=Vector3((i-2.5)*.49,.128,0)
        ball(bulbs,root,Vector3(.137,.175,.132),IVORY)
        ball(bulbs,root+Vector3.UP*.169,Vector3(.068,.183,.081),"86aa30")
    var bark=site("fert39",.089,-1.44)
    for i in 13:box(bark,Vector3(.191*sin(i*.49),.052,(i-6)*.251),Vector3(1.047,.098,.225),pick([HONEY,OAK]),Vector3(0,rand(-.09,.09),0))
    k.bed(site("fert40",5.61,-1.511),0,0,"bd77d9",4)
    var shade=site("fert42",-4.37,-4.858)
    for i in 6:fern(shade,Vector3(i*.855,0,0))
    var hotel=site("fert43",4.104,-3.453)
    box(hotel,Vector3.UP*.818,Vector3(1.08,1.641,.599),OAK)
    for s in [-1,1]:box(hotel,Vector3(.33*s,1.771,0),Vector3(.88,.145,.87),RED,Vector3(0,0,-.55*s))
    for j in 4:
        for i in 3:
            var p=Vector3((i-1)*.339,.493+j*.303,.329)
            cyl(hotel,p,.148,.136,HONEY,Vector3(PI/2,0,0))
            cyl(hotel,p+Vector3.BACK*.074,.065,.028,INK,Vector3(PI/2,0,0))
    pots(site("fert44",4.03,-.623))
    k.bench(site("fert45",2.131,-3.431),Vector3.ZERO,0,1.17)
    var chimes=site("fert46",2.131,-3.96)
    for s in [-1,1]:cyl(chimes,Vector3(s*1.253,1.373,0),.056,2.748,TEAL)
    box(chimes,Vector3.UP*2.752,Vector3(2.84,.113,.141),HONEY)
    for i in 7:
        var bell=node(chimes,"Wind_chime",Vector3((i-3)*.273,2.71,0))
        k.sway.append([bell,i*.74,.139])
        cyl(bell,Vector3.DOWN*.222,.019,.443,INK)
        cyl(bell,Vector3.DOWN*.611,.078,.678-.099*abs(i-3),BRASS if i%2 else TEAL)

func nursery():
    var fresh=["73532f","9da82d","d37b2d","629032"]
    var tools=site("fert14",1.923,.118,false)
    rake(tools,Vector3(-.84,.119,-.55),false)
    tools.get_child(0).rotation=Vector3(PI/2,-.796,0)
    for i in 3:
        var p=Vector3(i*.712,.099,0)
        box(tools,p,Vector3(.099,.083,.814),OAK,Vector3(0,.27,0))
        ball(tools,p+Vector3(.127,0,.427),Vector3(.19,.064,.299),"8e9791")
    for j in 3:
        var x=-5.515+j*1.869
        var bin=site("fert3",x,-3.04)
        var broken=site("fert3",x,-3.04,false)
        for s in [-1,1]:
            for i in 5:
                if s==1 and i==1:continue
                box(bin,Vector3(0,.137+i*.248,s*.731),Vector3(1.727,.203,.112),OAK if i%2 else HONEY)
                box(bin,Vector3(s*.808,.137+i*.248,0),Vector3(.099,.201,1.42),OAK)
            box(bin,Vector3(.743*s,.657,.786),Vector3(.128,1.314,.138),INK)
            box(broken,Vector3(s*.799,.497,0),Vector3(.129,1.01,1.411),"83634a",Vector3(0,0,.24*s))
            box(broken,Vector3(0,.202,.711*s),Vector3(1.59,.18,.114),OAK,Vector3(0,0,.16*s))
        for turned in [false,true]:
            var filling=site("fert4",x,-3.063,turned)
            var mix_colors=["512d21","764129","936438"] if turned else fresh
            heap(filling,Vector3.UP*.416,.932,mix_colors)
            # Inspection slot below the label stays visible with the lid closed.
            var sample=node(filling,"Inspection_strip",Vector3(0,.38,.701))
            box(sample,Vector3.ZERO,Vector3(1.37,.292,.081),mix_colors[0])
            for i in 9:ball(sample,Vector3((i-4)*.143,0,.056),Vector3(.095,.111,.047),mix_colors[i%mix_colors.size()])
        var lid=site("fert18",x,-3.042)
        for i in 5:box(lid,Vector3((i-2)*.349,1.348,0),Vector3(.337,.102,1.588),TEAL)
        box(lid,Vector3(0,1.47,.38),Vector3(.48,.113,.148),BRASS)
        var label=site("fert53",x,-2.217)
        box(label,Vector3.UP*.757,Vector3(.85,.51,.069),IVORY)
        for t in range(j+1):ball(label,Vector3((t-j*.5)*.242,.752,.065),Vector3(.094,.159,.059),[TEAL,RED,OAK][j],Vector3(0,0,-.441))
        var hinge=site("fert54",x,-2.23)
        for s in [-1,1]:box(hinge,Vector3(s*.643,1.224,0),Vector3(.15,.295,.086),BRASS)
    var wall=node(world,"Tool_wall",Vector3(2.121,0,-4.13))
    for j in 9:box(wall,Vector3((j-4)*.391,1.363,0),Vector3(.377,2.724,.188),HONEY if j%2 else OAK)
    box(wall,Vector3.UP*2.731,Vector3(3.802,.174,.61),TEAL)
    var grime=attached(wall,"fert57",Vector3.BACK*.125,false)
    for i in 18:ball(grime,Vector3(rand(-1.622,1.611),rand(.52,2.427),0),Vector3(.157,.146,.039),"67442e")
    var hooks=attached(wall,"fert15",Vector3(0,2.292,.181))
    box(hooks,Vector3.ZERO,Vector3(3.271,.161,.181),INK)
    for i in 3:
        var p=Vector3(.913*i-1.159,.057,.14)
        bar(hooks,p,p+Vector3.DOWN*.851,.055,HONEY)
        box(hooks,p+Vector3.DOWN*.837,Vector3(.461,.259,.095),TEAL)
    var shears=attached(wall,"fert58",Vector3(1.172,1.995,.329))
    for s in [-1,1]:
        ring(shears,Vector3(s*.151,.144,0),.133,RED,Vector3(PI/2,0,0))
        bar(shears,Vector3(s*.11,.018,0),Vector3(-s*.166,-.547,0),.049,"d6eaee")
    var desk=site("fert16",2.184,-2.928)
    k.bench(desk,Vector3.ZERO,0,1.263)
    var damage=site("fert16",2.184,-2.928,false)
    box(damage,Vector3.UP*.425,Vector3(2.792,.155,1.164),OAK,Vector3(0,0,-.231))
    barrow(-4.717,-.719,"fert17",true,fresh)
    var tray=site("fert19",.016,-1.207)
    for i in 4:k.pot(tray,Vector3((i-1.5)*.56,0,0),.831,"fec82c")
    k.bed(site("fert20",5.342,-.943),0,0,"f35871",4)
    var food=site("fert47",-6.671,-1.073)
    k.basket(food,Vector3.ZERO)
    var scraps=site("fert48",-2.341,-.947)
    for j in 2:
        var p=Vector3(j*.922,0,0)
        crate(scraps,p,TEAL)
        heap(scraps,p+Vector3.UP*.795,.501,[RED,BRASS] if j else ["7a9e31","bad041"])
    var boxes=site("fert49",-1.324,3.039,false)
    var strips=site("fert49",-1.324,3.039)
    for i in 3:box(boxes,Vector3(.05*i,.13+i*.096,0),Vector3(1.42,.083,.792),"d7ac70",Vector3(0,i*.197,0))
    for i in 24:box(strips,Vector3(rand(-.557,.591),.127+i*.009,rand(-.297,.254)),Vector3(.486,.058,.068),"d7ac70",Vector3(.11,i,.15))
    var tower=site("fert50",-6.971,-3.095)
    for i in 5:cyl(tower,Vector3.UP*(.191+i*.39),.447,.362,RED if i%2 else TEAL)
    cyl(tower,Vector3.UP*2.049,.541,.249,BRASS,Vector3.ZERO,"cone")
    var sieve=site("fert51",.013,-3.142)
    cyl(sieve,Vector3.UP*.453,.547,.906,OAK)
    ring(sieve,Vector3.UP*.954,.531,BRASS)
    heap(sieve,Vector3.UP*.954,.562,["623622","905634"])
    var bags=site("fert52",-4.454,3.203)
    for i in 3:sack(bags,Vector3(i*.699,0,0),IVORY)
    var herbs=site("fert55",4.236,-2.088)
    for i in 3:fern(herbs,Vector3(0,0,i*.421))
    var mix=site("fert56",2.261,-1.183)
    cyl(mix,Vector3.UP*.285,.642,.57,"b55435",Vector3(PI,0,0),"pot")
    heap(mix,Vector3.UP*.558,.649,["4d301e","89572f"])
    bar(mix,Vector3.UP*.615,Vector3(.481,1.37,0),.067,HONEY)
    var rack=site("fert59",5.599,-3.479)
    for s in [-1,1]:box(rack,Vector3(s*1.039,1.144,0),Vector3(.148,2.288,.88),OAK)
    for i in 3:
        box(rack,Vector3.UP*(.289+i*.731),Vector3(2.16,.114,1.033),TEAL)
        for j in 4:ball(rack,Vector3((j-1.5)*.47,.514+i*.731,0),Vector3(.188,.223,.181),"8bcf42")
    var can=site("fert60",1.451,-1.202)
    cyl(can,Vector3.UP*.334,.318,.683,TEAL)
    ring(can,Vector3.UP*.711,.243,TEAL,Vector3(PI/2,0,0))
    bar(can,Vector3.UP*.173,Vector3(-.657,.639,0),.084,TEAL)
    for i in 3:ball(can,Vector3(-.702-i*.077,.594-i*.107,0),.054,"71dbfb")
    pots(site("fert61",6.942,-1.14))
    k.bed(site("fert62",4.539,3.442),0,0,"ab83d9",5)
    var tea=site("fert63",7.077,-3.464)
    cyl(tea,Vector3.UP*.684,.521,1.378,OAK)
    for h in [.161,1.09]:ring(tea,Vector3.UP*h,.528,TEAL)
    cyl(tea,Vector3(0,.542,.664),.085,.408,BRASS,Vector3(PI/2,0,0))
    sack(site("fert64",.539,3.373),Vector3.ZERO,"fdb944")

func toad(n,p,s,color):
    var m=node(n,"Toadstool",p)
    m.scale=Vector3.ONE*s
    cyl(m,Vector3.UP*.485,.554,.974,"ffe0ab",Vector3.ZERO,"pot")
    ball(m,Vector3.UP*.959,Vector3(.986,.189,.986),IVORY)
    ball(m,Vector3.UP*1.135,Vector3(1.025,.58,1.025),color)
    for j in 9:
        var a=j*TAU/9
        ball(m,Vector3(.865*sin(a),1.417,.865*cos(a)),Vector3(.111,.059,.131),IVORY,Vector3(.847,a,0))
    ball(m,Vector3(.154,1.691,.081),Vector3(.177,.059,.181),IVORY)

func log_piece(n,p,length,r):
    bar(n,p-Vector3.RIGHT*length*.5,p+Vector3.RIGHT*length*.5,r,OAK)
    for s in [-1,1]:
        var end=p+Vector3.RIGHT*(length*.5*s)
        cyl(n,end,r*.823,.039,HONEY,Vector3(0,0,PI/2))
        ring(n,end+Vector3.RIGHT*.023*s,r*.489,INK,Vector3(0,0,PI/2))

func grove():
    var rotten=site("fert21",-2.671,-3.744,false)
    for j in 3:log_piece(rotten,Vector3(.325*j,.262+j%2*.173,j*.563),3.051,.281)
    var roots=site("fert22",-1.829,-.529,false)
    for j in 6:
        var start=Vector3(rand(-1.38,1.329),.092,-.982)
        for i in 4:
            var tip=start+Vector3(rand(-.478,.492),rand(-.073,.1),.491)
            bar(roots,start,tip,.092,INK)
            start=tip
    var branches=site("fert23",3.62,-5.69,false)
    for j in 5:
        var end=Vector3(rand(-2.31,1.661),rand(.811,1.762),rand(1.434,2.77))
        bar(branches,Vector3.UP*1.818,end,.111,OAK)
        ball(branches,end,Vector3(.458,.377,.44),"477933")
    log_piece(world,Vector3(-5.964,.341,-1.685),2.564,.352)
    var family=site("fert24",-5.964,-1.685)
    for j in 5:toad(family,Vector3((j-2)*.471,.588,0),.213+.123*(j%2),RED if j%2 else BRASS)
    var seat=site("fert25",2.936,-1.321)
    for j in 2:log_piece(seat,Vector3(0,.691,j*.413),2.687,.214)
    for i in range(4):fern(site("fert26",-6.5+i*.699,-3.995),Vector3.ZERO)
    for j in 8:
        var p=Vector3(-2.682+sin(j*.667)*.336,.068,-2.262+j*.423)
        cyl(world,p,.308,.125,"d7bbb2")
        ball(site("fert27",p.x,p.z,false),Vector3.UP*.141,Vector3(.252,.043,.183),"7a5a36")
    var cottage=site("fert28",-2.742,-3.967)
    toad(cottage,Vector3.ZERO,2.13,"db3744")
    var string=site("fert5",.491,-4.433)
    var last=Vector3(-1.88,2.917,0)
    for s in [-1,1]:cyl(string,Vector3(s*1.88,1.46,0),.064,2.92,OAK)
    for j in 12:
        var tip=Vector3(-1.88+(j+1)*3.76/12,2.917-.851*sin((j+1)*PI/12),0)
        bar(string,last,tip,.023,INK)
        piece(string,"shine",tip-Vector3.UP*.105,Vector3(.089,.146,.089),["ffdf70","ff95c0","7df9ef"][j%3])
        last=tip
    var soil=site("fert65",-5.775,-2.723)
    for i in 32:ball(soil,Vector3(rand(-.866,.846),.087,rand(-.504,.516)),Vector3(.162,.075,.122),pick([OAK,INK]))
    var moss=site("fert66",-3.776,-2.479)
    for i in 11:ball(moss,Vector3(rand(-.79,.537),.142,rand(-.373,.424)),Vector3(.321,.182,.284),pick(["94b941","589a49"]))
    var water=site("fert67",-5.953,-1.339)
    for i in 9:ball(water,Vector3((i-4)*.26,rand(.24,.52),0),Vector3(.05,.074,.061),"77e8ff")
    for j in 4:k.flowers(site("fert68",2.587+j*.433,-4.505),0,0,1.456,"f17eba")
    var path=site("fert69",.278,-2.021)
    for j in 8:log_piece(path,Vector3(.297*sin(j*.551),.035,(j-4)*.391),1.313,.183)
    var legs=site("fert70",2.936,-1.111)
    for s in [-1,1]:cyl(legs,Vector3(s*.938,.289,0),.313,.582,INK)
    for x in [-7.3,3.54]:
        var bird=site("fert71",x,-5.44)
        box(bird,Vector3(0,1.481,.166),Vector3(.76,.719,.661),HONEY)
        cyl(bird,Vector3(0,1.487,.524),.14,.085,INK,Vector3(PI/2,0,0))
        for s in [-1,1]:box(bird,Vector3(.244*s,1.924,.189),Vector3(.636,.118,.818),TEAL,Vector3(0,0,-s*.566))
    var clog=site("fert72",5.755,-1.573,false)
    var pool=site("fert72",5.755,-1.573)
    for j in 8:
        var p=Vector3(.302*sin(j*.698),.059,(j-4)*.421)
        ball(world,p+Vector3(5.755,0,-1.573),Vector3(.656,.061,.434),"816344")
        ball(pool,p+Vector3.UP*.032,Vector3(.515,.067,.331),"42b5bf")
        k.rock(clog,p.x,p.z,.115,.314)
    k.tree(site("fert73",6.691,-3.674),0,0,.49)
    var ring_set=site("fert74",2.49,-3.182)
    for j in 9:
        var a=j*TAU/9
        toad(ring_set,Vector3(1.061*cos(a),0,.759*sin(a)),.221+.067*(j%2),"e95e45")
    var steps=site("fert75",5.751,-1.571)
    for j in 4:cyl(steps,Vector3((j-1.5)*.443,.137,0),.222,.222,"8dac63")
    for x in [-5.773,4.676]:
        var lamp=site("fert76",x,-4.73)
        bar(lamp,Vector3.UP*2.319,Vector3.UP*1.586,.028,INK)
        k.lantern(lamp,Vector3.UP*1.039,false)
    var den=site("fert77",-6.76,-.239)
    box(den,Vector3.UP*.316,Vector3(1.155,.632,.754),OAK)
    cyl(den,Vector3(0,.219,.399),.221,.067,INK,Vector3(PI/2,0,0))
    for s in [-1,1]:box(den,Vector3(.336*s,.786,0),Vector3(.853,.154,1.049),"789634",Vector3(0,0,-.498*s))
    for j in 6:k.flowers(site("fert78",3.376+j*.443,2.81),0,0,1.24,"8462f2")
    var arch=site("fert79",.544,-2.214)
    for s in [-1,1]:
        var foot=Vector3(1.088*s,0,0)
        for j in 12:
            var a=(j+1)*PI/24
            var point=Vector3(1.088*s*cos(a),2.649*sin(a),.058*cos(j*PI))
            bar(arch,foot,point,.097,OAK)
            ball(arch,point,Vector3(.138,.205,.117),"7ab343",Vector3(0,0,s*a))
            if j%3==2:k.blossom(arch,point+Vector3.BACK*.103,.145,"ffa5bc",true)
            foot=point
    var door=site("fert80",-2.742,-2.693)
    box(door,Vector3.UP*.633,Vector3(1.19,1.257,.248),TEAL)
    cyl(door,Vector3.UP*1.257,.595,.248,TEAL,Vector3(PI/2,0,0))
    ring(door,Vector3(0,1.273,.139),.279,BRASS,Vector3(PI/2,0,0))
    piece(door,"shine",Vector3(0,1.273,.132),Vector3(.238,.238,.063),"ffde87")
    ball(door,Vector3(.369,.594,.149),.093,BRASS)
    k.picnic(site("fert81",-.845,2.767),Vector3.ZERO)
    var trail=site("fert82",.277,-1.973)
    for j in 8:
        for s in [-1,1]:
            var p=Vector3(s*.739+.294*sin(j*.551),.178,(j-4)*.391)
            piece(trail,"shine",p,Vector3(.092,.132,.093),"adffdc")
    for z in [-1.22,-3.23]:
        var glow=OmniLight3D.new()
        glow.position=Vector3(.614,.396,z+1.973)
        glow.light_color=Color("78eacf")
        glow.omni_range=1.84
        trail.add_child(glow)
        k.lamps.append(glow)
