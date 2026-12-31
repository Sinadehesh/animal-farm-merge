extends SceneTree
# Diagnostic capture of actual character performances in a non-saving profile.
func _initialize():call_deferred("run")
var game
var target=""
var shot=0
func snap(label):
    await process_frame
    await process_frame
    await RenderingServer.frame_post_draw
    var image=root.get_texture().get_image()
    var path=target.path_join("%02d-%s.jpg"%[shot,label])
    assert(image.save_jpg(path,.969)==OK)
    print("Exposure ",shot," ",label)
    shot+=1
func run():
    var args=OS.get_cmdline_user_args()
    target=args[0]
    DirAccess.make_dir_recursive_absolute(target)
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    game.tick_left=3600.
    await process_frame
    while game.s.queue.size()>1:game.advance(0)
    await process_frame
    await snap("opening")
    game.start_tour()
    game.show_moment(false)
    await process_frame
    await snap("barnyard")
    game.step_moment(1)
    await create_timer(.515).timeout
    await snap("reply")
    game.close_moment()
    game.show_cast()
    for i in [3,0,1,2,4,5,6,7,8]:
        game.select_cast(i)
        game.show_moment(true)
        await process_frame
        await snap(game.RESIDENTS[i])
        game.step_moment(1)
        await create_timer(.48).timeout
        await snap(game.RESIDENTS[i]+"-answer")
        game.step_moment(1)
        await create_timer(.48).timeout
        await snap(game.RESIDENTS[i]+"-third")
        game.step_moment(1)
        await create_timer(.48).timeout
        await snap(game.RESIDENTS[i]+"-fourth")
        game.close_moment()
    game.hide_cast()
    game.garden.tour_sky=3
    game.garden.tour_rain=true
    game.draw_all()
    game.show_moment(false)
    await snap("dusk")
    game.close_moment()
    game.s.lite=true
    game.s.calm=true
    game.garden.tour_sky=1
    game.draw_all()
    game.show_moment(false)
    await snap("light")
    game.close_moment()
    game.tour_close()
    game.queue_free()
    await process_frame
    quit()
