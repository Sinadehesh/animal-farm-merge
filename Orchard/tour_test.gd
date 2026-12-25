extends SceneTree
# Automated tour checks and optional real-time scene capture.
var game
var failed=false
var movie=false
func _initialize():
    call_deferred("run")
func verify(value,msg):
    if not value:
        failed=true
        push_error(msg)
func wait(t):
    await create_timer(t).timeout
func tap(x,y):
    var down=InputEventMouseButton.new()
    down.position=Vector2(x,y)
    down.global_position=down.position
    down.button_index=MOUSE_BUTTON_LEFT
    down.pressed=true
    root.push_input(down,true)
    await process_frame
    var up=down.duplicate()
    up.pressed=false
    root.push_input(up,true)
    await process_frame
func snap(label):
    if movie or DisplayServer.get_name()=="headless":return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("user://bloom-"+label+".png")
func run():
    movie=OS.get_cmdline_user_args().has("movie")
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    var garden=game.garden
    await wait(.35)
    if movie:
        await tap(1160,52)
        await wait(.55)
        for pos in [[807,115],[807,115],[1047,115],[1207,115],[1207,115],[887,275]]:
            await tap(pos[0],pos[1])
            await wait(.43)
        await wait(.5)
        await tap(570,731)
        await wait(3.55)
        verify(game.s.done.has("barn1"),"movie opening")
        for i in 4:
            await wait(1.0)
            await tap(975,701)
        await wait(.85)
        await tap(60,160)
        await wait(.72)
        await tap(889,85)
    else:
        await tap(117,41)
    verify(garden.preview,"enter the tour")
    if not garden.preview:quit(1);return
    var state=JSON.stringify(game.s)
    var sites=0
    var decorations=0
    var locations=game.tour_list()
    verify(locations.size()==20,"all locations")
    for z in locations:
        verify(game.tour_id==z and garden.scene_id==z,"displayed "+z)
        var g=garden.graph
        for n in g.get_point_ids():
            verify(g.get_id_path(0,n).size()>0,"walkable "+z)
        for id in garden.layout.sites:
            verify(game.m.place(id)==z,"job in correct area "+id)
            sites+=1
        decorations+=garden.island.built.size()
        if movie:
            if z in ["meadow","muddyshore","rosearch"]:await tap(394,730)
            if z in ["windmill","lilypond","greenhouse"]:await tap(394,730)
            if z in ["leafpiles","boatdock","market"]:await tap(394,730)
            if z in ["leafpiles","compostbins","muddyshore","lilypond"]:await tap(539,730)
            if z in ["barnyard","town"]:
                await tap(765,730)
                await wait(1.12)
                await tap(765,730)
            garden.travel(garden.clara,garden.along(.67))
            await wait(2.44 if z in ["barnyard","town","lilypond","greenhouse","market"] else 1.65)
        else:
            await wait(.16)
            await snap(z)
            if z!="market":
                await tap(765,730)
                verify(not garden.restored,"before "+z)
                if z in ["town","barnyard","greenhouse"]:
                    await wait(.68)
                    await snap("before-"+z)
                await tap(765,730)
                verify(garden.restored,"after "+z)
            game.tour_toggle("sky")
            game.tour_toggle("sky")
            game.tour_toggle("rain")
            verify(garden.light==3 and garden.rain==(z!="bigbarn"),"night and rain "+z)
            if z in ["lilypond","town","bigbarn","mushrooms"]:
                await wait(.9)
                await snap("night-"+z)
            game.tour_toggle("rain")
            game.tour_toggle("sky")
            garden.travel(garden.clara,garden.along(.78))
            await process_frame
        print("TOUR ",z," OK")
        if z!="market" or not movie:await tap(1046,735)
    verify(sites==494 and decorations==499,"landmark coverage")
    verify(JSON.stringify(game.s)==state,"tour changed campaign")
    if not movie:
        verify(game.tour_id=="barnyard","tour loops")
        await tap(213,732)
        verify(game.tour_id=="market","previous")
        await tap(1128,54)
        verify(not garden.preview and game.overlay=="story" and garden.scene_id=="barnyard","restore introduction")
        await tap(1160,52)
        await tap(60,160)
        await snap("map")
        await tap(889,85)
        verify(garden.preview,"enter tour from map")
        game.back()
        verify(game.split and not garden.preview and game.overlay=="map","back to map")
        game.back()
        verify(game.overlay=="" and game.split,"board restored")
    print("SITES ",sites," 3D JOBS ",decorations," END fatal=",failed)
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    await wait(.34)
    quit(int(failed))
