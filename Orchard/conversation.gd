extends TextureRect
## Two live characters in a single depth-sorted camera. Conversation time
## belongs to the view so skipping, reading and replay never affect the save.
const Resident=preload("res://citizen.gd")
const Kit=preload("res://workshop.gd")
var stage=SubViewport.new()
var camera=Camera3D.new()
var players=[]
var names=[]
var live
var quiet=false
var cheap=false
var clock=.0
var age=.0
var duration=.0
var current=0
var moods=["calm","calm"]
var outgoing=[]
var question=false
var previous_focus=.0
var serial=0
var lighting=.0
var wet=false
var started=false
var sentence=""
var phrase_end=.0
var settled=false

func setup(ids,reduced,lite,sky,rain):
    name="LivePortrait"
    mouse_filter=MOUSE_FILTER_IGNORE
    expand_mode=EXPAND_IGNORE_SIZE
    stretch_mode=STRETCH_SCALE
    quiet=reduced
    cheap=lite
    names=ids.duplicate()
    lighting=[.0,.0,.316,.644][clampi(sky,0,3)]
    wet=rain
    stage.size=Vector2i(size*(.667 if cheap else 1.))
    stage.own_world_3d=true
    stage.transparent_bg=true
    stage.handle_input_locally=false
    stage.gui_disable_input=true
    stage.render_target_update_mode=SubViewport.UPDATE_ONCE if quiet else SubViewport.UPDATE_ALWAYS
    if not cheap:stage.msaa_3d=Viewport.MSAA_2X
    add_child(stage)
    texture=stage.get_texture()
    material=CanvasItemMaterial.new()
    material.blend_mode=CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.keep_aspect=Camera3D.KEEP_HEIGHT
    camera.size=1.052
    camera.position=Vector3(0.,1.442,5.)
    stage.add_child(camera)
    camera.current=true
    for id in names:
        var body=Resident.new()
        stage.add_child(body)
        body.dress(Kit.new(),id)
        body.scale=Vector3.ONE*(.908+.33*(body.scale.y-.85))
        players.append(body)
        outgoing.append([])
    set_process(not quiet)

func joints(body):
    return [body.head,body.trunk]+body.arms+body.elbows+body.hands+([body.hair_tail] if body.hair_tail else [])

func say(id,words,intent,response):
    current=names.find(id)
    assert(current>=0)
    live=players[current]
    if started and not quiet:
        for i in players.size():
            outgoing[i].clear()
            for bone in joints(players[i]):outgoing[i].append(bone.quaternion)
    serial+=1
    age=0.
    settled=false
    sentence=words
    question=words.contains("?")
    moods[current]=intent if intent in Resident.EMOTIONS else "calm"
    moods[1-current]=response
    duration=live.script_line(words)
    phrase_end=duration+.33
    previous_focus=camera.position.x
    if not started:
        previous_focus=.0
        clock=.152
    update_cast(.0)
    started=true
    if quiet:stage.render_target_update_mode=SubViewport.UPDATE_ONCE

func _process(dt):
    if not started:return
    update_cast(dt)

func update_cast(dt):
    clock+=dt
    age+=dt
    var u=clampf(age/maxf(1.,duration),0.,1.)
    var onset=1. if quiet else smoothstep(0.,.267,age)
    var beat=sin(PI*smoothstep(.04,.769,u))
    var resolve=1. if quiet else smoothstep(duration-.29,phrase_end,age)
    var finish=sin(PI*smoothstep(.64,1.,u))
    settled=age>=phrase_end or quiet
    var two=players.size()==2
    var face_dir=-1. if current==0 else 1.
    var aim=face_dir*.074 if two else .0
    camera.position.x=.0 if quiet else lerpf(previous_focus,aim,smoothstep(.0,.482,age))
    if not quiet:camera.size=1.047+.012*cos(clock*.826)-.014*onset
    for i in players.size():
        var body=players[i]
        var active=i==current
        var side=1.-i*2.
        var t=0. if quiet else clock+fposmod(body.t_offset,.884)+.43*i
        var response=1. if quiet else smoothstep(.172,.556,age)
        var r=onset if active else response
        # The listener takes in the line, then responds with a short nod.
        var nod=.0 if quiet else sin(PI*smoothstep(.36,1.08,age))-.379*sin(PI*smoothstep(.94,1.47,age))
        var emphasis=.0 if quiet else (beat if active else nod)
        var angle=side*(.511 if active else .712) if two else .239
        var target_y=(-.037 if body.who in ["poppy","hattie","shopkeeper"] else .0)
        if body.who=="poppy":target_y-=.011
        var pos=Vector3(-side*.467 if two else 0.,target_y,(.069 if active else -.076))
        if not started or quiet:
            body.position=pos
            body.rotation.y=angle
        else:
            body.position=body.position.lerp(pos,1.-exp(-dt*9.))
            body.rotation.y=lerp_angle(body.rotation.y,angle,1.-exp(-dt*9.))
        var talking=active and age<duration and not quiet
        body.listening=.0 if active or quiet else nod
        var look=side*(.103 if active else .127) if two else -.037
        var handing=prop and holder_index!=take_from and not quiet
        var attention=sin(PI*clampf(age/1.26,.0,1.)) if handing else .0
        if not quiet and active and moods[i] in ["think","shy","sad"]:look-=side*.104*beat
        body.gaze=Vector2(look,(-.024 if active else .022)-.113*attention)
        var feel=moods[i] if active or quiet or age>.248 else "calm"
        body.pose(t,feel,talking,quiet)
        var point=side*(.203 if active else .148) if two else -.103
        if feel=="shy":point+=.29
        if feel in ["think","sly"]:point+=.088
        body.head.rotation.y=clampf(body.head.rotation.y*.48+point,-.489,.489)
        body.trunk.rotation.y*=.379
        body.head.rotation.x+=.287*attention
        body.trunk.rotation.x+=.079*attention
        body.trunk.rotation.z+=side*.034*r
        body.head.rotation.z+=side*(.033*emphasis-.039)
        body.head.rotation.x+=.057*emphasis if not active else (-.097*finish if question else .052*finish)
        # Conversation-scale gestures, keeping the space between faces clear.
        if active and not prop and feel in ["calm","sad","happy","shy"]:
            var hand=1-i
            var pole=Vector3(.778*side,-1.,-.125)
            var gesture=emphasis*.738+finish*.402
            if feel=="happy":
                # Keep the character's own greeting at the end of the line.
                gesture*=1.-resolve
            var target=Vector3(side*(.281+.047*gesture),.322+.113*gesture,.286+.065*gesture)
            var before=[body.arms[hand].quaternion,body.elbows[hand].quaternion,body.hands[hand].quaternion]
            body.reach(hand,target,pole,side*(-.854+.29*gesture),-.284+.129*gesture)
            var influence=(.81 if feel=="calm" else .42)*(.779+.221*gesture)*(1.-resolve)
            var group=[body.arms[hand],body.elbows[hand],body.hands[hand]]
            for j in 3:group[j].quaternion=before[j].slerp(group[j].quaternion,influence)
        if outgoing[i].size() and r<1.:
            var rig=joints(body)
            for k in rig.size():rig[k].quaternion=outgoing[i][k].slerp(rig[k].quaternion,r)
        body.light(lighting+(.0 if active else .139),wet)
        body.bend()
    pass_object()

