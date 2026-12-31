extends "res://tour_test.gd"
var g
var args
func shot(label):
    if DisplayServer.get_name()=="headless" or movie:return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../preview8/"+label+".png"))
func run():
    args=OS.get_cmdline_user_args()
    movie=args.has("movie")
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    g=game.garden
    await wait(.35)
    await shot("opening")
    await tap(117,41)
    await wait(.32)
    await shot("arrival")
    print("Locations ",game.tour_list()," meshes ",g.island.count)
    if args.has("barn"):
        await tap(1167,123)
        await wait(.6)
        await shot("closer")
        g.yaw=-.48
        await wait(.55)
        await shot("angle")
        g.travel(g.clara,g.along(.96))
        await wait(2.76)
        await shot("cross")
        await tap(1177,183)
        await wait(.58)
        await shot("far")
        await tap(404,732)
        await wait(.67)
        await shot("dusk")
        await tap(404,732)
        await wait(.87)
        await shot("night")
        game.tour_toggle("sky")
        await tap(759,740)
        await wait(.97)
        await shot("before")
    elif args.has("shots"):
        for z in game.tour_list():
            game.tour_id=z
            game.draw_all()
            await wait(.44)
            await shot(z)
    else:
        await record()
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    g.sound_floor.stop()
    await wait(.61)
    print("END fatal=",failed)
    quit(int(failed))

func visit(place,day=1,rain=false):
    game.tour_id=place
    g.restored=true
    g.tour_sky=day
    g.tour_rain=rain
    game.draw_all()
    await process_frame

func pan(angle,pitch,seconds):
    var motion=create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    motion.tween_property(g,"yaw",angle,seconds)
    motion.tween_property(g,"elevation",pitch,seconds)

func drag(p,q):
    var e=InputEventMouseButton.new()
    e.position=p
    e.button_index=MOUSE_BUTTON_LEFT
    e.pressed=true
    root.push_input(e,true)
    await process_frame
    var m=InputEventMouseMotion.new()
    m.button_mask=MOUSE_BUTTON_MASK_LEFT
    m.position=q
    m.relative=q-p
    root.push_input(m,true)
    await process_frame
    e=e.duplicate()
    e.pressed=false
    e.position=q
    root.push_input(e,true)
    await process_frame

