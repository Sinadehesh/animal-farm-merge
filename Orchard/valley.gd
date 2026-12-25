extends Node2D
## Navigation coordinates are a horizontal metric plane at eighty units per metre.
## Only name tags, tutorial hints and particles use the screen coordinate system.
const Neighbors=preload("res://neighbors.gd")
const Places=preload("res://neighborhood.gd")
var neighborhood
var helping=false
var demo_index=0
var demo_kind=""
var sound_floor
const Walker=preload("res://walker.gd")
const Sections=preload("res://sections.gd")
const DEEDS={"farm1":[14,48],"hay1":[37,40],"fert1":[59,40],"aqua1":[88,42],"flower1":[52,84]}
var layouts=JSON.parse_string(FileAccess.get_file_as_string("res://gardens.json"))
var m
var art
var layout
var scene_id=""
var graph
var people
var clara
var locals=[]
var light=0
var rain=false
var work_id=""
var busy=false
var job_pin
var preview=false
var restored=true
var tour_sky=1
var tour_rain=false
var road=[]
var last_mask=[]
var last_focus=""
var plans=JSON.parse_string(FileAccess.get_file_as_string("res://landmarks.json"))
var sections
var cached_plans={}
var stage=-1
var staged={}
var rotor

var island
var model3d
var walks=[]
var yaw=0.0
var elevation=.573
var zoom=16.56
var split_view=false
var inspect=false
var aim=Vector3(0,1.24,-.47)
var dragging=false
var screen_down=Vector2.ZERO
var screen_prev=Vector2.ZERO
var rotated=false
var cam_yaw=0.
var cam_pitch=.573
var shake=0.0

func floor_point(p):
    return Vector3((p.x-640.)/80.,0,(p.y-500.)/80.)
func coord(p):return Vector2(640+p.x*80,500+p.z*80)
func deck(p):
    if scene_id=="barnyard" and done("barn1") and absf(p.z-1.25)<1.17:
        return island.arch_height(p.x)
    if scene_id in ["muddyshore","boatdock","lilypond"] and p.z<.3 and absf(p.x+2.)<1.17:return .136
    return .012
func screen(p,dy=0.0):
    var at=floor_point(p)
    at.y=deck(at)+dy
    return island.camera.unproject_position(at)
func actor_pixel(a,top=false):
    return screen(a.position+a.aside,a.rig.view_height if top else 0.)
func cast_ray(pixel):
    var cam=island.camera
    var ray=cam.project_ray_normal(pixel)
    var base=cam.project_ray_origin(pixel)
    var plane=base-ray*(base.y/ray.y)
    var h=deck(plane)
    return coord(plane+ray*h/ray.y)
func vector(pt):return Vector2(pt[0]*12.8,pt[1]*9.22-54)
func spot(id):
    if island and island.marks.has(id):return coord(island.marks[id])
    var near=layout.sites.get(id,DEEDS.get(id,[50,57]))
    return Vector2(clampf(near[0]*12.8,144,1130),clampf(near[1]*7.13+96,245,785))
func done(id):
    if preview:
        return staged.has(id) if stage>=0 else restored
    return m.s.done.has(id)

