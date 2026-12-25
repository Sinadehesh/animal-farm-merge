extends "res://world_test.gd"
func run():
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    # Screenshots only. Avoid loading the soundtrack on a dummy audio device.
    var silence=AudioStreamWAV.new()
    silence.data=PackedByteArray([0,0,0,0])
    game.get_node("Music").stream=silence
    root.add_child(game)
    current_scene=game
    g=game.garden
    await wait(.22)
    await tap(117,41)
    var path=ProjectSettings.globalize_path("res://../review/")
    DirAccess.make_dir_recursive_absolute(path)
    for z in OS.get_cmdline_user_args():
        await visit(z)
        for i in [0,2,4,5]:
            if i==5:
                game.tour_toggle("sky")
                game.tour_toggle("sky")
                game.tour_toggle("rain")
                g.travel(g.clara,g.walks[1][-1])
            else:
                g.set_stage(g.sections.groups.size() if i==4 else i)
            await wait(.93)
            await RenderingServer.frame_post_draw
            verify(root.get_texture().get_image().save_png(path+z+str(i)+".png")==OK,"capture")
    for player in [game.get_node("Music"),game.get_node("Effects"),g.sound_floor]:
        player.stop()
        player.stream=null
    g.clara.stop()
    game.queue_free()
    await process_frame
    await wait(.7)
    quit(int(failed))
