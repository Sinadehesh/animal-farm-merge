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
var swifts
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
var moves=[]
var pivots=[]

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
    if river:water.set_shader_parameter("passage",1. if g.done("barn1") else 0.)
    if zone=="town":
        env.fog_enabled=not g.done("town1")
        env.fog_density=.021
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
    for pivot in pivots:pose(pivot,"rotation",animate)
    for move in moves:pose(move,"position",animate)
    if water:
        var clear_job={"muddyshore":"aqua41","boatdock":"aqua24","lilypond":"aqua17"}.get(zone,marker(1))
        water.set_shader_parameter("silt",.0 if g.done(clear_job) else (.61 if lake else .15))

# Moving attachments share their parent's transform. An instant view change
# must cancel a pending launch or gate swing before applying the saved pose.
func pose(entry,property,animate):
    var target=entry[0]
    var end=entry[3] if g.done(entry[1]) else entry[2]
    var tag="travel_"+property
    if target.has_meta(tag):
        var previous=target.get_meta(tag)
        if previous.is_valid():previous.kill()
        target.remove_meta(tag)
    if not animate or g.m.s.calm or target.get(property).is_equal_approx(end):
        target.set(property,end)
        return
    var tween=target.create_tween()
    target.set_meta(tag,tween)
    tween.tween_property(target,property,end,.76).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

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
    piece(n,"flint",Vector3(x,y,z),Vector3(r*1.14,r*.862,r*.93),pick(["d3b798","c1aaa3","d4c3a9","a79b9a"]),Vector3(rand(-.17,.23),rand(-1.,1.),rand(-.18,.24)))

# Keep the landing square to the bridge. Downstream the meadow curls into
# a small pool and then the banks taper together.
func shore_x(side,z):
    var reach=smoothstep(1.13,3.8,absf(z-1.25))
    var bend=reach*(.52*sin(z*.812-.39)+.21*cos(z*1.04))
    var neck=reach*(.935+.193*cos(z*1.814))
    var pool=.454*smoothstep(1.1,2.4,z-1.25)*(1.-smoothstep(2.4,4.76,z-1.25))
    return 4.2+bend+side*(1.7-neck+pool+reach*.117*sin(z*3.176+side*.8))

func soft_bank(side):
    var land=SurfaceTool.new()
    var cut=SurfaceTool.new()
    land.begin(Mesh.PRIMITIVE_TRIANGLES)
    cut.begin(Mesh.PRIMITIVE_TRIANGLES)
    var previous=Vector3(shore_x(side,-46.),0,-46.)
    for i in range(1,369):
        var z=-46.+i*.25
        var here=Vector3(shore_x(side,z),0,z)
        var a=previous if side==-1 else here
        var b=here if side==-1 else previous
        var c=Vector3(48.*side,0.,b.z)
        var d=Vector3(48.*side,0.,a.z)
        for corner in [a,c,d,c,a,b]:
            land.set_normal(Vector3.UP)
            land.add_vertex(corner)
        var foot_a=a+Vector3(-side*.087,-.32,0)
        var foot_b=b+Vector3(-side*.087,-.32,0)
        for corner in [a,b,foot_b,foot_b,foot_a,a]:
            cut.set_normal(Vector3(-side,.19,0).normalized())
            cut.add_vertex(corner)
        previous=here
    var soil=StandardMaterial3D.new()
    soil.albedo_color=Color("64502f")
    soil.cull_mode=BaseMaterial3D.CULL_DISABLED
    for part in [land,cut]:
        var piece3=MeshInstance3D.new()
        piece3.mesh=part.commit()
        piece3.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        piece3.name="Grassy_bank" if part==land else "Riverbed"
        piece3.material_override=skin if part==land else soil
        yard.add_child(piece3)
        
