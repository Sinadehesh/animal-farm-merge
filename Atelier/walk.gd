extends SceneTree
# Fixed-step live capture from a source project or a game pack. No file writes
# to a regular player profile. Supply an empty output folder after -- .
func _initialize():
    call_deferred("capture")
func capture():
    var game=load("res://main.tscn").instantiate()
    game.test_mode=true
    var silence=AudioStreamWAV.new()
    silence.data=PackedByteArray([0,0,0,0])
    game.get_node("Music").stream=silence
    root.add_child(game)
    current_scene=game
    var g=game.garden
    await process_frame
    game.start_tour()
    game.toggle_scenery()
    g.camera(false,true)
    var path=OS.get_cmdline_user_args()[0].path_join("")
    DirAccess.make_dir_recursive_absolute(path)
    var goal=g.along(.98)
    var crossed=false
    var peak=false
    var healthy=true
    for i in 144:
        if i==17:g.travel(g.clara,goal)
        if i==81:game.tour_toggle("sky")
        if i==103:game.tour_toggle("sky")
        if i==122:game.tour_toggle("rain")
        # Script the in-game camera and let the existing walker handle the deck.
        var k=smoothstep(3.,83.,float(i))
        g.yaw=-.49+.617*k
        g.elevation=.62-.092*sin(k*PI)
        g.zoom=16.56-3.72*sin(k*PI)
        if g.clara.rig.position.x>5.99:crossed=true
        if absf(g.clara.rig.position.x-4.2)<.18 and g.clara.rig.position.y>.347:peak=true
        await process_frame
        await RenderingServer.frame_post_draw
        var pic=root.get_texture().get_image()
        if pic.save_jpg(path.path_join("%04d.jpg"%i),.976)!=OK:healthy=false
        if i%24==0:print("Recorded ",i)
    print("Bridge crossing ",crossed," deck peak ",peak," frames written ",healthy)
    game.queue_free()
    await process_frame
    quit(int(not peak or not crossed or not healthy))
