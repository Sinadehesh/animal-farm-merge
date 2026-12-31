extends "res://farm_repairs.gd"
## The gate, formal garden and glasshouse share the nursery's materials.
const ROSE="ed4162"
const SAGE="579044"
const LILAC="9d71e2"
const LEAF="377942"
const AZURE="69cddd"

func install(owner):
    k=owner
    world=k.world
    batches=k.batches
    seedling.seed=hash(k.zone)
    if k.zone=="greenhouse":glasshouse()
    else:
        for x in [-6.655,6.677]:k.tree(world,x,-5.62,1.08,false,true)
        if k.zone=="gardengate":gate()
        else:roses()
    k.count+=count

func seat(n,c):
    var wood=k.bench(n,Vector3.ZERO,0,.739)
    for s in [-1,1]:
        box(wood,Vector3(.91*s,1.338,-.45),Vector3(.09,1.11,.111),INK)
        box(wood,Vector3(.971*s,1.108,.288),Vector3(.086,.482,.086),INK)
        box(wood,Vector3(.971*s,1.36,-.041),Vector3(.126,.102,.858),c)
    for i in 2:box(wood,Vector3(0,1.265+i*.34,-.468),Vector3(2.237,.289,.106),c)
    return wood

func jar(n,at,candle=false):
    cyl(n,at+Vector3.UP*.229,.183,.431,BRASS)
    cyl(n,at+Vector3.UP*.25,.194,.165,IVORY)
    if candle:
        piece(n,"shine",at+Vector3.UP*.55,Vector3(.057,.147,.057),"ffd066")
        bar(n,at+Vector3.UP*.432,at+Vector3.UP*.528,.018,INK)
    else:cyl(n,at+Vector3.UP*.475,.197,.082,RED)

func vine(n,p,count,c):
    var last=p
    for i in count:
        var pt=p+Vector3(.117*sin(i*1.72),.24*i+.18,.115*cos(i*.84))
        bar(n,last,pt,.039,LEAF)
        ball(n,pt,Vector3(.177,.133,.085),SAGE,Vector3(0,0,i*.886))
        if i%2==1:k.blossom(n,pt+Vector3.BACK*.109,.165,c,true)
        last=pt

func hanging(n,at,c):
    var pot=node(n,"Suspended",at)
    k.sway.append([pot,at.x,.063])
    for s in [-1,1]:bar(pot,Vector3.ZERO,Vector3(s*.312,-.721,0),.021,IVORY)
    k.pot(pot,Vector3.DOWN*1.16,1.026,c)

func string_lights(n,start,end,sag=.296):
    var last=start
    var segments=maxi(8,int(start.distance_to(end)*2.209))
    for j in range(1,segments+1):
        var u=j/float(segments)
        var p=start.lerp(end,u)-Vector3.UP*sag*sin(PI*u)
        bar(n,last,p,.021,INK)
        cyl(n,p-Vector3.UP*.052,.048,.101,OAK)
        piece(n,"shine",p-Vector3.UP*.137,Vector3(.085,.108,.086),"ffdf7b" if j%2 else IVORY)
        last=p

func pitcher(n,p,full):
    cyl(n,p+Vector3.UP*.299,.353,.579,TEAL)
    ring(n,p+Vector3.UP*.588,.37,IVORY)
    ring(n,p+Vector3(.319,.343,0),.242,TEAL,Vector3(PI/2,0,0))
    bar(n,p+Vector3(-.247,.15,0),p+Vector3(-.684,.661,0),.067,TEAL)
    cyl(n,p+Vector3(-.692,.666,0),.126,.092,BRASS,Vector3(0,0,.72))
    cyl(n,p+Vector3.UP*.607,.292,.018,AZURE if full else INK)
    if full:ball(n,p+Vector3(.111,.629,.062),Vector3(.098,.014,.047),IVORY)

