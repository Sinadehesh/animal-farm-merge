extends "res://tour_test.gd"
## Non-saving playable character checks. The demo option uses actual touch paths.
var g
var n
var shots=false
var all_cast={}

func view(tag):
    if not shots:return
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("user://people-"+tag+".png")

func visit(place,day=1,rain=false,after=true):
    game.tour_id=place
    g.restored=after
    g.tour_sky=day
    g.tour_rain=rain
    game.draw_all()
    n=g.neighborhood
    await process_frame

func until_active(test,seconds,label):
    var elapsed=0.0
    while not test.call() and elapsed<seconds:
        await process_frame
        elapsed+=g.get_process_delta_time()
    verify(test.call(),label)

func hit(actor):
    var p=g.actor_pixel(actor).lerp(g.actor_pixel(actor,true),.52)
    await tap(p.x,p.y)

func demo():
    await wait(.8)
    await tap(510,48)
    await until_active(func():return n.bubble.visible,9,"neighbors meet")
    await view("meeting")
    await until_active(func():return n.speaking==n.cast[1],6,"answer")
    await view("answer")
    await wait(3.47)
    await tap(720,51)
    await until_active(func():return g.clara.stance=="sweep",6,"sweep")
    await wait(.65)
    await view("broom")
    await wait(1.69)
    await view("jump")
    await wait(.9)
    await visit("greenhouse")
    await wait(.6)
    await tap(720,51)
    await until_active(func():return g.clara.stance=="water",6,"water")
    await wait(.98)
    await view("water")
    await wait(2.07)
    await visit("orchard")
    await wait(.8)
    await tap(720,51)
    await until_active(func():return g.clara.stance=="plant",6,"plant")
    await wait(1.67)
    await view("plant")
    await wait(1.42)
    await visit("lilypond",1,true)
    await wait(.45)
    await view("pond")
    await hit(n.cast[0])
    await until_active(func():return n.bubble.visible,8,"rain greeting")
    await view("rain")
    await until_active(func():return n.speaking==g.clara,6,"rain reply")
    await view("clara")
    await wait(3.1)
    await visit("town",3)
    await wait(.55)
    await view("night")
    await hit(n.cast[0])
    await until_active(func():return n.bubble.visible,8,"lamp greeting")
    await view("night-talk")
    await until_active(func():return n.speaking==g.clara,6,"night reply")
    await wait(3.28)
    await visit("market",2)
    await wait(.46)
    await view("market")
    await tap(511,50)
    await until_active(func():return n.bubble.visible,9,"shop chat")
    await wait(.72)
    await view("market-talk")
    await until_active(func():return n.speaking==n.cast[1],6,"shop reply")
    await wait(3.45)

