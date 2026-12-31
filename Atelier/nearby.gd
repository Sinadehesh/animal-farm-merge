extends SceneTree
# Continuation of the character reel. Automated desktop replay of the game pack.
func _initialize():call_deferred("run")
func run():
    var destination=OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(destination)
    var game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    game.tick_left=3600.
    await process_frame
    var g=game.garden
    game.start_tour()
    game.toggle_scenery()
    g.inspect=true
    g.zoom=10.4
    g.elevation=.544
    g.yaw=.585
    g.camera(false,true)
    g.travel(g.clara,g.along(.98))
    var healthy=true
    for i in 108:
        if i==64:
            game.tour_close()
            while game.s.queue.size()>1:game.advance(0)
            if game.s.queue.is_empty() or game.s.queue.front()[0]!="mayor":healthy=false
            await process_frame
        if i<64:g.yaw=.585+.572*smoothstep(7.,64.,float(i))
        await process_frame
        await RenderingServer.frame_post_draw
        var pic=root.get_texture().get_image()
        if pic.save_jpg(destination.path_join("%04d.jpg"%i),.976)!=OK:healthy=false
        if i%24==0:print("Closer ",i)
    print("Story and close-up ",healthy)
    game.queue_free()
    await process_frame
    quit(0 if healthy else 1)
