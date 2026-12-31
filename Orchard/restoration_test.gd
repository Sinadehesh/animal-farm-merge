extends "res://tour_test.gd"
# Run in a temporary game, preserving both the actual save and its backup.
var garden
var shot_mode=false

func capture(z):
    if not shot_mode:return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("user://stage-"+z+".png")

func run():
    var args=OS.get_cmdline_user_args()
    movie=args.has("demo")
    shot_mode=args.has("shots") and DisplayServer.get_name()!="headless"
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    garden=game.garden
    await wait(.24)
    if movie:
        await record_demo()
    else:
        await validate()
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    await wait(.35)
    print("END fatal=",failed)
    quit(int(failed))

func record_demo():
    await tap(117,41)
    verify(garden.preview,"intro to tour")
    for area in ["barnyard","windmill","lilypond","greenhouse","mushrooms","town","market"]:
        game.tour_id=area
        garden.restored=false
        if area=="mushrooms" or area=="town":garden.tour_sky=3
        else:garden.tour_sky=1
        game.draw_all()
        await wait(.42)
        if area in ["barnyard","windmill","lilypond","town"]:
            await tap(927,47)
            verify(game.replaying,"replay "+area)
            await wait(1.05)
            for frame in 64:
                if not game.replaying:break
                await wait(.2)
            verify(not game.replaying,"replay end "+area)
            await wait(.45)
        else:
            await wait(.87)
            await tap(781,732)
            await wait(1.95)
        verify(garden.restored,"final "+area)
        print("DEMO ",area)

func storeroom_scenery(garden):
    # Compare against Vale, excluding every resident and every held tool.
    # Procedural primitives and imported geometry use different render paths.
    var pieces=0
    var triangles=0
    for part in garden.model3d.find_children("*","GeometryInstance3D",true,false):
        var resident=false
        for member in garden.island.bodies:
            if member.is_ancestor_of(part):resident=true
        if resident:continue
        if part is MultiMeshInstance3D:pieces+=part.multimesh.instance_count
        elif part is MeshInstance3D:
            for i in part.mesh.get_surface_count():
                var surf=part.mesh.surface_get_arrays(i)
                var indices=surf[Mesh.ARRAY_INDEX]
                triangles+=(indices.size() if indices else surf[Mesh.ARRAY_VERTEX].size())/3
    verify(pieces>=907 and triangles>=11838,"Storeroom geometry without residents")
    print("STOREROOM scenery ",pieces," model triangles ",triangles)

func validate():
    var original=JSON.stringify(game.s)
    await tap(117,41)
    verify(garden.preview,"intro to tour")
    var stages=0
    var all_jobs={}
    var previous=Time.get_ticks_msec()
    for z in game.tour_list():
        game.tour_id=z
        garden.restored=false
        game.draw_all()
        var section=garden.sections
        var build_ms=Time.get_ticks_msec()-previous
        verify(section.ids.size()==garden.island.built.size(),"coverage "+z)
        verify(is_instance_valid(garden.model3d) and garden.island.count>1000,"3D scenery "+z)
        if z=="bigbarn":storeroom_scenery(garden)
        var covered=0
        for i in section.ids.size():
            var id=section.ids[i]
            verify(garden.island.built.has(id) and garden.island.built[id].size()>0,"empty section "+id)
            verify(not all_jobs.has(id),"duplicate "+id)
            all_jobs[id]=true
            covered+=1
            verify(garden.blocked(garden.work_position(id))=="","inaccessible "+id)
        verify(covered==section.ids.size(),"total area "+z)
        if z=="barnyard":verify(garden.blocked(garden.along(.98))!="","bridge blocked")
        if z=="muddyshore":verify(garden.blocked(garden.vector([34,33]))!="","jetty blocked")
        await tap(923,46)
        verify(game.replaying and garden.stage==0,"start replay "+z)
        if z=="barnyard":
            await tap(923,46)
            await wait(1.6)
            verify(garden.stage==0 and not game.replaying,"pause between steps")
            await tap(923,46)
        await capture(z+"0")
        for i in section.groups.size():
            var old=garden.last_mask.duplicate()
            game.advance_replay()
            await process_frame
            verify(old!=garden.last_mask,"new region "+z+str(i))
            verify(garden.stage==i+1,"step "+z)
            for id in section.ids:
                for record in garden.island.built[id]:
                    verify(record[0].visible==(garden.done(id)==record[1]),"mesh state "+id)
            stages+=1
            if shot_mode and (i==0 or i==section.groups.size()-1 or z in ["barnyard","windmill","lilypond","rosearch","town"]):
                await wait(.75)
                await capture(z+str(i+1))
        verify(garden.restored and not garden.last_mask.has(0),"all repaired "+z)
        if z=="barnyard":verify(garden.blocked(garden.along(.98))=="","bridge opens")
        if z=="muddyshore":verify(garden.blocked(garden.vector([34,33]))=="","jetty opens")
        if z=="windmill":
            var start=garden.rotor.rotation
            await wait(.25)
            verify(start!=garden.rotor.rotation,"sails moving")
        game.advance_replay()
        verify(not game.replaying,"automatic stop")
        print("RESTORED ",z,"  jobs ",section.ids.size(),"  build ms ",build_ms)
        previous=Time.get_ticks_msec()
    verify(stages==81 and all_jobs.size()==499,"job count")
    verify(JSON.stringify(game.s)==original,"tour changed campaign")
    game.tour_id="barnyard"
    game.draw_all()
    game.toggle_replay()
    game.tour_step(1)
    verify(not game.replaying and garden.stage==-1,"cancelled on travel")
    game.toggle_replay()
    game.back()
    verify(not garden.preview and not game.replaying and game.overlay=="story","exit to game")
    verify(JSON.stringify(game.s)==original,"exit changed campaign")
    await round_trip()
    print("Checked ",stages," stages and ",all_jobs.size()," regions")

func round_trip():
    var file="user://test-landmarks-"+str(Time.get_ticks_usec())+".json"
    var rules=preload("res://campaign.gd").new(true,file)
    rules.s.queue.clear()
    rules.s.calm=true
    rules.spawn(0)
    rules.spawn(0)
    rules.slide(3,5)
    rules.slide(5,13)
    verify(rules.finish("barn1"),"real first job")
    garden.populate(rules)
    var first=garden.last_mask.duplicate()
    verify(first[0]==255 and first.count(255)==1,"one repaired section")
    var reloaded=preload("res://campaign.gd").new(true,file)
    garden.populate(reloaded)
    verify(first==garden.last_mask and garden.blocked(garden.along(.96))=="","reloaded bridge")
    for z in game.tour_list():
        var section=garden.cached_plans[z]
        reloaded.s.zone=z
        for id in section.groups[0]:reloaded.s.done[id]=true
        reloaded.save()
        garden.populate(reloaded)
        var bits=garden.last_mask.duplicate()
        reloaded=preload("res://campaign.gd").new(true,file)
        garden.populate(reloaded)
        verify(bits==garden.last_mask,"restored after reload "+z)
    for ext in ["",".bak",".tmp"]:
        if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(file+ext)
