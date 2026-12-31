extends SceneTree
# Orthographic reviews of the real, posed resident meshes.
func _initialize():call_deferred("run")
func run():
    var args=OS.get_cmdline_user_args()
    root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
    var path=args[0]
    DirAccess.make_dir_recursive_absolute(path)
    var world=Node3D.new()
    root.add_child(world)
    var env=WorldEnvironment.new()
    env.environment=Environment.new()
    env.environment.background_mode=Environment.BG_COLOR
    env.environment.background_color=Color("f1e7d6")
    world.add_child(env)
    var camera=Camera3D.new()
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.keep_aspect=Camera3D.KEEP_HEIGHT
    world.add_child(camera)
    camera.current=true
    root.msaa_3d=Viewport.MSAA_4X
    var objs=load("res://citizen.gd")
    var kit=load("res://workshop.gd").new()
    for id in objs.SIZE:
        if args.size()>2 and not args.has(id):continue
        var live=objs.new()
        world.add_child(live)
        live.dress(kit,id)
        for tag in args[1].split(","):
            var shot=tag.split("_")
            var face=shot[0]=="face"
            var h=live.scale.y
            var close=shot[0]!="full"
            camera.size=(.974 if face else (1.263 if close else 2.337))*h
            camera.position=Vector3(0,(1.548 if face else (1.478 if close else 1.047))*h,5)
            if shot[0]=="icon":
                var extra=.115 if id in ["shopkeeper","poppy","hattie"] else 0.
                camera.size=(.799+extra)*h
                camera.position.y=(1.649+extra*.31)*h
            live.rotation.y=float(shot[2]) if shot.size()>=3 else .267
            live.pose(1.284,shot[1],false,true)
            await process_frame
            await RenderingServer.frame_post_draw
            var pic=root.get_texture().get_image()
            print(id," ",tag," ",pic.get_size())
            if shot[0]=="icon":
                pic.save_webp(path.path_join(id+".webp"),true,.97)
                continue
            pic.save_png(path.path_join(id+"-"+tag+".png"))
        world.remove_child(live)
        live.free()
    world.queue_free()
    await process_frame
    quit()
