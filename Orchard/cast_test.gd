extends "res://tour_test.gd"
# Exercise the same controls as the published game. Optional argument is a
# capture folder, only used when a real display is available.
var folder=""
func capture(name):
    if folder=="" or DisplayServer.get_name()=="headless":return
    await process_frame
    await RenderingServer.frame_post_draw
    var image=root.get_texture().get_image()
    verify(image.save_png(folder.path_join(name+".png"))==OK,"write "+name)
func run():
    var args=OS.get_cmdline_user_args()
    if args.size():
        folder=args[0]
        DirAccess.make_dir_recursive_absolute(folder)
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    await wait(.39)
    # Hold the recharge clock constant while rendering slow frames.
    # This leaves the entire state comparison in force.
    game.tick_left=3600.
    var state=JSON.stringify(game.s)
    await tap(117,41)
    await wait(.16)
    await capture("tour")
    await tap(86,128)
    verify(game.cast_open,"Cast button")
    if not game.cast_open:quit(1);return
    verify(not game.garden.model3d.visible and not game.garden.can_process(),"Garden suspended")
    var site=game.tour_id
    await wait(.2)
    await capture("clara")
    var first=game.cast_view
    await tap(522,198)
    verify(game.cast_walk and first.walking and game.refs.walk.text=="Pose","Walk control")
    await wait(.463)
    var boot=first.live.boots[0].global_position
    await wait(.202)
    verify(boot.distance_to(first.live.boots[0].global_position)>.034,"Stride advances")
    await capture("walk")
    await tap(522,198)
    verify(not first.walking and game.refs.walk.text=="Walk","Pose control")
    var angle=first.turn
    var down=InputEventMouseButton.new()
    down.position=Vector2(807,330)
    down.button_index=MOUSE_BUTTON_LEFT
    down.pressed=true
    root.push_input(down,true)
    var slide=InputEventMouseMotion.new()
    slide.position=Vector2(898,330)
    slide.relative=Vector2(91,0)
    slide.button_mask=MOUSE_BUTTON_MASK_LEFT
    root.push_input(slide,true)
    down.pressed=false
    root.push_input(down,true)
    await process_frame
    verify(abs(first.turn-angle)>.6,"Rotate resident")
    await tap(1140,66)
    verify(first.near,"Close up")
    await capture("profile")
    await tap(1068,737)
    verify(first.feeling=="think","Mood button")
    await wait(.4)
    var names={}
    var greetings={}
    for i in game.RESIDENTS.size():
        await tap(83+i%3*125,222+floori(i/3.)*172)
        var v=game.cast_view
        var live=v.live
        var who=game.RESIDENTS[i]
        verify(live.who==who,"Cast identity "+who)
        verify(live.head.has_node("Visage") and live.head.has_node("Mane"),"Face "+who)
        verify(live.cloth.size()>=2,"Continuous cloth "+who)
        verify(live.eyes.size()==2 and live.brows.size()==2 and live.lips.get_blend_shape_count()==5 and live.keys.size()==5,"Expressions "+who)
        verify(live.hands.size()==2 and live.elbows.size()==2 and live.calves.size()==2,"Rig "+who)
        verify((live.hair_tail!=null)==(who in ["finn","clara"]),"Plait "+who)
        verify(ResourceLoader.exists("res://"+game.art.portraits[who]),"Menu art "+who)
        names[live.head.get_node("Visage").mesh.resource_path]=true
        for mood in live.EMOTIONS:
            live.pose(1.0,mood,false,true)
            for side in 2:
                verify(live.hands[side].global_position.is_finite() and live.grip[side].x>=0. and live.grip[side].x<=1.,"Hand "+who+" "+mood)
            if mood=="think":
                var goal=live.trunk.to_local(live.hands[1].global_position)
                verify(abs(goal.x-.087)<.003 and abs(goal.z-.251)<.003 and live.grip[1].y>.96,"Thoughtful gesture "+who)
            if mood=="happy":
                greetings[live.trunk.to_local(live.hands[1].global_position).snapped(Vector3.ONE*.025)]=true
            var total=.0
            for key in live.keys:
                var weight=live.lips.get_blend_shape_value(live.keys[key])
                verify(weight>=.0 and weight<=1.0001,"Bounded "+key)
                total+=weight
            verify(total<=1.001 and live.lips.visible,"Blend "+who+" "+mood)
            var expected={"happy":"Grin","surprised":"Oh","angry":"Worry","sad":"Worry","scared":"Oh"}.get(mood,"Rest")
            verify(live.playing==expected,"Mood "+mood)
            if expected!="Rest":
                verify(live.lips.get_blend_shape_value(live.keys[expected])>.6,"Shape "+expected)
        var span=live.script_line("Mona opens a window.")
        var peaks={"Oh":.0,"Beam":.0,"Talk":.0}
        for tick in ceili(30*span):
            live.pose(tick/30.,"calm",true)
            for key in peaks:
                peaks[key]=maxf(peaks[key],live.lips.get_blend_shape_value(live.keys[key]))
        for key in peaks:verify(peaks[key]>.256,"Letter animation "+key+" "+who)
        live.pose(.539,"calm")
        verify(live.eyes[0].scale.y<.1 and live.lashes[0].visible and not live.eyes[0].visible,"Blink "+who)
        live.pose(.1,"sly")
        verify(live.lashes[1].visible and live.eyes[0].visible and not live.eyes[1].visible,"Wink "+who)
        live.pose(1.67,"think")
        var focus=live.irises[0].rotation
        live.pose(1.67,"sad")
        verify(not focus.is_equal_approx(live.irises[0].rotation),"Eye direction "+who)
        live.pose(.539,"calm",false,true)
        verify(live.eyes[0].scale.y>.9,"Quiet "+who)
        for key in live.keys:verify(live.lips.get_blend_shape_value(live.keys[key])<.001,"Silent "+who)
        live.try_stride(1.,"calm",true)
        var frozen=live.boots[0].global_transform
        live.try_stride(2.,"calm",true)
        verify(frozen.is_equal_approx(live.boots[0].global_transform),"Quiet stride "+who)
        for tick in 32:
            live.try_stride(tick/16.,"happy",false)
            for foot in 2:
                verify(live.boots[foot].global_position.is_finite() and live.calves[foot].rotation.x>=0.,"Stride "+who)
        v.apply_pose()
        game.cast_mood=[2,1,3,1,4,0,8,2,5][i]
        game.cycle_mood(0)
        if folder:
            await wait(.46)
            await capture(who+"-close")
    verify(greetings.size()==9,"Distinct greeting positions "+str(greetings.size()))
    verify(names.size()==9,"Nine separate faces "+str(names.size()))
    await tap(522,198)
    await tap(1220,386)
    verify(game.cast_view.walking and game.cast_view.near,"Keep motion and lens")
    verify(game.cast_view.live.who=="clara","Wrap forward")
    await tap(487,386)
    verify(game.cast_view.live.who=="crane","Wrap back")
    await tap(171,730)
    verify(not game.cast_open and not game.cast_walk and game.tour_id==site,"Return to tour")
    verify(game.garden.model3d.visible and game.garden.can_process(),"Garden resumed")
    game.tour_close()
    verify(JSON.stringify(game.s)==state,"No changes to actual campaign")
    var quiet=game.s.calm
    var lines=game.s.queue
    for i in game.RESIDENTS.size():
        var id=game.RESIDENTS[i]
        game.s.calm=i%2==1
        game.s.queue=[[id,"Every key on this hook needs a family back.","Continue",null,"happy"]]
        game.draw_all()
        await process_frame
        var dialog=game.modal.find_child("LivePortrait",true,false)
        verify(dialog!=null and dialog.live.who==id and dialog.is_processing()!=game.s.calm,"Live portrait and reduce motion "+id)
        if folder and i==0:
            await wait(.21)
            await capture("dialogue")
    game.s.queue=[["note","On the back of the old map.","Continue",null,"iron"]]
    game.draw_all()
    verify(not game.modal.find_child("LivePortrait",true,false),"Letter art preserved")
    game.s.queue=lines
    game.s.calm=quiet
    game.draw_all()
    verify(JSON.stringify(game.s)==state,"Save compatibility")
    game.queue_free()
    await process_frame
    print("CAST 9 characters, 81 poses, 9 conversations, speech shapes, stride, touch, rotation and return. Errors ",failed)
    quit(1 if failed else 0)
