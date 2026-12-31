extends SceneTree
# Automated tap, drag, repair, crossing and weather checks for the native scene.
var game
var failed := false
func _initialize():
    call_deferred("check")

func verify(ok: bool, message: String):
    if not ok:
        failed=true
        push_error(message)

func snapshot(name: String):
    if DisplayServer.get_name() == "headless": return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("user://"+name+".png")
    print(ProjectSettings.globalize_path("user://"+name+".png"))

func click(at: Vector2, dest := Vector2(-1,-1)):
    var down := InputEventMouseButton.new()
    down.position=at
    down.global_position=at
    down.button_index=MOUSE_BUTTON_LEFT
    down.button_mask=MOUSE_BUTTON_MASK_LEFT
    down.pressed=true
    root.push_input(down,true)
    await process_frame
    if dest.x>=0:
        for i in range(1,12):
            var motion := InputEventMouseMotion.new()
            motion.position=at.lerp(dest,i/11.0)+Vector2(0,-29*sin(PI*i/11.0))
            motion.global_position=motion.position
            motion.button_mask=MOUSE_BUTTON_MASK_LEFT
            root.push_input(motion,true)
            await process_frame
    var up:=down.duplicate()
    if dest.x>=0:
        up.position=dest
        up.global_position=dest
    up.pressed=false
    up.button_mask=0
    root.push_input(up,true)
    await process_frame

func spot(i):
    return Vector2(807+80*(i%6),115+80*floori(i/6.0))
func wait(t):
    await create_timer(t).timeout
func check():
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    var m=game.m
    var s=m.s
    await wait(.5)
    await snapshot("introduction")
    await click(Vector2(1160,52))
    await wait(.75)
    verify(game.split,"Open the board")
    await snapshot("board")
    await click(spot(0))
    await wait(.45)
    await click(spot(0))
    await wait(.65)
    await click(spot(3),spot(5))
    await wait(.7)
    await snapshot("egg")
    await click(spot(5),spot(13))
    await wait(.75)
    verify(m.ready("barn1"),"First crate")
    await snapshot("opened")
    await click(Vector2(570,731))
    await wait(1.7)
    await snapshot("work")
    for tick in 95:
        if m.s.done.has("barn1"):break
        await process_frame
    await wait(.35)
    verify(m.s.done.has("barn1"),"Repair was saved")
    await snapshot("dialog")
    for j in 4:
        await wait(1.7)
        await click(Vector2(974,703))
    await wait(2.5)
    await snapshot("map")
    if OS.get_cmdline_user_args().has("movie"):
        game.setting("light")
        game.setting("light")
        await wait(1.5)
        game.setting("light")
        game.s.weather=2
        game.draw_all()
        await click(Vector2(840,531))
        await wait(2.8)
        game.get_node("Music").stop()
        game.get_node("Effects").stop()
        await wait(.32)
        quit(int(failed))
        return
    verify(game.overlay=="","Return to map")
    for name in ["map","settings","market","jobs","gifts","bag","journal","boards","orders"]:
        game.open(name)
        await process_frame
        await snapshot("popup-"+name)
        if name in ["market","gifts","journal"]:
            for tab in [1,2]:
                game.open(name,tab)
                await process_frame
                await snapshot(name+str(tab))
    game.open("")
    game.start_board("barn")
    game.open("recipe")
    await snapshot("how")
    game.open("")
    await click(spot(13),spot(9))
    verify(m.ready("barn2"),"chicken")
    game.action("barn2")
    for tick in 60:
        if not game.garden.busy:break
        await wait(.10)
    verify(not game.garden.busy and s.done.has("barn2"),"weeds")
    game.s.queue=[]
    game.open("")
    game.s.level=25
    game.s.guides=11
    game.s.manual=7
    for land in game.db.areas:
        s.owned[land]=true
        game.start_board(land)
        verify(game.slots.size()==48,"board ready "+land)
        for i in [0,1,2]:game.produce(i)
        await process_frame
        print("BOARD ",land," OK")
    game.start_board("fair")
    game.produce(0)
    await process_frame
    game.split=false
    game.s.light=3
    game.s.weather=2
    for z in game.garden.layouts.keys():
        game.s.zone=z
        game.s.focus=""
        game.draw_all()
        await process_frame
        verify(game.garden.graph.get_point_count()>10,"road "+z)
        if z in ["barnyard","town","greenhouse","lilypond","henhouse"]:
            await wait(.8)
            await snapshot("night-"+z)
        for id in game.m.by_zone.get(z,[]):
            game.m.s.done[id]=true
        game.garden.props()
        await process_frame
        print("PLOT ",z," OK")
    game.s.queue=game.db.chapters[3].scene.duplicate(true)
    game.s.queue=game.s.queue.slice(4)
    game.open("story")
    await snapshot("guess")
    game.advance(3)
    verify(s.guess=="marigold","guess")
    print("END fatal=",failed)
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    await wait(.35)
    quit(int(failed))