func routes():
    # The first eight points define the through path, the following spurs
    # are used as work and social stops. Heights here are horizontal Z values.
    var profiles={
        "barnyard":[1.82,1.59,1.25,1.25,1.25,1.25,1.25,1.25],
        "henhouse":[1.1,1.02,1.54,1.86,1.91,1.52,1.12,.52],
        "bigbarn":[.84,1.19,1.22,1.22,1.22,1.22,1.22,.84],
        "fieldgate":[1.82,1.27,.45,.691,1.071,1.879,1.83,1.52],
        "berryrows":[.956,1.582,1.795,1.228,.86,.54,.935,1.392],
        "orchard":[1.714,1.524,.869,.427,.534,1.247,1.713,1.455],
        "meadow":[.881,1.411,1.744,1.207,.826,.356,.572,1.191],
        "stables":[1.924,1.612,1.026,.336,.361,1.022,1.522,1.239],
        "windmill":[1.071,1.27,.815,.385,.716,1.67,1.771,1.146],
        "leafpiles":[.842,1.031,1.579,1.742,1.244,.513,.763,1.014],
        "compostbins":[.937,1.328,.895,.577,.615,1.448,1.845,1.423],
        "mushrooms":[1.853,1.371,.72,.599,.854,1.686,1.52,.829],
        "muddyshore":[1.344,1.523,1.145,.842,.997,1.388,1.579,1.172],
        "lilypond":[1.903,1.756,1.128,.85,1.094,1.636,1.236,1.02],
        "boatdock":[1.51,1.247,1.141,1.082,1.431,1.704,1.323,.955],
        "gardengate":[.572,1.163,1.723,1.512,1.088,.642,1.017,1.582],
        "rosearch":[1.744,1.268,.963,1.481,1.625,1.017,.781,1.04],
        "greenhouse":[1.647,1.082,.917,1.263,1.521,1.51,.91,.496],
        "town":[1.425,.962,1.284,1.717,1.76,1.319,.916,1.296],
        "market":[.964,1.384,1.255,.606,.638,1.104,1.385,1.014]
    }
    var coast=scene_id in ["lilypond","muddyshore","boatdock"]
    var left=-2. if coast else (-1.52 if scene_id=="greenhouse" else -2.98)
    var fork=-1.24
    match scene_id:
        "lilypond":fork=-6.66
        "muddyshore","boatdock","greenhouse":fork=-4.174
        "rosearch","gardengate":fork=-4.71
        "fieldgate":fork=-3.342
    var x=[-6.58,-4.87,left,0.,1.,3.18,5.06,6.57]
    if scene_id=="barnyard":
        x[5]=2.12
        x[6]=6.26
    var main=[]
    for i in x.size():main.append([x[i],profiles[scene_id][i]])
    var w=[main,[main[2],[left,fork]],[main[4],[1.,.39 if coast else -1.03]],
      [main[3],[0.,3.825]],[main[1],[-5.31,.153 if coast else -.27]]]
    if scene_id!="barnyard":
        w.append([main[6],[5.16,.156 if coast else -1.096]])
    walks=[]
    for route in w:
        var arr=[]
        for pt in route:arr.append(coord(Vector3(pt[0],0,pt[1])))
        walks.append(arr)

func build_paths():
    graph=AStar2D.new()
    road=[]
    var nodes={}
    routes()
    for route in walks:
        var before=-1
        for coords in route:
            var pt=coords
            if before>=0:
                var start=graph.get_point_position(before)
                var segments=ceili(pt.distance_to(start)/11.0)
                for k in range(1,segments):
                    var n=graph.get_point_count()
                    graph.add_point(n,start.lerp(pt,float(k)/segments))
                    graph.connect_points(before,n)
                    before=n
            var index=nodes.get(pt,-1)
            if index<0:
                index=graph.get_point_count()
                graph.add_point(index,pt)
                nodes[pt]=index
            if before>=0:graph.connect_points(before,index)
            before=index
        if road.is_empty():
            for n in graph.get_point_count():road.append(graph.get_point_position(n))

func along(fraction):
    return road[roundi((road.size()-1)*fraction)]

