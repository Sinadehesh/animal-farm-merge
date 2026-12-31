extends "res://workshop.gd"
## Individual components sit in the barn's own coordinates. Repair nodes
## belong to their physical hosts, so orbiting and rewinding need no masks.
const HONEY="cd8848"
const WHEAT="ede7d7"
const FLAX="ffeece"
const AMBER="edac4a"
const COPPER="bd6133"
const TIMBER="524637"
const OAK="8e6546"
const SHADE="442634"
const PINE="34586a"
const JADE="2c9491"
const CLAY="bd4933"
var k
var b
var lite

func install(owner):
    k=owner
    batches=k.batches
    seedling.seed=3809
    lite=k.g.m.s.get("lite",false)
    b=node(k.world,"Rosewood_Barn",Vector3(-3.01,0,-4.06),.145)
    shadow(b,0,.531,4.52,3.54)
    var barn=preload("res://atelier/loft.glb").instantiate()
    barn.name="Dairy"
    b.add_child(barn)
    var paint=ShaderMaterial.new()
    paint.shader=preload("res://siding.gdshader")
    for shell in barn.find_children("*","MeshInstance3D",true,false):
        shell.material_override=paint
    entry()
    for side in [-1,1]:
        window(node(b,"Casement",Vector3(1.84*side,1.574,1.952)),.684,1.01)
        for i in 3:
            var win=node(b,"Dairy_window",Vector3(side*2.597,1.344,.16-1.65*i),side*PI/2)
            window(win,1.044,.927)
            var planter=k.select(win,"barn17",Vector3(0,-.743,.237))
            box(planter,Vector3.ZERO,Vector3(1.318,.245,.313),TIMBER)
            box(planter,Vector3.UP*.13,Vector3(1.38,.074,.369),COPPER)
            roses(planter,Vector3(0,.204,0),1.24,.25,7,0)
    planting()
    k.count+=count
    return b

func window(n,w,h):
    box(n,Vector3.ZERO,Vector3(w+.24,h+.229,.194),TIMBER)
    box(n,Vector3(0,.019,.081),Vector3(w+.137,h+.148,.114),FLAX)
    box(n,Vector3(0,0,.144),Vector3(w,h,.072),SHADE)
    var cols=2 if w<1. else 3
    for i in cols:
        var x=((i+.5)/cols-.5)*w
        for j in 3:
            var p=Vector3(x,(j-1)*h/3.,.193)
            var tile=Vector3(w/cols-.041,h/3.-.039,.043)
            piece(n,"glass",p,tile,["658f9b","3f728c","29445f"][j])
        if i:box(n,Vector3(x-w/cols*.5,0,.211),Vector3(.043,h+.035,.064),FLAX)
    for s in [-1,1]:box(n,Vector3(0,s*h/6.,.211),Vector3(w,.044,.064),FLAX)
    box(n,Vector3(0,-h*.5-.092,.147),Vector3(w+.31,.085,.364),WHEAT)
    box(n,Vector3(0,h*.5+.127,.129),Vector3(w+.319,.078,.304),OAK)

func entry():
    var gate=node(b,"Carriage_entry",Vector3(0,0,1.907))
    for j in 2:
        box(gate,Vector3(0,.967,.068*j),Vector3(2.601-j*.216,1.937,.159),[TIMBER,SHADE][j])
    for i in 13:
        var dx=(i-6)*.17
        var h=1.809+.704*sqrt(maxf(0.,1.-dx*dx/1.26))
        box(gate,Vector3(dx,h*.5,.16),Vector3(.167,h,.136),pick(["456480","55768c","496c83","436a78"]))
        if i%2==1:box(gate,Vector3(dx-.08,1.056,.226),Vector3(.014,1.963,.021),"44918a")
    for i in 23:
        var a=PI*(i+.5)/23.
        var p=Vector3(1.203*cos(a),1.81+.77*sin(a),.25)
        var angle=atan2(.77*cos(a),-1.203*sin(a))
        var l=PI/23.*Vector2(1.203*sin(a),.77*cos(a)).length()
        box(gate,p,Vector3(l+.007,.172,.252),[WHEAT,"e9b879",FLAX][i%3],Vector3(0,0,angle))
        box(gate,p+Vector3(.124*cos(a),.119*sin(a),-.068),Vector3(l*1.18,.088,.142),TIMBER,Vector3(0,0,angle))
    for s in [-1,1]:
        box(gate,Vector3(s*1.186,.899,.225),Vector3(.157,1.812,.267),WHEAT)
        for h in [.161,1.791]:
            box(gate,Vector3(s*1.187,h,.229),Vector3(.256,.184,.324),OAK)
            box(gate,Vector3(s*1.187,h+.099,.224),Vector3(.281,.044,.361),AMBER)
        var door=node(gate,"Carriage_door",Vector3(s*.557,0,.246))
        box(door,Vector3(0,1.029,0),Vector3(1.035,1.762,.098),PINE)
        for j in 5:box(door,Vector3((j-2)*.18,.992,.048),Vector3(.172,1.581,.058),pick(["678c96","6a8c94","70959d"]))
        for h in [.154,.371,1.832]:
            box(door,Vector3(0,h,.083),Vector3(.998,.144,.123),PINE)
            box(door,Vector3(0,h+.055,.15),Vector3(.997,.028,.022),"8aafb0")
        for edge in [-1,1]:box(door,Vector3(edge*.461,.961,.084),Vector3(.108,1.868,.128),PINE)
        beam(door,Vector3(s*.414,.458,.098),Vector3(-s*.419,1.769,.098),.098,.089,PINE)
        for h in [.376,1.817]:
            box(door,Vector3(s*.321,h,.167),Vector3(.487,.074,.063),SHADE)
            for i in 3:ball(door,Vector3(s*(.161+i*.151),h,.203),.034,AMBER)
        box(door,Vector3(-s*.349,.984,.16),Vector3(.161,.229,.042),SHADE,Vector3(0,0,.785))
        ring(door,Vector3(-s*.349,.921,.236),.109,AMBER,Vector3(PI/2,0,0))
        ball(door,Vector3(-s*.349,1.023,.226),.056,AMBER)
    box(gate,Vector3(0,.048,.282),Vector3(2.62,.137,.599),"c89972")
    box(gate,Vector3(0,.021,.606),Vector3(2.819,.071,.321),"e8c19a")

