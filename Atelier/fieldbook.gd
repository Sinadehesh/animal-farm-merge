extends SceneTree
# Automated in-engine camera review. Run on a separate test profile.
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
    if not OS.get_cmdline_user_args().has("--hud"):game.toggle_scenery()
    var args=OS.get_cmdline_user_args()
    var path=args[0]
    DirAccess.make_dir_recursive_absolute(path)
    var scenes=game.tour_list()
    var modes=args[1].split(",")
    for z in scenes:
        if args.size()>(3 if args.has("--hud") else 2) and not args.has(z):continue
        game.tour_id=z
        g.tour_sky=1
        g.tour_rain=false
        g.restored=true
        game.draw_all()
        g.camera(false,true)
        for mode in modes:
            if mode=="arrival":g.set_stage(0)
            if mode=="mid":g.set_stage(maxi(1,floori(g.sections.groups.size()*.53)))
            if mode=="done":g.set_stage(g.sections.groups.size())
            if mode=="rain":
                g.tour_sky=3
                g.tour_rain=z!="bigbarn"
                g.set_sky()
            if mode=="lite" and not game.s.get("lite",false):game.setting("lite")
            g.island.first=true
            g.island.sky(g.tour_sky,g.tour_rain,1.)
            g.camera(false,true)
            for i in (4 if modes.size()>1 else 2):await process_frame
            await RenderingServer.frame_post_draw
            var pic=root.get_texture().get_image()
            print(z," ",mode," ",pic.get_size()," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
            if pic.save_jpg(path.path_join(z+"-"+mode+".jpg"),.97)!=OK:
                quit(1)
                return
    game.queue_free()
    await process_frame
    quit()