func record():
    var destination=g.along(.98)
    var center=g.coord(Vector3(4.20,0.,1.25))
    var start=g.screen(destination)
    await tap(758,735)
    verify(g.blocked(destination)!="" and not g.island.bridge.visible,"broken bridge blocks travel")
    var here=g.clara.position
    await tap(start.x,start.y)
    await wait(.89)
    verify(g.clara.position==here,"stayed on the west bank")
    await tap(758,735)
    await wait(.97)
    verify(g.blocked(destination)=="" and g.island.bridge.visible,"bridge repaired")
    await tap(start.x,start.y)
    verify(g.clara.walking,"screen tap sends Clara across")
    await wait(.41)
    await tap(1170,126)
    pan(.58,.448,3.47)
    var reached_peak=false
    var held=[null,null]
    var last_side=Vector2.ZERO
    var samples=0
    var peak_samples=0
    var error=.0
    var slip=.0
    for i in 145:
        await process_frame
        var position3=g.clara.rig.position
        var body=g.clara.rig
        for foot in 2:
            if body.planted[foot]:
                samples+=1
                if position3.y>.19:peak_samples+=1
                error=maxf(error,body.contact[foot].distance_to(body.heel_world[foot]))
                if held[foot]!=null and last_side.is_equal_approx(g.clara.aside):
                    slip=maxf(slip,held[foot].distance_to(body.heel_world[foot]))
                held[foot]=body.heel_world[foot]
            else:held[foot]=null
        last_side=g.clara.aside
        if absf(position3.x-4.2)<.18:
            reached_peak=true
            verify(absf(position3.z-1.25)<.54 and position3.y>.347,"boots on curved bridge")
        if not g.clara.walking:break
    print("Bridge stance samples ",samples,", raised ",peak_samples,", tracking ",error,", slip ",slip)
    verify(samples>2 and peak_samples>0 and error<.012 and slip<.013,"Bridge stance tracking")
    verify(g.inspect and reached_peak and g.clara.position.distance_to(destination)<22,"walk and camera")
    await wait(.584)
    g.travel(g.clara,g.along(.398))
    pan(-.469,.548,3.488)
    var separation=INF
    var back=0.
    var glances=0
    var lead=.0
    while back<3.96:
        await process_frame
        back+=g.get_process_delta_time()
        if g.clara.rig.looking_at!="":glances+=1
        lead=maxf(lead,absf(g.clara.rig.heading_lead))
        for other in g.neighborhood.cast:
            separation=minf(separation,other.rig.position.distance_to(g.clara.rig.position))
    print("Closest return pass in metres ",separation," glances ",glances," head lead ",lead)
    verify(glances>0 and lead>.012,"Looks ahead and acknowledges passing neighbour")
    verify(separation>.89,"passing clearance")
    await tap(1172,179)
    await wait(.46)
    if not movie:
        await drag(Vector2(722,418),Vector2(812,456))
        await wait(.6)
        var v=g.screen(destination)
        verify(absf(g.cam_yaw)>.42 and v.distance_to(start)>34.,"real pointer orbit")
        verify(g.cast_ray(v).distance_to(destination)<3.2,"camera picking")
        print("Yaw ",g.cam_yaw," peak ",reached_peak," ray error ",g.cast_ray(v).distance_to(destination))
        await tap(1176,242)
        verify(game.tour_hidden and game.hud.get_child_count()==0,"Scenery without the tour panels")
        var before=g.island
        for direction in [true,false]:
            var shortcut=InputEventKey.new()
            shortcut.keycode=KEY_H
            shortcut.pressed=direction
            root.push_input(shortcut,true)
            await process_frame
        verify(not game.tour_hidden and game.hud.get_child_count()>0 and g.island==before,"H restores the controls in place")
        verify(g.island.plants[0][1].scene_file_path.ends_with("crabapple.glb"),"Full tree detail")
        game.setting("lite")
        verify(g.island.plants[0][1].scene_file_path.ends_with("grove.glb"),"Switch the foliage mesh in Light mode")
        verify(not g.island.sun.shadow_enabled and root.msaa_3d==Viewport.MSAA_DISABLED,"light graphics")
        for z in game.tour_list():
            await visit(z)
            verify(not g.island.sun.shadow_enabled,"light graphics persisted "+z)
            for id in g.sections.ids:
                verify(g.island.built.has(id),"missing 3D repair "+id)
            if z in ["muddyshore","boatdock","lilypond","greenhouse"]:
                g.set_stage(0)
                var end=g.walks[1][-1]
                verify(g.blocked(end)!="","before gate "+z)
                g.set_stage(g.sections.groups.size())
                verify(g.blocked(end)=="","after gate "+z)
        game.setting("lite")
        verify(g.island.sun.shadow_enabled and root.msaa_3d==Viewport.MSAA_2X,"full graphics")
        return
    await visit("windmill")
    g.travel(g.clara,g.along(.135))
    pan(.278,.593,3.51)
    await wait(3.62)
    await visit("rosearch")
    g.travel(g.clara,g.walks[1][-1])
    pan(-.361,.496,3.2)
    await wait(3.56)
    await visit("boatdock",2)
    g.travel(g.clara,g.walks[1][-1])
    pan(.437,.578,3.753)
    await wait(3.996)
    await visit("greenhouse")
    pan(.297,.686,3.49)
    await tap(725,54)
    await wait(3.66)
    await visit("market",2)
    pan(.304,.496,3.58)
    g.travel(g.clara,g.along(.185))
    await wait(1.09)
    await tap(407,732)
    await wait(2.782)
    await visit("town",3,true)
    pan(-.253,.57,3.76)
    g.travel(g.clara,g.along(.768))
    await wait(3.817)
