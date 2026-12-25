extends "res://tour_test.gd"
## Verify the actual jobs used in saved campaigns, including independent
## cleanup states and the wheelbarrow, pump and fence upgrades.
func run():
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    await process_frame
    var g=game.garden
    var file="user://rebuild-check-"+str(Time.get_ticks_usec())+".json"
    var rules=preload("res://campaign.gd").new(true,file)
    rules.s.calm=true
    rules.s.queue.clear()
    var total=0
    var shared=0
    for z in game.tour_list():
        g.populate(rules,z)
        var generic=g.island.shared_jobs
        print("COVERAGE ",z," meshes ",g.island.count," ",g.sections.ids.size()," ",generic.size()," ",generic)
        if z!="market":
            total+=g.sections.ids.size()
            shared+=generic.size()
        if z=="barnyard":
            verify(generic.is_empty(),"Barnyard still uses the shared garden border")
            for id in g.sections.ids:verify(g.island.marks.has(id),"Missing work marker "+id)
        await process_frame
    verify(total==494,"Farm and town job total")
    verify(shared==0,"No area should still use generic shared placements")
    print("AREA JOBS ",total," SHARED ",shared)
    rules.s.zone="barnyard"
    g.populate(rules)
    var jobs=g.sections.ids.duplicate()
    var dirty=["barn2","barn3","barn8","barn12","barn20"]
    for id in dirty:
        verify(g.island.built[id][0][0].is_visible_in_tree(),"Initial cleanup prop "+id)
    for id in jobs:
        rules.s.done[id]=true
        g.props()
        verify(g.blocked(g.work_position(id))=="","Work point "+id)
        for record in g.island.built[id]:
            verify(record[0].is_visible_in_tree()==record[1],"After "+id)
        if id=="barn6":
            verify(g.island.built.barn18[0][0].is_visible_in_tree(),"Flat tyre before patch")
        if id=="barn7":
            verify(not g.island.built.barn14[0][0].is_visible_in_tree(),"No wool before knitting")
        if id=="barn16" or id=="barn29":
            rules.save()
            rules=preload("res://campaign.gd").new(true,file)
            g.populate(rules)
            for key in jobs:
                for record in g.island.built[key]:
                    verify(record[0].visible==(rules.s.done.has(key)==record[1]),"Saved state "+key)
            await process_frame
    verify(g.last_mask.count(255)==29,"Complete barnyard after reload")
    var checked=0
    for z in ["henhouse","bigbarn","fieldgate","berryrows","orchard","meadow","stables","windmill","leafpiles","compostbins","mushrooms","muddyshore","lilypond","boatdock","gardengate","rosearch","greenhouse","town","market"]:
        rules.s.zone=z
        rules.s.land=rules.zones[z].land if rules.zones.has(z) else "barn"
        rules.s.owned[rules.s.land]=true
        g.populate(rules)
        var local_ids=g.sections.ids.duplicate()
        verify(g.island.shared_jobs.is_empty(),"Generic placements "+z)
        if z=="town":verify(g.island.env.fog_enabled,"Fog on arrival")
        if z in ["fieldgate","muddyshore","lilypond","boatdock","greenhouse"]:
            var exit=g.walks[1][-1]
            verify(g.blocked(exit)!="","Gate starts closed "+z)
            g.travel(g.clara,exit)
            verify(g.clara.position!=exit,"Closed gate refused entry "+z)
        for id in local_ids:
            verify(g.island.marks.has(id),"Missing location "+id)
            verify(not g.blocked(g.work_position(id)),"Inaccessible "+id)
            verify(g.island.built[id].size()>0,"Missing prop "+id)
            var seen=false
            for record in g.island.built[id]:
                if record[0].is_visible_in_tree() and record[0].get_child_count()>0:seen=true
            rules.s.done[id]=true
            g.props()
            for record in g.island.built[id]:
                if record[0].is_visible_in_tree() and record[0].get_child_count()>0:seen=true
                verify(record[0].visible==record[1],"After "+id)
            verify(seen,"No independent scene change for "+id)
            if id in ["farm6","aqua30","aqua15","aqua23","flower23"]:
                var goal=g.walks[1][-1]
                verify(g.blocked(goal)=="","Repaired gate opens "+id)
                g.travel(g.clara,goal)
                verify(g.clara.position.distance_to(goal)<1.,"Walk through repaired gate "+id)
                g.clara.position=g.along(.45)
            if id=="town1":verify(not g.island.env.fog_enabled,"Repair clears fog")
            if z=="market":verify(g.last_mask.count(255)==1,"Only purchased deed "+id)
            rules.s.done.erase(id)
            g.props()
            checked+=1
        for group in g.sections.groups:
            for id in group:rules.s.done[id]=true
            g.props()
            rules.save()
            rules=preload("res://campaign.gd").new(true,file)
            verify(rules.s.zone==z,"Loaded area "+z)
            g.populate(rules)
            for key in local_ids:
                for record in g.island.built[key]:
                    verify(record[0].visible==(rules.s.done.has(key)==record[1]),"Reload "+key)
            await process_frame
        verify(g.last_mask.count(255)==local_ids.size(),"Full reload "+z)
        if z=="leafpiles":
            for raked in ["fert2","fert10","fert32"]:
                verify(g.island.built[raked].all(func(r):return not r[1] and not r[0].is_visible_in_tree()),"Raking removes leaves "+raked)
            verify(g.island.built.fert9.filter(func(r):return r[0].is_visible_in_tree()).is_empty(),"Emptied wheelbarrow")
        if z=="compostbins":
            verify(g.island.built.fert14.all(func(r):return not r[0].is_visible_in_tree()),"Cleared scattered tools")
            verify(g.island.built.fert18[0][0].is_visible_in_tree() and g.island.built.fert53[0][0].is_visible_in_tree(),"Lids and labels on bins")
        if z=="mushrooms":
            verify(g.island.built.fert28[0][0].is_visible_in_tree() and g.island.built.fert80[0][0].is_visible_in_tree(),"Giant toadstool and fairy door")
            verify(g.island.lamps.size()>=4,"Grove and glow path lamps")
        if z=="muddyshore":
            verify(g.island.built.aqua2.all(func(r):return not r[0].is_visible_in_tree()),"Old tyre removed")
            verify(g.island.built.aqua30[0][0].is_visible_in_tree() and g.island.built.aqua43[0][0].is_visible_in_tree(),"Painted jetty")
        if z=="lilypond":
            verify(g.island.built.aqua15[0][0].is_visible_in_tree(),"Stone bridge built")
            verify(g.island.splashes.size()>=24,"Pond fountain splashes")
            verify(g.island.flags.size()>=15,"Swimming goldfish, koi and candle boats")
        if z=="boatdock":
            verify(g.island.built.aqua23[0][0].is_visible_in_tree(),"Harbor dock built")
            verify(g.island.built.aqua78[0][0].get_parent()==g.island.built.aqua79[0][0].get_parent(),"Sailboat hull and mast share anchor")
        if z=="gardengate":
            verify(g.island.built.flower6.all(func(r):return not r[0].is_visible_in_tree()),"Broken pots removed")
            verify(g.island.flags.size()>=9,"Orbiting bees on hives")
        if z=="rosearch":
            verify(g.island.built.flower4[0][0].is_visible_in_tree() and g.island.built.flower59[0][0].is_visible_in_tree(),"Rose arch and fairy lights")
            verify(g.island.splashes.size()>=48,"Fountain spray active")
        if z=="greenhouse":
            verify(g.island.built.flower24[0][0].is_visible_in_tree() and g.island.built.flower23.any(func(r):return not r[1] and not r[0].is_visible_in_tree()),"Unboarded and glazed greenhouse")
        if z=="meadow":
            verify(g.island.critters.size()==5,"Flock remains after shearing")
            for animal in g.island.critters:
                verify(animal[0].is_visible_in_tree(),"Moving sheep")
                verify(g.island.built.hay9.any(func(r):return r[0].get_parent()==animal[1] and not r[0].visible),"Fleece removed")
        if z=="stables":
            verify(not g.island.critters.is_empty(),"Ponies present")
            for animal in g.island.critters:
                verify(g.island.built.hay19.any(func(r):return r[0].get_parent()==animal[1] and r[0].visible),"Mounted saddle")
                verify(g.island.built.hay50.any(func(r):return r[0].get_parent()==animal[2] and r[0].visible),"Bridle follows head")
        if z=="windmill":
            for job in ["hay24","hay25"]:
                verify(g.island.built[job].any(func(r):return r[0].get_parent()==g.rotor and r[0].get_child_count()==4 and r[0].is_visible_in_tree()),"Rotor carries all four pieces "+job)
        if z=="orchard":
            verify(g.island.built.farm24.filter(func(v):return v[0].is_visible_in_tree()).size()==1,"Single occupied hive on stand")
        if z=="fieldgate":
            verify(g.island.built.farm34.filter(func(v):return v[0].is_visible_in_tree()).size()==1,"Single loaded cart")
        if z=="henhouse":
            verify(g.island.built.barn34.size()==5,"Four worn jumpers and folded spares")
            verify(g.island.built.barn34[0][0].get_parent()==g.island.critters[0][1],"Clothes follow hen")
        if z=="bigbarn":
            verify(g.island.built.barn49[0][0].get_parent()==g.island.built.big5[0][0],"Label on jar")
            for bag in g.island.built.big4:
                verify(g.island.built.barn51.any(func(entry):return entry[0].get_parent()==bag[0]),"Tag on seed sack")
    print("INDEPENDENT JOBS ",checked)
    for ext in ["",".bak",".tmp"]:
        if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(file+ext)
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    g.sound_floor.stop()
    await process_frame
    print("END fatal=",failed)
    quit(int(failed))
