extends RefCounted
## Transient village events, kept apart from save and story queues.
const Lines=preload("res://neighborhood.gd")
var g
var game
var place
var bubble
var panel
var nameplate
var speech
var tail
var actors=[]
var cast=[]
var speaking
var pair=[]
var words=[]
var remaining=0.0
var social_clock=19.0
var turns={}
var reaction_until=0.0
var sky=""
var last_calm=false
var chat_count=0

func _init(garden):
    g=garden
    game=g.get_parent()
    place=Lines.PLACES[g.scene_id]
    actors=[g.clara]
    for v in g.locals:
        actors.append(v.node)
        cast.append(v.node)
    # A single small balloon follows the speaker under the interface.
    bubble=Node2D.new()
    g.add_child(bubble)
    bubble.visible=false
    bubble.z_index=6
    panel=game.box(bubble,0,0,380,108,Color("fff6df"),22,Color("643821"),3)
    panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
    nameplate=game.text(panel,"",18,6,345,29,19,Color("a05122"),false,true)
    speech=game.text(panel,"",18,33,345,68,22,Color("462918"),false,true,true)
    tail=Polygon2D.new()
    tail.color=Color("643821")
    bubble.add_child(tail)
    var inside=Polygon2D.new()
    inside.color=Color("fff6df")
    inside.polygon=PackedVector2Array([Vector2(-13,-3),Vector2(12,-3),Vector2(0,13)])
    tail.add_child(inside)
    tail.polygon=PackedVector2Array([Vector2(-16,-1),Vector2(16,-1),Vector2(0,18)])

func environment():
    var key=str(g.rain)+"/"+str(g.light)
    var still=g.m.s.calm
    if key==sky and still==last_calm:return
    var fresh=sky==""
    sky=key
    last_calm=still
    for a in actors:
        a.calm=still
        if still:
            a.step_aside(Vector2.ZERO,1.0)
            if a.walking:a.position=a.path.get_point_position(a.path.point_count-1)
            a.stop()
        # At night, preserve the warm color of illuminated clothes and faces.
        a.self_modulate=Color.WHITE

    if not fresh:cancel()
    for v in g.locals:
        if v.node.walking:continue
        v.arrived=false
        v.wait=.7+cast.find(v.node)*.82
        if g.light==3:v.wait+=2.8
        if v.node.hold>0:v.node.stop()
        v.node.act(task(v),v.wait-.1)

func task(v):
    if g.light==3:return "lamp"
    if g.rain:
        if v.node.name in ["shopkeeper","rook","crane"]:return "detail"
        return "task"
    if g.light==2 and v.next%2==0:return "lamp"
    if v.node.name=="finn" and g.scene_id not in ["muddyshore","boatdock","lilypond"]:return "task"
    return "detail" if v.next%2==0 else "task"

func reset_routes():
    cancel()
    for i in g.locals.size():
        var v=g.locals[i]
        var a=v.node
        if g.blocked(a.position) or (a.walking and g.blocked(a.path.get_point_position(a.path.point_count-1))):
            a.stop()
            a.position=g.along(.59) if g.blocked(v.points[0]) else v.points[0]
            v.next=1
            v.wait=1.2
        if not a.walking:a.act(task(v),1.1)

func cancel():
    for actor in pair:
        actor.stop()
    words.clear()
    pair.clear()
    speaking=null
    bubble.visible=false
    social_clock=32.0
    remaining=0.0

func hit(p):
    if not can_talk():return false
    if bubble.visible and Rect2(bubble.position,Vector2(380,108)).has_point(p):
        advance()
        return true
    var target
    var distance=INF
    for actor in cast:
        var feet=g.actor_pixel(actor)
        var h=feet.distance_to(g.actor_pixel(actor,true))
        if absf(p.x-feet.x)>h*.30+7 or p.y>feet.y+7 or p.y<feet.y-h-4:continue
        var d=p.distance_to(feet-Vector2(0,h*.5))
        if d<distance:
            distance=d
            target=actor
    if not target:return false
    if target in pair:
        if bubble.visible:advance()
        return true
    greet(target)
    return true