func roses(n,p,width,depth,amount,pal):
    var colors=[["f23058","ff6882","ffa5a1","ffebbf"],["e15882","ee4575","fa897b","fff2c6"],["985ed1","b094ee","7576e9","eeeaff"]][pal]
    for j in amount:
        var d=p+Vector3((float(j)/(amount-1)-.5)*width,0,rand(-depth*.51,depth*.51))
        var radius=rand(.105,.205)
        piece(n,"spear",d,Vector3(radius*1.443,radius*1.522,radius*1.712),pick(["418345","549a31","81ad3c"]),Vector3(0,j,0))
        var center=d+Vector3(rand(-.06,.06),radius*rand(.94,1.547),rand(-.059,.063))
        if j%3 or not lite:
            piece(n,"bud",center,Vector3.ONE*rand(.068,.135),pick(colors),Vector3(rand(.119,.983),rand(-.632,.661),j))
        if j%3==0:
            k.blossom(n,center+Vector3(.126,-.051,.109),.092,FLAX)

func vine(n,base,tip,bend,pal):
    var last=base
    for j in 17:
        var u=(j+1)/17.
        var p=base.lerp(tip,u)+bend*sin(u*PI)+Vector3(.047*sin(j*2.39),.07*cos(j*2.21),.047*cos(j))
        bar(n,last,p,.029,"53682d")
        last=p
        var r=rand(.114,.247)
        piece(n,"spear",p,Vector3(r*1.117,r*1.373,r),pick(["448033","689536","729d34"]),Vector3(1.09,j*1.83,.03))
        if j%2==0:
            piece(n,"bud",p+Vector3(0,.07,.131),Vector3.ONE*rand(.083,.16),pick(pal),Vector3(.85,rand(-.41,.4),j))

func planting():
    var gardens=k.select(b,"barn11")
    var shades=["f54767","ff6473","ff9e92","fff3c4"]
    for s in [-1,1]:
        vine(gardens,Vector3(2.511*s,.344,2.088),Vector3(1.636*s,2.677,2.226),Vector3(.789*s,.35,.075),shades)
        vine(gardens,Vector3(2.47*s,.426,2.021),Vector3(2.73*s,2.228,1.435),Vector3(.334*s,.206,0),shades)
        var ledge=k.select(b,"barn17")
        roses(ledge,Vector3(1.863*s,.944,2.223),.971,.31,6,0)
        var bed=node(gardens,"Borders",Vector3(2.69*s,0,2.173))
        roses(bed,Vector3.ZERO,1.134,.684,9,1)
        shadow(bed,0,0,.941,.644)
    var beds=k.select(k.yard,"barn11")
    for item in [[-7.358,-1.961,.889,.85,2],[1.343,-3.91,1.56,1.36,1],[6.975,-1.582,1.366,1.012,2],[1.019,4.173,1.76,.576,1],[-4.789,4.82,3.363,.723,2],[7.471,3.996,2.847,.732,0],[6.58,-4.63,1.53,.849,0]]:
        var point=Vector3(item[0],0,item[1])
        var w=item[2]
        var d=item[3]
        shadow(beds,point.x,point.z,.862*w,1.38*d)
        roses(beds,point,w,d,int(w*6)+2,item[4])
        roses(beds,point+Vector3(.153,0,.33),w*.984,d,int(w*4)+3,item[4])
    for s in [-1,1]:
        for j in 3:
            var z=-1.52-1.719*j+.12*sin(j*3.)
            var x=k.shore_x(s,z)+s*.592
            roses(beds,Vector3(x,0,z),.658,.634,6,0 if j%2==0 else 2)
    # A growing rambling rose belongs to the bridge. It goes away with it.
    var rail=k.select(k.bridge,"barn11")
    for s in [-1,1]:
        vine(rail,Vector3(s*1.882,.28,1.093),Vector3(s*.514,1.029,1.089),Vector3(-s*.253,.279,0),shades)
