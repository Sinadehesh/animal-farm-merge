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
    var unique_art={}
    var previous_material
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
            verify(g.island.bridge.find_children("Pierced_brass*","Node3D",true,false).size()==8,"Eight bridge panels")
            verify(g.island.bridge.find_children("Bank_basket*","Node3D",true,false).size()==4,"Four landing baskets")
            var birds=g.island.swifts
            verify(birds.flock.size()==2,"Swallow pair")
            birds.flight(.6,0.,false,false)
            var first_bird=birds.flock[0][0]
            var flight_start=first_bird.position
            birds.flight(1.6,0.,false,false)
            verify(first_bird.is_visible_in_tree() and flight_start.distance_to(first_bird.position)>.23,"Flight along bridge")
            birds.flight(1.6,1.,false,false)
            verify(not first_bird.visible,"Swallows shelter at night")
            birds.flight(1.6,0.,true,false)
            verify(not first_bird.visible,"Swallows shelter in rain")
            birds.flight(1.6,0.,false,true)
            verify(not first_bird.visible,"Reduced motion")
            verify(generic.is_empty(),"Barnyard still uses the shared garden border")
            for id in g.sections.ids:verify(g.island.marks.has(id),"Missing work marker "+id)
            var barn=g.island.building
            verify(barn.has_node("Dairy") and barn.has_node("Carriage_entry"),"Custom barn parts")
            var loft=barn.get_node("Dairy").find_children("*","MeshInstance3D",true,false)[0]
            verify(loft.mesh.get_aabb().size.z>7. and loft.mesh.get_aabb().size.y>7.,"Extended barn and two ventilators")
            verify(barn.find_children("Dairy_window*","Node3D",true,false).size()>=1,"Side lighting")
            verify(g.clara.rig.view_height<1.85 and g.clara.step_length<40.,"Barnyard scale and gait")
            verify(g.clara.rig.head.has_node("Visage") and g.clara.rig.head.get_node("Visage").mesh.get_surface_count()>0,"Sculpted portrait on Clara's rig")
            for z_edge in [.16,1.25,2.34]:
                verify(is_equal_approx(g.island.shore_x(-1,z_edge),2.5) and is_equal_approx(g.island.shore_x(1,z_edge),5.9),"Both landing widths")
            for sample in range(-18,20):
                var depth=sample*.5
                verify(g.island.shore_x(-1,depth)<g.island.shore_x(1,depth),"Crossed banks")
            verify(g.island.built.barn24.size()>=3,"Both raised beds follow the marigold job")
            var trees=g.island.yard.find_children("Fruit_spurs","Node3D",true,false)
            verify(trees.size()==2,"Two fruiting trees")
            for tree in trees:
                verify(tree.get_node("Batch_pole").multimesh.instance_count==62,"Fork, twig and stem connections")
                verify(tree.get_node("Batch_dot").multimesh.instance_count==23,"One apple per stem")
            verify(g.island.cache.has("bud") and g.island.plants.size()>=2,"Layered vegetation")
            g.island.sky(3,false,2.)
            verify(g.island.finishes.glass.get_shader_parameter("dusk")==1.,"Windows at night")
            g.island.sky(1,false,2.)
            verify(g.island.finishes.glass.get_shader_parameter("dusk")==0.,"Daylight glazing")
        else:
            var enamel=g.island.finishes.get("enamel")
            verify(enamel!=null and enamel!=previous_material,"Separate lighting "+z)
            previous_material=enamel
            verify(g.clara.rig.view_height<1.85 and g.clara.step_length<40.,"Consistent stride "+z)
            verify(g.clara.rig.head.has_node("Visage") and g.clara.rig.head.get_node("Visage").mesh.get_surface_count()>0,"Modelled face "+z)
            verify(g.island.water==null or g.island.lake,"Wrong watercourse "+z)
            g.island.sky(3,true,2.)
            verify(enamel.get_shader_parameter("dusk")==1.,"Night finish "+z)
            verify(enamel.get_shader_parameter("rain")==(0. if g.island.indoor else 1.),"Outdoor rain "+z)
            g.island.sky(1,false,2.)
            verify(enamel.get_shader_parameter("dusk")==0.,"Day finish "+z)
            for part in preload("res://estates.gd").PLANS[z]:
                var item=g.island.world.find_child("Vale_"+part[0],true,false)
                verify(item!=null and not unique_art.has(part[0]),"Distinct model "+part[0])
                unique_art[part[0]]=true
                if not item:continue
                var models=item.find_children("*","MeshInstance3D",true,false)
                verify(models.size()>0 and models[0].mesh.get_aabb().size.length()>.8,"Model volume "+z)
                verify(models[0].material_override==enamel,"Scene material "+z)
                if part[1]=="":
                    verify(item.is_visible_in_tree(),"Permanent shell "+z)
                    continue
                verify(part[1] in g.sections.ids,"Job in area "+part[1])
                var index=0
                for group in g.sections.groups:
                    index+=1
                    if part[1] in group:break
                g.set_stage(index-1)
                verify(not item.is_visible_in_tree(),"Not installed early "+part[1])
                g.set_stage(index)
                verify(item.is_visible_in_tree(),"Installed "+part[1])
                g.set_stage(0)
                if part==preload("res://estates.gd").PLANS[z][0] and z!="bigbarn":
                    var old=g.island.world.find_child("Remnant",true,false)
                    verify(old!=null and old.is_visible_in_tree() and old.get_child_count()>0,"Weathered structure "+z)
                    g.set_stage(index)
                    verify(not old.visible or not old.is_visible_in_tree(),"Retire remnant "+z)
                    g.set_stage(0)
                verify(not item.is_visible_in_tree(),"Rewind "+part[1])
                g.set_stage(g.sections.groups.size())
                verify(item.is_visible_in_tree(),"Return to complete "+part[1])
            if not g.island.indoor:
                g.island.set_plant_detail(true)
                for plant in g.island.plants:
                    verify(plant[1].scene_file_path.ends_with("grove.glb"),"Light foliage "+z)
                g.island.set_plant_detail(false)
                for plant in g.island.plants:
                    verify(plant[1].scene_file_path.ends_with("crabapple.glb"),"Full foliage "+z)
        await process_frame
    verify(unique_art.size()==21,"All 21 new architectural models")
    verify(shared==0,"All locations have dedicated repairs")
    verify(total==494,"Farm and town job total")
    print("AREA JOBS ",total," SHARED ",shared)
    rules.s.zone="barnyard"
    g.populate(rules)
    var jobs=g.sections.ids.duplicate()
    var dirty=["barn2","barn3","barn8","barn12","barn20"]
    verify(g.island.water.get_shader_parameter("passage")==0.,"No shadow across the broken bridge")
    for id in dirty:
        verify(g.island.built[id][0][0].is_visible_in_tree(),"Initial cleanup prop "+id)
    for id in jobs:
        rules.s.done[id]=true
        g.props()
        verify(g.blocked(g.work_position(id))=="","Work point "+id)
        for record in g.island.built[id]:
            verify(record[0].is_visible_in_tree()==record[1],"After "+id)
        if id=="barn1":
            verify(g.island.water.get_shader_parameter("passage")==1.,"Repaired bridge shades the stream")
        if id=="barn11":
            verify(g.island.built.barn11.any(func(e):return e[0].get_parent()==g.island.bridge),"Roses belong to the bridge")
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
        var unlock={"muddyshore":"aqua30","lilypond":"aqua15","boatdock":"aqua23"}.get(z,"")
        var garden_key={"gardengate":"flower8","rosearch":"flower4","greenhouse":"flower23"}.get(z,"")
        if garden_key:
            var goal=g.walks[1][-1]
            verify(g.blocked(goal)!="","Closed garden "+z)
            g.travel(g.clara,goal)
            verify(g.clara.position!=goal,"Refuse blocked entry "+z)
        if unlock:
            var goal=g.walks[1][-1]
            verify(g.blocked(goal)!="","Crossing starts closed "+z)
            g.travel(g.clara,goal)
            verify(g.clara.position!=goal,"Closed crossing refused "+z)
        if z=="town":verify(g.island.env.fog_enabled,"Fog on arrival")
        if z=="fieldgate":
            var exit=g.walks[1][-1]
            verify(g.blocked(exit)!="","Field gate starts closed")
            g.travel(g.clara,exit)
            verify(g.clara.position!=exit,"Closed gate refused entry")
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
            if z=="leafpiles" and id in ["fert2","fert10","fert32"]:
                for heap in g.island.built[id]:
                    verify(not heap[0].is_visible_in_tree(),"Raked heap removed "+id)
                verify(g.island.built.fert35[0][0].is_visible_in_tree(),"Turning pile kept")
            if unlock:
                var goal=g.walks[1][-1]
                verify((g.blocked(goal)=="")==(id==unlock),"Only crossing job may grant passage "+id)
                if id==unlock:
                    g.travel(g.clara,goal)
                    verify(g.clara.position.distance_to(goal)<1.,"Walk across "+z)
                    g.clara.position=g.along(.45)
                var clear_job={"muddyshore":"aqua41","lilypond":"aqua17","boatdock":"aqua24"}[z]
                verify((g.island.water.get_shader_parameter("silt")==0.)==(id==clear_job),"Water quality "+id)
            if garden_key:
                var goal=g.walks[1][-1]
                verify((g.blocked(goal)=="")==(id==garden_key),"Garden access "+id)
                if id==garden_key:
                    g.travel(g.clara,goal)
                    verify(g.clara.position.distance_to(goal)<1.,"Opened garden "+z)
                    g.clara.position=g.along(.45)
            if id=="flower17":verify(not g.island.built.flower20[0][0].visible,"Arch still needs training")
            if id=="flower15":verify(not g.island.built.flower19[0][0].visible,"Repaired basin dry")
            if id=="flower22":verify(not g.island.built.flower24[0][0].visible,"Sweep before glazing")
            if id=="flower7":verify(not g.island.built.flower8[0][0].visible,"Fence and gate separate")
            if id=="aqua2":verify(g.island.built.aqua8[0][0].is_visible_in_tree(),"Big tyre remains")
            if id=="aqua36":verify(not g.island.built.aqua45[0][0].visible,"Canoe patch cannot add a rowboat")
            if id=="aqua4":verify(not g.island.built.aqua20[0][0].visible,"Koi separate from goldfish")
            if id=="aqua78":verify(not g.island.built.aqua79[0][0].visible,"Mast must be fitted separately")
            if id=="fert9":
                var mud=g.island.built.fert41[0][0]
                var load_node=g.island.built.fert9[0][0]
                verify(mud.get_parent()==load_node.get_parent(),"Single barrow")
                verify(mud.is_visible_in_tree() and not load_node.visible,"Empty barrow still needs cleaning")
            if id=="fert18":
                for fill in g.island.built.fert4:
                    verify(fill[0].visible!=fill[1],"Lids do not turn compost")
            if id=="farm6":
                var goal=g.walks[1][-1]
                verify(g.blocked(goal)=="","Repaired gate opens")
                g.travel(g.clara,goal)
                verify(g.clara.position.distance_to(goal)<1.,"Walk through repaired gate")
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
            if garden_key:verify((g.blocked(g.walks[1][-1])=="")==rules.s.done.has(garden_key),"Garden access after reload "+z)
            for entry in g.island.pivots:
                verify(entry[0].rotation.is_equal_approx(entry[3] if rules.s.done.has(entry[1]) else entry[2]),"Hinge/rig state "+entry[1])
            if unlock:verify((g.blocked(g.walks[1][-1])=="")==rules.s.done.has(unlock),"Saved access "+z)
            for entry in g.island.moves:
                verify(entry[0].position.is_equal_approx(entry[3] if rules.s.done.has(entry[1]) else entry[2]),"Saved transform "+entry[1])
            for key in local_ids:
                for record in g.island.built[key]:
                    verify(record[0].visible==(rules.s.done.has(key)==record[1]),"Reload "+key)
            await process_frame
        verify(g.last_mask.count(255)==local_ids.size(),"Full reload "+z)
        if z=="gardengate":
            verify(g.island.pivots.size()==2,"Two garden gate hinges")
            verify(g.island.flags.size()==3,"Three bees at hive")
        if z=="rosearch":verify(g.island.splashes.size()==48,"Eight rose fountain jets")
        if z=="greenhouse":
            var panes=g.island.built.flower24[0][0].get_children()
            verify(panes.size()==4 and panes.all(func(p):return p.is_visible_in_tree() and p is MeshInstance3D),"Four glass panels")
            verify(g.island.lamps.size()>=2,"Show lights")
        if z=="boatdock":
            var vessel=g.island.built.aqua78[0][0].get_parent()
            for id in ["aqua79","aqua73","aqua68"]:
                verify(g.island.built[id][0][0].get_parent()==vessel,"Sailing rig belongs to one boat "+id)
            verify(vessel.position.z > -3.,"Launch persists")
        if z=="lilypond":verify(g.island.flags.size()==8 and g.island.splashes.size()==42,"Two schools and seven fountain jets")
        if z=="leafpiles":
            var chimes=g.island.built.fert46[0][0]
            verify(g.island.sway.filter(func(e):return e[0].get_parent()==chimes).size()==7,"Seven wind chimes")
        if z=="compostbins":
            var strips=0
            for fill in g.island.built.fert4:
                if fill[0].get_node("Inspection_strip").is_visible_in_tree():strips+=1
            verify(strips==3,"One visible compost sample per closed bin")
        if z=="mushrooms":
            var trail=g.island.built.fert82[0][0]
            var lights=g.island.lamps.filter(func(l):return l.get_parent()==trail)
            verify(lights.size()==2,"Two path lights")
            g.island.sky(1,false,2.)
            for lamp in lights:verify(lamp.light_energy<.2,"Daylight dimming")
            g.island.sky(3,true,2.)
            for lamp in lights:verify(lamp.is_visible_in_tree() and lamp.light_energy>2.,"Light path in rain")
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
    verify(checked==470,"Every non-Barnyard change is tested separately")
    print("INDEPENDENT JOBS ",checked)
    for ext in ["",".bak",".tmp"]:
        if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(file+ext)
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    g.sound_floor.stop()
    await process_frame
    print("END fatal=",failed)
    quit(int(failed))