func can_talk():
    return not g.busy and game.overlay=="" and (g.preview or not game.split) and not game.replaying and not g.helping

func greet(target):
    var who=str(target.name)
    var n=turns.get(who,0)
    var lines=Lines.HELLO[who][n%2]
    if g.rain:lines=Lines.RAIN[(cast.find(target)+n)%4]
    elif g.light==3:lines=Lines.NIGHT[who]
    turns[who]=n+1
    cancel()
    target.stop()
    g.clara.stop()
    pair=[target,g.clara]
    words=lines.duplicate()
    if not g.m.s.calm and g.clara.position.distance_to(target.position)>205:
        # Find a point on the accessible road on Clara's side of her neighbor.
        var route=g.graph.get_point_path(g.graph.get_closest_point(target.position),g.graph.get_closest_point(g.clara.position))
        for pt in route:
            if absf(pt.x-target.position.x)>151 and not g.blocked(pt):
                g.travel(g.clara,pt)
                break
    elif g.clara.position.distance_to(target.position)<80 and not g.m.s.calm:
        g.travel(g.clara,g.snap(target.position+Vector2(145 if target.position.x<620 else -145,0)))
    face_pair()
    if not g.clara.walking:advance()

func meet():
    if not can_talk():return
    if pair.size():
        if bubble.visible:advance()
        return
    cancel()
    pair=[cast[0],cast[1]]
    words=place[4 if g.done(place[0]) else 3].duplicate()
    for a in pair:a.stop()
    if g.m.s.calm:
        advance()
        return
    # Prefer a segment with room for both people and a clear view of Clara.
    var best=INF
    var stops=[]
    for f in [.29,.36,.43,.50,.57,.64,.71]:
        var a=g.along(f-.10)
        var b=g.along(f+.10)
        if g.blocked(a) or g.blocked(b) or absf(a.x-b.x)<78:continue
        var cost=pair[0].position.distance_to(a)+pair[1].position.distance_to(b)
        for pt in [a,b]:
            for actor in actors:
                if actor not in pair:cost+=maxf(0,142-pt.distance_to(actor.position))*6
        if cost<best:
            best=cost
            stops=[a,b]
    if stops.size():
        for i in 2:
            if pair[i].position.distance_to(stops[i])>36:g.travel(pair[i],stops[i])
    if not pair[0].walking and not pair[1].walking:advance()

func face_pair():
    if pair.size()!=2:return
    for i in 2:
        if not pair[i].walking:pair[i].face(pair[1-i].position)

func advance():
    if words.is_empty():
        cancel()
        return
    face_pair()
    var i=2-words.size()
    var actor=pair[i]
    var line=words.pop_front()
    remaining=clampf(1.5+line.length()*.051,2.7,4.4)
    if i==0:chat_count+=1
    if not g.m.s.calm:
        if g.light==3:
            for a in pair:
                if a!=g.clara:a.act("lamp",remaining+.35)
        if g.light==3 and actor!=g.clara:pass
        elif i==0:actor.greet(.68)
        elif actor!=g.clara:actor.act("cheer",.96)
        else:actor.greet(.86)
    display(actor,line)

func display(actor,line):
    speaking=actor
    nameplate.text=game.CAST[actor.name]
    speech.text=line
    bubble.visible=true
    track()

func track():
    var head=g.actor_pixel(speaking,true)
    var left=clampf(head.x-190,16 if g.preview else 112,882)
    var top=head.y-140
    # Keep both faces visible even when the path slopes away from the viewer.
    for a in actors:
        if a==speaking:continue
        var brow=g.actor_pixel(a,true)
        if brow.x>left-35 and brow.x<left+415 and brow.y>top-34 and brow.y<top+116:
            top=maxf(95,brow.y-122)
    var under=top<94
    if under:top=g.actor_pixel(speaking).y+26
    if not g.preview and left>690 and top<174:left=690
    bubble.position=Vector2(left,clampf(top,95,503)).round()
    tail.position=Vector2(clampf(head.x-left,25,355),1 if under else 107)
    tail.scale.y=-1 if under else 1
    var fade=1.0 if g.m.s.calm else minf(1,remaining*5.0)
    bubble.modulate=Color(1/g.modulate.r,1/g.modulate.g,1/g.modulate.b,fade)