func watercourse():
    water=ShaderMaterial.new()
    water.shader=preload("res://stream.gdshader") if river else preload("res://brook.gdshader")
    plane(yard,40,98 if river else 40,Vector3(0,-.209,0),water)
    if river:
        for side in [-1,1]:
            soft_bank(side)
            for i in 45:
                var z=-10+i*.47
                var x=shore_x(side,z)+side*rand(-.071,.11)
                if absf(z-1.25)<1.17:continue
                x+=side*(.061*sin(2.14*z)+.045*sin(z*1.81))
                var radius=rand(.196,.487)
                if z>-.5 and z<4.:radius*=1.24
                rock(yard,x,z,-.079,radius)
                shadow(yard,x+side*.082,z,radius*1.45,radius*1.29)
                if i%2==1:
                    rock(yard,x-side*.326,z+.166,-.146,rand(.114,.27))
                    piece(yard,"spear",Vector3(x+side*.225,.015,z),Vector3(.357,.447,.36),pick(["84b540","529837","3d9660"]))
                if i%3==1:
                    piece(yard,"bough_far",Vector3(x+side*.387,.184,z),Vector3(.464,.339,.395),pick(["90c14c","519944","52984e"]))
                if i%4==0:flowers(yard,x+side*.406,z,.608,"fff6b8")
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
    var rot=Vector3(1.09 if front else .47,.46*sin(p.x*7.),.061)
    piece(n,"asters",p,Vector3.ONE*d*1.21,c,rot)
    ball(n,p+Basis.from_euler(rot).y*d*.28,d*.368,"ffad29")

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

const GROVE={
    "apple":preload("res://atelier/crabapple.glb"),
    "wood":preload("res://atelier/grove.glb"),
    "hedge":preload("res://atelier/thicket.glb"),
    "grass":preload("res://atelier/tufts.glb")
}
var seasons={}
var plants=[]
func botanic(parent,kind,point,size,angle,hue=Vector3.ONE):
    var thing=GROVE[kind].instantiate()
    parent.add_child(thing)
    thing.position=point
    thing.scale=size
    thing.rotation.y=angle
    if not seasons.has(hue):
        var mat=ShaderMaterial.new()
        mat.shader=preload("res://linden.gdshader")
        mat.set_shader_parameter("variety",hue)
        seasons[hue]=mat
    for mesh in thing.find_children("*","MeshInstance3D",true,false):
        mesh.material_override=seasons[hue]
        mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return thing

func set_plant_detail(lite):
    # Substitute the cheaper tree meshes at once, also when the user
    # toggles Light without travelling to a new location.
    var key="wood" if lite else "apple"
    for plant in plants:
        if plant[1].scene_file_path==GROVE[key].resource_path:continue
        plant[1].queue_free()
        plant[1]=botanic(plant[0],key,Vector3.ZERO,Vector3.ONE,0.,plant[2])

func long_grass(x,z,w,h,ang=0.):
    botanic(yard,"grass",Vector3(x,.007,z),Vector3(w,h,w),ang,Vector3(1.08,1.04,.93))

func orchard_tree(n,x,z,s,fruit,red):
    var root=node(n,"OrchardTree",Vector3(x,0,z),rand(0,TAU))
    var near=fruit or (x>-4. and z< -6. and z> -10. and x<3.) or (absf(z)<5. and absf(x)<11.)
    var h=rand(.84,1.128)
    root.scale=Vector3(1.,h,1.)*s
    shadow(root,0.,0.,2.527,2.284)
    shadow(root,.36,-.09,2.5,1.828)
    var shade=Vector3(1.563,.552,.925) if red else pick([Vector3(.82,.93,.91),Vector3(.94,1.,.74),Vector3(1.03,1.01,.92),Vector3(.67,.84,1.06)])
    if zone=="leafpiles":shade=pick([Vector3(1.69,.55,.44),Vector3(1.62,.92,.46),Vector3(1.47,.4,.58)])
    elif red and zone in ["rosearch","gardengate","greenhouse"]:shade=Vector3(1.842,.938,2.079)
    elif lake and not red:shade*=Vector3(.794,.94,1.26)
    elif zone=="mushrooms":shade=pick([Vector3(.56,.78,1.27),Vector3(.77,.89,1.244),Vector3(1.1,.791,1.794)])
    var canopy=botanic(root,"apple" if near and not g.m.s.get("lite",false) else "wood",Vector3.ZERO,Vector3.ONE,0.,shade)
    if near:plants.append([root,canopy,shade])
    if fruit:
        # Fruit, twigs and leaf sprays share the same branch anchors, including
        # while switching between the two GLB canopy levels at runtime.
        var fruiting=node(root,"Fruit_spurs")
        for i in 8:
            var a=i*TAU/8.+.179*sin(i*7.61)
            var axis=Vector3(cos(a),0,sin(a))
            var side=Vector3(-axis.z,0,axis.x)
            var origin=Vector3(.046,1.726+.144*cos(i*2.39),-.063)
            var joint=Vector3.UP*(2.312+.246*cos(i*4.68))+axis*1.126
            var end=joint+Vector3.UP*(.321+.275*sin(i*1.89))+axis*(.721+.309*sin(i*2.812))
            bar(fruiting,origin,joint,.049,"684529")
            bar(fruiting,joint,end,.034,"70502f")
            for j in (2 if i==7 else 3):
                var twig=end+side*(j-1)*.248+axis*(.124+.046*j)+Vector3.UP*(.107*sin(i+j))
                var p=twig-Vector3.UP*(.141+.061*cos(i*2.+j*3.))
                bar(fruiting,end,twig,.019,"694030")
                bar(fruiting,twig,p,.014,"543521")
                piece(fruiting,"spear",twig,Vector3(.132,.178,.197),"769834",Vector3(.823,i+j,.57))
                ball(fruiting,p,.098,pick(["bb3925","e83817","ad3219"]))