func check_all():
    var visited=0
    for z in game.tour_list():
        await visit(z,1,false,false)
        for a in n.cast:
            all_cast[a.name]=true
            verify(is_instance_valid(a.rig) and a.rig.arms.size()==2 and a.rig.boots.size()==2,"rig for "+a.name)
            verify(a.rig.gear.has("lamp"),"lantern for "+a.name)
        await tap(502,51)
        await until_active(func():return n.bubble.visible,12,"gather in "+z)
        verify(n.speech.text==n.place[3][0],"before line "+z)
        await tap(502,51)
        verify(n.speech.text==n.place[3][1],"before reply "+z)
        await tap(502,51)
        verify(n.pair.is_empty(),"conversation ended "+z)
        await tap(768,737)
        verify(g.restored,"after "+z)
        await tap(502,51)
        await until_active(func():return n.bubble.visible,12,"meet in "+z)
        verify(n.speech.text==n.place[4][0],"after line "+z)
        await until_active(func():return n.speaking==n.cast[1],5,"automatic reply "+z)
        verify(n.speech.text==n.place[4][1],"after reply "+z)
        await tap(718,51)
        await until_active(func():return g.helping and g.clara.hold>0,7,"help "+z)
        await wait(.168)
        verify(g.clara.rig.grip[1].x>.481 and g.clara.rig.last_tool!="","Grasp chore tool "+z)
        await until_active(func():return not g.helping,4,"chore completes "+z)
        verify(n.cast[0].stance=="cheer","reaction "+z)
        await tap(398,731)
        await tap(398,731)
        verify(g.light==3 and n.cast[0].stance=="lamp","night "+z)
        await tap(768,737)
        for t in 45:
            await wait(.25)
            for a in n.actors:verify(not g.blocked(a.position),"on accessible path "+z+" "+a.name)
        await tap(542,733)
        verify(g.rain==(z!="bigbarn"),"wet outside "+z)
        visited+=1
        print("RESIDENTS ",z," OK")
    verify(visited==20 and all_cast.size()==8,"all eight neighbors across twenty locations")
    await visit("barnyard",1,false,true)
    await hit(n.cast[0])
    await until_active(func():return n.bubble.visible,10,"tapped Bram")
    verify(n.speaking==n.cast[0],"villager speaks")
    await until_active(func():return n.speaking==g.clara,6,"Clara answers")
    await tap(938,47)
    verify(game.replaying and n.pair.is_empty(),"replay interrupts conversation")
    await tap(938,47)
    await tap(715,50)
    verify(g.helping,"help during pause")
    await tap(938,47)
    verify(not g.helping,"resume stops chore")
    await tap(1047,735)
    await visit("barnyard")
    for kind in ["sweep","plant","water","hammer"]:
        await tap(720,51)
        await until_active(func():return g.clara.stance==kind,7,"correct animation "+kind)
        await wait(.168)
        verify(g.clara.rig.grip[1].x>.481 and g.clara.rig.last_tool==kind,"Grasp chore tool "+kind)
        await until_active(func():return not g.helping,4,"finish "+kind)
    await wait(1.72)
    n.chat_count=0
    n.social_clock=.1
    await until_active(func():return n.bubble.visible,11,"automatic meeting")
    n.cancel()
    game.s.calm=true
    game.draw_all()
    await tap(502,51)
    verify(n.bubble.visible,"readable in reduced motion")
    for a in n.actors:verify(not a.walking,"stationary in reduced motion")
    await tap(718,51)
    await wait(.9)
    verify(not g.helping,"reduced motion complete")
    game.s.calm=false
    game.draw_all()

func run():
    var args=OS.get_cmdline_user_args()
    movie=args.has("demo")
    shots=args.has("shots") and DisplayServer.get_name()!="headless"
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    g=game.garden
    await wait(.28)
    await tap(117,41)
    n=g.neighborhood
    var unchanged=JSON.stringify(game.s)
    if args.has("review"):
        for z in game.tour_list():
            await visit(z)
            await wait(.35)
            await view(z+"day")
            n.meet()
            await until_active(func():return n.bubble.visible,12,"meet "+z)
            await wait(.28)
            await view(z+"gather")
            n.advance()
            await wait(.28)
            await view(z+"response")
    elif movie or shots:await demo()
    else:await check_all()
    verify(JSON.stringify(game.s)==unchanged,"tour preserved progress")
    if not shots and not movie:
        await tap(1135,43)
        await tap(1160,52)
        for pos in [[807,115],[807,115],[1047,115],[1207,115],[1207,115],[887,275]]:
            await tap(pos[0],pos[1])
        await tap(570,731)
        await until_active(func():return g.clara.stance=="hammer",4,"bridge hammer")
        await until_active(func():return g.clara.stance=="jump",3,"celebrate repair")
        n=g.neighborhood
        verify(n.bubble.visible and n.speech.text==n.place[5],"repair response")
        await until_active(func():return game.overlay=="story",2,"dialogue after work")
        verify(game.s.done.has("barn1") and game.s.queue.size()==4,"first job story")
        for i in 4:
            await tap(975,701)
            await wait(.21)
        verify(not game.split and not game.overlay,"return from story")
        await hit(n.cast[1])
        await until_active(func():return n.bubble.visible,10,"campaign greeting")
        game.open("map")
        await wait(.15)
        verify(n.pair.is_empty() and not n.bubble.visible,"close chat in map")
        game.back()
        verify(game.s.queue.is_empty() and game.s.done.size()==1,"campaign intact")
        print("Campaign bridge, celebration, story and free talk OK")
    game.get_node("Music").stop()
    game.get_node("Effects").stop()
    game.get_node("Music").stream=null
    game.get_node("Effects").stream=null
    g.sound_floor.stop()
    g.sound_floor.stream=null
    await wait(.67)
    print("END fatal=",failed)
    quit(int(failed))
