extends "res://tour_test.gd"
# Exercise story controls, camera, contact, calm mode and unchanged saves.
var count=0
var scenes=0
var max_error=.0
func inspect(view,who,what):
    verify(view!=null and view.live.who==who and view.sentence==what,"Speaker "+who)
    verify(view.players.size()==2 and view.players[0]!=view.players[1],"Separate actors")
    verify(view.camera.current and view.stage.own_world_3d,"Live stage")
    for p in view.players:
        verify(p.head.global_transform.is_finite() and p.head.get_node("Smile").visible,"Head "+p.who)
        for side in 2:
            verify(p.irises[side].scale.is_equal_approx(Vector3.ONE) and p.irises[side].visible==p.eyes[side].visible,"Independent iris "+p.who)
            verify(p.eye_window[side].z>.03 and p.eye_window[side].z<1.11,"Lid bounds "+p.who)
    count+=1
func inspect_hand(view):
    verify(view.prop and view.prop.visible and view.prop.global_position.is_finite(),"One visible prop")
    verify(maxf(view.contact[0],view.contact[1])>.997,"Held throughout the pass")
    for i in 2:
        if view.contact[i]>.9999:
            var palm=view.players[i].hands[1-i]
            var err=palm.global_position.distance_to(view.wrists[i])
            max_error=maxf(max_error,err)
            verify(err<.026,"Reach "+view.item+" "+str(err))
func run():
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    await wait(.35)
    game.tick_left=3600.
    var original=JSON.stringify(game.s)
    await tap(96,45)
    var g=game.garden
    for z in game.tour_list():
        game.tour_id=z
        g.restored=true
        game.draw_all()
        for stage in [1,0]:
            if stage==0:game.tour_toggle("restore")
            var group=g.neighborhood.cast
            var lines=g.neighborhood.place[4 if stage==1 else 3]
            await tap(90,190)
            verify(game.moment.size()==4 and game.scene_view,"Story control "+z)
            if not game.scene_view:quit(1);return
            var view=game.scene_view
            inspect(view,str(group[0].name),lines[0])
            await tap(1011,693)
            inspect(view,str(group[1].name),lines[1])
            verify(view==game.scene_view and view.current==1,"Keep actors for reply")
            await tap(202,693)
            verify(view.serial==3 and view.current==0,"Previous")
            await tap(202,693)
            verify(view.serial==4 and view.current==0,"Replay")
            await tap(1141,59)
            verify(game.moment.is_empty() and not game.scene_view and g.restored==(stage==1) and g.can_process(),"Return "+z)
        print("ACTED ",z," OK")
        g.restored=true
    game.tour_id="barnyard"
    g.tour_sky=3
    g.tour_rain=true
    game.draw_all()
    game.show_moment(false)
    verify(game.scene_view.lighting>.6 and game.scene_view.wet,"Night and weather")
    game.close_moment()
    game.show_cast()
    var objects={}
    for i in 9:
        game.select_cast(i)
        await tap(521,268)
        var v=game.scene_view
        if not v:verify(false,"My story button");quit(1);return
        var episode=game.moment
        var code=game.RESIDENTS[i]
        var plan=game.Scenes.PROPS[code]
        verify(v.item==plan[0],"Correct object "+code)
        objects[v.item]=true
        v.set_process(false)
        var last_index=v.holder_index
        var transferred=false
        for line in 4:
            if line>0:game.step_moment(1)
            var speech=episode[3][line]
            inspect(v,episode[1+speech[0]],speech[1])
            var shared=false
            for sample in 34:
                v.update_cast(1./30.)
                inspect_hand(v)
                if minf(v.contact[0],v.contact[1])>.97:shared=true
            if last_index!=v.holder_index:
                # Reversing while two hands meet must never teleport the object.
                game.step_moment(-1)
                v.update_cast(.55)
                var middle=v.prop.position
                game.step_moment(1)
                verify(middle.distance_to(v.prop.position)<.0001,"Interrupted pass "+code)
                v.update_cast(.327)
                middle=v.prop.position
                game.step_moment(0)
                verify(middle.distance_to(v.prop.position)<.0001,"Replay during transfer "+code)
                v.update_cast(1.05)
                inspect_hand(v)
                transferred=true
                verify(shared,"Both hands meet "+code)
            verify(v.holder_index==plan[1+line] and v.contact[v.holder_index]>.999,"Transfer complete "+code)
            last_index=v.holder_index
        verify(transferred,"Performed "+code)
        game.step_moment(-1)
        game.step_moment(1)
        game.step_moment(-1)
        game.step_moment(1)
        v.update_cast(.986)
        inspect_hand(v)
        game.step_moment(1)
        verify(game.cast_open and game.cast_view.live.who==code and not game.moment,"Same resident "+code)
        scenes+=1
    verify(objects.size()==9,"Distinct props")
    game.hide_cast()
    game.tour_close()
    verify(JSON.stringify(game.s)==original,"No progress change")
    var was=game.s.queue
    var prev=game.s.calm
    var had_lite=game.s.has("lite")
    var lite=game.s.get("lite",false)
    game.s.calm=true
    game.s.lite=true
    game.start_tour()
    game.show_cast()
    game.select_cast(3)
    game.show_moment(true)
    var quiet=game.scene_view
    verify(not quiet.is_processing() and quiet.stage.size.x<1000,"Reduced motion and Light")
    var fixed=quiet.live.head.global_transform
    await wait(.28)
    verify(quiet.live.head.global_transform.is_equal_approx(fixed),"Motion stopped")
    game.step_moment(1)
    game.step_moment(1)
    verify(quiet.contact[1]>.99 and quiet.passing==1.,"Instant handoff")
    game.back()
    game.back()
    game.back()
    game.s.lite=lite
    if not had_lite:game.s.erase("lite")
    game.s.calm=prev
    game.s.queue=[["mayor","Clara? Every key on this hook needs a family back.","I’ll help.",null,"calm"]]
    game.draw_all()
    verify(game.scene_view and game.scene_view.item=="HouseKey" and game.scene_view.current==1,"Opening key")
    game.s.queue=[["note","Found under a board."]]
    game.draw_all()
    verify(not game.scene_view,"Preserve letter")
    game.s.queue=was
    game.draw_all()
    verify(JSON.stringify(game.s)==original,"Restored state")
    print("ACTING ",count," lines, ",scenes," personal stories, maximum reach error ",max_error,", failed ",failed)
    game.queue_free()
    await process_frame
    quit(int(failed))