func celebrate(id):
    cancel()
    reaction_until=1.28
    var nearest=cast[0]
    for a in cast:
        a.stop()
        a.face(g.clara.position)
        if a.position.distance_to(g.clara.position)<nearest.position.distance_to(g.clara.position):nearest=a
        if not g.m.s.calm:
            a.act("cheer" if a==cast[0] or id==place[0] else "wave",1.14+cast.find(a)*.26)
    if id==place[0] and not g.preview:
        remaining=3.0
        display(nearest,place[5])

func activity(v,delta):
    var a=v.node
    if a in pair or a.walking or a.hold>0:return
    if v.arrived:
        v.arrived=false
        var pause=2.2+.65*((v.next+cast.find(a))%3)
        if g.rain:pause+=1.3
        if g.light==3:pause+=2.5
        a.face(Vector2(640,a.position.y))
        a.act(task(v),pause)
        v.wait=.45
        return
    v.wait-=delta
    if v.wait>0:return
    for trial in v.points.size():
        var pt=v.points[v.next]
        v.next=(v.next+1)%v.points.size()
        if g.blocked(pt) or a.position.distance_to(pt)<40:continue
        var free=true
        for other in actors:
            if other==a:continue
            var end=other.path.get_point_position(other.path.point_count-1) if other.walking else other.position
            if pt.distance_to(end)<117:free=false
        if not free:continue
        a.walk_speed=v.pace*(1.15 if g.rain else (.84 if g.light==3 else 1.0))
        v.arrived=true
        g.travel(a,pt)
        return
    v.wait=1.35

func tick(delta):
    if not bubble.visible and not pair.is_empty() and not pair[0].walking and not pair[1].walking:advance()
    if bubble.visible:
        remaining-=delta
        if remaining<=0:advance()
        else:track()
    reaction_until-=delta
    if not can_talk() and not g.busy and (pair.size() or bubble.visible):cancel()
    if g.m.s.calm:return
    # Reserve both sides before walkers reach one another. Keep the
    # centreline unchanged for routing, arrival and the next tap.
    var offsets=[]
    for person in actors:offsets.append(Vector2.ZERO)
    for i in actors.size():
        var a=actors[i]
        for j in i:
            var other=actors[j]
            var gap=a.position-other.position
            if gap.length_squared()>230.*230.:continue
            var v1=Vector2(sin(a.heading),cos(a.heading))*a.walk_speed if a.walking else Vector2.ZERO
            var v2=Vector2(sin(other.heading),cos(other.heading))*other.walk_speed if other.walking else Vector2.ZERO
            var v=v1-v2
            var projected=gap+v*clampf(-gap.dot(v)/maxf(1.,v.length_squared()),0.,.383)
            var close=1.-smoothstep(52.,114.,projected.length())
            if close<.001:continue
            var side=1. if i%2 else -1.
            var lane=Vector2(0,side)
            if not a.walking and not other.walking:
                lane=gap.normalized() if gap.length()>.01 else Vector2(side,0)
            elif absf(v.y)>absf(v.x)*1.12:
                lane=Vector2(side,0)
            if absf(projected.dot(lane))>9 and projected.dot(lane)<0:lane=-lane
            var width=48. if a.walking and other.walking else 45.
            offsets[i]+=lane*close*width
            offsets[j]-=lane*close*width
    for i in actors.size():
        var a=actors[i]
        var wish=offsets[i].limit_length(63)
        if g.scene_id=="barnyard" and a.position.x>793:
            wish.y=clampf(wish.y,-40.,40.)
        elif g.scene_id in ["lilypond","boatdock","muddyshore","greenhouse"] and a.position.y<547:
            wish.x=clampf(wish.x,-37.,37.)
        a.step_aside(wish,delta)
    if g.busy or g.helping or reaction_until>0:return
    if can_talk() and pair.is_empty() and not g.clara.walking and chat_count==0:
        social_clock-=delta
        if social_clock<=0:meet()
    for v in g.locals:activity(v,delta)
