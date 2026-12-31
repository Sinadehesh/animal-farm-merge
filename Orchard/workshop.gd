extends RefCounted
## Model kit. All coordinates in metres, +Y up, +Z toward the front of a building.
## Combine like shapes in each moving part into an instanced mesh.
var cache={}
var finishes={}
const CARVED=["portrait","curl","denim","shirt","bough","bough_far","spear","bud","asters","flint","slate"]
func summer_finish():
    var complexion=ShaderMaterial.new()
    complexion.shader=preload("res://porcelain.gdshader")
    finishes["portrait"]=complexion
    var windows=ShaderMaterial.new()
    windows.shader=preload("res://windows.gdshader")
    finishes["glass"]=windows
    var lacquer=ShaderMaterial.new()
    lacquer.shader=preload("res://orchard_light.gdshader")
    var botany=ShaderMaterial.new()
    botany.shader=preload("res://leaf_light.gdshader")
    var plank=lacquer.duplicate()
    plank.set_shader_parameter("grain",1.)
    for key in ["curl","shirt","binding","denim","s","dot","face","cyl","ring","pot","cone","pole","flint","slate"]:finishes[key]=lacquer
    for key in ["board","box"]:finishes[key]=plank
    for key in ["bough","bough_far","spear","bud","asters"]:finishes[key]=botany

var batches={}
var clay=StandardMaterial3D.new()
var light=StandardMaterial3D.new()
var contact=ShaderMaterial.new()
var count=0
var seedling=RandomNumberGenerator.new()

func _init():
    seedling.seed=341
    for m in [clay,light]:
        m.vertex_color_use_as_albedo=true
        m.roughness=.86
        m.metallic_specular=.22
    light.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    contact.shader=preload("res://contact.gdshader")

func node(parent,label,at=Vector3.ZERO,yaw=0.0):
    var n=Node3D.new()
    n.name=label
    n.position=at
    n.rotation.y=yaw
    parent.add_child(n)
    return n

func roundbox():
    var a=SurfaceTool.new()
    a.begin(Mesh.PRIMITIVE_TRIANGLES)
    for n in [Vector3.UP,Vector3.DOWN,Vector3.RIGHT,Vector3.LEFT,Vector3.FORWARD,Vector3.BACK]:
        var x=Vector3.RIGHT if n.x==0 else Vector3.UP
        var y=n.cross(x)
        var vals=[-.5,-.415,.415,.5]
        for i in 3:
            for j in 3:
                for uv in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]:
                    var p=n*.5+x*vals[i+uv.x]+y*vals[j+uv.y]
                    var q=p.clamp(Vector3.ONE*-.415,Vector3.ONE*.415)
                    var normal=(p-q).normalized()
                    a.set_normal(normal)
                    a.add_vertex(q+normal*.085)
    a.index()
    return a.commit()

func primitive(key):
    if cache.has(key):return cache[key]
    var m
    if key in CARVED:
        m=preload("res://carving.gd").new().asset(key)
    elif key in ["s","dot","shine","face"]:
        m=SphereMesh.new()
        m.radius=1
        m.height=2
        m.radial_segments=24 if key=="face" else (12 if key=="s" else 7)
        m.rings=13 if key=="face" else (6 if key=="s" else 3)
    elif key=="box":
        m=roundbox()
    elif key in ["board","glass"]:
        m=BoxMesh.new()
    elif key=="contact":
        m=PlaneMesh.new()
        m.size=Vector2.ONE*2
    elif key=="binding":
        m=TorusMesh.new()
        m.inner_radius=.971
        m.outer_radius=1.0
        m.rings=32
        m.ring_segments=4
    elif key=="ring":
        m=TorusMesh.new()
        m.inner_radius=.77
        m.outer_radius=1.0
        m.rings=20
        m.ring_segments=6
    else:
        m=CylinderMesh.new()
        m.height=1.0
        m.radial_segments=14 if key!="pole" else 7
        m.rings=0
        m.top_radius=0.0 if key=="cone" else (.69 if key=="pot" else 1.0)
        m.bottom_radius=1.0
    cache[key]=m
    return m

func piece(parent,k,p,r,c,angles=Vector3.ZERO):
    if not batches.has(parent):batches[parent]={}
    var table=batches[parent]
    if not table.has(k):table[k]=[]
    var b=angles if angles is Basis else Basis.from_euler(angles)
    var color=Color(c) if c is String else c
    table[k].append([Transform3D(b*Basis.from_scale(r),p),color])
    count+=1

func bake():
    for parent in batches:
        var table=batches[parent]
        for k in table:
            var arr=table[k]
            var mm=MultiMesh.new()
            mm.transform_format=MultiMesh.TRANSFORM_3D
            mm.use_colors=true
            mm.mesh=primitive(k)
            mm.instance_count=arr.size()
            for i in arr.size():
                mm.set_instance_transform(i,arr[i][0])
                mm.set_instance_color(i,arr[i][1])
            var inst=MultiMeshInstance3D.new()
            inst.multimesh=mm
            inst.name="Batch_"+k
            inst.material_override=contact if k=="contact" else (light if k=="shine" else clay)
            if finishes.has(k):inst.material_override=finishes[k]
            if k in ["contact","shine","bough_far","spear","bud","asters","portrait","glass","binding"] or (not finishes.is_empty() and k in ["dot","ring","pole","slate"]):inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            parent.add_child(inst)
    batches.clear()

func ball(n,p,r,c,angles=Vector3.ZERO):
    var size=r if r is Vector3 else Vector3.ONE*r
    piece(n,"dot" if size.length()<.32 else "s",p,size,c,angles)
func box(n,p,size,c,angles=Vector3.ZERO):
    piece(n,"box",p,size,c,angles)
func board(n,p,size,c,angles=Vector3.ZERO):
    piece(n,"board",p,size,c,angles)
func cyl(n,p,r,h,c,angles=Vector3.ZERO,kind="cyl"):
    piece(n,kind,p,Vector3(r,h,r),c,angles)
func ring(n,p,r,c,angles=Vector3.ZERO):
    piece(n,"ring",p,Vector3.ONE*r,c,angles)
func bar(n,a,b,r,c,kind="pole"):
    var d=b-a
    if d.length_squared()<.000001:return
    var m=Basis(Quaternion(Vector3.UP,d.normalized()))
    piece(n,kind,(a+b)*.5,Vector3(r,d.length(),r),c,m)
func beam(n,a,b,w,h,c):
    var d=b-a
    piece(n,"box",(a+b)*.5,Vector3(w,d.length(),h),c,Basis(Quaternion(Vector3.UP,d.normalized())))
func shadow(n,x,z,w,d,y=.018):
    piece(n,"contact",Vector3(x,y,z),Vector3(w,1,d),"ffffff")
func rand(a,b):return seedling.randf_range(a,b)
func pick(values):return values[seedling.randi()%values.size()]