func populate(model,visit=""):
    m=model
    art=m.db.art
    preview=visit!=""
    scene_id=visit if preview else m.s.zone
    layout=layouts[scene_id]
    helping=false
    demo_index=0
    demo_kind=""
    neighborhood=null
    if not cached_plans.has(scene_id):
        var sites=DEEDS if scene_id=="market" else layout.sites
        cached_plans[scene_id]=Sections.new(sites,plans[scene_id])
    sections=cached_plans[scene_id]
    stage=-1
    staged.clear()
    job_pin=null
    rotor=null
    for o in get_children():
        remove_child(o)
        o.queue_free()
    locals=[]
    last_mask=[]
    model3d=Node3D.new()
    model3d.name="Sunnyvale3D"
    add_child(model3d)
    island=preload("res://homestead.gd").new()
    build_paths()
    people=Node2D.new()
    add_child(people)
    var home=along(.35 if scene_id=="barnyard" else .50)
    clara=actor("clara",home,layout.size)
    if not sound_floor:
        sound_floor=preload("res://ground.gd").new()
        get_parent().add_child(sound_floor)
        sound_floor.setup(self)
    clara.footfall.connect(sound_floor.contact)
    clara.footfall.connect(step_puff)
    clara.walk_speed=181
    clara.reached.connect(arrive)
    var cast=["hattie","ruby"]
    match scene_id:
        "market":cast=["shopkeeper","rook" if not done("town6") else "poppy"]
        "town":cast=["mayor","shopkeeper","finn"]
        _:
            var land=m.zones[scene_id].land
            if land=="farm":cast=["poppy","hattie"]
            elif land=="aqua":cast=["finn","ruby"]
            elif land=="hay":cast=["hattie","mayor"]
            elif land=="flower":cast=["poppy","finn"]
            elif land=="fert":cast=["poppy","shopkeeper"]
            elif scene_id=="bigbarn":cast=["mayor","ruby"]
            if scene_id=="fieldgate" and not done("town6"):cast=["crane","rook"]
    var notes=Places.PLACES[scene_id]
    for i in cast.size():
        var route=[]
        var stops=notes[i+1] if i<2 else [-2,.55,-4,.64]
        for f in stops:
            var pt=along(f) if f>=0 else walks[mini(walks.size()-1,-int(f))][-1]
            route.append(pt)
        var who=cast[i]
        if blocked(route[0]):route[0]=along(.59)
        var guy=actor(who,route[0],layout.size*(.86 if who=="poppy" else .96))
        var pace={"hattie":115,"ruby":134,"mayor":102,"shopkeeper":120,"finn":131,"poppy":137,"crane":118,"rook":142}[who]
        guy.walk_speed=pace
        guy.direction=1 if i==0 else -1
        guy.heading=.55*guy.direction
        locals.append({"node":guy,"points":route,"next":1,"wait":.6+i*.8,"arrived":false,"pace":pace})
    island.build(self,model3d)
    if island.spins.size():rotor=island.spins[0]
    props()
    work_id=""
    busy=false
    job_pin=Node2D.new()
    add_child(job_pin)
    neighborhood=Neighbors.new(self)
    reset_view()
    camera(false,true)

func props(changed=""):
    last_focus=m.s.focus
    last_mask=sections.flags(self)
    island.change(changed!="" and changed!="focus")
    if changed=="replay" and stage>0:
        burst(spot(sections.groups[stage-1][0]))

func set_stage(step):
    stage=step
    staged.clear()
    if step>=0:
        restored=step==sections.groups.size()
        for i in step:
            for id in sections.groups[i]:staged[id]=true
    props("replay" if step>0 else "view")
    end_help()
    if not clara.walking:clara.stop()
    if blocked(clara.position) or (clara.walking and blocked(clara.path.get_point_position(clara.path.point_count-1))):
        clara.stop()
        clara.position=along(.40)
    neighborhood.reset_routes()
    if step>0:
        var marker=sections.groups[step-1][0]
        if neighborhood.place[0] in sections.groups[step-1]:marker=neighborhood.place[0]
        neighborhood.celebrate(marker)
        if not m.s.calm:
            if restored:clara.act("jump",.71)
            else:clara.greet(.88)

func blocked(p):
    var at=floor_point(p)
    if scene_id=="barnyard" and not done("barn1") and at.x>2.14:return "Repair the footbridge first."
    if scene_id=="muddyshore" and not done("aqua30") and at.z<.20:return "Repair the jetty first."
    if scene_id=="boatdock" and not done("aqua23") and at.z<.20:return "Replace the missing boards first."
    if scene_id=="lilypond" and not done("aqua15") and at.z<.20:return "Rebuild the stone bridge first."
    if scene_id=="fieldgate" and not done("farm6") and at.z < -1.05 and absf(at.x+2.98)<.95:return "Fix the field gate first."
    if scene_id=="greenhouse" and not done("flower23") and at.z<-1.29 and absf(at.x+1.52)<.87:return "Open the greenhouse first."
    return ""
func work_position(id):
    var p=snap(spot(id)+Vector2(-53,16))
    if not blocked(p):return p
    if scene_id=="barnyard":return snap(Vector2(792,600))
    return along(.38)

func actor(who,at,h):
    var a=Walker.new()
    a.name=who
    a.calm=m.s.calm
    a.position=at
    a.height=h
    people.add_child(a)
    return a
func snap(p):return graph.get_point_position(graph.get_closest_point(p))
func travel(a,p):
    var pts=graph.get_point_path(graph.get_closest_point(a.position),graph.get_closest_point(p))
    if blocked(snap(p)):
        if a==clara and busy:arrive()
        return
    if pts.size()<2 or m.s.calm:
        a.stop()
        a.position=snap(p)
        if a==clara:arrive()
        return
    var simple=PackedVector2Array([a.position])
    for i in range(1,pts.size()-1):
        var bend=(pts[i]-pts[i-1]).normalized().dot((pts[i+1]-pts[i]).normalized())
        if (pts[i]-simple[-1]).length()>60 or (bend<.96 and (pts[i]-simple[-1]).length()>7):
            simple.append(pts[i])
    simple.append(pts[-1])
    a.follow(simple)
    if a==clara and busy:a.duration=min(2.12,a.duration)
    elif a in neighborhood.pair:a.duration=max(a.duration*.76,min(a.duration,2.1))

