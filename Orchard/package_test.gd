extends SceneTree
# Run as an external script with --main-pack in an isolated data directory.
var failures=[]
func require(ok,where):
    if not ok:
        failures.append(where)
        push_error(where)
func _initialize():
    call_deferred("exercise")
func exercise():
    var game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    await process_frame
    var g=game.garden
    var snapshot=JSON.stringify(game.s)
    game.start_tour()
    game.show_cast()
    for i in game.RESIDENTS.size():
        game.select_cast(i)
        var v=game.cast_view
        require(v.live.who==game.RESIDENTS[i] and v.live.cloth.size()>=2,"Bundled character "+str(i))
        require(v.live.keys.size()==5 and v.live.lips.get_blend_shape_count()==5,"Bundled smile "+str(i))
        game.toggle_cast_walk()
        require(v.walking,"Bundled walk "+str(i))
        game.cycle_mood(1)
        await process_frame
        game.toggle_cast_walk()
        await process_frame
        game.show_moment(true)
        require(game.scene_view.item==game.Scenes.PROPS[game.RESIDENTS[i]][0] and game.scene_view.prop.mesh.get_surface_count()>0,"Packed keepsake "+str(i))
        for n in 3:
            game.step_moment(1)
            game.scene_view.update_cast(1.02)
        game.close_moment()
    game.hide_cast()
    require(game.garden.model3d.visible,"Cast return")
    var total=0
    var stages=0
    var places=game.tour_list()
    require(places.size()==20,"19 restoration areas and the Market")
    for area in places:
        require(g.scene_id==area and g.preview,"Location "+area)
        game.show_moment(false)
        require(game.scene_view.players.size()==2,"Dialogue at "+area)
        game.step_moment(1)
        game.close_moment()
        require(g.island.shared_jobs.is_empty(),"Shared "+area)
        var island=g.island
        var custom=island.building if area=="barnyard" else island.world.find_child("Vale_*",true,false)
        require(custom!=null and custom.is_visible_in_tree(),"Loaded architecture "+area)
        require(g.clara.rig.head.has_node("Visage") and g.clara.rig.head.get_node("Visage").mesh.get_surface_count()>0,"Loaded rig "+area)
        game.toggle_replay()
        require(g.stage==0 and not g.restored,"Arrival "+area)
        total+=g.sections.ids.size()
        for i in g.sections.groups.size():
            game.advance_replay()
            await process_frame
            require(g.stage==i+1,"Replay "+area)
            stages+=1
        require(g.restored and not g.last_mask.has(0),"Unfinished "+area)
        game.advance_replay()
        game.tour_step(1)
        await process_frame
    require(stages==81 and total==499,"Tour totals")
    game.tour_close()
    require(JSON.stringify(game.s)==snapshot,"Campaign changed")
    print("PACKED TOUR ",places.size()," places, ",total," changes, ",stages," stages, errors=",failures.size())
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    g.sound_floor.stop()
    game.queue_free()
    await process_frame
    quit(int(not failures.is_empty()))