func deep_border():
    for item in [[-9.56,-9.86,1.01,0],[-5.1,-11.,1.4,0],[-2.2,-11.7,1.,0],[.4,-9.48,1.,1],[.94,-7.394,.767,1],[6.68,-8.99,1.34,0],[9.36,-7.517,1.16,1],[11.017,-4.354,1.078,0],[12.68,-1.2,1.14,0],[12.8,1.97,.933,0],[11.496,5.22,.816,1],[11.,7.74,.94,0],[-11.88,-7.72,.967,0],[-11.36,-2.974,.82,1],[-12.6,.38,1.304,0],[-11.568,3.814,.937,0],[-9.945,6.17,1.1,0],[-7.16,8.48,1.07,0],[-4.769,10.43,.801,1],[-.681,9.767,.885,0],[1.68,9.871,.863,0],[7.912,8.641,.705,0]]:
        var x=float(item[0])
        var z=float(item[1])
        var factor=1.
        if z>5.:
            z+=1.46
            factor=.681
        elif z> -.4 and x<0.:
            factor=.788
        orchard_tree(yard,x,z,item[2]*factor,false,item[3]>0)
    # A distant row hides the horizon without blocking the bank.
    for i in range(7):
        orchard_tree(yard,-15.88+1.62*i,-14.53,1.44,false,false)
        orchard_tree(yard,5.88+1.62*i,-14.06,1.36,false,false)
    for i in 13:
        var z=-8.51+1.231*i
        hedge(yard,rand(8.49,9.714),z,rand(.816,1.47))
        if z>-.5:hedge(yard,-9.077,z,rand(.638,1.336))
    for j in 17:
        var x=j*1.18-9.35
        if absf(x-4.2)<1.972:continue
        var z=6.726+.42*cos(j*.74)
        hedge(yard,x,z,rand(.735,1.373))
        if j%2==1:rock(yard,x+.48,z-.34,.034,.43)
        if j%4==0:flowers(yard,x,z-.45,.85,"fff4d1")
    for j in 6:
        hedge(yard,-.34+cos(j*1.18)*1.489,-7.68+sin(j*1.18)*.812,.87)
    for item in [[-7.229,-1.124],[-7.12,2.49],[-4.299,2.99],[-2.78,3.01],[-1.126,-1.473],[1.76,3.449],[7.738,2.516],[6.592,-2.616],[1.62,-4.621],[.78,4.603],[-6.97,4.883],[-5.04,4.884]]:
        long_grass(item[0],item[1],.79,.784,rand(-.5,.5))
    for side in [-1,1]:
        for j in 29:
            var z=-8.2+j*.572
            if absf(z-1.25)<1.297:continue
            long_grass(shore_x(side,z)+side*rand(.046,.261),z,rand(.638,1.035),rand(.64,1.648),1.571+rand(-.44,.44))
    lantern(yard,Vector3(1.92,0,2.772))
    # Field rails, off the play route, continue through the back of the orchard.
    fence(yard,7.757,-6.022,5.104,-.158)
    fence(yard,9.886,-3.18,5.19,1.719)
    for i in 4:
        long_grass(5.52+i*.335,-5.66,.645,.71,.24)
    for x in [-8.534,-7.786]:
        long_grass(x,-.815,1.105,.654,-.28)
    for i in 3:butterfly(world,Vector3(-4.36+i*3.1,.864,rand(-1.,3.3)),pick(["ff871a","68deed","ffb344"]))
    
