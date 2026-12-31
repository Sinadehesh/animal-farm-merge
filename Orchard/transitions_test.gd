extends "res://tour_test.gd"

# Guard against stale tweens after rapid replay reversals, and verify that
# the accessibility preference applies to the rig, launched hull and gate.
func run():
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    await process_frame
    var g=game.garden
    game.s.mute=true
    game.s.calm=false
    game.start_tour()
    var snapshot=JSON.stringify(game.s)
    for z in ["boatdock","gardengate"]:
        game.tour_id=z
        game.draw_all()
        g.set_stage(0)
        var boat=z=="boatdock"
        var actor=g.island.built.aqua78[0][0].get_parent() if boat else g.island.pivots[0][0]
        var key="position" if boat else "rotation"
        var begin=actor.get(key)
        var step=3 if boat else 1
        g.set_stage(step)
        await wait(.23)
        var half=actor.get(key)
        verify(begin.distance_to(half)>.01,"Starts moving "+z)
        g.set_stage(0)
        await wait(.84)
        verify(actor.get(key).is_equal_approx(begin),"No movement after rewind "+z)
        g.set_stage(step)
        await wait(.93)
        var end=actor.get(key)
        verify(half.distance_to(end)>.01,"Distinct midpoint "+z)
        g.set_stage(0)
        game.s.calm=true
        g.set_stage(step)
        verify(actor.get(key).is_equal_approx(end),"Reduced motion immediate "+z)
        game.s.calm=false
        if boat:
            g.set_stage(4)
            await wait(.98)
            var deck=g.walks[1][-1]
            g.travel(g.clara,deck)
            await wait(5.2)
            verify(g.clara.position.distance_to(deck)<4,"Walk to end of dock at normal speed")
            g.set_stage(0)
            verify(g.blocked(g.clara.position)=="","Rewind releases visitor safely")
    game.tour_close()
    verify(JSON.stringify(game.s)==snapshot,"Motion test changed campaign")
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    g.sound_floor.stop()
    game.queue_free()
    await process_frame
    print("END fatal=",failed)
    quit(int(failed))