func reset_view():
    inspect=false
    var framing={
        "henhouse":[.247,.628],"fieldgate":[-.18,.655],"berryrows":[.18,.701],
        "orchard":[-.22,.575],"meadow":[.224,.617],"stables":[-.197,.579],
        "windmill":[-.173,.512],"leafpiles":[.27,.547],"compostbins":[-.197,.612],
        "mushrooms":[.212,.507],"muddyshore":[.219,.688],"boatdock":[-.191,.636],
        "lilypond":[.153,.693],"gardengate":[-.139,.671],"rosearch":[.155,.651],
        "greenhouse":[-.19,.533],"town":[.079,.54],"market":[-.135,.568]}
    var start=framing.get(scene_id,[0.,.573])
    yaw=start[0]
    elevation=start[1]
    cam_yaw=yaw
    cam_pitch=elevation
    zoom=16.56
    dragging=false
    rotated=false

func orbit(delta):
    yaw=clampf(yaw-delta.x*.0057,-1.26,1.26)
    elevation=clampf(elevation+delta.y*.0041,.336,1.014)
    if m.s.calm:camera(split_view,true)

func camera(split,instant=false):
    split_view=split
    if instant:frame_camera(1.,true)

func frame_camera(dt,instant=false):
    var cam=island.camera
    var ratio=1. if instant or m.s.calm else 1.-exp(-dt*12.4)
    cam_yaw=lerpf(cam_yaw,yaw,ratio)
    cam_pitch=lerpf(cam_pitch,elevation,ratio)
    var pivot=Vector3(.0,1.56,-.63)
    if scene_id in ["windmill","town","greenhouse"]:
        pivot+=Vector3(0,.477,-.336)
    if scene_id in ["lilypond","muddyshore","boatdock"]:pivot.z-=.526
    if scene_id=="windmill":pivot.y+=.461
    var span=zoom*1.079 if scene_id=="windmill" else zoom
    if inspect and not split_view:
        pivot=floor_point(clara.position)
        pivot.y=1.25+deck(pivot)
        span=zoom*.60
    if split_view:
        span=15.7
        pivot=floor_point(clara.position)
        pivot.y=1.15
        pivot.z-=.78
        pivot+=Vector3(cos(cam_yaw),0,-sin(cam_yaw))*3.34
    aim=aim.lerp(pivot,ratio)
    cam.size=lerpf(cam.size,span,ratio)
    var jitter=Vector3.ZERO
    if shake>.002 and not m.s.calm:
        jitter=Vector3(randf_range(-1.,1.),randf_range(-.7,.7),0.)*shake
        shake=move_toward(shake,0.,dt*1.35)
    else:shake=0.
    cam.position=aim+jitter+Vector3(sin(cam_yaw)*cos(cam_pitch),sin(cam_pitch),cos(cam_yaw)*cos(cam_pitch))*19.
    cam.look_at(aim+jitter*.4)
    if job_pin and job_pin.get_child_count() and m.s.focus:
        var p=screen(spot(m.s.focus),.52)
        var button=job_pin.get_child(0)
        job_pin.position=Vector2(clampf(p.x,153,1196),clampf(p.y,226,612))-button.get_meta("base",p)

func time_of_day():
    var l=m.s.light
    if l==0:
        var hour=Time.get_time_dict_from_system().hour
        l=3 if hour<6 or hour>=21 else (2 if hour>=18 or hour==6 else 1)
    if m.s.queue.size():
        var line=m.s.queue.front()
        if line.size()>4 and line[4] in ["storm","rain","friends"]:l=3
        if "that night" in line[1].to_lower():l=3
    return l
func set_sky():
    light=tour_sky if preview else time_of_day()
    rain=m.s.weather==2 or (m.s.weather==0 and floori(m.now()/600.0)%7==2)
    if m.s.queue.size() and m.s.queue[0].size()>4 and m.s.queue[0][4] in ["storm","rain","friends"]:rain=true
    if preview:rain=tour_rain
    if m.s.mute:sound_floor.stop()
    if scene_id=="bigbarn":rain=false
    neighborhood.environment()
    get_parent().get_node("Atmosphere").rain(rain and not m.s.calm)
    island.sky(light,rain,0.)
