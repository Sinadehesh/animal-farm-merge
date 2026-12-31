extends SceneTree
# Nine direct Godot views of the live cast, composed at native resolution.
func _initialize():call_deferred("run")
func run():
    var args=OS.get_cmdline_user_args()
    root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
    var people=[
        ["clara","happy",.62,"f3ddbc",1.33],
        ["hattie","surprised",-.17,"f1e7d6",1.1],
        ["ruby","happy",-.53,"d0e3de",1.7],
        ["poppy","happy",.434,"d0e3de",1.347],
        ["finn","think",.45,"f3ddbc",1.75],
        ["shopkeeper","shy",-.16,"f1e7d6",1.3],
        ["rook","sly",.24,"f1e7d6",.1],
        ["mayor","happy",-.07,"d0e3de",2.0],
        ["crane","angry",-.36,"f3ddbc",1.25]]
    var stage=Node3D.new()
    root.add_child(stage)
    var env=WorldEnvironment.new()
    env.environment=Environment.new()
    env.environment.background_mode=Environment.BG_COLOR
    stage.add_child(env)
    var cam=Camera3D.new()
    cam.projection=Camera3D.PROJECTION_ORTHOGONAL
    cam.keep_aspect=Camera3D.KEEP_HEIGHT
    stage.add_child(cam)
    cam.current=true
    root.msaa_3d=Viewport.MSAA_4X
    var resident=load("res://citizen.gd")
    var kit=load("res://workshop.gd").new()
    var sheet
    for i in people.size():
        var row=people[i]
        env.environment.background_color=Color(row[3])
        var live=resident.new()
        stage.add_child(live)
        live.dress(kit,row[0])
        var h=live.scale.y
        var extra=.146 if live.who in ["shopkeeper","poppy","hattie"] else 0.
        cam.size=(1.08+extra)*h
        cam.position=Vector3(0,(1.519+extra*.38)*h,5)
        live.rotation.y=row[2]
        live.pose(row[4],row[1])
        await process_frame
        await RenderingServer.frame_post_draw
        var view=root.get_texture().get_image()
        if not sheet:sheet=Image.create_empty(view.get_width()*3,view.get_height()*3,false,view.get_format())
        sheet.blit_rect(view,Rect2i(Vector2i.ZERO,view.get_size()),Vector2i(i%3,i/3)*view.get_size())
        stage.remove_child(live)
        live.free()
    var error=sheet.save_jpg(args[0],.973)
    print("Samplers ",people.size()," ",sheet.get_size()," ",error)
    stage.queue_free()
    await process_frame
    quit(error)