func hedge(n,x,z,s=1.,hue="619e30"):
    botanic(n,"hedge",Vector3(x,0,z),Vector3(1.,rand(.947,1.267),.92)*s,rand(-.53,.53),pick([Vector3(.914,1.,.833),Vector3(1.067,1.07,1.003),Vector3(.85,.96,.83)]))
    shadow(n,x,z,1.307*s,.865*s)

func tree(n,x,z,s=1.,fruit=false,pink=false):
    orchard_tree(n,x,z,s,fruit,pink)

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
        box(bridge,Vector3(x,h-.043,0),Vector3(.236,.15,2.19),pick(["a38771","ab9074","b2987d"]),Vector3(0,0,-.172*x))
        if abs(i)>5:
            box(broken,Vector3(x,h-.072,0),Vector3(.226,.14,2.146),"976240",Vector3(rand(-.21,.21),.06,-.22*x))
        for side in [-1,1]:
            ball(bridge,Vector3(x,h+.033,side*.837),.027,"694031")
            if i%4==0:
                var pt=Vector3(x,h,side*1.)
                box(bridge,pt+Vector3.UP*.455,Vector3(.124,.927,.132),"efeee5")
                cyl(bridge,pt+Vector3.UP*.915,.116,.084,WOOD)
                ball(bridge,pt+Vector3.UP*1.019,.098,GOLD)
                if i<8:
                    for high in [.34,.822]:
                        beam(bridge,pt+Vector3.UP*high,Vector3(x+.948,arch_height(x+5.148)+high,pt.z),.105,.096,"f8f6e8")
                if abs(i)==8:
                    box(broken,pt+Vector3.UP*.35,Vector3(.182,.8,.165),"9c663e",Vector3(0,0,.091*i/8))
    for i in 2:
        box(broken,Vector3(-1.5,.4+i*.16,0),Vector3(.176,.13,1.96),"e2813f",Vector3(.26-i*.49,0,0))

func pathwork():
    var roads=PackedVector4Array()
    for line in g.walks:
        for i in range(1,line.size()):
            var a=g.floor_point(line[i-1])
            var b=g.floor_point(line[i])
            roads.append(Vector4(a.x,a.z,b.x,b.z))
    skin.set_shader_parameter("links",mini(16,roads.size()))
    roads.resize(16)
    skin.set_shader_parameter("roads",roads)
    if river:skin.set_shader_parameter("crossing",true)

func roof(n,y,w,d,h,c):
    var pitch=atan2(h,w*.5)
    var length=sqrt(h*h+w*w*.25)
    for side in [-1,1]:
        var eave=node(n,"Slope",Vector3(side*w*.25,y+h*.5,0))
        eave.rotation.z=-side*pitch
        box(eave,Vector3.ZERO,Vector3(length+.25,.197,d+.39),DARK)
        var rows=clampi(ceili(length*2.7),3,9)
        for i in rows:
            var num=ceili((d+.39)*3.11)+i%2
            for j in num:
                var t=Vector3(side*(float(i)-(rows-1)*.5)*length/rows,.146,(j-(num-1)*.5)*(d+.39)/num)
                var hue=Color(c).darkened(rand(.036,.265)).lerp(Color("445267"),.194)
                piece(eave,"slate",t,Vector3(length*1.287/rows,.116,(d+.39)/num+.008),hue,Vector3(0,0 if side>0 else PI,0))
        box(eave,Vector3(side*length*.5,.014,0),Vector3(.142,.134,d+.43),"774f3c")
        for edge in [-1,1]:box(eave,Vector3(0,.06,edge*(d+.397)*.5),Vector3(length+.32,.227,.122),CREAM)
    box(n,Vector3(0,y+h+.143,0),Vector3(.24,.23,d+.51),c)