func gate():
    var shards=site("flower6",-3.597,-.371,false)
    for j in 9:
        box(shards,Vector3(rand(-.72,.728),.122,rand(-.351,.366)),Vector3(.334,.099,.25),RED,Vector3(.387,j,-.21))
    for ready in [false,true]:
        var fence=site("flower7",-5.51,-2.729,ready)
        for x in [-5.927,.245]:
            var line=node(fence,"Pickets",Vector3(x+5.51,0,0))
            for j in 10:
                if not ready and j in [1,5,6]:continue
                var post=node(line,"Slat",Vector3((j-4.5)*.323,0,0))
                post.rotation.z=0 if ready else sin(j)*.25
                box(post,Vector3.UP*.591,Vector3(.224,1.179,.122),IVORY if ready else OAK)
                box(post,Vector3.UP*1.183,Vector3(.157,.157,.111),IVORY if ready else OAK,Vector3(0,0,PI/4))
            for h in [.26,.852]:box(line,Vector3(0,h,-.073),Vector3(3.21,.117,.127),HONEY)
    # Each leaf rotates on its own hinge. Paint follows the leaf in both poses.
    var frame=site("flower8",-2.98,-2.73)
    var broken=site("flower8",-2.98,-2.73,false)
    for side in [-1,1]:
        box(world,Vector3(-2.98+side*1.349,.819,-2.73),Vector3(.241,1.631,.249),TEAL)
        ball(frame,Vector3(1.349*side,1.735,0),.167,BRASS)
        var hinge=node(world,"Hinge",Vector3(-2.98+1.273*side,0,-2.73))
        k.pivots.append([hinge,"flower8",Vector3(0,0,.263*side),Vector3(0,-side*1.314,0)])
        for painted in [false,true]:
            var leaf=attached(hinge,"flower32",Vector3.ZERO,painted)
            var c=TEAL if painted else OAK
            for j in 5:box(leaf,Vector3(-side*(.139+j*.24),.838,0),Vector3(.208,1.242+j*.063,.111),c)
            for h in [.425,1.301]:box(leaf,Vector3(-side*.65,h,.079),Vector3(1.246,.112,.087),IVORY if painted else HONEY)
            beam(leaf,Vector3(-side*.077,.382,.121),Vector3(-side*1.118,1.301,.121),.102,.089,IVORY if painted else HONEY)
        box(broken,Vector3(.37*side,.847,.182),Vector3(1.375,.15,.11),INK,Vector3(0,0,side*.4))
    k.marks.flower32=Vector3(-2.98,0,-2.67)
    var dirt=site("flower10",3.473,-1.286)
    for i in 6:ball(dirt,Vector3((i-2.5)*.563,.056,0),Vector3(.377,.167,.689),pick([OAK,"79432e"]))
    bramble("flower9",3.667,-1.364)
    k.bed(site("flower2",-5.855,-1.358),0,0,IVORY,5)
    var tulips=site("flower3",3.359,-1.286)
    for j in 12:
        var base=Vector3((j%6-2.5)*.539,.1,(j/6-.5)*.617)
        var p=base+Vector3.UP*rand(.614,.898)
        bar(tulips,base,p,.024,LEAF)
        for s in [-1,1]:
            ball(tulips,base+Vector3(s*.081,.247,0),Vector3(.074,.262,.064),SAGE,Vector3(0,0,-s*.452))
            ball(tulips,p+Vector3(s*.066,0,0),Vector3(.101,.162,.126),[RED,BRASS,ROSE][j%3],Vector3(0,0,-s*.341))
    for filled in [false,true]:
        pitcher(site("flower11",-.486,-.731,filled),Vector3.ZERO,filled)
        for j in 2:pitcher(site("flower43",5.416+j*1.223,3.291,filled),Vector3.ZERO,filled)
    seat(site("flower12",-5.002,3.237),TEAL)
    k.hive(site("flower30",3.176,-3.958),0,0)
    var hedge=site("flower31",-3,-5.123,false)
    for s in [-1,1]:
        for j in 3:
            k.hedge(world,-2.974+s*(1.448+j*.782),-5.213,.979)
            k.hedge(hedge,s*(1.45+j*.784),0,1.58)
    var herbs=site("flower33",6.087,-1.378)
    for i in 21:
        var p=Vector3(rand(-.737,.731),0,rand(-.4,.4))
        var tip=p+Vector3(rand(-.147,.162),rand(.341,.918),0)
        bar(herbs,p,tip,.022,LEAF)
        ball(herbs,tip,Vector3(.061,.184,.073),LILAC)
    var path=site("flower34",-2.98,-2.34)
    for i in 8:
        box(path,Vector3(0,.044,1.15-i*.517),Vector3(1.542,.061,.478),"cba373")
        for j in 5:ball(path,Vector3(rand(-.61,.62),.092,1.15-i*.517+rand(-.163,.161)),Vector3(.089,.026,.067),IVORY)
    var bath=site("flower35",1.877,3.37)
    cyl(bath,Vector3.UP*.496,.215,.956,IVORY,Vector3.ZERO,"pot")
    cyl(bath,Vector3.UP*.995,.593,.281,IVORY,Vector3(PI,0,0),"pot")
    cyl(bath,Vector3.UP*1.142,.498,.027,AZURE)
    var roses=site("flower36",.517,-2.027)
    for i in 4:k.flowers(roses,i*.413-.677,0,1.271,ROSE)
    var hook=site("flower37",-4.493,-2.423)
    cyl(hook,Vector3.UP*1.248,.053,2.496,INK)
    bar(hook,Vector3.UP*2.489,Vector3(-.582,2.489,0),.049,INK)
    hanging(hook,Vector3(-.516,2.491,0),BRASS)
    var mail=site("flower38",-1.141,-1.89)
    box(mail,Vector3.UP*.622,Vector3(.143,1.244,.143),OAK)
    box(mail,Vector3.UP*1.284,Vector3(.671,.472,.565),RED)
    box(mail,Vector3(0,1.329,.292),Vector3(.443,.061,.032),INK)
    var mix=site("flower39",3.411,3.589)
    for i in 6:k.flowers(mix,rand(-.747,.802),rand(-.343,.38),1.187,pick(k.COLS))
    var honey=site("flower40",-6.758,3.417)
    for i in 3:jar(honey,Vector3(.286*cos(i*2.094),0,.286*sin(i*2.094)))
    var trellis=site("flower41",5.184,-3.45)
    var peas=site("flower42",5.184,-3.45)
    for i in 5:
        box(trellis,Vector3((i-2)*.456,1.051,0),Vector3(.08,2.096,.076),IVORY)
        box(trellis,Vector3(0,.24+i*.435,0),Vector3(2.077,.084,.085),IVORY)
        vine(peas,Vector3((i-2)*.456,0,.134),8,ROSE if i%2 else LILAC)
    bramble("flower44",-2.897,.638)
    var arch=site("flower45",-2.98,-2.752)
    k.arbor(arch,arch,Vector3.ZERO,false)
    var planters=site("flower46",-1.612,3.287)
    for i in 3:k.pot(planters,Vector3(.527*(i-1),0,.184*cos(i*3.14)),.88,IVORY)
    pennants(site("flower47",.383,-3.217),-1.727,1.561,2.926,0)