# A single prop follows a curved handoff path. Both wrists solve against
# the same world point until the receiving hand has taken the weight.
var prop
var item=""
var holder_index=-1
var take_from=-1.
var grip_position=.0
var passing=.0
var contact=[.0,.0]
var wrists=[Vector3.ZERO,Vector3.ZERO]

func carry(key,holder):
    if not prop:
        var display=preload("res://cast/souvenirs.glb").instantiate()
        item=key
        prop=MeshInstance3D.new()
        prop.name=key
        prop.mesh=display.get_node(key).mesh
        prop.material_override=players[0].palette[0]
        prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        stage.add_child(prop)
        display.free()
    take_from=grip_position if holder_index>=0 and not quiet else float(holder)
    holder_index=holder
    passing=0. if take_from!=holder_index else 1.

func pass_object():
    if not prop:return
    var u=1. if take_from==holder_index else smoothstep(.167,.96,age)
    # A new line, rewind or replay can interrupt a pass at any instant.
    # Preserve the physical point, including height and both grips.
    passing=u
    grip_position=lerpf(take_from,float(holder_index),u)
    var arc=sin(PI*grip_position)
    var direction=2.*grip_position-1.
    var sway=.0 if quiet else .009*sin(3.14*clock)
    var h=(1.216 if item in ["Route","Loaf"] else 1.191)+sway+arc*.065
    var x=.149*direction
    var z=.194+.032*arc
    prop.position=Vector3(x,h,z)
    var tilt=.0
    if item=="Pencil":tilt=.568
    if item=="HouseKey":tilt=.373
    prop.rotation=Vector3(-.055,-direction*.242,direction*tilt+sway*3.23)
    for i in 2:
        var body=players[i]
        var hand=1-i
        var side=1.-i*2.
        var grasp=smoothstep(.043,.476,grip_position) if i==1 else 1.-smoothstep(.524,.957,grip_position)
        contact[i]=grasp
        if grasp<=.0:continue
        var wide=item in ["Preserves","Lantern","Loaf","Sparrow","Route","Feather"]
        var c=Vector3(-side*(.061 if wide else .017),-.044 if wide else -.03,.019)
        if item=="Route":c=Vector3(-side*.108,-.052,.011)
        if item=="Loaf":c.y=-.062
        if item=="Lantern":c=Vector3(-side*.039,-.035,.028)
        var aim=prop.position+c
        var raw=aim+Vector3(-.047*side,-.037,-.016)
        if item=="Daisy":raw.y-=.017
        wrists[i]=raw
        var nodes=[body.arms[hand],body.elbows[hand],body.hands[hand]]
        var saved=[nodes[0].quaternion,nodes[1].quaternion,nodes[2].quaternion]
        body.reach(hand,body.trunk.to_local(raw),Vector3(-.438*side,-1.,-.034),.0,.0)
        var up=(raw-aim).normalized()
        var right=up.cross(Vector3.BACK).normalized()
        var wrist=Basis(right,up,right.cross(up)).orthonormalized()
        nodes[2].basis=(nodes[1].global_basis.orthonormalized().inverse()*wrist).orthonormalized()
        for j in 3:
            nodes[j].quaternion=saved[j].slerp(nodes[j].quaternion,grasp)
        body.fingers(hand,.624 if wide else .818,0.,grasp)
        body.bend()
