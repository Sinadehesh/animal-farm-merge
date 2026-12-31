extends SceneTree
# Pose plate from the same resident and camera as the rotating Cast view.
# Run this script from outside the game pack at 2640x1040. The optional
# second argument is a resident id, e.g. poppy. No photos or painted sprites.
func _initialize():call_deferred("run")
func run():
    var args=OS.get_cmdline_user_args()
    var id=args[1] if args.size()>1 else "clara"
    var channel=load("res://sitting_room.gd")
    root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
    var back=ColorRect.new()
    back.size=Vector2(root.size)
    root.add_child(back)
    var paper=ShaderMaterial.new()
    var shader=Shader.new()
    shader.code="""shader_type canvas_item;
void fragment() {
    vec2 p=UV;
    vec3 ivory=mix(vec3(.94,.857,.715),vec3(1.,.959,.873),1.-smoothstep(.0,.886,length((p-vec2(.55,.38))*vec2(.887,1.))));
    float shade=0.;
    for(int i=0;i<5;i++){
        vec2 d=(p-vec2(.117+.195*float(i)+(i==2?-.022:0.),.912))*vec2(12.,37.);
        shade+=.197*exp(-2.1*dot(d,d));
    }
    COLOR=vec4(ivory*(1.-shade),1.);
}"""
    paper.shader=shader
    back.material=paper
    var poses=[["think",.473,1.461],["walk",1.184,1.249],["happy",-.231,1.192],["surprised",-.421,1.893],["sly",-.412,.102]]
    var viewport_size=Vector2(root.size)
    for i in poses.size():
        var pose=poses[i]
        var actor=channel.new()
        actor.size=Vector2(.287*viewport_size.x,viewport_size.y)
        actor.position=Vector2(viewport_size.x*(.112+.195*i-(.022 if i==2 else .0))-actor.size.x*.5,0.)
        root.add_child(actor)
        actor.start(id,pose[0] if pose[0]!="walk" else "calm",false,false,false)
        actor.set_process(false)
        actor.stage.msaa_3d=Viewport.MSAA_4X
        actor.stage.render_target_update_mode=SubViewport.UPDATE_ONCE
        actor.turn=pose[1]
        actor.clock=pose[2]
        actor.live.last_stamp=-1.
        actor.walking=pose[0]=="walk"
        actor.camera.size=2.411*actor.live.scale.y
        actor.camera.position.y=.991*actor.live.scale.y
        actor.apply_pose()
    await process_frame
    await RenderingServer.frame_post_draw
    var picture=root.get_texture().get_image()
    var result=picture.save_jpg(args[0],.975)
    print("Lineup ",id," ",picture.get_size()," ",result)
    for child in root.get_children():child.queue_free()
    await process_frame
    quit(result)