func repair(id):
    if preview or busy:return
    neighborhood.cancel()
    work_id=id
    busy=true
    for v in locals:
        v.node.stop()
        v.node.face(work_position(id))
    travel(clara,work_position(id))

func work_type(title):
    var verb=title.get_slice(" ",0)
    if verb in ["Plant","Pot","Sow","Graft","Mulch"]:return "plant"
    if verb in ["Water","Grow","Mist"] or title in ["Feed the roses","Feed the plants"]:return "water"
    if verb in ["Sweep","Clear","Rake","Scrub","Pull","Mop","Clean","Weed","Muck","Wipe","Brush"]:return "sweep"
    if verb in ["Build","Fix","Mend","Lay","Repair","Rebuild","Patch","Fit","Replace","Saw","Fence","Restore","Hang"]:return "hammer"
    return "wave"

func help_out():
    if not preview or busy or helping or get_parent().replaying:return
    neighborhood.cancel()
    var jobs=["sweep","plant","water","hammer"]
    var first="sweep"
    if scene_id in ["greenhouse","lilypond","rosearch","compostbins","berryrows"]:first="water"
    elif scene_id in ["orchard","meadow","gardengate","mushrooms","fieldgate"]:first="plant"
    elif scene_id in ["stables","windmill","muddyshore","boatdock","bigbarn"]:first="hammer"
    demo_kind=jobs[(jobs.find(first)+demo_index)%4]
    demo_index+=1
    helping=true
    var best=INF
    var stop=along(.50)
    for f in [.29,.38,.48,.56,.63,.74]:
        var pt=along(f)
        if blocked(pt) or pt.y>675 or pt.y<348:continue
        var cost=absf(pt.distance_to(clara.position)-160)
        for v in locals:
            cost+=maxf(0,193-pt.distance_to(v.node.position))*3
        if cost<best:
            best=cost
            stop=pt
    for v in locals:
        v.node.stop()
        v.node.face(stop)
        if not m.s.calm:v.node.act(neighborhood.task(v),.85)
    travel(clara,stop)

func end_help():
    if helping:clara.stop()
    helping=false
    demo_kind=""

func arrive():
    if helping:
        clara.direction=1 if clara.position.x<680 else -1
        clara.act(demo_kind,2.14)
        get_parent().sound("knock" if demo_kind=="hammer" else "whoosh")
        return
    if work_id=="" or not busy:return
    var id=work_id
    work_id=""
    var kind=work_type(m.db.jobs[id].name)
    clara.direction=1 if spot(id).x>=clara.position.x else -1
    if not m.s.calm:
        clara.act(kind,.96)
        if kind=="hammer":
            for i in 3:
                await get_tree().create_timer(.154).timeout
                get_parent().sound("knock")
                kick_shake(.11)
                step_puff(i%2==0,spot(id))
                await get_tree().create_timer(.128).timeout
        else:
            get_parent().sound("whoosh" if kind!="wave" else "sparkle")
            await get_tree().create_timer(.93).timeout
    clara.stop()
    var prev_money=m.s.money
    var prev_xp=m.db.jobs[id].xp
    if m.finish(id):
        props(id)
        burst(spot(id))
        kick_shake(.18)
        float_reward(spot(id),"+%d XP  +%d coins"%[prev_xp,m.s.money-prev_money])
        neighborhood.celebrate(id)
        if not m.s.calm:
            if neighborhood.place[0]==id or not last_mask.has(0):clara.act("jump",.69)
            else:clara.greet(.85)
        get_parent().sound("taskdone")
        if not m.s.calm:await get_tree().create_timer(.93).timeout
    busy=false
    get_parent().finish_repair()

func kick_shake(power):
    if not m.s.calm:shake=maxf(shake,power)

func step_puff(_left,at_pos=Vector2.INF):
    if not m or m.s.calm or DisplayServer.get_name()=="headless" or not island:return
    var pt=clara.position+clara.aside if at_pos==Vector2.INF else at_pos
    var pos=screen(pt,.04)
    var puff=CPUParticles2D.new()
    add_child(puff)
    puff.position=pos
    puff.amount=4
    puff.emitting=false
    puff.one_shot=true
    puff.lifetime=.38
    puff.explosiveness=.92
    puff.spread=72.
    puff.direction=Vector2.UP
    puff.initial_velocity_min=18.
    puff.initial_velocity_max=48.
    puff.gravity=Vector2(0,95.) if rain else Vector2(0,-14.)
    puff.scale_amount_min=3.0
    puff.scale_amount_max=5.5
    puff.color=Color(.76,.93,1.,.55) if rain else Color(.95,.87,.72,.45)
    puff.finished.connect(puff.queue_free)
    puff.emitting=true

