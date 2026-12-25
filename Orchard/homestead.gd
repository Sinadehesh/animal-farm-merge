extends "res://workshop.gd"
## Authored site plans. Every roof, rail and plank occupies world space.
const CREAM="fff0c4"
const WOOD="98512b"
const DARK="623526"
const GOLD="ffa72c"
const BRICK="c94332"
const PINK="f45073"
const COLS=["ff5273","ffca34","fff5de","b06fcc","f86346"]
var g
var world
var zone
var built={}
var spins=[]
var sway=[]
var lamps=[]
var critters=[]
var flags=[]
var splashes=[]
var water
var wings=[]
var bridge
var yard
var road_node
var env
var sun
var skin
var clock=0.0
var dusk=0.0
var first=true
var river=false
var lake=false
var indoor=false
var bodies=[]
var camera
var building
var saved={}
var marks={}
var states={}
var shared_jobs=[]

func select(n,key,p=Vector3.ZERO,expected=true):
    var obj=node(n,"After_"+key if expected else "Before_"+key,p)
    if not built.has(key):built[key]=[]
    built[key].append([obj,expected])
    obj.visible=(g.done(key)==expected)
    return obj

func register(n,key,point):
    marks[key]=point

func part(n,index,p=Vector3.ZERO,expected=true):
    return select(n,marker(index),p,expected)
# Use the repair that physically installs a feature, even when the tour
# starts that stage with another task such as clearing the worksite.
const MAIN_JOBS={
    "barnyard":["barn1","barn7","barn17","barn11"],
    "henhouse":["barn32","hen4","hen3","barn43"],
    "fieldgate":["farm6","farm37","farm5","farm31"],
    "orchard":["farm21","farm65","farm24","farm28"],
    "meadow":["hay2","hay8","hay9","hay45"],
    "stables":["hay14","hay16","hay51","hay63"],
    "windmill":["hay22","hay25","hay80","hay6"],
    "leafpiles":["fert2","fert41","fert45","fert13"],
    "compostbins":["fert3","fert16","fert19","fert20"],
    "mushrooms":["fert21","fert24","fert80","fert5"],
    "muddyshore":["aqua2","aqua29","aqua45","aqua3"],
    "lilypond":["aqua15","aqua17","aqua18","aqua19"],
    "boatdock":["aqua23","aqua26","aqua80","aqua28"],
    "gardengate":["flower8","flower9","flower30","flower3"],
    "rosearch":["flower4","flower15","flower17","flower21"]}
func marker(index):
    if MAIN_JOBS.has(zone):return MAIN_JOBS[zone][index]
    return g.sections.groups[index][0]