func pane(n,p,w,h):
    box(n,p,Vector3(w+.172,h+.185,.137),CREAM)
    box(n,p+Vector3(0,0,.074),Vector3(w+.011,h+.04,.063),"5a3a2a")
    piece(n,"glass",p+Vector3(0,0,.109),Vector3(w-.056,h-.026,.055),"417182")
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
    root.scale=Vector3.ONE*(.81 if spec=="sheep" else .795)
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
    footbridge()
    var b=preload("res://rosestead.gd").new().install(self)
    building=b
    var old=part(b,2,Vector3.ZERO,false)
    for side in [-1,1]:
        box(old,Vector3(side*.597,1.12,2.391),Vector3(1.287,.237,.107),"97623c",Vector3(0,0,.4*side))
        pot(part(b,3),Vector3(side*1.508,.0,2.385),1.18,"ffcf25")
        var ledge=part(b,2)
        box(ledge,Vector3(side*1.841,.834,2.13),Vector3(1.,.232,.38),"794335")
        box(ledge,Vector3(side*1.841,.945,2.13),Vector3(1.071,.062,.43),"eb9453")
    lantern(select(b,"barn9"),Vector3(1.324,1.72,2.379),false)
    var vane=part(b,2,Vector3(0,7.011,-.52))
    cyl(vane,Vector3(0,.333,0),.033,.714,DARK)
    bar(vane,Vector3(-.477,.535,0),Vector3(.466,.535,0),.031,DARK)
    cyl(vane,Vector3(.41,.537,0),.109,.25,GOLD,Vector3(0,0,-PI/2),"cone")
    ball(vane,Vector3(-.048,.714,0),.122,GOLD)
    shadow(b,-3.141,-1.34,1.173,4.681)
    for post in [-3.96,-2.31,-.66,.99]:shadow(b,-3.701,post,.49,.541)
    for side in [-1,1]:
        # A low kitchen garden with a timber lip, handles, and planted rows.
        var basket=select(world,"barn24",Vector3(5.837,0,-2.62+side*.597))
        basket.rotation.y=.176
        shadow(basket,0,0,1.18,.724)
        box(basket,Vector3(0,.201,0),Vector3(1.33,.301,.71),"59402d")
        for edge in [-1,1]:
            for j in 2:
                box(basket,Vector3(.687*edge,.117+j*.17,0),Vector3(.066,.162,.838),"926545" if j else "79533a")
                box(basket,Vector3(0,.117+j*.17,.371*edge),Vector3(1.371,.162,.066),"b57948" if j else "9d6138")
            box(basket,Vector3(0,.373,.385*edge),Vector3(1.473,.063,.104),"d49b66")
            box(basket,Vector3(.736*edge,.228,0),Vector3(.054,.078,.292),"67412a")
        for i in 3:
            flowers(basket,(i-1)*.417,0,.752 if i==1 else .672, "f89319" if side==1 else "ffa921",.347)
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
        var top=Vector3(u,2.776+.046*u*u,2.361)
        cloth_sail(ribbon,[top-Vector3(.228,0,0),top+Vector3(.228,0,0),top-Vector3.UP*.357],COLS[j%5])
    var wreath=select(b,"barn15",Vector3(0,1.543,2.385))
    ring(wreath,Vector3.ZERO,.419,"52862b",Vector3(PI/2,0,0))
    for j in 12:
        var at=Vector3(.366*sin(j*PI/6),.366*cos(j*PI/6),.053)
        piece(wreath,"spear",at,Vector3(.131,.192,.162),"70ab37",Vector3(.74,0,-j*PI/6))
        if j%3==1:piece(wreath,"bud",at+Vector3.BACK*.125,Vector3.ONE*.117,"fd4163",Vector3(1.36,0,j))
        if j%2==0:blossom(wreath,at+Vector3(0,0,.108),.087,"ffcc35",true)
    var mat=select(b,"barn29",Vector3(0,.092,2.674))
    box(mat,Vector3.ZERO,Vector3(1.959,.044,.627),"bd422e")
    box(mat,Vector3.UP*.026,Vector3(1.78,.018,.511),"e8aa45")
    var mail=select(world,"barn10",Vector3(-2.28,0,3.24))
    shadow(mail,0,0,.389,.476)
    box(mail,Vector3(0,.64,0),Vector3(.119,1.261,.119),WOOD)
    box(mail,Vector3(0,1.239,0),Vector3(.411,.414,.549),BRICK)
    box(mail,Vector3(0,1.25,.274),Vector3(.363,.35,.038),"ae302b")
    for i in 7:
        var a=(i-3)*.417
        box(mail,Vector3(.194*sin(a),1.414+.152*cos(a),0),Vector3(.099,.064,.589),BRICK,Vector3(0,0,-a))
    box(mail,Vector3(0,1.295,.302),Vector3(.267,.069,.032),DARK)
    box(mail,Vector3(0,1.334,.315),Vector3(.287,.024,.044),GOLD)
    box(mail,Vector3(0,1.176,.298),Vector3(.173,.084,.026),CREAM)
    box(mail,Vector3(.25,1.52,0),Vector3(.046,.48,.042),DARK)
    box(mail,Vector3(.25,1.737,-.087),Vector3(.053,.133,.206),GOLD)
    for i in 2:animal(world,Vector3(-5.+i*.814,.044,2.515),"hen",.233)
    preload("res://yard_repairs.gd").new().install(self)
    tree(yard,7.51,-3.763,.807,true)
    tree(yard,-10.03,-5.76,.622,true)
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
    if river:
        deep_border()
        return
    if indoor:return
    # Layered groves frame the camera. The open southern apron leaves the
    # street, work markers, and entrances readable while orbiting.
    var petal=pick(["fff1d2","f0957e","db8bba","ffbf59"])
    if zone=="leafpiles":petal="ef932d"
    if lake:petal="d6c6fe"
    var plaza=zone in ["town","market"]
    for row in 2:
        for i in (9 if row==0 else 8):
            var x=-13.6+i*3.59+row*1.732
            var z=-10.301-row*4.12+rand(-.86,.877)
            if lake:z-=3.463
            elif zone in ["meadow","compostbins","leafpiles","orchard"]:z-=1.354
            orchard_tree(yard,x,z,rand(.868,1.38)+row*.122,false,i%5==1)
            if row==0:hedge(yard,x+.891,z+1.846,rand(.977,1.485))
    for side in [-1,1]:
        for i in 6:
            var z=-8.176+3.031*i
            var x=side*rand(10.971,12.295)
            orchard_tree(yard,x,z,rand(.812,1.177)*(.803 if z>3. else 1.),false,i==3 and side<0)
            hedge(yard,x-side*1.563,z+rand(-.681,.697),rand(.916,1.418))
            if i%2==1:flowers(yard,x-side*2.634,z+.516,.986,petal)
        for i in 4:
            var x=side*(8.974-i*2.634)
            orchard_tree(yard,x,rand(9.778,10.84),rand(.577,.849),false,i==1)
            hedge(yard,x,rand(6.736,7.77),rand(.862,1.296))
        for i in 15:
            var z=rand(4.911,6.759)
            var x=side*rand(1.88,9.37)
            long_grass(x,z,rand(.512,1.35),rand(.401,1.046),rand(-2.2,1.87))
            if i%3==0:flowers(yard,x,z,rand(.684,1.03),petal)
            if i%4==0:rock(yard,x,z,-.064,rand(.241,.46))
        var verge=rand(7.617,8.429)*side
        for i in 9:
            var z=rand(-6.145,3.717)
            long_grass(verge,z,.967,rand(.634,1.204),rand(-.9,1.4))
            if i%3==0:hedge(yard,verge,z-.377,.845)
        if plaza:
            lantern(yard,Vector3(6.398*side,0,3.433))
            pot(yard,Vector3(6.921*side,0,3.405),1.457,petal)
        elif lake:
            for i in 9:
                var z=-.87-i*.873
                long_grass(6.288*side,z,1.012,.857,.093)
                if i%3==0:lily(5.17*side,z)
                if i%3==2:flowers(yard,6.515*side,z,1.17,petal)
                if i%2==1:reeds(5.58*side,z)
        elif zone in ["orchard","meadow","henhouse","fieldgate","windmill","stables"]:
            fence(yard,5.944*side,4.735,3.353,side*-.187)
            flowers(yard,side*4.882,4.414,1.149,petal)
        elif zone in ["rosearch","gardengate","greenhouse"]:
            for i in 5:hedge(yard,side*(3.149+i*1.219),4.831-.187*i,.711)
    if not plaza:lantern(yard,Vector3(-2.261 if not lake else 3.907,0,4.124))
    for i in 3:butterfly(world,Vector3(-4.918+i*4.421,.918,rand(-.54,3.28)),pick(["ff871a","68deed","ffb344"]))
    for i in 62:
        var x=rand(-7.594,7.689)
        var z=rand(2.46,4.164) if lake or plaza else rand(-.82,4.178)
        if absf(x)<1.17 or (absf(z-1.36)<.947):continue
        if i%3==0:long_grass(x,z,.451,.329,rand(-.271,.272))
        else:
            for j in 3:piece(yard,"asters",Vector3(x+.073*j,.052,z+.107*sin(i+j)),Vector3.ONE*.064,"fff4b6")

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
    sun.position=Vector3(-6,10,7.5) if river else Vector3(-7,11,4.5)
    sun.look_at(Vector3.ZERO)
    sun.shadow_enabled=not g.m.s.get("lite",false)
    sun.shadow_opacity=.82
    sun.shadow_bias=.038 if river else .038
    sun.shadow_normal_bias=.57 if river else .64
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
    skin.shader=preload("res://meadow.gdshader") if river else preload("res://terrace.gdshader")
    summer_finish()
    yard=node(world,"Landscape")
    road_node=node(world,"Footpaths")
    if river or lake:watercourse()
    else:bank(yard,-20,20,-20,20)
    if not indoor:pathwork()
    if zone=="barnyard":barn()
    else:
        district()
        preload("res://estates.gd").new().install(self)
    preload("res://heirlooms.gd").new().install(self)
    if zone in ["barnyard","meadow","windmill","fieldgate","muddyshore","lilypond"]:
        swifts=preload("res://swifts.gd").new()
        swifts.build(self)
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
    if not river:
        var wet=1. if rain and not indoor else 0.
        finishes.enamel.set_shader_parameter("dusk",dusk)
        finishes.enamel.set_shader_parameter("rain",wet)
        skin.set_shader_parameter("rain",wet)
        if lake:water.set_shader_parameter("rain",wet)
    for style in ["s","box","bud","glass","portrait"]:finishes[style].set_shader_parameter("dusk",dusk)
    for mat in seasons.values():
        mat.set_shader_parameter("dusk",dusk)
        mat.set_shader_parameter("wind",clock)
        mat.set_shader_parameter("damp",1. if rain else 0.)
    sun.light_energy*=.743
    sun.shadow_opacity=.76
    env.ambient_light_energy=.414-.126*dusk
    env.ambient_light_color=Color("dfecff").lerp(Color("acbcfe"),dusk)

