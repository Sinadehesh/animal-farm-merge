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
    var snapshot=JSON.stringify(game.s)
    var capture=DisplayServer.get_name()!="headless"
    for z in OS.get_cmdline_user_args():
        if z not in game.tour_list():
            verify(false,"Unknown area "+z)
            continue
        await visit(z)
        for i in [0,2,4,5]:
            # Use live controls so the HUD and repair mask change together.
            if i==0 or i==4:
                await tap(785,737)
                verify(g.stage==-1 and g.restored==(i==4),"Restore toggle "+z)
            elif i==2:
                await tap(932,50)
                await tap(932,50)
                verify(not game.replaying and g.stage==0,"Pause "+z)
                for n in mini(2,g.sections.groups.size()-1):
                    game.advance_replay()
            else:
                await tap(394,737)
                await tap(394,737)
                if z!="bigbarn":await tap(550,737)
                verify(g.tour_sky==3 and g.tour_rain==(z!="bigbarn"),"Weather "+z)
                g.travel(g.clara,g.walks[1][-1])
            await wait(.93)
            var captions=[]
            for label in game.hud.find_children("*","Label",true,false):
                if label.is_visible_in_tree():captions.append(label.text)
            var expected="Show before" if i>=4 else "Show restored"
            verify(expected in captions and g.scene_id==z,"Displayed controls "+z+" "+str(i))
            if capture:
                await RenderingServer.frame_post_draw
                var image=root.get_texture().get_image()
                verify(image!=null and not image.is_empty() and image.save_png(path+z+str(i)+".png")==OK,"capture "+z)
        print("Verified controls ",z," capture=",capture)
    verify(JSON.stringify(game.s)==snapshot,"Review changed campaign")
    for player in [game.get_node("Music"),game.get_node("Effects"),g.sound_floor]:
        player.stop()
        player.stream=null
    g.clara.stop()
    game.queue_free()
    await process_frame
    await wait(.7)
    quit(int(failed))