func float_reward(p,words):
    if m.s.calm or DisplayServer.get_name()=="headless":return
    var top=get_parent().top_layer
    if not is_instance_valid(top):return
    var scr=screen(p,.95)
    var lbl=Label.new()
    lbl.text=words
    lbl.position=Vector2(clampf(scr.x-150.,24.,950.),clampf(scr.y-42.,96.,640.))
    lbl.size=Vector2(300,38)
    lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    lbl.mouse_filter=Control.MOUSE_FILTER_IGNORE
    lbl.add_theme_font_override("font",get_parent().bold)
    lbl.add_theme_font_size_override("font_size",22)
    lbl.add_theme_color_override("font_color",Color("fff3a8"))
    lbl.add_theme_constant_override("outline_size",6)
    lbl.add_theme_color_override("font_outline_color",Color("563120"))
    top.add_child(lbl)
    var tw=lbl.create_tween().set_parallel()
    tw.tween_property(lbl,"position:y",lbl.position.y-64.,1.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    tw.tween_property(lbl,"modulate:a",0.,1.15).set_delay(.38)
    tw.chain().tween_callback(lbl.queue_free)

func burst(p):
    if m.s.calm:return
    var scr=screen(p,.55)
    var stars=CPUParticles2D.new()
    add_child(stars)
    stars.position=scr
    stars.texture=load("res://"+art.ui.star)
    stars.amount=20
    stars.emitting=false
    stars.one_shot=true
    stars.lifetime=1.05
    stars.explosiveness=.94
    stars.spread=84
    stars.direction=Vector2.UP
    stars.initial_velocity_min=105
    stars.initial_velocity_max=255
    stars.gravity=Vector2(0,330)
    stars.scale_amount_min=.035
    stars.scale_amount_max=.08
    stars.finished.connect(stars.queue_free)
    stars.emitting=true
    var confetti=CPUParticles2D.new()
    add_child(confetti)
    confetti.position=scr
    confetti.amount=24
    confetti.emitting=false
    confetti.one_shot=true
    confetti.lifetime=1.15
    confetti.explosiveness=.90
    confetti.spread=135
    confetti.direction=Vector2.UP
    confetti.initial_velocity_min=80
    confetti.initial_velocity_max=215
    confetti.gravity=Vector2(0,260)
    confetti.angular_velocity_min=-360.
    confetti.angular_velocity_max=360.
    confetti.scale_amount_min=5.0
    confetti.scale_amount_max=9.0
    var grad=Gradient.new()
    grad.colors=PackedColorArray([Color("ff5e7e"),Color("ffd24c"),Color("56d9b8"),Color("fff5d6")])
    confetti.color_initial_ramp=grad
    confetti.finished.connect(confetti.queue_free)
    confetti.emitting=true
    var ring_fx=Polygon2D.new()
    var pts=PackedVector2Array()
    for i in 24:
        var a=i*TAU/24.
        pts.append(Vector2(cos(a),sin(a))*16.)
    ring_fx.polygon=pts
    ring_fx.position=scr
    ring_fx.color=Color(1.,.90,.48,.48)
    add_child(ring_fx)
    var tw=ring_fx.create_tween().set_parallel()
    tw.tween_property(ring_fx,"scale",Vector2.ONE*5.2,.46).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tw.tween_property(ring_fx,"modulate:a",0.,.46)
    tw.chain().tween_callback(ring_fx.queue_free)
func _process(delta):
    if not m or not island:return
    frame_camera(delta)
    if helping and not clara.walking and (clara.hold<=0 or (m.s.calm and clara.hold<1.6)):
        var finish=demo_kind
        end_help()
        if not m.s.calm:
            burst(clara.position+Vector2(clara.direction*54,-44))
            clara.act("jump",.66)
            neighborhood.celebrate(finish)
        get_parent().sound("taskdone")
    elif helping and m.s.calm:clara.hold-=delta
    neighborhood.tick(delta)
    island.animate(delta)
