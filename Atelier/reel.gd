extends SceneTree
# A silent screen recording driven through the in-game controls. For example
# godot --path Orchard --fixed-fps 16 --resolution 960x600 --script "$PWD/Atelier/reel.gd" -- "$PWD/frames"
var dest
var serial=0
var ok=true
func _initialize():call_deferred("run")
func frame():
    await process_frame
    await RenderingServer.frame_post_draw
    var image=root.get_texture().get_image()
    if image.save_jpg(dest.path_join("%04d.jpg"%serial),.981)!=OK:ok=false
    serial+=1
func run():
    dest=OS.get_cmdline_user_args()[0]
    DirAccess.make_dir_recursive_absolute(dest)
    var game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    await process_frame
    game.tick_left=3600.
    var original=JSON.stringify(game.s)
    game.start_tour()
    game.show_cast()
    var ids=[0,1,3,2,4,5,8,7,6]
    for i in ids:
        game.cast_close=i!=0 and i!=5
        game.cast_mood=[1,2,3,1,4,6,0,2,5][i]
        game.select_cast(i)
        var v=game.cast_view
        v.clock=.837
        var span=63 if i==0 else 34
        for j in span:
            if i==0 and j in [5,40]:game.toggle_cast_walk()
            if i==5 and j in [1,26]:game.toggle_cast_walk()
            if i==0:
                v.turn=.361-TAU*smoothstep(3.,43.,float(j))
                if j==20:game.cycle_mood(-1)
                if j==39:game.cycle_mood(2)
                if j==47:game.cast_lens()
            else:
                v.turn=lerpf(-.635,.519,smoothstep(0.,float(span)-3.,float(j)))
                if i%2==1:v.turn*=-1
                if j==14:game.cycle_mood([0,1,-2,7,-4,-5,8,-1,-1][i])
                if i==6 and j==14:v.clock=-.28
            await frame()
        print("Recorded ",v.live.who," ",serial)
    game.hide_cast()
    var g=game.garden
    game.toggle_scenery()
    g.camera(false,true)
    g.travel(g.clara,g.along(.98))
    var peak=false
    for i in 69:
        var k=smoothstep(.0,62.,float(i))
        g.yaw=-.46+.364*k
        g.elevation=.571
        g.zoom=12.82-1.6*sin(k*PI)
        if absf(g.clara.rig.position.x-4.2)<.29 and g.clara.rig.position.y>.347:peak=true
        await frame()
    game.tour_close()
    if JSON.stringify(game.s)!=original:ok=false
    print("Capture frames ",serial," bridge peak ",peak," state and writes ",ok)
    game.queue_free()
    await process_frame
    quit(0 if ok else 1)
