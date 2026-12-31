extends "res://world_test.gd"
func run():
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    var silence=AudioStreamWAV.new()
    silence.data=PackedByteArray([0,0,0,0])
    game.get_node("Music").stream=silence
    root.add_child(game)
    current_scene=game
    g=game.garden
    await process_frame
    await tap(117,41)
    await wait(.36)
    var path=ProjectSettings.globalize_path("res://../")
    var goal=g.along(.98)
    var crossed=false
    var peak=false
    var frames=200
    for frame in frames:
        var t=frame/20.
        if frame==22:game.change_view()
        if frame==55:
            g.travel(g.clara,goal)
            print("Walk duration ",g.clara.duration)
        if frame==126:game.home_view()
        if frame==144:game.tour_toggle("sky")
        if frame==160:game.tour_toggle("sky")
        if frame==176:game.tour_toggle("rain")
        if frame<126:
            g.yaw=-.34+.63*smoothstep(.15,5.25,t)
            if frame>22:g.elevation=.392+.137*smoothstep(2.84,5.74,t)
        if g.clara.rig.position.x>5.99:crossed=true
        if absf(g.clara.rig.position.x-4.2)<.16 and g.clara.rig.position.y>.347:peak=true
        await process_frame
        await RenderingServer.frame_post_draw
        var pic=root.get_texture().get_image()
        if pic.save_jpg(path+"movie/%04d.jpg"%frame,.964)!=OK:quit(1)
    print("Bridge crossing ",crossed," deck peak ",peak)
    game.queue_free()
    await process_frame
    quit(int(not peak or not crossed))
