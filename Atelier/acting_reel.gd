extends SceneTree
# Fixed-step screen capture. Each cut uses the existing controls and viewports.
var dest
var serial=0
var ok=true
func _initialize():call_deferred("run")
func frame():
    await process_frame
    await RenderingServer.frame_post_draw
    var image=root.get_texture().get_image()
    if image.save_jpg(dest.path_join("%04d.jpg"%serial),.981)!=OK:ok=false
    serial+=1
func run():
    dest=OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(dest)
    var game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    await process_frame
    game.tick_left=3600.
    var original=JSON.stringify(game.s)
    game.start_tour()
    game.show_cast()
    game.cast_close=false
    game.cast_mood=1
    game.select_cast(0)
    var view=game.cast_view
    game.toggle_cast_walk()
    await process_frame
    await process_frame
    for j in 43:
        view.turn=.635-TAU*smoothstep(1.,39.,float(j))
        if j==36:game.toggle_cast_walk()
        await frame()
    print("Clara ",serial)
    for data in [[3,0,[37,34,41,33]],[6,0,[33,29,30,39]],[7,2,[31,38]]]:
        game.select_cast(data[0])
        game.show_moment(true)
        for k in data[1]:game.step_moment(1)
        await process_frame
        await process_frame
        for line in data[2].size():
            if line>0:game.step_moment(1)
            for j in data[2][line]:await frame()
            print(game.moment[0]," ",serial)
        game.close_moment()
        await process_frame
    game.hide_cast()
    game.tour_close()
    if JSON.stringify(game.s)!=original:ok=false
    print("Recorded ",serial," frames. Save and writes ",ok)
    game.queue_free()
    await process_frame
    quit(0 if ok else 1)