func change(animate):
    if zone=="town":
        env.fog_enabled=not g.done("town1")
        env.fog_density=.028
        env.fog_light_color=Color("c4d2ec")
    for id in built:
        var status=g.done(id)
        if states.get(id,null)==status:continue
        states[id]=status
        for record in built[id]:
            var n=record[0]
            var show=status==record[1]
            if n.has_meta("rise"):
                var old=n.get_meta("rise")
                if old and old.is_valid():old.kill()
            n.visible=show
            if not saved.has(n):saved[n]=n.scale
            n.scale=saved[n]
            if animate and show and not g.m.s.calm:
                var rise=n.create_tween()
                n.set_meta("rise",rise)
                n.scale=saved[n]*Vector3(.8,.035,.8)
                rise.tween_property(n,"scale",saved[n],.51).set_delay(rand(.0,.13)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
    if water:
        water.set_shader_parameter("silt",.0 if g.done(marker(1)) else (.61 if lake else .15))

func plane(n,w,d,at,shader):
    var inst=MeshInstance3D.new()
    var mesh=PlaneMesh.new()
    mesh.size=Vector2(w,d)
    inst.mesh=mesh
    inst.position=at
    inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    inst.material_override=shader
    n.add_child(inst)
    return inst

func bank(n,x1,x2,z1,z2):
    var p=Vector3((x1+x2)/2.,0,(z1+z2)/2.)
    plane(n,x2-x1,z2-z1,p,skin)
    board(n,p-Vector3(0,.39,0),Vector3(x2-x1,.756,z2-z1),"996d42")
    board(n,p-Vector3(0,.095,0),Vector3(x2-x1+.01,.166,z2-z1+.01),"739538")

func rock(n,x,z,y=-.045,size=.34):
    var r=size*rand(.76,1.21)
    box(n,Vector3(x,y,z),Vector3(r*1.52,r*1.3,r*1.24),pick(["8f817c","928977","c4b799","b5a193"]),Vector3(rand(-.24,.24),rand(-1.,1.),rand(-.2,.3)))

func watercourse():
    water=ShaderMaterial.new()
    water.shader=preload("res://brook.gdshader")
    plane(yard,40,40,Vector3(0,-.209,0),water)
    if river:
        bank(yard,-20,2.50,-20,20)
        bank(yard,5.90,20,-20,20)
        for side in [-1,1]:
            for i in 45:
                var z=-10+i*.47
                var x=4.2+side*(1.72+rand(-.115,.11))
                if absf(z-1.25)<1.17:continue
                rock(yard,x,z,-.107,rand(.26,.46))
                if i%3==0:reeds(x-side*.23,z)
                if i%5==1:lily(x-side*.62,z+.17)
    else:
        bank(yard,-20,20,-.44,20)
        bank(yard,-20,-6.0,-20,-.44)
        bank(yard,5.9,20,-20,-.44)
        bank(yard,-6,5.9,-20,-8.4)
        for i in 33:
            var x=-6.+i*.376
            if absf(x+2.)>1.3:
                rock(yard,x,-.50+rand(-.13,.13),-.134,rand(.22,.43))
                if i%7==0:reeds(x,-.78)
            if i%2:rock(yard,x,-8.36,.0,.53)
        for s in [-1,1]:
            for i in 15:
                rock(yard,5.97*s,-1-i*.52,-.092,.47)
                if i%4==0:reeds(5.58*s,-1-i*.52)
        for i in 19:
            var x=rand(-5.3,5.0)
            if absf(x+2)>1.52:lily(x,rand(-7.3,-1.34))

func reeds(x,z):
    for i in 6:
        var h=rand(.25,.78)
        var at=Vector3(x+rand(-.14,.14),-.21,z+rand(-.22,.22))
        var tip=at+Vector3(rand(-.12,.12),h,rand(-.13,.13))
        bar(yard,at,tip,.027,"76a232")
        if i%2:ball(yard,tip,Vector3(.045,.157,.046),"994b25")

func lily(x,z):
    var d=rand(.16,.33)
    cyl(yard,Vector3(x,-.195,z),d,.032,"4a9d57")
    if rand(0,1)>.55:
        for i in 6:
            ball(yard,Vector3(x+.08*cos(i),-.13,z+.08*sin(i)),Vector3(.087,.113,.067),"ff8db2",Vector3(0,-i,-.6))
        ball(yard,Vector3(x,-.097,z),.075,GOLD)

func blossom(n,p,d,c,front=false):
    for i in 5:
        var a=i*TAU/5.0
        var v=Vector3(cos(a),sin(a),0) if front else Vector3(cos(a),.18,sin(a))
        piece(n,"dot",p+v*d*.53,Vector3(d*.51,d*(.49 if front else .31),d*(.32 if front else .5)),c)
    ball(n,p+(Vector3.BACK if front else Vector3.UP)*d*.43,d*.38,"ffb229")

func flowers(n,x,z,s=1.,c="",y=0.):
    for i in 5:
        var a=i*1.257
        var p=Vector3(x,y,z)
        var v=Vector3(cos(a),0,sin(a))
        ball(n,p+(v*.15+Vector3.UP*.174)*s,Vector3(.123,.244,.134)*s,pick(["579333","428834","89b52d"]),Vector3(0,-a,-.74))
        if i%2==0:
            var top=p+(v*.225+Vector3.UP*rand(.30,.514))*s
            bar(n,p,top,.021*s,"5b902b")
            blossom(n,top,.144*s,c if c else pick(COLS),i==0)
func pot(n,p,s=1.,c="ff4b66"):
    cyl(n,p+Vector3.UP*.194*s,.291*s,.38*s,"c85633",Vector3(PI,0,0),"pot")
    cyl(n,p+Vector3.UP*.374*s,.32*s,.105*s,"ec8354")
    cyl(n,p+Vector3.UP*.432*s,.29*s,.028*s,DARK)
    flowers(n,p.x,p.z,.88*s,c,p.y+.432*s)

func hedge(n,x,z,s=1.,hue="619e30"):
    for i in 5:
        var a=i*1.257
        var r=s*rand(.334,.554)
        ball(n,Vector3(x+cos(a)*s*.36,r*.69,z+sin(a)*s*.32),Vector3(r,r*1.13,r),Color(hue).lightened(.04*(i%3)))
    shadow(n,x,z,1.03*s,.76*s)

func tree(n,x,z,s=1.,fruit=false,pink=false):
    var log=node(n,"OrchardTree",Vector3(x,0,z))
    log.scale=Vector3.ONE*s
    shadow(log,0,0,1.6,1.3)
    bar(log,Vector3(0,-.18,0),Vector3(-.13,2.6,0),.33,WOOD,"pot")
    for j in 5:
        var a=j*1.256
        var dir=Vector3(cos(a),0,sin(a))
        bar(log,Vector3(.0,.11,0),dir*.612,.186,"794026","pot")
        bar(log,Vector3(-.072,1.28,0),dir*.98+Vector3.UP*2.445,.171,"834223","pot")
    var leaves=node(log,"Canopy",Vector3(0,1.54,0))
    if absf(x)<9.7 and absf(z)<8:sway.append([leaves,rand(0,6.2),.024])
    var list=["a6c936","6caa31","4d9739","98bf33"] if not pink else ["e1567c","ff9fa4","f47397","f4596d"]
    if zone=="leafpiles":list=["f6aa28","df6324","ffcb39","d24b28"]
    elif zone=="mushrooms":list=["358670","358658","478265","83a348"]
    for i in 9:
        var a=i*TAU/9.
        var pos=Vector3(cos(a)*1.12,1.01+rand(-.11,.34),sin(a)*1.07)
        ball(leaves,pos,rand(.761,1.07),pick(list))
        if fruit:
            for j in 2:
                var at=pos+Vector3(.34*j,.03-.44*j,0)+Vector3(cos(a),0,sin(a))*.854
                ball(leaves,at,.158,"e53a2e")
                ball(leaves,at+Vector3(.059,.16,0),Vector3(.101,.038,.057),"518a20",Vector3(0,0,.4))
    for j in 5:
        ball(leaves,Vector3(cos(j*1.26)*.65,2.042+rand(-.12,.32),sin(j*1.26)*.64),1.08,pick(list))
    ball(leaves,Vector3(0,2.56,0),1.16,list[0])

func fence(n,x,z,length,angle=0.,white=true):
    var rail=node(n,"Fence",Vector3(x,0,z),angle)
    var c="ffefc9" if white else "b86a36"
    var num=maxi(1,roundi(length/1.48))
    for i in num+1:
        var px=length*(float(i)/num-.5)
        box(rail,Vector3(px,.51,0),Vector3(.166,1.02,.185),c)
        box(rail,Vector3(px,.944,0),Vector3(.216,.084,.223),"d99854" if white else DARK)
        ball(rail,Vector3(px,1.04,0),.112,c)
        shadow(rail,px,0,.34,.32)
    for h in [.36,.773]:box(rail,Vector3(0,h,.02),Vector3(length,.132,.096),c)

func lantern(n,p,standing=true):
    if standing:
        cyl(n,p+Vector3.UP*.85,.066,1.7,"3c4443")
        cyl(n,p+Vector3.UP*.152,.15,.304,"4b4d43",Vector3.ZERO,"pot")
        p+=Vector3.UP*1.7
    cyl(n,p,.184,.075,"67482a")
    piece(n,"shine",p+Vector3.UP*.203,Vector3(.135,.205,.135),"ffdc77")
    for i in [-1,1]:cyl(n,p+Vector3(i*.117,.206,.055),.021,.319,DARK)
    cyl(n,p+Vector3.UP*.438,.233,.226,"31545a",Vector3.ZERO,"cone")
    ball(n,p+Vector3.UP*.554,.047,GOLD)
    var amber=OmniLight3D.new()
    amber.position=p+Vector3(0,.23,.139)
    amber.light_color=Color("ffb448")
    amber.light_energy=0.
    amber.omni_range=3.88
    n.add_child(amber)
    lamps.append(amber)

func arch_height(x):
    return maxf(0.,.345*(1.-pow((x-4.2)/2.,2)))

func footbridge():
    var broken=select(world,"barn1",Vector3(4.2,0,1.25),false)
    bridge=select(world,"barn1",Vector3(4.2,0,1.25))
    register(bridge,"barn1",Vector3(2.49,.18,1.25))
    for i in range(-8,9):
        var x=i*.237
        var h=arch_height(x+4.2)
        box(bridge,Vector3(x,h-.043,0),Vector3(.236,.15,2.19),pick(["ca7b42","df9158","e4a36a"]),Vector3(0,0,-.172*x))
        if abs(i)>5:
            box(broken,Vector3(x,h-.072,0),Vector3(.226,.14,2.146),"976240",Vector3(rand(-.21,.21),.06,-.22*x))
        for side in [-1,1]:
            ball(bridge,Vector3(x,h+.033,side*.837),.027,"694031")
            if i%4==0:
                var pt=Vector3(x,h,side*1.)
                box(bridge,pt+Vector3.UP*.455,Vector3(.147,.94,.151),CREAM)
                cyl(bridge,pt+Vector3.UP*.915,.116,.084,WOOD)
                ball(bridge,pt+Vector3.UP*1.019,.098,GOLD)
                if i<8:
                    for high in [.34,.822]:
                        beam(bridge,pt+Vector3.UP*high,Vector3(x+.948,arch_height(x+5.148)+high,pt.z),.14,.105,CREAM)
                if abs(i)==8:
                    box(broken,pt+Vector3.UP*.35,Vector3(.182,.8,.165),"9c663e",Vector3(0,0,.091*i/8))
    for i in 2:
        box(broken,Vector3(-1.5,.4+i*.16,0),Vector3(.176,.13,1.96),"e2813f",Vector3(.26-i*.49,0,0))

func gravel(n,x,z,r=1.14):
    var color="e6b874" if zone!="town" else "e3bf9a"

    for j in 3:
        var p=Vector3(x+rand(-.35,.35),.026,z+(j-1)*r*.69+rand(-.119,.119))
        if river and absf(p.x-4.2)<1.9:continue
        box(n,p,Vector3(rand(.15,.43),.036,rand(.155,.32)),pick(["eec886","f2d594","db9c61","deb070"]),Vector3(0,rand(-.56,.63),0))

func pathwork():
    var roads=PackedVector4Array()
    for line in g.walks:
        for i in range(1,line.size()):
            var a=g.floor_point(line[i-1])
            var b=g.floor_point(line[i])
            roads.append(Vector4(a.x,a.z,b.x,b.z))
            var num=ceili(a.distance_to(b)/.59)
            for j in num:
                var p=a.lerp(b,float(j)/num)
                if river and absf(p.x-4.2)<2.57:continue
                if lake and p.z<.49:continue
                gravel(road_node,p.x,p.z,1.02 if line==g.walks[0] else .74)

    skin.set_shader_parameter("links",roads.size())
    roads.resize(16)
    skin.set_shader_parameter("roads",roads)
    skin.set_shader_parameter("crossing",river)

func roof(n,y,w,d,h,c):
    var pitch=atan2(h,w*.5)
    var length=sqrt(h*h+w*w*.25)
    for side in [-1,1]:
        var eave=node(n,"Slope",Vector3(side*w*.25,y+h*.5,0))
        eave.rotation.z=-side*pitch
        box(eave,Vector3.ZERO,Vector3(length+.25,.197,d+.39),DARK)
        for i in 5:
            for j in 8:
                var t=Vector3(side*(i-2)*length*.203,.132,j*(d+.31)/8.-(d+.31)*.4375)
                board(eave,t,Vector3(.232*length,.092,(d+.342)/8.),Color(c).lightened(rand(0,.134)),Vector3(0,0,.098*side))
                ball(eave,t+Vector3(side*length*.101,.023,0),Vector3(.089,.035,(d+.31)/16.),Color(c).lightened(.13))
        for edge in [-1,1]:box(eave,Vector3(0,.06,edge*(d+.397)*.5),Vector3(length+.32,.227,.122),CREAM)
    box(n,Vector3(0,y+h+.143,0),Vector3(.24,.23,d+.51),c)

func pane(n,p,w,h):
    box(n,p,Vector3(w+.172,h+.185,.137),CREAM)
    box(n,p+Vector3(0,0,.074),Vector3(w+.011,h+.04,.063),"5a3a2a")
    box(n,p+Vector3(0,0,.109),Vector3(w-.056,h-.026,.055),"417182")
    for s in [-1,1]:
        box(n,p+Vector3(s*w*.225,0,.15),Vector3(.082,h,.072),CREAM)
    box(n,p+Vector3(0,h*.093,.152),Vector3(w,.069,.076),CREAM)
    box(n,p+Vector3(0,-h*.5-.076,.124),Vector3(w+.27,.106,.26),"ffcf8a")

func house(parent,x,z,yaw,scale_factor,cladding,tiles,style_name="barn"):
    var n=node(parent,"Gabled_"+style_name,Vector3(x,0,z),yaw)
    n.scale=Vector3.ONE*scale_factor
    shadow(n,0,.53,4.52,3.54)
    var frame=style_name=="barn"
    var d=3.55
    var w=5.1
    board(n,Vector3(0,1.447,0),Vector3(w,2.894,d),Color(cladding).darkened(.245))
    for j in 20:
        var dx=(j-9.5)*.255
        var h=2.78+1.66*(1.-absf(dx)/2.55)
        var shade=Color(cladding).lightened(rand(.01,.108))
        for side in [-1,1]:
            board(n,Vector3(dx,h*.5+.068,side*1.798),Vector3(.241,h,.119),shade)
    for side in [-1,1]:
        box(n,Vector3(0,.147,side*1.81),Vector3(w+.07,.225,.147),"a99478")
        box(n,Vector3(0,2.691,side*1.89),Vector3(w+.1,.134,.116),CREAM)
        for edge in [-1,1]:
            box(n,Vector3(edge*2.50,1.417,side*1.82),Vector3(.163,2.82,.186),CREAM)
        var wall=node(n,"Side",Vector3(side*2.568,0,0),PI/2*side)
        pane(wall,Vector3(.0,1.44,.0),1.3,1.17)
        pane(n,Vector3(side*1.829,1.54,1.88),.726,.924)
    roof(n,2.611,5.742,3.94,1.931,tiles)
    if style_name!="coop":
        box(n,Vector3(-1.35,3.83,-.907),Vector3(.639,1.661,.664),"a44a38")
        for i in 3:box(n,Vector3(-1.35,4.2+i*.241,-.907),Vector3(.761,.11,.744),"dc7751")
    if frame:
        box(n,Vector3(0,1.212,1.915),Vector3(2.42,2.42,.155),DARK)
        for side in [-1,1]:
            var door=node(n,"Door",Vector3(.553*side,0,2.022))
            box(door,Vector3(0,1.171,0),Vector3(1.075,2.227,.124),"b13428")
            for j in 4:board(door,Vector3((j-1.5)*.248,1.147,.063),Vector3(.235,2.091,.056),"d34332")
            for j in [-1,1]:
                beam(door,Vector3(-.516,1.18-j*.994,.12),Vector3(.516,1.18+j*.994,.12),.108,.066,CREAM)
                box(door,Vector3(j*.493,1.17,.132),Vector3(.106,2.201,.105),CREAM)
            for hi in [.117,2.247]:
                box(door,Vector3(0,hi,.123),Vector3(1.065,.125,.11),CREAM)
                box(door,Vector3(.363*side,hi,.184),Vector3(.29,.078,.073),DARK)
            ball(door,Vector3(-.353*side,1.106,.215),.064,GOLD)
    else:
        box(n,Vector3(0,1.026,1.96),Vector3(1.572,2.12,.154),DARK)
        box(n,Vector3(0,1.015,2.005),Vector3(1.36,2.03,.185),"28796d")
        for j in 6:board(n,Vector3((j-2.5)*.224,1.01,2.108),Vector3(.208,1.86,.066),"308578")
        ball(n,Vector3(.44,1.084,2.197),.09,GOLD)
        pane(n,Vector3(0,1.51,2.14),.65,.587)
        box(n,Vector3(0,.09,2.285),Vector3(1.823,.18,.58),"d6b483")
    cyl(n,Vector3(0,3.416,1.911),.454,.17,CREAM,Vector3(PI*.5,0,0))
    cyl(n,Vector3(0,3.416,2.033),.359,.133,"365465",Vector3(PI*.5,0,0))
    for j in [0.,PI/2]:box(n,Vector3(0,3.416,2.114),Vector3(.073,.696,.084),GOLD,Vector3(0,0,j))
    return n

func well(n,p):
    var w=node(n,"WishingWell",p)
    shadow(w,0,0,1.36,1.32)
    for i in 12:
        var a=i*PI/6.
        for j in 3:
            var u=a+j*PI/12.
            box(w,Vector3(.66*sin(u),.129+j*.224,.66*cos(u)),Vector3(.327,.208,.207),pick(["c4a982","d7b583","e6bd91","a6886c"]),Vector3(0,u,0))
    cyl(w,Vector3(0,.412,0),.608,.062,"29545b")
    for side in [-1,1]:box(w,Vector3(.637*side,1.37,0),Vector3(.128,1.83,.14),WOOD)
    bar(w,Vector3(-.889,1.59,0),Vector3(.967,1.59,0),.079,DARK)
    bar(w,Vector3(.09,.42,0),Vector3(.09,1.59,0),.029,"ba8137")
    roof(w,2.,2.055,1.24,.68,"ad4229")
    ring(w,Vector3(.815,1.557,0),.252,WOOD,Vector3(0,0,PI/2))

func hay(n,p):
    box(n,p+Vector3.UP*.293,Vector3(.81,.573,.59),"e8a034")
    for i in 5:box(n,p+Vector3.UP*(.12*i+.073),Vector3(.849,.076,.609),pick(["efb535","f4be40","ffcf53"]))
    for s in [-1,1]:box(n,p+Vector3(s*.253,.305,0),Vector3(.061,.612,.633),"956030")
    shadow(n,p.x,p.z,.725,.505)

func stall(n,p,col,yaw,goods="fruit"):
    var t=node(n,"Produce",p,yaw)
    shadow(t,0,.24,1.85,1.25)
    for s in [-1,1]:box(t,Vector3(1.23*s,1.162,0),Vector3(.133,2.32,.132),WOOD)
    for j in 9:
        var x=(j-4)*.343
        var c=col if j%2==0 else CREAM
        box(t,Vector3(x,2.28,0),Vector3(.352,.14,1.753),c,Vector3(.26,0,0))
        ball(t,Vector3(x,1.99,.817),Vector3(.177,.199,.073),c)
    box(t,Vector3(0,.433,0),Vector3(2.617,.848,1.113),WOOD)
    for i in 4:
        box(t,Vector3(0,.156+i*.183,.561),Vector3(2.583,.165,.072),"c47636")
    for j in 3:
        var x=(j-1)*.81
        box(t,Vector3(x,.869,0),Vector3(.76,.165,1.101),"e2954d")
        if goods=="fish":
            for i in 3:
                var pt=Vector3(x,.997,(i-1)*.321)
                ball(t,pt,Vector3(.262,.107,.116),["71bcd4","f98c59","67bbaa"][j])
                ball(t,pt+Vector3(.244,0,0),Vector3(.092,.116,.153),"448ba6")
                ball(t,pt+Vector3(-.171,.051,.056),.033,DARK)
        elif goods=="flowers":flowers(t,x,.081,1.04,COLS[j],.932)
        elif goods=="bread":basket(t,Vector3(x,.95,0),true)
        else:
            for i in 9:
                ball(t,Vector3(x+(i%3-1)*.216,1.022+rand(.0,.075),(i/3-1)*.28),.134,["df3731","7aaf2d","ed9229"][j])

func animal(n,p,spec,range_x=.72):
    var root=node(n,"Farm_"+spec,p)
    var body=node(root,"Body")
    var neck=node(body,"Neck")
    var feet=[]
    var chicken=spec in ["hen","duck"]
    var horse=spec=="pony"
    var fleece=spec=="sheep"
    var base="fff3d4" if chicken or fleece else "b66231"
    var coat="623b33" if fleece else base
    var y=.33 if chicken else (.757 if horse else .586)
    var len=.35 if chicken else (.7 if horse else .579)
    ball(body,Vector3(0,y,0),Vector3(len*.746,len*.726,len),base)
    if fleece:
        var wool=select(body,"barn12",Vector3.ZERO,false) if zone=="barnyard" else (select(body,"hay9",Vector3.ZERO,false) if zone=="meadow" else body)
        for i in 12:
            ball(wool,Vector3(.287*cos(i*2.4),.746+.079*cos(i),.369*sin(i*2.4)),.243,base)
    shadow(root,0,0,len*1.229,len*1.581,.047)
    if horse:
        bar(body,Vector3(.0,.688,.31),Vector3(.0,1.455,.683),.214,base,"pot")
        ball(body,Vector3(.0,.793,-.76),Vector3(.112,.531,.133),DARK,Vector3(.411,0,0))
        for i in 5:ball(body,Vector3(.0,1.502-i*.113,.522-i*.068),Vector3(.121,.12,.143),DARK)
    neck.position=Vector3(0,y+(len*.774 if not horse else .711),len*.934)
    var h=.174 if chicken else .255
    ball(neck,Vector3.ZERO,Vector3(h,h*1.137,h),coat)
    if chicken:
        for i in [-1,1]:
            ball(body,Vector3(i*.22,.351,0),Vector3(.09,.145,.198),"ffd687")
        if spec=="hen":
            for j in 3:ball(neck,Vector3(0,.177,(j-1)*.063),Vector3(.046,.089,.059),"ec3126")
            ball(neck,Vector3(0,-.077,.144),Vector3(.066,.113,.054),"cc3627")
        ball(neck,Vector3(0,-.017,.196),Vector3(.101,.053,.116),"f69e21")
        ball(body,Vector3(.0,.439,-.287),Vector3(.105,.175,.094),"f7cc80",Vector3(-.527,0,0))
    else:
        ball(neck,Vector3(0,-.099,.19),Vector3(.189,.139,.149),"db926b")
        for j in [-1,1]:
            ball(neck,Vector3(.084*j,-.076,.318),.024,DARK)
            ball(neck,Vector3(.218*j,.17,.025),Vector3(.081,.163,.062),coat,Vector3(0,0,-j*(.37 if horse else 1.27)))
            ball(neck,Vector3(j*.092,.202,.098),.126,DARK if horse else base)
    for j in [-1,1]:
        ball(neck,Vector3(j*h*.673,.033,h*.74),.033 if chicken else .045,"201b27")
        for end in ([0] if chicken else [-1,1]):
            var leg=node(root,"Leg",Vector3(j*len*.37,y*.813,end*len*.579))
            var col="f5871c" if chicken else coat
            cyl(leg,Vector3(0,-.382*y,0),len*.105,.78*y,col)
            ball(leg,Vector3(0,-.74*y,.047),Vector3(.071,.061,.109)*(1. if not chicken else .65),col if chicken else DARK)
            feet.append([leg,j*(1 if end==0 else end)])
    critters.append([root,body,neck,feet,p,range_x,rand(0,6.1),spec])

func butterfly(n,p,c):
    var bug=node(n,"Butterfly",p)
    ball(bug,Vector3.ZERO,Vector3(.025,.026,.097),DARK)
    var flaps=[]
    for s in [-1,1]:
        var tip=node(bug,"Wing")
        ball(tip,Vector3(s*.101,.0,.035),Vector3(.116,.016,.093),c)
        ball(tip,Vector3(s*.087,.0,-.064),Vector3(.073,.015,.065),c)
        ball(tip,Vector3(s*.137,.015,.084),Vector3(.046,.008,.031),CREAM)
        flaps.append(tip)
    wings.append([bug,p,rand(0,6.),flaps])

func barn():
    var b=house(world,-3.04,-4.43,.123,1.084,"c7352b","355676")
    building=b
    var old=part(b,2,Vector3.ZERO,false)
    for side in [-1,1]:
        box(old,Vector3(side*.597,1.12,2.284),Vector3(1.287,.237,.107),"97623c",Vector3(0,0,.4*side))
        pot(part(b,3),Vector3(side*1.508,.0,2.385),1.18,"ffcf25")
        var ledge=part(b,2)
        box(ledge,Vector3(side*1.841,.834,2.13),Vector3(1.,.232,.38),"794335")
        flowers(ledge,side*1.831,2.15,.88,"ef4e76",.966)
    lantern(select(b,"barn9"),Vector3(1.324,1.72,2.379),false)
    var vane=part(b,2,Vector3(0,4.669,0))
    cyl(vane,Vector3(0,.333,0),.033,.714,DARK)
    bar(vane,Vector3(-.477,.535,0),Vector3(.466,.535,0),.031,DARK)
    cyl(vane,Vector3(.41,.537,0),.109,.25,GOLD,Vector3(0,0,-PI/2),"cone")
    ball(vane,Vector3(-.048,.714,0),.122,GOLD)
    footbridge()
    var rails=select(world,"barn5")
    fence(rails,-5.144,3.376,4.99,-.064,false)
    var paint=select(rails,"barn22",Vector3(-5.144,0,3.376))
    marks.barn22=paint.position
    paint.rotation.y=-.064
    for i in 4:
        var x=(i/3.-.5)*4.99
        box(paint,Vector3(x,.511,0),Vector3(.182,1.041,.198),CREAM)
        box(paint,Vector3(x,.942,0),Vector3(.227,.094,.232),BRICK)
        ball(paint,Vector3(x,1.047,0),.119,CREAM)
    register(world,"barn5",Vector3(-4.155,0,3.33))
    var gate=select(world,"barn5",Vector3.ZERO,false)
    fence(gate,-6.83,3.49,1.704,-.17,false)
    box(gate,Vector3(-5.1,.347,3.49),Vector3(2.36,.137,.116),WOOD,Vector3(0,.12,-.294))
    hay(world,Vector3(-7.49,0,-.624))
    marks.merge({"barn10":Vector3(-2.28,0,3.24),
        "barn12":Vector3(-.72,0,-.686),"barn9":Vector3(-1.122,0,-2.011),
        "barn28":Vector3(-2.99,0,-1.94),"barn29":Vector3(-2.75,0,-1.65),
        "barn15":Vector3(-2.77,0,-1.991)})
    var ribbon=select(b,"barn28")
    for j in 9:
        var u=(j-4)*.499
        var top=Vector3(u,2.707+.055*u*u,2.076)
        cloth_sail(ribbon,[top-Vector3(.228,0,0),top+Vector3(.228,0,0),top-Vector3.UP*.357],COLS[j%5])
    var wreath=select(b,"barn15",Vector3(0,1.722,2.261))
    ring(wreath,Vector3.ZERO,.419,"52862b",Vector3(PI/2,0,0))
    for j in 12:
        var at=Vector3(.366*sin(j*PI/6),.366*cos(j*PI/6),.053)
        ball(wreath,at,.104,"578b31")
        if j%2==0:blossom(wreath,at+Vector3(0,0,.108),.087,"ffcc35",true)
    var mat=select(b,"barn29",Vector3(0,.046,2.457))
    box(mat,Vector3.ZERO,Vector3(1.959,.044,.627),"bd422e")
    box(mat,Vector3.UP*.026,Vector3(1.78,.018,.511),"e8aa45")
    var mail=select(world,"barn10",Vector3(-2.28,0,3.24))
    box(mail,Vector3(0,.64,0),Vector3(.119,1.261,.119),WOOD)
    box(mail,Vector3(0,1.239,0),Vector3(.411,.414,.549),BRICK)
    box(mail,Vector3(0,1.25,.274),Vector3(.363,.35,.038),"ae302b")
    box(mail,Vector3(.25,1.52,0),Vector3(.046,.48,.042),DARK)
    box(mail,Vector3(.25,1.737,-.087),Vector3(.053,.133,.206),GOLD)
    for i in 2:animal(world,Vector3(-5.+i*.99,.044,2.515),"hen",.32)
    preload("res://yard_repairs.gd").new().install(self)
    tree(yard,7.63,-3.96,1.03,true)
    tree(yard,-8.07,-5.78,.86,true)
    flowers(yard,1.91,3.49,.86,"ffb916")
    var tulips=select(world,"barn11",Vector3(-1.32,0,3.069))
    marks.barn11=tulips.position
    for j in 5:
        var stem=Vector3((j-2)*.247,0,.108*cos(j*2.4))
        var tip=stem+Vector3(0,.473+.08*sin(j*2.4),0)
        bar(tulips,stem,tip,.024,"539135")
        ball(tulips,stem+Vector3(.082,.181,0),Vector3(.072,.188,.046),"78a82a",Vector3(0,0,-.42))
        for side in [-1,0,1]:
            ball(tulips,tip+Vector3(.061*side,abs(side)*.042,0),Vector3(.069,.129,.087),
                [PINK,"ffcc28","ff5f46"][j%3],Vector3(0,0,-side*.254))
    fence(yard,.24,-5.7,3.53,.14)

func surroundings():
    if indoor:return
    for i in 16:
        var x=i*1.683-12.5
        if not river or absf(x-4.2)>2.05:
            tree(yard,x,-10-rand(.26,2.1),rand(.80,1.58),false,i%5==1)
            hedge(yard,x,-8.263,rand(1.02,1.652))
    for s in [-1,1]:
        for j in 9:
            var z=-8.26+j*1.71
            if j<6:tree(yard,rand(10.98,12.41)*s,z,rand(.71,1.22),false,j%4==0)
            hedge(yard,s*rand(8.27,9.17),z,1.26)
        for j in 3:tree(yard,s*(8.9+j*2.7),11.9+j*1.42,.78,false,j%2==0)
    for i in 23:
        var x=(i-11)*.747
        if river and absf(x-4.2)<1.932:continue
        var z=5.52+cos(i*.64)*.62
        if river and x< -1.6:z+=1.13
        hedge(yard,x,z,rand(.71,1.1))
        if i%2:flowers(yard,x,z-.50,1.08,pick(COLS))
        if i%3==0:rock(yard,x+.65,z-.38,.044,.436)
    for j in 211:
        var x=rand(-8.52,8.52)
        var z=rand(-7.015,6.1)
        if lake and z<0:continue
        if river and absf(x-4.2)<1.842:continue
        if z>-.065 and z<2.72:continue
        if absf(x)<1.24 and z>0:continue
        for i in 3:
            piece(yard,"dot",Vector3(x+i*.067,.072,z),Vector3(.034,rand(.065,.164),.038),pick(["9abe31","599337","a6c837","5d9128"]),Vector3(.02,0,.563-.62*i))
        if j%5==0:ball(yard,Vector3(x,.124,z),.052,"ffec99")
    for x in [-7.13,-6.44,-4.53,1.42,7.44]:
        if not (zone=="barnyard" and (x<-2 or x==1.42)):flowers(yard,x,rand(3.12,3.98),rand(.89,1.37),pick(COLS))
    if not river:
        fence(yard,-4.916,3.533,4.783,.011)
        lantern(yard,Vector3(-2.218,0,3.457))
    else:lantern(yard,Vector3(1.92,0,2.772))
    for i in 4:butterfly(world,Vector3(-5.36+i*3.1,1.017,rand(-1.,3.3)),pick(["ff871a","68deed","ffb344","e55bd7"]))

func garden_jobs():
    # Secondary repairs grow a distinct piece of the garden for every job.
    # Position the hammer and work point in front of the actual landmarks.
    var anchors={
        "barnyard":[[2.43,1.25],[1.16,-1.92],[-2.98,-1.75],[-1.42,3.54]],
        "henhouse":[[-3.13,-2.16],[2.6,-2.47],[4.3,-1.56],[4.47,3.31]],
        "bigbarn":[[1.,-4.19],[-1.2,-2.56],[4.3,-3.85],[.1,1.2]],
        "fieldgate":[[-3,-2.4],[5.19,-2.53],[.63,-3],[ -4.31,-3.5]],
        "berryrows":[[-3.85,-1.98],[1.36,-2.4],[3.6,-2],[4.72,3.7]],
        "orchard":[[-4.12,-1.58],[-3.25,-3.1],[2.89,-2.45],[4.16,3.8]],
        "meadow":[[3.2,-4.91],[2.9,-1.7],[.1,-3.4],[4.3,3.5]],
        "stables":[[3.1,-4.6],[-3.58,-2.4],[3.5,-3.2],[-1.27,-1.69]],
        "windmill":[[-2.85,-2.22],[-2.85,-2.12],[3.1,-1.62],[-4.43,-1.9]],
        "leafpiles":[[-1.5,1.25],[-3.3,-2.3],[2.1,-2.7],[-5.1,-1.4]],
        "compostbins":[[-4,-2.6],[2.1,-2.5],[1.8,-2.6],[5.42,-2.5]],
        "mushrooms":[[-2.8,-1.8],[1.9,-2.5],[-2.8,-2.5],[-1.37,-1.6]],
        "muddyshore":[[-6,-2.8],[-2,-1.5],[1.8,-3.5],[3.4,-1.47]],
        "lilypond":[[-2,-2.8],[6,-3.42],[2.4,-3.85],[-1,-1.42]],
        "boatdock":[[-2,-2.5],[4.4,-5.7],[1.8,-3.5],[-1,-1.42]],
        "gardengate":[[-3,-2.5],[-2.9,-3.12],[3.2,-3.6],[4.4,-1.78]],
        "rosearch":[[-3,-2.5],[3.2,-2.6],[-1.5,-2.4],[.4,-1.3]],
        "greenhouse":[[-1.5,-2.3],[.3,-2.3],[-3.2,-1.75],[4.7,-2.15]],
        "town":[[-2.8,-1.6],[-5.4,-2.5],[0,-2.2],[0,-2.2]],
        "market":[[-5,-2.7],[-1.32,-2.9],[2.1,-2.9],[5.89,-2.4],[4.68,3.7]]}
    for i in anchors[zone].size():
        var pos=anchors[zone][i]
        if not marks.has(marker(i)):marks[marker(i)]=Vector3(pos[0],0,pos[1])
    var n=0
    for id in g.sections.ids:
        if built.has(id):continue
        shared_jobs.append(id)
        var key=str(id)
        var lane=n%3
        var x=-6.66+(n/3)*.827+lane*.175
        var z=3.12+lane*.404+sin(x*1.22)*.113
        if x>-.93:x+=2.125
        if river and x>1.82:x+=4.67
        if x>7.81:
            x=-7.45+fmod(n*.96,5.8)
            z=-1.263
        var p=Vector3(x,.0,z)
        var parcel=select(world,key,p)
        var job=g.m.db.jobs[key].name.to_lower()
        if job.contains("lantern") or job.contains("lamp"):lantern(parcel,Vector3.ZERO)
        elif job.contains("basket") or job.begins_with("bake") or job.contains("apple") or job.contains("berry"):
            basket(parcel,Vector3.ZERO,job.begins_with("bake"))
            parcel.scale=Vector3.ONE*.727
        elif job.contains("wood") or job.contains("log"):
            for j in 3:cyl(parcel,Vector3(0,.114+int(j==2)*.185,[-.115,.115,.0][j]),.118,.689,WOOD,Vector3(0,0,PI/2))
        elif job.contains("bucket") or job.contains("trough") or job.contains("barrel"):
            cyl(parcel,Vector3(0,.203,0),.243,.422,WOOD,Vector3(PI,0,0),"pot")
            ring(parcel,Vector3(0,.389,0),.269,DARK)
            cyl(parcel,Vector3(0,.42,0),.21,.021,"55b9d1")
        elif job.contains("jar") or job.contains("honey"):
            cyl(parcel,Vector3(0,.237,0),.178,.446,GOLD)
            cyl(parcel,Vector3(0,.475,0),.146,.089,BRICK)
            cyl(parcel,Vector3(0,.268,0),.18,.139,CREAM)
        elif job.begins_with("stack") or job.contains("hay bale"):hay(parcel,Vector3.ZERO)
        elif job.contains("fence") or job.contains("gate"):fence(parcel,0,0,.724)
        elif job.begins_with("plant") or job.begins_with("grow"):flowers(parcel,0,0,1.31,pick(COLS))
        elif n%4==0:pot(parcel,Vector3.ZERO,.89,pick(COLS))
        else:flowers(parcel,0,0,.811,pick(COLS))
        if not marks.has(key):marks[key]=p
        n+=1

func build(owner,location):
    g=owner
    world=location
    zone=g.scene_id
    seedling.seed=hash(zone)
    river=zone=="barnyard"
    lake=zone in ["lilypond","muddyshore","boatdock"]
    indoor=zone=="bigbarn"
    env=Environment.new()
    env.background_mode=Environment.BG_COLOR
    env.background_color=Color("acd6e0")
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    var e=WorldEnvironment.new()
    e.environment=env
    world.add_child(e)
    sun=DirectionalLight3D.new()
    world.add_child(sun)
    sun.position=Vector3(-7,11,4.5)
    sun.look_at(Vector3.ZERO)
    sun.shadow_enabled=not g.m.s.get("lite",false)
    sun.shadow_opacity=.82
    sun.shadow_bias=.046
    sun.shadow_normal_bias=.93
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
    sun.directional_shadow_max_distance=36.
    sun.light_color=Color("fff0d6")
    camera=Camera3D.new()
    camera.name="FarmCamera"
    camera.keep_aspect=Camera3D.KEEP_WIDTH
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.far=44.
    camera.size=16.56
    world.add_child(camera)
    camera.current=true
    skin=ShaderMaterial.new()
    skin.shader=preload("res://terrace.gdshader")
    yard=node(world,"Landscape")
    road_node=node(world,"Footpaths")
    if river or lake:watercourse()
    else:bank(yard,-20,20,-20,20)
    if not indoor:pathwork()
    if zone=="barnyard":barn()
    else:district()
    surroundings()
    garden_jobs()
    for a in g.people.get_children():
        var h=preload("res://citizen.gd").new()
        world.add_child(h)
        h.build(self,a)
        a.rig=h
        bodies.append(h)
    bake()
    change(false)

func sky(light,rain,dt):
    var target=[.0,.0,.52,1.][light]
    dusk=target if first or g.m.s.calm else move_toward(dusk,target,dt*1.2)
    first=false
    var warm=1.-absf(dusk*2.-1.)
    var tint=Color("fff1d2").lerp(Color("ff9f56"),warm).lerp(Color("8eb1ff"),dusk*dusk)
    sun.light_color=tint
    sun.light_energy=(.436-.154*dusk)*(.664 if rain else 1.)
    env.ambient_light_color=Color("e0edff").lerp(Color("acbcfe"),dusk)
    env.ambient_light_energy=.463-.124*dusk
    for i in lamps.size():
        lamps[i].light_energy=(.14+dusk*2.35)*(1+.036*sin(clock*6+i))
    if water:water.set_shader_parameter("night",dusk)

func animate(dt):
    if not g.m.s.calm:clock+=dt
    sky(g.light,g.rain,dt)
    var t=clock
    for h in bodies:
        var a=h.actor
        var p=g.floor_point(a.position+a.aside)
        p.y=g.deck(p)+.038
        h.update(dt,p,t,g.neighborhood.speaking==a)
    if water:water.set_shader_parameter("time",t)
    if zone=="windmill" and g.done("hay6") and not g.m.s.calm:
        for blade in spins:blade.rotation.z+=dt*(.64 if g.rain else .43)
    for jet in splashes:
        var u=fmod(t*.741+jet[2],1.)
        jet[0].position=jet[1]*(.154+u*1.132)+Vector3.UP*(1.843+u*2.382-u*u*3.614)
    for fly in flags:fly[0].rotation.y=t*fly[1]+fly[2]
    for leaf in sway:leaf[0].rotation.z=sin(t*1.66+leaf[1])*leaf[2]
    for entry in critters:
        var n=entry[0]
        var phase=t*.87+entry[6]
        var duck=entry[7]=="duck"
        n.position=entry[4]+Vector3(entry[5]*sin(phase),.023*sin(phase*6.),(.15 if not duck else .52)*cos(phase))
        n.rotation.y=atan2(entry[5]*cos(phase),-.166*sin(phase))
        entry[2].rotation.x=.12+maxf(0,sin(phase*2.-.42))**6*1.25
        for foot in entry[3]:foot[0].rotation.x=foot[1]*.45*sin(phase*9.)
    for a in wings:
        var b=a[0]
        b.visible=not g.rain and dusk<.78
        var f=t*1.2+a[2]
        b.position=a[1]+Vector3(1.128*sin(f*.91),.44*cos(f*1.55),.64*cos(f*.65))
        b.rotation.y=f
        for j in 2:a[3][j].rotation.z=(j*2-1)*(.35+sin(f*13.4)*.714)


func bed(n,x,z,c,count=5):
    var row=node(n,"Kitchen_garden",Vector3(x,0,z))
    var w=.62*count
    box(row,Vector3(0,.121,0),Vector3(w,.27,1.04),"754330")
    for s in [-1,1]:
        box(row,Vector3(0,.153,.527*s),Vector3(w+.12,.318,.08),"bf7445")
        box(row,Vector3(s*w*.5,.17,0),Vector3(.116,.38,1.147),"da904c")
    for i in count:
        var dx=(i-count*.5+.5)*.62
        for j in 4:
            var a=j*PI*.5
            ball(row,Vector3(dx+.149*cos(a),.432,.162*sin(a)),Vector3(.131,.24,.086),pick(["59972f","8dbd27","51a43e"]),Vector3(0,-a,-.877))
        if c=="berry":
            for j in 3:ball(row,Vector3(dx+.122*cos(j*2.08),.53,.145*sin(j*2.08)),.121,"df2936")
        elif c=="veg":
            for j in 6:ball(row,Vector3(dx+.105*cos(j*1.04),.565,.111*sin(j*1.04)),Vector3(.134,.185,.134),["ed6a26","ffa024"][j%2])
            cyl(row,Vector3(dx,.793,0),.043,.164,"517325")
        else:blossom(row,Vector3(dx,.667,.008),.176,c)

func basket(n,p,bread=false):
    cyl(n,p+Vector3(0,.196,0),.381,.366,"be762f",Vector3(PI,0,0),"pot")
    ring(n,p+Vector3(0,.368,0),.404,"f1af47")
    ring(n,p+Vector3(0,.405,.0),.354,WOOD,Vector3(PI/2,0,0))
    for j in 5:
        if bread:ball(n,p+Vector3((j-2)*.113,.51,0),Vector3(.106,.312,.122),"ffaf36",Vector3(-.3,0,.32-.171*j))
        else:ball(n,p+Vector3(cos(j*1.256)*.21,.41,sin(j*1.256)*.21),.139,"ed4231")

func bench(n,p,yaw=0.,size=1.):
    var t=node(n,"Table",p,yaw)
    t.scale=Vector3.ONE*size
    for s in [-1,1]:
        for e in [-1,1]:box(t,Vector3(.871*s,.412,.362*e),Vector3(.149,.83,.164),DARK)
        box(t,Vector3(0,.415,.35*s),Vector3(1.81,.155,.132),WOOD)
    for i in 4:box(t,Vector3(.0,.885,(i-1.5)*.292),Vector3(2.346,.133,.281),"ca8542")
    return t

func picnic(n,p):
    var cloth=node(n,"Picnic",p,-.193)
    for i in 9:
        for j in 6:board(cloth,Vector3((i-4)*.337,.028,(j-2.5)*.337),Vector3(.337,.029,.337),[CREAM,"ed7467","d4443b"][i%2+j%2])
    basket(cloth,Vector3(-.87,.054,0),true)
    cyl(cloth,Vector3(.412,.084,.144),.433,.09,CREAM)
    for i in 4:ball(cloth,Vector3(.341+i%2*.218,.209,i/2*.24),.146,"d93532")

func hive(n,x,z):
    for i in 5:
        var r=.624-.038*(i-1.)**2
        cyl(n,Vector3(x,i*.239+.193,z),r,.226,["f5a12b","ffcf3b"][i%2])
    ball(n,Vector3(x,1.28,z),Vector3(.27,.12,.27),GOLD)
    ball(n,Vector3(x,.441,z+.59),Vector3(.113,.14,.042),DARK)
    for j in 3:
        var a=node(n,"Honeybee",Vector3(x,1.1+j*.29,z))
        ball(a,Vector3(.78,0,0),Vector3(.089,.087,.134),DARK)
        cyl(a,Vector3(.78,0,0),.096,.083,GOLD,Vector3(PI/2,0,0))
        for s in [-1,1]:ball(a,Vector3(.78+s*.071,.078,0),Vector3(.081,.042,.062),CREAM,Vector3(0,0,.521*s))
        flags.append([a,1.82+j*.88,j*1.69])

func mill(a,b,c,d):
    var t=node(world,"Flour_mill",Vector3(-2.85,0,-4.34))
    cyl(t,Vector3(0,2.22,0),1.864,4.44,"f4d396",Vector3.ZERO,"pot")
    for i in 3:cyl(t,Vector3(0,.16+.291*i,0),1.948-i*.047,.235,"b77155")
    cyl(t,Vector3(0,4.442,0),1.72,.24,"734530")
    cyl(t,Vector3(0,5.12,0),1.814,1.26,"30638a",Vector3.ZERO,"cone")
    ball(t,Vector3(0,5.85,0),.181,GOLD)
    box(a,Vector3(-2.85,.99,-2.45),Vector3(1.32,2.05,.26),"256b6b")
    for i in 6:box(a,Vector3(-3.368+i*.21,1,-2.303),Vector3(.192,1.81,.078),"2f8d7a")
    ball(a,Vector3(-2.419,1.061,-2.196),.091,GOLD)
    var rotor=node(world,"Turning_sails",Vector3(-2.85,3.529,-2.039))
    spins.append(rotor)
    var cloth=select(rotor,marker(1))
    var spars=select(rotor,"hay24")
    marks["hay24"]=Vector3(-2.844,0,-2.097)
    for i in 4:
        var shaft=node(spars,"Spar")
        var wing=node(cloth,"Canvas")
        shaft.rotation.z=i*PI/2+.24
        wing.rotation.z=shaft.rotation.z
        box(shaft,Vector3(0,1.442,0),Vector3(.111,2.921,.112),"874121")
        for j in 8:
            var w=.61+j*.035
            box(wing,Vector3(w*.5,.951+j*.257,.016),Vector3(w,.249,.078),CREAM if j not in [1,6] else "ef653b")
        box(wing,Vector3(.772,1.838,.02),Vector3(.073,2.076,.105),WOOD,Vector3(0,0,-.139))
    cyl(rotor,Vector3.ZERO,.314,.349,"ab5431",Vector3(PI/2,0,0))
    ball(rotor,Vector3(0,0,.195),.203,GOLD)
    lantern(d,Vector3(-4.431,0,-1.914))
    house(world,2.7,-4.183,-.13,.822,"ea964d","b54533","shop")
    preload("res://farm_repairs.gd").new().install(self)

func district():
    if zone in ["henhouse","bigbarn","fieldgate","berryrows","orchard","meadow","stables"]:
        preload("res://farm_repairs.gd").new().install(self)
        return
    var a=part(world,0)
    var b=part(world,1)
    var c=part(world,2)
    var d=part(world,3)
    match zone:
        "windmill":mill(a,b,c,d)
        "leafpiles","compostbins","mushrooms":woodland(a,b,c,d)
        "muddyshore","lilypond","boatdock":waterside(a,b,c,d)
        "gardengate","rosearch","greenhouse":conservatory(a,b,c,d)
        "town","market":village(a,b,c,d)


func woodland(a,b,c,d):
    for x in [-7.14,-4.18,3.54,6.99]:tree(world,x,-5.665,rand(.88,1.22))
    if zone=="mushrooms":
        for j in 3:box(a,Vector3(-2.8,j*.129,-1.84-j*.344),Vector3(1.988-j*.19,.321,.509),"bd9c86")
        for i in 10:
            var x=-2.835 if not i else -7.334+i*1.52
            var z=-4.122 if not i else -2.695+rand(-.604,.457)
            if i and absf(x+2.835)<1.86:continue
            var m=node(world if not i else b,"Toadstool",Vector3(x,0,z))
            m.scale=Vector3.ONE*(2.416 if not i else rand(.46,1.17))
            cyl(m,Vector3(0,.485,0),.627,.97,"ffe1af",Vector3.ZERO,"pot")
            ball(m,Vector3(0,.956,0),Vector3(.96,.211,.96),CREAM)
            ball(m,Vector3(0,1.135,0),Vector3(1.025,.58,1.025),"dd3847")
            for j in 9:
                var r=j*.698
                ball(m,Vector3(.865*sin(r),1.417,.865*cos(r)),Vector3(.111,.059,.131),CREAM,Vector3(.847,r,0))
            ball(m,Vector3(.154,1.691,.081),Vector3(.177,.059,.181),CREAM)
        box(c,Vector3(-2.837,.993,-2.698),Vector3(1.213,1.456,.254),"26665c")
        cyl(c,Vector3(-2.837,1.725,-2.698),.606,.254,"26665c",Vector3(PI/2,0,0))
        ring(c,Vector3(-2.83,1.648,-2.55),.286,GOLD,Vector3(PI/2,0,0))
        ball(c,Vector3(-2.387,1,-2.504),.094,GOLD)
        for x in [-4.265,-1.376,4.217]:lantern(d,Vector3(x,0,-1.676))
        return
    var leaves=zone=="leafpiles"
    if leaves:
        for i in 84:
            var p=Vector3(rand(-7.3,7.3),.061,rand(-3.2,3.1))
            ball(a,p,Vector3(.127,.027,.063),pick(["d74f27","ea7924",GOLD]),Vector3(0,i,0))
        var cart=node(b,"Orchard_cart",Vector3(-3.32,0,-2.613),-.231)
        box(cart,Vector3(0,.607,0),Vector3(2.694,.224,1.315),WOOD)
        for s in [-1,1]:
            ring(cart,Vector3(.142,.586,.746*s),.604,DARK,Vector3(PI/2,0,0))
            cyl(cart,Vector3(.142,.586,.746*s),.114,.242,GOLD,Vector3(PI/2,0,0))
            for j in 5:box(cart,Vector3(.142,.586,.746*s),Vector3(1.024,.055,.064),"c5753f",Vector3(0,0,j*.628))
            box(cart,Vector3(1.869,.624,.437*s),Vector3(1.86,.123,.114),WOOD,Vector3(0,0,-.389))
            for k in 3:
                box(cart,Vector3(0,.814+.216*k,.622*s),Vector3(2.678,.197,.09),"ca7643")
                box(cart,Vector3(1.322*s,.814+.216*k,0),Vector3(.087,.193,1.313),"b56432")
        for j in 18:ball(cart,Vector3(rand(-1.11,1.11),rand(1.299,1.536),rand(-.41,.41)),.295,pick(["cd5225","ed8627","fda637"]))
    else:
        for j in 3:
            var x=-5.839+j*1.979
            for s in [-1,1]:
                for k in 5:
                    box(a,Vector3(x,.154+k*.252,-3.546+.829*s),Vector3(1.772,.229,.109),"ac6039")
                    box(a,Vector3(x+.889*s,.154+k*.252,-3.546),Vector3(.134,.229,1.814),"bc7743")
                box(a,Vector3(x+.798*s,.704,-2.603),Vector3(.166,1.409,.141),WOOD)
            for i in 7:ball(c,Vector3(x+rand(-.53,.53),1.153,rand(-4.18,-2.891)),.334,pick(["5b8634","654133","80ab34"]))
    var t=bench(c if leaves else b,Vector3(2.061,0,-2.723),-.186,1.427)
    for i in 3:pot(c,Vector3(2.085+(i-1)*.924,1.357,-2.67+(i-1)*.191),.904,COLS[i])
    bed(d,5.431,-2.526,"d482cd")
    bed(d,-5.126,-1.468,"ffbc28",6)

func cloth_sail(n,points,color):
    var tool=SurfaceTool.new()
    tool.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in [0,1,2,2,1,0]:
        tool.set_color(Color(color))
        tool.add_vertex(points[i])
    tool.generate_normals()
    var sail=MeshInstance3D.new()
    sail.mesh=tool.commit()
    sail.material_override=clay
    n.add_child(sail)

func waterside(a,b,c,d):
    var stone=zone=="lilypond"
    var harbor=zone=="boatdock"
    var fix=marker(0) if stone or harbor else "aqua30"
    var deck=select(world,fix)
    var wood="b4ab96" if stone else "b86c39"
    var length=8.934 if stone else 5.595
    for i in 19:
        var z=.271-length*(i+.5)/19
        box(deck,Vector3(-2,.036,z),Vector3(1.966,.21,length/19-.011),Color(wood).lightened(rand(0,.172)))
        if i%3==0:
            for s in [-1,1]:
                cyl(world,Vector3(-2.+s*.942,-.132,z),.148,.676,DARK if not stone else "857467")
                cyl(deck,Vector3(-2.+s*.942,.359,z),.142,.347,wood)
                cyl(deck,Vector3(-2.+s*.942,.522,z),.166,.074,CREAM)
                if i%9==0:lantern(d if stone or harbor else b,Vector3(-2.+s*.942,.564,z),false)
    for s in [-1,1]:
        box(deck,Vector3(-2.+s*.938,.449,.271-length*.5),Vector3(.099,.121,length),wood)
    if stone:
        for s in [-1,1]:tree(b,7.23*s,-3.415,.982,false,true)
        for j in 5:
            var koi=node(c,"Koi",Vector3(2.444,-.226,-4.134))
            var x=.764+j*.441
            ball(koi,Vector3(x,0,0),Vector3(.15,.128,.369),"ff9d26")
            ball(koi,Vector3(x,.025,-.075),Vector3(.152,.119,.099),CREAM)
            ball(koi,Vector3(x,0,.382),Vector3(.179,.07,.092),"eb5c34")
            flags.append([koi,.89-.106*j,j*1.19])
        for i in 10:blossom(c,Vector3(rand(.15,4.44),-.096,rand(-7.32,-1.586)),.311,"ff94b6")
    else:
        tree(a,-7.29,-4.045,1.2)
        if harbor:
            for j in 8:cyl(b,Vector3(2.673+j%4*1.247,-.399,-6.46-j/4*1.765),.126,1.144,DARK)
            house(b,4.488,-7.304,-.173,.792,"3d94b1","c04531","coop")
        else:
            for x in [1.341,3.47,5.267]:
                cyl(d,Vector3(x,-.17,-1.45),.468,.081,"528b49")
                ball(d,Vector3(x,.054,-1.45),Vector3(.292,.248,.322),"78b33a")
                for s in [-1,1]:
                    ball(d,Vector3(x+s*.154,.21,-1.318),.114,"89c64a")
                    ball(d,Vector3(x+s*.154,.252,-1.243),.063,DARK)
        var boat=node(c,"Sailing_dinghy" if harbor else "Canoe",Vector3(1.791,-.1,-3.553),-.344)
        sway.append([boat,.31,.043])
        for j in 15:
            var x=(j-7)*.247
            var w=.713-.021*(j-7)**2*.52
            box(boat,Vector3(x,.0,0),Vector3(.259,.198,w*2),"a45532")
            for s in [-1,1]:
                var h=.446+x*x*.053
                box(boat,Vector3(x,h*.5-.056,w*s),Vector3(.27,h,.09),"225a77" if harbor else "cc4a31",Vector3(.135*s,0,0))
                box(boat,Vector3(x,h-.043,(w+.032)*s),Vector3(.281,.075,.123),CREAM)
        for s in [-1,1]:box(boat,Vector3(s*.904,.293,0),Vector3(.28,.124,1.168),"d89151")
        if harbor:
            cyl(boat,Vector3(-.318,1.825,0),.053,3.622,DARK)
            box(boat,Vector3(.487,.762,0),Vector3(1.947,.084,.085),WOOD)
            cloth_sail(boat,[Vector3(-.278,.813,0),Vector3(1.423,.813,0),Vector3(-.278,3.341,0)],CREAM)
            cloth_sail(boat,[Vector3(-.395,.744,0),Vector3(-1.673,.744,0),Vector3(-.395,3.064,0)],"ed553b")
            cloth_sail(boat,[Vector3(-.318,3.685,0),Vector3(-.318,3.365,0),Vector3(.373,3.545,0)],"ed3e36")
        else:bar(boat,Vector3(-1.44,.484,.359),Vector3(1.574,.55,-.504),.055,WOOD)
    animal(world,Vector3(-4.416,-.538,-3.423),"duck",.785)
    animal(world,Vector3(4.385,-.538,-2.484),"duck",.597)
    register(deck,fix,Vector3(-2,0,-2.82))


func arbor(n,blooms,p,rose=true):
    var frame=node(n,"Trellis",p)
    var buds=node(blooms,"Rose_vine",p)
    var shade="fff3d4" if rose else "a76637"
    for s in [-1,1]:
        box(frame,Vector3(s*1.464,1.088,0),Vector3(.263,2.218,.27),shade)
        box(frame,Vector3(s*1.464,.23,0),Vector3(.509,.472,.54),"b99174")
        for i in 6:
            var at=Vector3(s*1.46+cos(i*2.7)*.099,.58+i*.328,.194)
            ball(buds,at,.23,"538837")
            blossom(buds,at+Vector3(0,0,.183),.216,"f44267" if rose else GOLD,true)
    for i in 18:
        var r=i*PI/18
        var p0=Vector3(cos(r)*1.463,2.12+sin(r)*1.411,0)
        var p1=Vector3(cos(r+.178)*1.463,2.12+sin(r+.178)*1.411,0)
        beam(frame,p0,p1,.27,.273,shade)
        ball(buds,p0+Vector3(0,0,.112),.338,pick(["497d28","74ad30","548831"]))
        blossom(buds,p0+Vector3(0,.039,.423),.245,pick(["ed334f","ff86a1",CREAM]) if rose else GOLD,true)

func conservatory(a,b,c,d):
    if zone=="greenhouse":
        var at=Vector3(-1.527,.0,-4.463)
        var frame=node(world,"Winter_garden",at)
        var panels=node(b,"Glass",at)
        var coat="268775"
        var glass=StandardMaterial3D.new()
        glass.albedo_color=Color(.424,.87,.94,.361)
        glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
        glass.cull_mode=BaseMaterial3D.CULL_DISABLED
        var panel_mesh=BoxMesh.new()
        for s in [-1,1]:
            box(frame,Vector3(3.616*s,1.516,0),Vector3(.156,3.129,4.41),coat)
            for i in 7:
                var x=.78+i*.47
                box(frame,Vector3(x*s,.381,2.169),Vector3(.488,.791,.271),"3fa98a")
            for j in 5:
                var z=-2.15+j*1.085
                beam(frame,Vector3(3.616*s,2.97,z),Vector3(0,4.735,z),.14,.146,"a3d486")
            for side in [-1,1]:
                var panel=MeshInstance3D.new()
                panel.mesh=panel_mesh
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
                    box(frame,Vector3(x*s,1.49,side*2.175),Vector3(.112,3.02,.134),coat)
                for h in [1.894,2.988]:
                    box(frame,Vector3(2.16*s,h,side*2.197),Vector3(3.01,.094,.14),coat)
            box(a,at+Vector3(.757*s,1.551,2.318),Vector3(.195,3.107,.194),"fbe386")
            tree(c,at.x+2.344*s,at.z+.187,.683,true)
            for j in 3:pot(c,at+Vector3((1.33+j*.945)*s,0,2.781),1.01,COLS[j])
        box(frame,Vector3(0,4.73,0),Vector3(.157,.17,4.5),coat)
        box(a,at+Vector3(0,3.08,2.343),Vector3(1.92,.201,.232),"fbe386")
        var latch=select(world,"flower23",at+Vector3(0,0,2.241),false)
        for i in [-1,0,1]:box(latch,Vector3(.0,1.369+i*.536,0),Vector3(1.722,.312,.114),WOOD,Vector3(0,0,.164*i))
        bed(d,4.776,-2.14,"fe6db9",6)
        tree(world,6.158,-5.431,1.033,false,true)
        return
    var roses=zone=="rosearch"
    arbor(a,c if roses else d,Vector3(-2.884,0,-2.444),roses)
    for i in 2:
        fence(a,-6.27,-2.51-i*.259,3.861,.16) if i==0 else fence(a,.331,-2.581,3.7,-.14)
        tree(world,-6.32+i*12.934,-5.089,.988,false,true)
    if roses:
        var pool=node(b,"Fountain",Vector3(3.262,0,-3.645))
        cyl(pool,Vector3(0,.243,0),1.715,.46,"c59772")
        ring(pool,Vector3(0,.55,0),1.826,CREAM)
        cyl(pool,Vector3(0,.575,0),1.48,.06,"58c6d5")
        cyl(pool,Vector3(0,.994,0),.305,1.04,"f1c992",Vector3.ZERO,"pot")
        cyl(pool,Vector3(0,1.478,0),.817,.377,CREAM,Vector3(PI,0,0),"pot")
        cyl(pool,Vector3(0,1.688,0),.758,.082,"70cfe7")
        ball(pool,Vector3(0,1.798,0),.231,GOLD)
        for j in 8:
            var axis=Vector3(cos(j*PI/4),0,sin(j*PI/4))
            for k in 6:
                var drop=node(pool,"Droplet")
                piece(drop,"dot",Vector3.ZERO,Vector3(.041,.102,.041),"b3f6ff")
                splashes.append([drop,axis,k/6.+j*.216])
        for x in [-5.847,.455,6.137]:
            lantern(d,Vector3(x,0,-1.298))
            pot(d,Vector3(x+.51,0,-1.323),1.,PINK)
    else:
        for i in 3:hive(c,2.977+1.231*i,-3.977)
        for j in 5:box(b,Vector3(-2.877,.026,-2.621-j*.733),Vector3(1.52,.083,.696),"cda781")
        bed(d,4.426,-1.914,"ef4753",6)
        bed(d,-5.694,-1.614,"fbb325",5)

func village(a,b,c,d):
    preload("res://farm_repairs.gd").new().install(self)
    if zone=="market":
        stall(a,Vector3(-4.955,0,-2.737),"cb3a37",.283)
        stall(b,Vector3(-1.343,0,-3.523),"f3a528",.047,"bread")
        stall(c,Vector3(2.124,0,-3.464),"278562",-.155,"flowers")
        well(d,Vector3(5.889,0,-3.144))
        for i in 3:basket(b,Vector3(-2.113+i*.767,0,-2.274),true)
        var fair=part(world,4)
        for i in 3:pot(fair,Vector3(1.312+i*.849,0,-2.227),1.,COLS[i])
        bed(fair,4.685,3.749,"ff688d",7)
    else:
        house(b,-5.638,-4.372,.227,.793,"f49541","37867b","shop")
        house(select(world,"town3"),5.319,-4.476,-.238,.828,"f88471","3d699c","shop")
        stall(select(world,"town4"),Vector3(-6.43,0,-1.572),"3178b1",.237,"fish")
        marks["town3"]=Vector3(5.3,0,-2.6)
        marks["town4"]=Vector3(-6.36,0,-1.54)
        marks["town5"]=Vector3(5.78,0,-1.76)
        house(c,-.126,-5.113,0.,.925,"ffe2a8","426585","shop")
        var tower=node(c,"Clock_tower",Vector3(-.14,0,-3.039))
        box(tower,Vector3(0,2.396,0),Vector3(1.794,4.834,1.34),"e8b36c")
        box(tower,Vector3(0,1.011,.722),Vector3(1.281,2.074,.133),"39646b")
        for h in [2.148,3.841,4.826]:box(tower,Vector3(0,h,0),Vector3(2.03,.187,1.501),CREAM)
        cyl(tower,Vector3(0,2.996,.744),.759,.188,GOLD,Vector3(PI/2,0,0))
        cyl(tower,Vector3(0,2.996,.849),.636,.09,CREAM,Vector3(PI/2,0,0))
        for i in 12:ball(tower,Vector3(.541*cos(i*PI/6),2.996+.541*sin(i*PI/6),.908),.036,DARK)
        for i in [-1,1]:bar(tower,Vector3(0,3,.933),Vector3(.343*i,3.226,.933),.039,DARK)
        cyl(tower,Vector3(0,5.369,0),1.338,1.018,"35647b",Vector3.ZERO,"cone")
        box(tower,Vector3(0,4.321,.702),Vector3(1.113,.779,.102),DARK)
        var bell=node(d,"Belfry",Vector3(-.14,4.665,-2.183))
        sway.append([bell,0,.362])
        cyl(bell,Vector3(0,-.279,0),.318,.481,GOLD,Vector3.ZERO,"pot")
        ring(bell,Vector3(0,-.537,0),.364,GOLD)
        ball(bell,Vector3(0,-.587,0),.102,"ed8426")
        for i in [-1,1]:lantern(a,Vector3(i*2.851,0,-1.677))
    var ribbons=d if zone=="town" else part(world,4)
    for side in [-1,1]:
        var start=Vector3(7.43*side,3.42,-.754)
        cyl(ribbons,start*.0+Vector3(start.x,1.71,start.z),.049,3.42,WOOD)
        var last=start
        for i in 12:
            var pt=start+Vector3(-.542*(i+1)*side,-sin((i+1)*PI/12)*.542,-.084*(i+1))
            bar(ribbons,last,pt,.013,DARK)
            cloth_sail(ribbons,[last,pt,(last+pt)/2.-Vector3.UP*.484],COLS[i%5])
            last=pt

