extends TextureRect
## Portrait and full-length close inspection, using the *same* geometry as the village.
const Resident=preload("res://citizen.gd")
var stage=SubViewport.new()
var camera=Camera3D.new()
var live
var clock=0.
var feeling="calm"
var reading=false
var quiet=false
var turn=.307
var near=false
var dragging=false
var old_pose=[]
var walking=false
var old_hips=Vector3.ZERO
var blend=0.
var duration=0.
var age=0.
var canvas_height=1.
var centre=1.

func start(id,mood,dialogue,reduced,lite,closeup=false,words=0):
    name="LivePortrait" if dialogue else "CastModel"
    reading=dialogue
    quiet=reduced
    near=reading or closeup
    expand_mode=EXPAND_IGNORE_SIZE
    stretch_mode=STRETCH_SCALE
    mouse_filter=MOUSE_FILTER_IGNORE if reading else MOUSE_FILTER_STOP
    if not reading:mouse_default_cursor_shape=CURSOR_HSIZE
    stage.own_world_3d=true
    stage.transparent_bg=true
    stage.handle_input_locally=false
    stage.gui_disable_input=true
    stage.render_target_update_mode=SubViewport.UPDATE_ONCE if quiet else SubViewport.UPDATE_WHEN_VISIBLE
    stage.size=Vector2i(size*(1. if lite else (1.65 if reading else 1.25)))
    if not lite:stage.msaa_3d=Viewport.MSAA_2X
    if reading:
        material=ShaderMaterial.new()
        material.shader=preload("res://vignette.gdshader")
    else:
        material=ShaderMaterial.new()
        material.shader=preload("res://footlights.gdshader")
    add_child(stage)
    texture=stage.get_texture()
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.keep_aspect=Camera3D.KEEP_HEIGHT
    stage.add_child(camera)
    camera.current=true
    live=Resident.new()
    stage.add_child(live)
    live.dress(preload("res://workshop.gd").new(),id)
    clock=.721+fposmod(live.t_offset,.501)
    duration=clampf(words*.038,1.35,5.25)
    feeling=mood if mood in Resident.EMOTIONS else "calm"
    if mood=="arrive":feeling="happy"
    frame_model()
    apply_pose()
    set_process(not quiet)

func frame_model():
    var h=live.scale.y
    var extra=.125 if live.who in ["shopkeeper","poppy","hattie"] else 0.
    canvas_height=h*((1.106+extra) if near else (2.327+extra*.65))
    centre=h*((1.508+extra*.38) if near else (1.048+extra*.25))
    camera.size=canvas_height
    camera.position=Vector3(0,centre,5)
    shadow_feet()
    if quiet:stage.render_target_update_mode=SubViewport.UPDATE_ONCE

func shadow_feet():
    if reading:return
    for i in 2:
        var shoe=live.boots[i]
        var sole=shoe.to_global(Vector3(0.,-.141,.047))
        var y=maxf(0.,sole.y/live.scale.y)
        var span=absf(shoe.global_basis.z.normalized().x)
        var at=camera.unproject_position(Vector3(sole.x,0.,sole.z))/Vector2(stage.size)
        var strength=0. if near else .568*exp(-12.*y)
        var foot=Vector4(at.x,at.y+.002,.049+.034*span+.154*y,strength)
        material.set_shader_parameter("left_boot" if i==0 else "right_boot",foot)

func limbs():
    return [live.head,live.trunk]+live.arms+live.elbows+live.hands+live.thighs+live.calves+live.boots+([live.hair_tail] if live.hair_tail else [])

func switch_motion(enabled):
    if enabled==walking:return
    remember_pose()
    walking=enabled
    apply_pose()

func remember_pose():
    if not quiet:
        old_pose.clear()
        for joint in limbs():old_pose.append(joint.quaternion)
        old_hips=live.pelvis.position
        blend=.372

func change_mood(mood):
    if mood==feeling:return
    remember_pose()
    feeling=mood
    apply_pose()

func apply_pose():
    live.rotation.y=turn
    if walking:live.try_stride(clock,feeling,quiet)
    else:live.pose(clock,feeling,reading and age<duration and not quiet,quiet)
    if blend>0.:
        var joints=limbs()
        var t=smoothstep(.0,.372,blend)
        live.pelvis.position=live.pelvis.position.lerp(old_hips,t)
        for i in joints.size():
            joints[i].quaternion=joints[i].quaternion.slerp(old_pose[i],t)
    if blend>0.:live.bend()
    if not near:shadow_feet()
    if quiet:stage.render_target_update_mode=SubViewport.UPDATE_ONCE

func _process(dt):
    age+=dt
    clock+=dt
    blend=maxf(0,blend-dt)
    apply_pose()

func _gui_input(e):
    if reading:return
    if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
        dragging=e.pressed
        accept_event()
    elif e is InputEventMouseMotion and dragging:
        if e.button_mask & MOUSE_BUTTON_MASK_LEFT:
            turn=wrapf(turn+e.relative.x*.012,-PI,PI)
            apply_pose()
            accept_event()
        else:dragging=false