func roses():
    var center=Vector3(-2.98,0,-2.636)
    var broken=site("flower4",center.x,center.z,false)
    for s in [-1,1]:
        box(broken,Vector3(s*1.382,.872,0),Vector3(.26,1.81,.272),"ac9e7f",Vector3(0,0,s*.19))
        box(broken,Vector3(s*.708,.275,0),Vector3(1.69,.251,.26),OAK,Vector3(0,0,s*.28))
    bramble("flower13",-4.24,-1.818,true)
    bramble("flower14",-2.84,-2.163)
    var frame=site("flower4",center.x,center.z)
    var leaves=site("flower17",center.x,center.z)
    var petals=site("flower20",center.x,center.z)
    k.arbor(frame,leaves,Vector3.ZERO,true,petals)
    clear_floor("flower18",-2.944,.791,"leaves")
    for j in 10:
        for i in 3:box(world,Vector3(-2.98+(i-1)*.477,.041,-.44-.44*j),Vector3(.451,.074,.414),"c47a61" if (i+j)%2 else "db9b71")
    var pool=node(world,"Rose_fountain",Vector3(3.267,0,-3.591))
    cyl(pool,Vector3.UP*.242,1.713,.469,"b28967")
    cyl(pool,Vector3.UP*.487,1.504,.04,INK)
    for fixed in [false,true]:
        var rim=attached(pool,"flower15",Vector3.UP*.524,fixed)
        for i in 20:
            if not fixed and i in [1,2,17]:continue
            var a=i*TAU/20
            box(rim,Vector3(1.598*sin(a),.101 if fixed else .143*sin(7*a),1.598*cos(a)),Vector3(.501,.302,.276),IVORY if fixed else "a7907c",Vector3(0,a,0 if fixed else sin(i)*.27))
    cyl(pool,Vector3.UP*.942,.304,1.014,IVORY,Vector3.ZERO,"pot")
    cyl(pool,Vector3.UP*1.473,.824,.371,IVORY,Vector3(PI,0,0),"pot")
    ball(pool,Vector3.UP*1.788,.224,BRASS)
    var water=attached(pool,"flower19",Vector3.ZERO)
    cyl(water,Vector3.UP*.594,1.465,.041,AZURE)
    cyl(water,Vector3.UP*1.676,.759,.057,AZURE)
    for j in 8:
        var axis=Vector3(cos(j*PI/4),0,sin(j*PI/4))
        for i in 6:
            var drop=node(water,"Spray")
            piece(drop,"dot",Vector3.ZERO,Vector3(.047,.112,.047),"aff6ff")
            k.splashes.append([drop,axis,i/6.+j*.216])
    var grime=attached(pool,"flower53",Vector3.UP*.506,false)
    for i in 18:ball(grime,Vector3(rand(.47,1.3)*sin(i),.027,rand(.46,1.23)*cos(i)),Vector3(.296,.125,.223),"758337")
    ring(attached(pool,"flower63",Vector3.UP*.336),Vector3.ZERO,1.743,TEAL)
    var lilies=attached(pool,"flower54",Vector3.UP*.638)
    k.moves.append([lilies,"flower19",Vector3.UP*.526,lilies.position])
    for j in 4:
        var p=Vector3(1.088*sin(j*1.57),0,1.088*cos(j*1.57))
        cyl(lilies,p,.277,.047,LEAF)
        k.blossom(lilies,p+Vector3.UP*.061,.193,IVORY)
    var mosaic=site("flower55",3.267,-3.591)
    for i in 48:
        var a=i*TAU/48
        box(mosaic,Vector3(1.972*sin(a),.054,1.972*cos(a)),Vector3(.249,.082,.351),[TEAL,IVORY,ROSE,IVORY][i%4],Vector3(0,a,0))
    var scatter=site("flower21",-2.93,1.319)
    for i in 77:ball(scatter,Vector3(rand(-1.733,1.966),.111,rand(-2.97,.638)),Vector3(.078,.024,.054),pick(["ff7299",RED,ROSE]),Vector3(0,i,0))
    sack(site("flower48",-4.939,-.538),Vector3.ZERO,HONEY)
    var ties=site("flower49",center.x,center.z)
    k.moves.append([ties,"flower4",Vector3(center.x,-.394,center.z),center])
    for s in [-1,1]:
        for j in 3:ring(ties,Vector3(s*1.461,.672+j*.527,0),.315,BRASS)
    var bush=site("flower50",-5.876,-1.769)
    for i in 3:
        k.hedge(bush,.61*i-.61,0,.717)
        k.flowers(bush,.61*i-.61,.223,1.251,ROSE,.328)
    var basket=site("flower51",-1.307,3.54)
    k.basket(basket,Vector3.ZERO)
    for j in 4:k.blossom(basket,Vector3(.227*cos(j*1.57),.516,.227*sin(j*1.57)),.155,ROSE)
    var honey=site("flower52",2.056,3.151)
    for j in 3:
        jar(honey,Vector3(j*.452-.452,0,0))
        k.blossom(honey,Vector3(j*.452-.452,.224,.19),.098,ROSE,true)
    var pergola=site("flower56",-5.776,-3.952)
    for s in [-1,1]:
        for z in [-.839,.839]:box(pergola,Vector3(s*1.024,1.129,z),Vector3(.148,2.284,.155),IVORY)
        box(pergola,Vector3(0,2.298,s*.84),Vector3(2.461,.183,.16),TEAL)
    for j in 6:box(pergola,Vector3((j-2.5)*.454,2.437,0),Vector3(.186,.154,2.294),IVORY)
    var uncut=site("flower57",-.586,-2.478,false)
    for i in 4:
        k.hedge(world,-.585,-2.55-i*.59,.673)
        k.flowers(world,-.578,-2.478-i*.59,1.01,ROSE,.411)
        k.hedge(uncut,.05,-i*.59,1.106)
    var maze=site("flower58",5.263,3.432)
    for i in 6:
        box(maze,Vector3((i-2.5)*.55,.341,-.67),Vector3(.57,.674,.382),SAGE)
        if i%2:box(maze,Vector3((i-2.5)*.55,.341,-.112),Vector3(.334,.688,.91),LEAF)
        else:box(maze,Vector3((i-2.5)*.55,.341,.685),Vector3(.975,.674,.324),SAGE)
    var lights=site("flower59",-2.98,-2.201)
    string_lights(lights,Vector3(-1.472,2.526,0),Vector3(1.454,2.526,0),.216)
    for s in [-1,1]:k.lantern(lights,Vector3(s*1.797,0,.172))
    var loveseat=seat(site("flower60",-5.413,3.045),ROSE)
    for s in [-1,1]:box(loveseat,Vector3(.509*s,1.043,0),Vector3(.869,.167,.764),ROSE)
    var blues=site("flower61",5.921,-1.377)
    for j in 4:k.flowers(blues,j*.426-.632,0,1.247,"7383ff")
    var candles=site("flower62",-.981,-.867)
    for j in 3:jar(candles,Vector3(.437*j-.391,0,.211*sin(j*2.9)),true)
    var birds=site("flower64",6.277,-3.036)
    cyl(birds,Vector3.UP*.739,.077,1.485,OAK)
    cyl(birds,Vector3.UP*1.484,.411,.109,BRASS)
    for s in [-1,1]:cyl(birds,Vector3(.267*s,1.685,0),.039,.435,OAK)
    cyl(birds,Vector3.UP*2.051,.502,.396,RED,Vector3.ZERO,"cone")
    pennants(site("flower65",3.109,-5.785),-2.514,2.44,2.611,0)