func animate(dt):
    if not g.m.s.calm:clock+=dt
    sky(g.light,g.rain,dt)
    var t=clock
    if swifts:swifts.flight(t,dusk,g.rain,g.m.s.calm)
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
    if zone in ["gardengate","rosearch","greenhouse"]:
        preload("res://floral.gd").new().install(self)
        return
    if lake:
        preload("res://waterfront.gd").new().install(self)
        return
    if zone in ["leafpiles","compostbins","mushrooms"]:
        preload("res://woodland.gd").new().install(self)
        return
    if zone in ["henhouse","bigbarn","fieldgate","berryrows","orchard","meadow","stables"]:
        preload("res://farm_repairs.gd").new().install(self)
        return
    var a=part(world,0)
    var b=part(world,1)
    var c=part(world,2)
    var d=part(world,3)
    match zone:
        "windmill":mill(a,b,c,d)
        "town","market":village(a,b,c,d)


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

func arbor(n,blooms,p,rose=true,crown_parent=null):
    var frame=node(n,"Trellis",p)
    var buds=node(blooms,"Rose_vine",p)
    var crown=node(crown_parent,"Trained",p) if crown_parent!=null else buds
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
        ball(crown,p0+Vector3(0,0,.112),.338,pick(["497d28","74ad30","548831"]))
        blossom(crown,p0+Vector3(0,.039,.423),.245,pick(["ed334f","ff86a1",CREAM]) if rose else GOLD,true)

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