func orchid(n,p,c):
    for j in 3:
        var start=p+Vector3((j-1)*.051,0,0)
        var tip=p+Vector3((j-1)*.227,.731+.167*cos(j),.068*j)
        bar(n,start,tip,.019,LEAF)
        ball(n,start+Vector3(.117*(j-1),.107,0),Vector3(.084,.247,.097),SAGE,Vector3(0,0,(1-j)*.857))
        k.blossom(n,tip,.16,c,true)
        k.blossom(n,tip+Vector3(.112,.209,0),.139,c,true)

func glasshouse():
    var at=Vector3(-1.527,0,-4.463)
    var frame=node(world,"Winter_garden",at)
    var panels=site("flower24",at.x,at.z)
    var entry=site("flower23",at.x,-2.228,false)
    for j in [-1,0,1]:box(entry,Vector3(0,1.376+j*.54,0),Vector3(1.694,.306,.122),OAK,Vector3(0,0,j*.16))
    bramble("flower23",-1.435,-3.572)
    k.marks.flower23=entry.position
    var shards=site("flower22",-1.846,-.483,false)
    for i in 14:box(shards,Vector3(rand(-.92,1.),.092,rand(-.485,.464)),Vector3(.217,.031,.173),pick([AZURE,"b3f6f5"]),Vector3(.083,i,.231))
    var soil=site("flower67",at.x,-2.194,false)
    # Dust on remaining side bars can be removed before the new glass is fitted.
    var vents=site("flower68",at.x,-4.392)
    var paint=site("flower80",at.x,-2.271)
    var glass=StandardMaterial3D.new()
    glass.albedo_color=Color(.424,.87,.94,.276)
    glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.cull_mode=BaseMaterial3D.CULL_DISABLED
    var pane_mesh=BoxMesh.new()
    for s in [-1,1]:
        for i in 7:
            var x=.78+i*.47
            box(frame,Vector3(x*s,.381,2.169),Vector3(.488,.791,.271),OAK)
            box(paint,Vector3(x*s,.391,.068),Vector3(.47,.809,.271),TEAL)
        for j in 5:
            var z=-2.15+j*1.085
            beam(frame,Vector3(3.616*s,2.97,z),Vector3(0,4.735,z),.14,.146,TEAL)
            box(frame,Vector3(3.616*s,1.488,z),Vector3(.098,3.02,.101),TEAL)
        for side in [-1,1]:
            var panel=MeshInstance3D.new()
            panel.mesh=pane_mesh
            panel.material_override=glass
            if side==1:
                panel.position=Vector3(2.139*s,1.726,2.16)
                panel.scale=Vector3(2.931,2.494,.052)
            else:
                panel.position=Vector3(1.81*s,3.831,0)
                panel.rotation.z=-s*.456
                panel.scale=Vector3(3.95,.072,4.339)
            panels.add_child(panel)
            for i in 5:
                var x=.716+i*.724
                box(frame,Vector3(x*s,1.49,side*2.175),Vector3(.112,3.02,.134),TEAL)
            for h in [1.894,2.988]:box(frame,Vector3(2.16*s,h,side*2.197),Vector3(3.01,.094,.14),TEAL)
        box(frame,Vector3(.757*s,1.551,2.318),Vector3(.195,3.107,.194),BRASS)
        for j in 6:box(vents,Vector3(1.448*s,4.179,(j-2.5)*.246),Vector3(1.063,.073,.189),IVORY,Vector3(.203,0,-s*.452))
        for i in 10:ball(soil,Vector3(s*(.716+(i%5)*.724),rand(1.,2.719),.012),Vector3(.168,.226,.018),"99a883")
        for ready in [false,true]:
            var table=k.bench(site("flower25",at.x+1.995*s,-3.628,ready),Vector3.ZERO,0,.814)
            if not ready:
                table.rotation.z=s*PI/2
                table.position=Vector3(s*.28,.974,0)
        hanging(site("flower27",at.x+s*3.016,-1.91),Vector3.UP*2.946,ROSE)
        for j in 2:
            var loc=at.x+(1.436+j*.819)*s
            for fixed in [false,true]:
                var pot=site("flower26",loc,-1.476,fixed)
                if fixed:
                    cyl(pot,Vector3.UP*.251,.369,.482,RED,Vector3(PI,0,0),"pot")
                    ring(pot,Vector3.UP*.483,.408,HONEY)
                    cyl(pot,Vector3.UP*.488,.32,.022,INK)
                else:
                    for m in 3:box(pot,Vector3(.205*cos(m*2.094),.117,.207*sin(m*2.094)),Vector3(.342,.202,.141),RED,Vector3(.148,m,.367))
            orchid(site("flower28",loc,-1.476),Vector3.UP*.497,IVORY if j else LILAC)
    box(frame,Vector3(0,4.73,0),Vector3(.157,.17,4.5),TEAL)
    box(frame,Vector3(0,3.08,2.343),Vector3(1.92,.201,.232),BRASS)
    var fairy=site("flower29",at.x,-1.979)
    string_lights(fairy,Vector3(-3.64,3.014,0),Vector3(3.64,3.014,0))
    for s in [-1,1]:k.lantern(fairy,Vector3(s*.756,2.164,.194),false)
    var garden=site("flower5",4.431,-1.187)
    for i in 2:k.bed(garden,0,-1.126*i,ROSE if i==0 else IVORY,5)
    var pots=site("flower66",-6.418,-.973)
    for x in [-.42,.42]:
        cyl(pots,Vector3(x,.216,0),.33,.424,TEAL,Vector3(PI,0,0),"pot")
        orchid(pots,Vector3(x,.426,0),ROSE)
    var shelves=site("flower69",4.161,-4.16)
    for s in [-1,1]:box(shelves,Vector3(s*1.307,1.056,0),Vector3(.139,2.107,.771),INK)
    for j in 3:box(shelves,Vector3(0,.438+j*.744,0),Vector3(2.827,.106,.784),HONEY)
    var pipes=site("flower70",at.x,-3.62)
    for s in [-1,1]:
        var x=3.378*s
        cyl(pipes,Vector3(x,1.316,0),.059,2.625,BRASS)
        bar(pipes,Vector3(x,2.624,0),Vector3(s*1.126,2.624,0),.054,BRASS)
        for j in 4:
            var p=Vector3((1.36+j*.523)*s,2.544,0)
            cyl(pipes,p,.113,.154,TEAL)
            for i in 4:ball(pipes,p-Vector3.UP*(.228+i*.251),Vector3(.028,.063,.029),AZURE)
    var cacti=site("flower71",4.631,-3.254)
    for j in 4:
        var p=Vector3((j-1.5)*.698,0,0)
        cyl(cacti,p+Vector3.UP*.201,.304,.394,RED,Vector3(PI,0,0),"pot")
        ball(cacti,p+Vector3.UP*.633,Vector3(.186,.42,.17),LEAF)
        ball(cacti,p+Vector3(.183,.774,0),Vector3(.092,.211,.12),SAGE,Vector3(0,0,-.7))
        k.blossom(cacti,p+Vector3.UP*1.053,.104,ROSE)
    var gauge=site("flower72",.676,-1.93)
    box(gauge,Vector3.UP*1.722,Vector3(.254,1.119,.097),IVORY)
    cyl(gauge,Vector3(0,1.625,.064),.049,.738,RED)
    ball(gauge,Vector3(0,1.297,.071),.092,RED)
    var seedlings=site("flower73",-5.52,3.521)
    for j in 5:
        var p=Vector3(j*.401-.803,0,0)
        cyl(seedlings,p+Vector3.UP*.141,.182,.284,OAK,Vector3(PI,0,0),"pot")
        for s in [-1,1]:ball(seedlings,p+Vector3(.065*s,.391,0),Vector3(.067,.17,.057),SAGE,Vector3(0,0,-s*.637))
    var polish=site("flower74",2.347,3.176)
    for j in 3:
        cyl(polish,Vector3(0,.097+.186*j,0),.302,.189,BRASS)
        cyl(polish,Vector3(0,.167+.186*j,0),.315,.047,IVORY)
    var lemon=site("flower75",6.382,-4.545)
    k.tree(lemon,0,0,.896)
    for i in 14:
        var a=i*2.4
        ball(lemon,Vector3(1.147*sin(a),1.646+rand(-.26,.72),1.121*cos(a)),Vector3(.128,.182,.131),"ffdf2d",Vector3(0,a,.316))
    var baskets=site("flower76",-6.55,-3.527)
    for x in [-.619,.619]:cyl(baskets,Vector3(x,1.173,0),.062,2.357,TEAL)
    box(baskets,Vector3.UP*2.347,Vector3(1.791,.133,.154),TEAL)
    for x in [-.387,.387]:hanging(baskets,Vector3(x,2.337,0),LILAC)
    var mist=site("flower77",-.96,3.117)
    for i in 9:
        ball(world,mist.position+Vector3(.239*sin(i*2.4),.334,.183*cos(i*2.4)),Vector3(.096,.434,.117),SAGE,Vector3(.746,i*2.4,0))
        ball(mist,Vector3(rand(-.416,.415),rand(.523,1.079),rand(-.32,.32)),.061,AZURE)
    pitcher(mist,Vector3(-.822,0,0),true)
    var lilies=site("flower78",4.099,3.629)
    for j in 3:k.flowers(lilies,j*.503-.51,0,1.53,"ff9157")
    var candles=site("flower79",-3.482,3.561)
    for j in 3:jar(candles,Vector3(.411*j-.42,0,.108*cos(j)),true)
    var seeds=site("flower81",4.038,-4.16)
    for i in 5:
        for j in 2:
            var p=Vector3(i*.47-.94,.774+j*.743,.115)
            box(seeds,p,Vector3(.444,.516,.412),TEAL)
            box(seeds,p+Vector3.BACK*.226,Vector3(.252,.124,.047),IVORY)
    var giant=site("flower82",6.678,-1.112)
    bar(giant,Vector3.ZERO,Vector3.UP*2.667,.083,LEAF)
    for j in 16:
        var a=j*TAU/16
        ball(giant,Vector3(.477*sin(a),2.666+.477*cos(a),0),Vector3(.136,.365,.095),"ffbf27",Vector3(0,0,-a))
    ball(giant,Vector3(0,2.666,.141),Vector3(.467,.467,.168),"734329")
    for s in [-1,1]:ball(giant,Vector3(.277*s,1.444+.316*s,0),Vector3(.191,.549,.113),LEAF,Vector3(0,0,-s*.981))
    pennants(site("flower83",4.388,-2.753),-1.744,1.827,2.932,0)
