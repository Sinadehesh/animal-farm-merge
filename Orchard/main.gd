extends Node
## A single scene keeps the village alive while the worktable slides into view.
const Rules=preload("res://campaign.gd")
const INK=Color("563120")
const HONEY=Color("9b552c")
const PAPER=Color("fff2d6")
const GREEN=Color("277343")
const CAST={"clara":"Clara","mayor":"Mayor Bramble","ruby":"Ellis","hattie":"Bram","poppy":"Mae","finn":"Mira","shopkeeper":"Marigold","rook":"Rook","crane":"Mr. Crane","narrator":"Sunnyvale","stranger":"The man in grey","letter":"R. Grimsby","note":"A Friend"}
const SIDE=740
const TILE=80
const START=Vector2(768,76)
@onready var garden=$Valley
@onready var hud=$Interface/HUD
@onready var modal=$Interface/Modal
@onready var top_layer=$Interface/Top
var m
var db
var s
var art
var test_mode=false
var split=false
var overlay=""
var page=0
var chosen=-1
var drag=-1
var hover_slot=-1
var ghost
var ghost_shadow
var press=Vector2.ZERO
var elapsed=0.0
var tick_left=0.0
var note_time=0.0
var idle_hint=0.0
var merge_streak=0
var last_merge_t=-10.0
var last_level=1
var toast_box
var refs={}
var bold
var slots=[]
var active_dialog=""
var audio={}
var message=""
var cooldown_labels={}
var board_hint
var fair_text
var last_sky=-1
var save_pending=false
var closing=false
var tour_id=""
var return_overlay=""
var replaying=false
var replay_left=0.0

func _ready():
    m=Rules.new(not test_mode)
    db=m.db
    s=m.s
    art=db.art
    last_level=int(s.level)
    bold=FontVariation.new()
    bold.base_font=ThemeDB.fallback_font
    bold.variation_embolden=.65
    garden.populate(m)
    graphics()
    split=s.queue.is_empty() and not s.done.has("barn1")
    if s.queue.size():overlay="story"
    music()
    draw_all()
    get_tree().auto_accept_quit=false

func _notification(what):
    if not m:return
    if what in [NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
        m.save()
        if what==NOTIFICATION_WM_CLOSE_REQUEST:leave()
        elif what==NOTIFICATION_APPLICATION_PAUSED:$Music.stream_paused=true
    elif what==NOTIFICATION_APPLICATION_RESUMED:
        $Music.stream_paused=false
        m.tick()
        chosen=-1
        draw_all()
    elif what==NOTIFICATION_WM_GO_BACK_REQUEST:
        back()
func _process(delta):
    if not m:return
    note_time-=delta
    if note_time<=0 and toast_box:
        toast_box.queue_free()
        toast_box=null
    if tour_id:
        if replaying:
            replay_left-=delta
            if replay_left<=0:advance_replay()
        return
    elapsed+=delta
    tick_left-=delta
    if split and overlay=="" and drag<0 and not garden.busy and not s.calm:
        idle_hint+=delta
        if idle_hint>=5.5:
            idle_hint=1.5
            pulse_hint_pair()
    else:idle_hint=0.0
    if note_time<=0 and m.notices.size() and overlay!="story":toast(m.notices.pop_front())
    if tick_left<=0:
        tick_left=1
        var old_day=s.day
        m.tick()
        if old_day!=s.day and not garden.busy:
            chosen=-1
            if overlay=="gifts":page=0
            draw_all()
        if save_pending:
            m.save()
            save_pending=false
        if refs.has("energy"):refs.energy.text=str(int(s.energy))
        for i in cooldown_labels:
            var x=m.grid()[i]
            var left=0 if not x else int(x.get("until",x.get("bubble",0)))-m.now()
            if left>0:cooldown_labels[i].text=seconds(left)
            elif drag<0 and overlay=="":
                draw_all()
                break
        if last_sky!=floori(m.now()/60.0):
            last_sky=floori(m.now()/60.0)
            garden.set_sky()
func seconds(n):return "%d:%02d"%[int(n/60),int(n)%60]
func music():
    if DisplayServer.get_name()=="headless":return
    if not $Music.stream:
        $Music.stream=load("res://"+art.music)
        $Music.stream.loop=true
    if s.mute:$Music.stop()
    elif not $Music.playing:$Music.play()
func sound(key,pitch=1.0,vol=-6.0):
    if s.mute or DisplayServer.get_name()=="headless":return
    if not art.sounds.has(key):key="merge"
    if not audio.has(key):audio[key]=load("res://"+art.sounds[key])
    $Effects.stream=audio[key]
    $Effects.volume_db=vol
    var p=pitch
    if is_equal_approx(p,1.0) and key in ["tap","click","knock","coin","pop"]:
        p=randf_range(.95,1.06)
    $Effects.pitch_scale=clampf(p,.75,1.65)
    $Effects.play()
func clear(parent):
    for o in parent.get_children():
        parent.remove_child(o)
        o.queue_free()
func box(parent,x,y,w,h,fill=PAPER,radius=24,edge=INK,stroke=3):
    var n=Panel.new()
    n.position=Vector2(x,y)
    n.size=Vector2(w,h)
    var st=StyleBoxFlat.new()
    st.bg_color=fill
    st.set_corner_radius_all(radius)
    st.set_border_width_all(stroke)
    st.border_color=edge
    if stroke>=3:
        st.shadow_size=6
        st.shadow_color=Color(0.13,.08,.04,.3)
        st.shadow_offset=Vector2(0,4)
    n.add_theme_stylebox_override("panel",st)
    parent.add_child(n)
    return n
func text(parent,words,x,y,w,h,px=21,ink=INK,center=false,weight=false,wrap=false):
    var n=Label.new()
    n.text=str(words)
    n.position=Vector2(x,y)
    n.size=Vector2(w,h)
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    if center:n.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    n.add_theme_color_override("font_color",ink)
    if weight:n.add_theme_font_override("font",bold)
    n.add_theme_font_size_override("font_size",px)
    if wrap:n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    else:
        n.clip_text=true
        n.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
    parent.add_child(n)
    return n
func pic(parent,path,x,y,w,h):
    var n=TextureRect.new()
    if path:n.texture=load("res://"+path)
    n.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    n.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    n.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    n.position=Vector2(x,y)
    n.size=Vector2(w,h)
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    parent.add_child(n)
    return n
func btn(parent,words,x,y,w,h,fn,color="blue",px=21,icon=""):
    var b=TextureButton.new()
    b.ignore_texture_size=true
    b.stretch_mode=TextureButton.STRETCH_SCALE
    b.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
    b.texture_normal=load("res://"+art.kit["btn_"+color])
    b.position=Vector2(x,y)
    b.size=Vector2(w,h)
    b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
    b.pivot_offset=b.size*.5
    b.focus_mode=Control.FOCUS_NONE
    if fn.is_valid():
        b.pressed.connect(func():
            sound("click")
            fn.call())
        b.button_down.connect(func():b.scale=Vector2(.94,.94))
        b.button_up.connect(func():b.scale=Vector2.ONE)
        b.mouse_entered.connect(func():b.modulate=Color(1.07,1.07,1.07))
        b.mouse_exited.connect(func():b.modulate=Color.WHITE)
    else:b.disabled=true
    parent.add_child(b)
    var offset=0
    if icon:
        offset=mini(h-12,w-16)
        pic(b,icon,9 if words else (w-offset)/2.0,(h-offset)/2.0-2,offset,offset)
    if words:
        var l=text(b,words,offset+4,-3,w-offset-8,h,px,Color.WHITE,true,true)
        l.add_theme_constant_override("outline_size",4)
        l.add_theme_color_override("font_outline_color",{"green":Color("346a23"),"blue":Color("195473"),"orange":Color("97431c")}.get(color,INK))
    return b
func toast(words):
    if toast_box:
        toast_box.queue_free()
    note_time=2.1
    toast_box=box(top_layer,24,96,666,50,Color("432717ee"),18,Color("f7c071"),2)
    toast_box.mouse_filter=Control.MOUSE_FILTER_IGNORE
    text(toast_box,words,12,0,642,48,20,Color.WHITE,true,true)
func open(which,pg=0):
    overlay=which
    page=pg
    drag=-1
    hover_slot=-1
    if ghost:ghost.queue_free()
    ghost=null
    if ghost_shadow:ghost_shadow.queue_free()
    ghost_shadow=null
    draw_all()
func back():
    if tour_id:
        tour_close()
        return
    if garden.busy or overlay=="story":return
    if overlay!="":open("")
    elif split:
        split=false
        chosen=-1
        draw_all()
    else:open("settings")
func change():
    if int(s.level)>last_level:
        last_level=int(s.level)
        sound("levelup",1.0,-3.0)
        level_up_fx()
    m.save()
    draw_all()
func draw_all():
    refs={}
    cooldown_labels={}
    slots=[]
    clear(hud)
    clear(modal)
    clear(garden.job_pin)
    if tour_id:
        if garden.scene_id!=tour_id or not garden.preview:garden.populate(m,tour_id)
        garden.set_sky()
        garden.camera(false)
        render_tour()
        return
    if garden.scene_id!=s.zone or garden.preview:garden.populate(m)
    elif garden.last_focus!=s.focus:garden.props("focus")
    garden.set_sky()
    garden.camera(split)
    if overlay=="story":
        popup()
        return
    if not garden.busy:
        header()
        if split:worktable()
        if not split or s.land!="fair":job_card()
        else:fair_card()
        if not split:marker()
    else:
        var p=box(hud,370,690,540,67)
        text(p,db.jobs[s.focus].name if db.jobs.has(s.focus) else "Restoring Sunnyvale",8,4,524,55,23,INK,true,true)
    if overlay!="":popup()
func header():
    var h=box(hud,16,14,696,67,Color("5c3524"),30,Color("3c231a"))
    var i=0
    for key in ["star","energy","coin","gem"]:
        var x=[14,167,309,509][i]
        var w=[142,129,185,168][i]
        var p=box(h,x,10,w,46,Color("40241e"),22,Color("915638"),2)
        pic(p,art.ui[key],-3,-4,52,52)
        var v=str(int(s.level)) if key=="star" else str(int(s.money if key=="coin" else (s.energy if key=="energy" else s.gems)))
        refs[key]=text(p,("Lv. " if key=="star" else "")+v,45,-2,w-48,48,21,Color("fff7dc"),true,true)
        if key=="star" and s.level<=db.levels.size():
            var ratio=float(s.xp)/db.levels[int(s.level)-1]
            box(p,44,37,85,5,Color("865438"),2,INK,0)
            if ratio>0:box(p,44,37,85*ratio,5,Color("ffcc4b"),2,INK,0)
        i+=1
    if not split:
        var title=box(hud,740,14,457,67)
        var name_str=m.zones[s.zone].name if s.zone in m.zones else ("Town Square" if s.zone=="town" else "Market")
        text(title,name_str,20,2,265,44,24,INK,false,true)
        var prog=garden.sections.ids
        var done_cnt=m.count(prog)
        var ratio=float(done_cnt)/maxf(1.,float(prog.size()))
        box(title,20,48,262,9,Color("e4c99b"),4,INK,0)
        if ratio>0:box(title,20,48,maxf(10.,262.*ratio),9,Color("54ad42") if ratio<1. else Color("f2b52c"),4,INK,0)
        text(title,"%d / %d"%[done_cnt,prog.size()],292,4,138,57,22,GREEN,true,true)
        btn(hud,"•••",1202,15,66,65,open.bind("settings"),"blue",23)
    var buttons=[["Map","map",art.buildings.town],["Jobs","jobs",art.ui.jobs],["Market","market",art.portraits.shopkeeper],["Story","journal",art.story.book],["Gifts","gifts",art.ui.gift]]
    for j in buttons.size():
        var v=buttons[j]
        var y=136+j*95
        var b=btn(hud,"",18,y,79,75,open.bind(v[1]),"blue" if j%2==0 else "orange",18,v[2])
        var l=text(hud,v[0],5,y+60,105,30,17,Color.WHITE,true,true)
        l.add_theme_constant_override("outline_size",6)
        l.add_theme_color_override("font_outline_color",INK)
        if v[1]=="gifts" and (s.gift!=s.day or s.crates.size()):
            pic(b,art.kit.badge_alert,54,-6,32,32)
        if v[1]=="jobs" and m.active.any(func(jid):return m.ready(jid)):
            pic(b,art.kit.badge_alert,54,-6,32,32)
    if split:
        btn(hud,"Settings",112,94,152,52,open.bind("settings"),"blue",18)
        btn(hud,"Orders",280,94,140,52,open.bind("orders"),"green",18)
        btn(hud,"Bag %d/%d"%[s.bag.size(),s.slots],436,94,165,52,open.bind("bag"),"orange",18,art.ui.inventory)
    else:
        lens()
        btn(hud,"Orders",1086,107,166,63,open.bind("orders"),"orange",20,art.ui.coin)

func marker():
    var id=s.focus
    if not id or m.place(id)!=s.zone or overlay!="":return
    var p=garden.screen(garden.spot(id),.52)
    p.y=clampf(p.y,200,623)
    p.x=clampf(p.x,158,1170)
    var b=btn(garden.job_pin,"",p.x-36,p.y-94,74,73,action.bind(id),"green" if m.ready(id) else "orange",18,art.ui.hammer)
    b.set_meta("base",p)
    if not s.calm:
        var bob=b.create_tween().set_loops()
        bob.tween_property(b,"position:y",p.y-104,.82).set_trans(Tween.TRANS_SINE)
        bob.tween_property(b,"position:y",p.y-94,.82).set_trans(Tween.TRANS_SINE)
func need_icon(n):
    if n.has("item"):return art.items[n.item][int(n.tier)]
    if n.has("own"):return art.buildings[n.own]
    return {"sold":art.ui.coin,"boxes":art.props.crate,"webs":art.ui.cobweb,"upgrades":art.producers.barn[0]}[n.stat]
func need_name(n):
    if n.has("item"):return db.names[n.item][int(n.tier)]
    if n.has("own"):return "%d coins"%m.cost(n.own)
    return db.stats[n.stat].label
func missing(id):
    for n in db.jobs[id].needs:
        if m.have(id,n)<n.get("n",1):return n
    return null
func need_strip(parent,id,x,y):
    var t=db.jobs[id]
    for j in t.needs.size():
        var n=t.needs[j]
        var done=m.have(id,n)>=n.get("n",1)
        var card=box(parent,x+j*83,y,77,83,Color("e1f4bd") if done else Color("f6dfb4"),15,Color("93b454") if done else Color("d1975d"),2)
        pic(card,need_icon(n),11,0,55,55)
        text(card,"%d / %d"%[min(m.have(id,n),n.get("n",1)),n.get("n",1)],3,53,71,26,17,GREEN if done else INK,true,true)
func job_card():
    var id=s.focus
    var p=box(hud,13 if split else 89,606 if split else 643,704 if split else 1102,177 if split else 140)
    if not id:
        text(p,"Sunnyvale is home.",22,7,450,60,28,INK,false,true)
        text(p,"Keep merging, or explore the valley.",22,67,415,50,20)
        btn(p,"Merge",474,34,205,74,start_board.bind(s.land),"green")
        return
    var t=db.jobs[id]
    var ok=m.ready(id)
    var need=missing(id)
    var job_area=m.place(id)
    var place_name=db.areas[t.land].name if job_area=="market" else (m.zones[job_area].name if m.zones.has(job_area) else "Town Square")
    var who=t.who
    pic(p,art.portraits[who],14,9,83 if split else 113,83 if split else 113)
    var x=105 if split else 136
    text(p,place_name+"   •   "+CAST[who],x,11,330,28,17,HONEY,false,true)
    text(p,t.name,x,40,317 if split else 414,55,22 if split else 25,INK,false,true,true)
    need_strip(p,id,437 if split else 565,12 if split else 27)
    var caption="Ready to repair" if ok else need_name(need)
    var action_name="Repair" if ok else "Merge"
    if ok and t.has("share"):action_name="Deliver"
    if t.needs[0].has("own"):
        action_name="Buy" if ok else "Orders"
        caption=need_name(t.needs[0])
    elif need and need.has("item"):
        var land=m.board(need.item)
        var prod=db.tools[need.item].name if need.item in db.tools else db.producers[land].names[3]
        caption+="  •  "+prod
        if not s.owned.has(land):action_name="Deeds"
        elif split and land==s.land:action_name="How to make"
    elif need and split:action_name="Show me"
    var act_btn
    if split:
        text(p,caption,20,105,432,60,19,GREEN if ok else HONEY,false,true,true)
        act_btn=btn(p,action_name,477,102,209,64,action.bind(id),"green" if ok else "blue")
    else:
        text(p,caption,x,95,413,31,18,GREEN if ok else HONEY,false,true)
        act_btn=btn(p,action_name,844,27,235,88,action.bind(id),"green" if ok else "blue",26,art.ui.hammer if ok else art.ui.merge)
    if ok and not s.calm and act_btn:
        var pulse=act_btn.create_tween().set_loops()
        pulse.tween_property(act_btn,"scale",Vector2.ONE*1.045,.62).set_trans(Tween.TRANS_SINE)
        pulse.tween_property(act_btn,"scale",Vector2.ONE,.62).set_trans(Tween.TRANS_SINE)
    if not split and (ok or action_name!="Merge"):
        btn(hud,"Merge",1065,542,180,73,start_board.bind(s.land),"blue",21,art.ui.merge)

func show_job(id):
    s.focus=id
    s.zone=m.place(id)
    if m.zones.has(s.zone):s.land=m.zones[s.zone].land
    elif s.land=="fair":s.land="barn"
    split=false
    chosen=-1
    overlay=""
    change()
func action(id):
    if garden.busy or not m.active.has(id):return
    s.focus=id
    var t=db.jobs[id]
    if m.ready(id):
        if t.needs[0].has("own"):
            m.finish(id)
            sound("unlock",1.0,-3.0)
            finish_repair()
        else:
            show_job(id)
            garden.repair(id)
            if garden.busy:draw_all()
        return
    var need=missing(id)
    if need.has("own"):
        open("orders")
        return
    var l=m.board(need.item) if need.has("item") else (t.land if t.land!="town" else "barn")
    if not s.owned.has(l):
        open("market")
    elif split and s.land==l:
        if need.has("item"):open("recipe")
        else:
            var key=need.get("item",l)
            var found=false
            for i in 48:
                var x=m.grid()[i]
                if x and m.producer(x) and x.get("chain",l)==key:
                    bounce(slots[i])
                    found=true
            if need.get("stat")=="upgrades":open("market",1)
            elif need.has("stat"):toast(stat_tip(need.stat))
            elif found:toast("Tap the highlighted producer. Merge matching pairs.")
    else:start_board(l)
func stat_tip(k):
    return {"boxes":"Merge beside a crate to open it.","webs":"Drag a matching piece onto the one in a web.","upgrades":"Merge two matching producer parts.","sold":"Select an item, then tap Sell."}[k]
func start_board(l):
    chosen=-1
    split=true
    s.land=l
    if not s.focus:s.focus=m.best(s.zone)
    overlay=""
    change()
func finish_repair():
    chosen=-1
    split=false
    if not s.queue.is_empty():overlay="story"
    else:overlay=""
    draw_all()
func fair_key():
    return "fair_"+db.themes[int(s.fair)%db.themes.size()].id
func icon(x,land):
    var kind=m.special(x)
    match kind:
        "box":return art.props.crate
        "shop":return art.producers[land][int(x.level)-1]
        "tool":return art.toolProducers[x.chain]
        "fair":return art.producers[fair_key()][3]
        "":
            var key=x.get("chain",land)
            return art.items[fair_key() if key=="fair" else key][int(x.tier)]
        _:return art.special[kind][int(x.level)-1]
func title_of(x,l):
    match m.special(x):
        "box":return "Crate"
        "shop":return db.producers[l].names[int(x.level)-1]
        "tool":return db.tools[x.chain].name
        "fair":return db.themes[int(s.fair)%4].producer[1]
        "":
            var key=x.get("chain",l)
            if key=="fair":return db.themes[int(s.fair)%4].names[int(x.tier)].get_slice(" ",1)
            return db.names[key][int(x.tier)]
        _:return m.special(x).capitalize()
func needed_items():
    var wanted={}
    var ids=[s.focus] if s.focus and m.active.has(s.focus) else []
    for id in m.active:
        if id not in ids:ids.append(id)
    for id in ids:
        if not db.jobs.has(id):continue
        for n in db.jobs[id].needs:
            if n.has("item") and m.have(id,n)<n.get("n",1):
                wanted[n.item+":"+str(int(n.tier))]=true
    return wanted

func worktable():
    var base=box(hud,SIDE,5,532,790,Color("fff2d6"),26)
    var tray=box(base,18,64,496,648,Color("b97b42"),18,Color("6e3d21"),3)
    tray.clip_children=CanvasItem.CLIP_CHILDREN_AND_DRAW
    tray.mouse_filter=Control.MOUSE_FILTER_IGNORE
    var bg_path=art.boards.get(s.land,art.boards.barn)
    var bg_pic=pic(tray,bg_path,0,0,496,648)
    bg_pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
    bg_pic.modulate=Color(1.,.94,.85,.42) if s.land!="fair" else Color(1.,.88,.66,.48)
    var title=db.areas[s.land].name if s.land!="fair" else db.themes[int(s.fair)%4].name
    text(base,title,22,6,282,56,26,INK,false,true)
    btn(base,"Board",282,7,127,53,open.bind("boards"),"orange",18)
    btn(base,"Back",414,7,105,53,back,"blue",18)
    var b=m.grid()
    var wanted=needed_items()
    for i in 48:
        var x=b[i]
        var even=(i+floori(i/6.0))%2==0
        var cell=box(base,START.x-SIDE+TILE*(i%6),START.y-5+TILE*floori(i/6.0),77,77,Color("f2deb6e6") if even else Color("fbf0d6ee"),13,Color("d8a968"),1)
        slots.append(cell)
        cell.mouse_filter=Control.MOUSE_FILTER_IGNORE
        cell.pivot_offset=Vector2(38,38)
        if not x:continue
        var is_needed=m.available(x) and wanted.has(x.get("chain",s.land)+":"+str(int(x.tier)))
        if i==chosen or (chosen>=0 and m.compatible(b[chosen],x)):
            var style=cell.get_theme_stylebox("panel")
            style.bg_color=Color("ffda74") if i==chosen else Color("d9efa9")
            style.border_color=Color("dc8a28") if i==chosen else Color("5ba832")
            style.set_border_width_all(3)
        elif is_needed:
            var style=cell.get_theme_stylebox("panel")
            style.bg_color=Color("e6f8c2")
            style.border_color=Color("4ea334")
            style.set_border_width_all(3)
        var icon_pic=pic(cell,icon(x,s.land),3,3,71,71)
        if m.producer(x):
            pic(cell,art.ui.energy,-2,-2,31,31)
            if not x.has("until") and not x.get("web",false) and not s.calm:
                icon_pic.pivot_offset=Vector2(35,35)
                var br=icon_pic.create_tween().set_loops()
                br.tween_property(icon_pic,"scale",Vector2.ONE*1.045,1.05).set_trans(Tween.TRANS_SINE)
                br.tween_property(icon_pic,"scale",Vector2.ONE,1.05).set_trans(Tween.TRANS_SINE)
        if is_needed:
            var chk=pic(cell,art.ui.check,49,-3,28,28)
            if not s.calm:
                chk.pivot_offset=Vector2(14,14)
                var tw=chk.create_tween().set_loops()
                tw.tween_property(chk,"scale",Vector2.ONE*1.12,.65).set_trans(Tween.TRANS_SINE)
                tw.tween_property(chk,"scale",Vector2.ONE,.65).set_trans(Tween.TRANS_SINE)
        if x.get("web",false):pic(cell,art.ui.cobweb,0,0,77,77).modulate.a=.65
        if x.has("bubble"):pic(cell,art.special.bubble if art.special.bubble is String else art.special.bubble[0],0,0,77,77)
        if x.has("until") or x.has("bubble"):
            var secs=int(x.get("until",x.get("bubble",0)))-m.now()
            var tab=box(cell,3,47,71,28,Color("482d22de"),10,INK,0)
            cooldown_labels[i]=text(tab,seconds(secs),0,0,71,27,16,Color.WHITE,true,true)
        elif m.special(x)=="shop" or x.get("tier",0)>0:
            var d=box(cell,51,50,26,26,Color("70432d"),13,Color("ffeda1"),1)
            text(d,int(x.get("level",x.get("tier",0))),0,0,26,25,15,Color.WHITE,true,true)
        if s.land=="barn" and not s.done.has("barn1") and not m.ready("barn1") and ((i==0 and m.s.stats.get("taps",0)<2) or (i==13 and m.s.stats.get("merges",0)>0)):
            var mark=pic(cell,art.ui.hand,32,33,55,55)
            if not s.calm:
                var t=mark.create_tween().set_loops()
                t.tween_property(mark,"position:y",24,.5)
                t.tween_property(mark,"position:y",33,.55)
    var x=b[chosen] if chosen>=0 else null
    if not x:
        var hint="Tap a producer. Drag matching pairs together."
        if s.land=="barn" and not s.done.has("barn1"):
            hint="Tap the red Feed Bin twice."
            if s.stats.get("taps",0)>=2:hint="Merge two Feed. Drag one onto the other."
            if s.stats.get("merges",0)>0:hint="Drag your Egg onto the webbed Egg in row 3." if b[13] and b[13].get("web",false) else "Merge beside a crate to open it."
            if m.ready("barn1"):hint="Crate open! Tap Repair to fix the bridge."
        text(base,hint,15,713,501,74,19,INK,true,true,true)
        return
    var label=title_of(x,s.land)
    if x.has("until"):label+="  •  Resting"
    text(base,label,17,710,243,76,19,INK,false,true,true)
    if x.has("until"):
        btn(base,"Skip • "+("1 token" if s.skip else "2 gems"),263,722,252,58,use_selected,"green",19)
    elif x.get("web",false):
        btn(base,"Dust • 5 gems",263,722,252,58,use_selected,"blue",19)
    elif x.has("bubble"):
        btn(base,"Pop • %d"%bubble_price(x),255,722,136,57,use_selected,"green",18)
        btn(base,"Sell",395,722,121,57,sell,"orange",18)
    elif m.producer(x):
        btn(base,"Make",268,722,245,58,produce.bind(chosen),"green",19)
    elif m.special(x)=="box":text(base,"Merge next to this crate.",219,713,294,74,18,HONEY,true,true,true)
    elif m.sale(chosen)>0:
        btn(base,"Store",241,722,113,57,store_item,"blue",18)
        btn(base,"Sell %d"%m.sale(chosen),358,722,158,57,sell,"orange",18)
    else:btn(base,"Collect",280,722,225,57,use_selected,"green",19)
func bubble_price(x):return maxi(2,int(pow(2,int(x.tier)-2)))
func use_selected():
    if chosen<0:return
    var x=m.grid()[chosen]
    if not x:return
    var sfx="coin"
    if x.has("until") and s.skip>0:
        s.skip-=1
        x.erase("until")
        x.erase("left")
        sfx="sparkle"
    elif x.has("until") or x.has("bubble") or x.get("web",false):
        var price=bubble_price(x) if x.has("bubble") else (5 if x.get("web",false) else 2)
        if s.gems<price:
            sound("nope")
            toast("You need more gems.")
            return
        s.gems-=price
        sfx="pop" if x.has("bubble") else "sparkle"
        if x.has("web"):m.record("webs")
        for key in ["web","bubble","until","left"]:x.erase(key)
    elif m.special(x) in ["coin","xp","gem","energy"]:
        var amt=int(pow(2,x.level-1))
        if x.type=="xp":m.experience(amt)
        else:s[{"coin":"money","energy":"energy","gem":"gems"}[x.type]]+=amt
        m.record("collected")
        m.grid()[chosen]=null
        m.refresh()
    sound(sfx)
    chosen=-1
    change()
func sell():
    m.sell(chosen)
    sound("coin")
    chosen=-1
    change()
func store_item():
    if s.bag.size()>=s.slots:
        open("bag")
        return
    if s.land=="fair":
        toast("Fair entries stay on their board.")
        return
    s.bag.append({"land":s.land,"x":m.grid()[chosen]})
    m.grid()[chosen]=null
    chosen=-1
    change()
func restore_item(i):
    var slot=s.bag[i]
    var b=s.grid[slot.land]
    var target=b.find(null)
    if target<0:
        toast("That board is full.")
        return
    b[target]=slot.x
    s.bag.remove_at(i)
    start_board(slot.land)
func slot_center(i):
    return START+Vector2(TILE*(i%6)+38.5,TILE*floori(i/6.0)+38.5)
func bounce(node,peak=1.16):
    if s.calm:return
    var move=node.create_tween()
    move.tween_property(node,"scale",Vector2.ONE*peak,.08)
    move.tween_property(node,"scale",Vector2.ONE,.19).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func shake_slot(i):
    if s.calm or i<0 or i>=slots.size():return
    var n=slots[i]
    var ox=n.position.x
    var tw=n.create_tween()
    tw.tween_property(n,"position:x",ox-7.,.045)
    tw.tween_property(n,"position:x",ox+7.,.055)
    tw.tween_property(n,"position:x",ox-4.,.045)
    tw.tween_property(n,"position:x",ox,.045)
func float_board_text(pos,words,col=Color("fff6b8"),px=19):
    if s.calm or DisplayServer.get_name()=="headless":return
    var l=Label.new()
    l.text=words
    l.position=pos-Vector2(115,24)
    l.size=Vector2(230,36)
    l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    l.mouse_filter=Control.MOUSE_FILTER_IGNORE
    l.add_theme_font_override("font",bold)
    l.add_theme_font_size_override("font_size",px)
    l.add_theme_color_override("font_color",col)
    l.add_theme_constant_override("outline_size",5)
    l.add_theme_color_override("font_outline_color",INK)
    top_layer.add_child(l)
    var tw=l.create_tween().set_parallel()
    tw.tween_property(l,"position:y",l.position.y-46.,.82).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    tw.tween_property(l,"modulate:a",0.,.82).set_delay(.28)
    tw.chain().tween_callback(l.queue_free)
func board_burst(pos,count=10,col=Color("ffd759")):
    if s.calm or DisplayServer.get_name()=="headless":return
    var fx=CPUParticles2D.new()
    top_layer.add_child(fx)
    fx.position=pos
    fx.texture=load("res://"+art.ui.star)
    fx.amount=count
    fx.emitting=false
    fx.one_shot=true
    fx.lifetime=.62
    fx.explosiveness=.96
    fx.spread=180.
    fx.initial_velocity_min=65.
    fx.initial_velocity_max=165.
    fx.gravity=Vector2(0,180.)
    fx.scale_amount_min=.022
    fx.scale_amount_max=.055
    fx.color=col
    fx.finished.connect(fx.queue_free)
    fx.emitting=true
    var ring_fx=Polygon2D.new()
    var pts=PackedVector2Array()
    for k in 20:
        var a=k*TAU/20.
        pts.append(Vector2(cos(a),sin(a))*14.)
    ring_fx.polygon=pts
    ring_fx.position=pos
    ring_fx.color=Color(col.r,col.g,col.b,.45)
    top_layer.add_child(ring_fx)
    var tw=ring_fx.create_tween().set_parallel()
    tw.tween_property(ring_fx,"scale",Vector2.ONE*3.2,.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tw.tween_property(ring_fx,"modulate:a",0.,.32)
    tw.chain().tween_callback(ring_fx.queue_free)
func spawn_arc(from_i,to_i,tex_path):
    if s.calm or DisplayServer.get_name()=="headless" or from_i<0 or to_i<0:return
    var a=slot_center(from_i)-Vector2(34,34)
    var b=slot_center(to_i)-Vector2(34,34)
    var flyer=pic(top_layer,tex_path,a.x,a.y,68,68)
    flyer.pivot_offset=Vector2(34,34)
    flyer.scale=Vector2.ONE*.52
    var peak=a.lerp(b,.5)-Vector2(0,38.)
    var tw=flyer.create_tween()
    tw.tween_method(func(u):
        var p1=a.lerp(peak,u)
        var p2=peak.lerp(b,u)
        flyer.position=p1.lerp(p2,u)
        flyer.scale=Vector2.ONE*(.52+.56*sin(u*PI*.75)),0.,1.,.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    tw.tween_callback(flyer.queue_free)
func level_up_fx():
    if s.calm or DisplayServer.get_name()=="headless":return
    board_burst(Vector2(100,48),24,Color("ffda4b"))
    float_board_text(Vector2(640,185),"LEVEL %d!"%int(s.level),Color("ffeb85"),30)
func pulse_hint_pair():
    var b=m.grid()
    for i in 48:
        var a=b[i]
        if not a or a.get("web",false) or a.has("bubble") or m.special(a)=="box":continue
        for j in range(i+1,48):
            if m.compatible(a,b[j]):
                if i<slots.size() and j<slots.size():
                    bounce(slots[i],1.09)
                    bounce(slots[j],1.09)
                return
func update_drag_highlights(src,hov):
    if src<0 or slots.size()!=48:return
    var b=m.grid()
    var a=b[src]
    for k in 48:
        var cell=slots[k]
        if k==src:
            cell.modulate.a=.42
            continue
        cell.modulate.a=1.0
        var compat=a and b[k] and m.compatible(a,b[k])
        var style=cell.get_theme_stylebox("panel")
        if compat and k==hov:
            style.bg_color=Color("fff08a")
            style.border_color=Color("42a82a")
            style.set_border_width_all(4)
            cell.scale=Vector2.ONE*1.07
        elif compat:
            style.bg_color=Color("d9efa9")
            style.border_color=Color("5ba832")
            style.set_border_width_all(3)
            cell.scale=Vector2.ONE
        else:
            cell.scale=Vector2.ONE
func produce(i):
    if garden.busy or not split or overlay or tour_id:return
    idle_hint=0.0
    var j=m.grid().find(null)
    var issue=m.spawn(i)
    chosen=-1
    if issue:
        chosen=i
        sound("nope")
        shake_slot(i)
        toast(issue)
        draw_all()
        return
    sound("tap")
    save_pending=true
    draw_all()
    if i>=0 and i<slots.size():bounce(slots[i],.91)
    if j>=0 and j<slots.size():
        bounce(slots[j],1.18)
        if m.grid()[j]:spawn_arc(i,j,icon(m.grid()[j],s.land))
func index_at(p):
    var loc=p-START
    if loc.x<0 or loc.y<0 or loc.x>=TILE*6 or loc.y>=TILE*8:return -1
    return floori(loc.y/TILE)*6+floori(loc.x/TILE)
func _input(e):
    if not m or garden.busy:return
    if e is InputEventKey and e.pressed and not e.echo:
        if e.keycode==KEY_ESCAPE:
            back()
            return
        if overlay=="story" and not s.queue.is_empty() and e.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
            var cur=s.queue.front()
            if not (cur.size()>2 and cur[2] is Array):
                sound("click")
                advance(0)
                return
        if tour_id and e.keycode in [KEY_LEFT,KEY_RIGHT]:tour_step(-1 if e.keycode==KEY_LEFT else 1)
    if tour_id:return
    if overlay!="" or not split:return
    if e is InputEventMouseMotion and drag>=0 and ghost:
        var moved=e.position.distance_to(press)>9
        ghost.position=e.position-Vector2(45,52)
        ghost.visible=moved
        if ghost_shadow:
            ghost_shadow.position=e.position-Vector2(38,34)
            ghost_shadow.visible=moved
        if moved:
            idle_hint=0.0
            var hov=index_at(e.position)
            if hov!=hover_slot:
                hover_slot=hov
                update_drag_highlights(drag,hover_slot)
    if not (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT):return
    var i=index_at(e.position)
    if e.pressed:
        if i<0:return
        idle_hint=0.0
        drag=i
        hover_slot=-1
        press=e.position
        var x=m.grid()[i]
        if x and m.special(x)!="box" and not x.get("web",false) and not x.has("bubble"):
            ghost_shadow=box(top_layer,0,0,76,76,Color(0,0,0,.22),38,INK,0)
            ghost_shadow.mouse_filter=Control.MOUSE_FILTER_IGNORE
            ghost_shadow.visible=false
            ghost=pic(top_layer,icon(x,s.land),0,0,90,90)
            ghost.visible=false
    elif drag>=0:
        var src=drag
        drag=-1
        hover_slot=-1
        if ghost:ghost.queue_free()
        ghost=null
        if ghost_shadow:ghost_shadow.queue_free()
        ghost_shadow=null
        if i<0:
            draw_all()
            return
        if src!=i:drop(src,i)
        else:tap(i)
func tap(i):
    idle_hint=0.0
    var x=m.grid()[i]
    if chosen>=0 and i!=chosen and (not x or m.compatible(m.grid()[chosen],x)):
        drop(chosen,i)
        return
    if x and m.producer(x) and not x.has("until") and not x.get("web",false):
        produce(i)
        return
    chosen=i if x and chosen!=i else -1
    sound("click")
    draw_all()
func drop(i,j):
    idle_hint=0.0
    var b=m.grid()
    var had_web=b[j] and b[j].get("web",false)
    var boxes_before=s.stats.get("boxes",0)
    var level_before=int(s.level)
    var state=m.slide(i,j)
    chosen=-1
    if state=="locked":
        sound("nope")
        toast("Use a match, or merge next to a crate.")
    if state=="merge":
        if elapsed-last_merge_t<2.6:merge_streak=mini(merge_streak+1,8)
        else:merge_streak=1
        last_merge_t=elapsed
        var merged=m.grid()[j]
        var sfx="merge_"+s.land
        if merged:
            var mk=m.special(merged)
            var mchain=merged.get("chain",s.land)
            if mk=="shop":sfx="merge_level"
            elif mk=="" and art.sounds.has("merge_"+mchain):sfx="merge_"+mchain
            if mk=="" and int(merged.get("tier",0))>=7:sfx="merge_big"
            elif mk=="" and int(merged.get("tier",0))>=4:sfx="merge_mid"
        sound(sfx,1.0+(merge_streak-1)*.06,-5.0)
        if had_web:sound("sparkle",1.08,-7.0)
        if s.stats.get("boxes",0)>boxes_before:sound("pop",1.04,-5.0)
        m.refresh()
    save_pending=true
    if int(s.level)>level_before:
        last_level=int(s.level)
        sound("levelup",1.0,-3.0)
        level_up_fx()
    draw_all()
    if state=="locked":shake_slot(j)
    if state=="merge" and j>=0 and j<slots.size():
        var merged=m.grid()[j]
        var tier_val=int(merged.get("tier",merged.get("level",1))) if merged else 1
        bounce(slots[j],1.22 if tier_val>=4 else 1.16)
        var center=slot_center(j)
        board_burst(center,18 if tier_val>=5 else 11,Color("ffda55") if tier_val>=4 else Color("8ce868"))
        if merged:
            var tag=title_of(merged,s.land)
            if merge_streak>=2:tag+="  ×%d!"%merge_streak
            float_board_text(center,tag,Color("fff5a8") if merge_streak<2 else Color("98ff98"),19 if merge_streak<2 else 21)
        if s.stats.get("boxes",0)>boxes_before:
            float_board_text(center+Vector2(0,-28),"Crate open!",Color("ffd27d"),18)
func _unhandled_input(e):
    if not m or overlay or garden.busy:return
    if not tour_id and split and e is InputEventMouse and e.position.x>SIDE:return
    if e is InputEventMouseMotion:
        if garden.dragging and e.button_mask&MOUSE_BUTTON_MASK_LEFT:
            if e.position.distance_to(garden.screen_down)>8:garden.rotated=true
            if garden.rotated:garden.orbit(e.position-garden.screen_prev)
            garden.screen_prev=e.position
        return
    if e is InputEventMagnifyGesture:
        garden.zoom=clampf(garden.zoom/e.factor,11.8,22.)
        return
    if not e is InputEventMouseButton:return
    if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
        garden.zoom=clampf(garden.zoom*(.91 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1.10),11.8,22.)
        return
    if e.button_index!=MOUSE_BUTTON_LEFT:return
    if e.pressed:
        garden.screen_down=e.position
        garden.screen_prev=e.position
        garden.dragging=true
        garden.rotated=false
        return
    if not garden.dragging:return
    garden.dragging=false
    if garden.rotated:return
    if garden.neighborhood.hit(e.position):return
    var p=garden.cast_ray(e.position)
    var snapped=garden.snap(p)
    if p.distance_to(snapped)>150:return
    var warning=garden.blocked(snapped)
    if warning:toast(warning)
    else:
        garden.neighborhood.cancel()
        garden.end_help()
        garden.travel(garden.clara,snapped)
func change_view():
    if garden.inspect:garden.reset_view()
    else:
        garden.inspect=true
        garden.elevation=.365
        garden.zoom=15.5
    draw_all()
func home_view():
    garden.reset_view()
    draw_all()
func lens():
    btn(hud,"Wide" if garden.inspect else "Closer",1086,183,166,56,change_view,"blue",19)
    btn(hud,"Center",1086,244,166,56,home_view,"green",19)
func popup():
    var cover=ColorRect.new()
    cover.size=Vector2(1280,800)
    cover.color=Color("2c1e1855") if overlay=="story" else Color("281c17a3")
    modal.add_child(cover)
    if overlay=="story":
        story_card()
        return
    var names={"map":"Sunnyvale","jobs":"Restoration jobs","market":"Marigold’s Market","journal":"The Lost Golden Bell","gifts":"Rewards","bag":"Inventory","orders":"Town orders","settings":"Settings","boards":"Choose a board","recipe":"How to make it"}
    var panel=box(modal,124,39,1032,722)
    panel.pivot_offset=panel.size*.5
    box(panel,18,12,920,64,Color("f7deb0"),18,Color("d9a868"),1).mouse_filter=Control.MOUSE_FILTER_IGNORE
    text(panel,names[overlay],34,15,842,61,33,INK,false,true)
    btn(panel,"",948,12,66,65,back,"close")
    if not s.calm:
        panel.scale=Vector2(.95,.95)
        panel.modulate.a=.0
        var ptw=panel.create_tween().set_parallel()
        ptw.tween_property(panel,"scale",Vector2.ONE,.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
        ptw.tween_property(panel,"modulate:a",1.,.10)
    match overlay:
        "map":map_panel(panel)
        "jobs":job_list(panel)
        "market":market(panel)
        "journal":journal(panel)
        "gifts":gifts(panel)
        "settings":settings(panel)
        "orders":orders(panel)
        "bag":bag(panel)
        "boards":boards(panel)
        "recipe":recipe(panel)
func story_card():
    var line=s.queue.front()
    var who=line[0]
    var msg=line[1]
    var reply=line[2] if line.size()>2 else null
    var signed_by=line[3] if line.size()>3 else null
    var mood=line[4] if line.size()>4 and line[4] else "calm"
    var portrait=art.story.book
    if who in art.faces:
        portrait=art.faces[who].get(mood,art.faces[who].get("calm",art.portraits.get(who,art.story.book)))
    elif who in ["note","letter"]:
        portrait=art.story.letters["sealed" if who=="note" else "iron"]
        for part in mood.split(" "):
            if part in art.story.letters:portrait=art.story.letters[part]
    elif mood=="arrive":portrait=art.faces.clara.happy
    elif who=="stranger":portrait=art.story.letters.iron
    var p=box(modal,116,472,1048,289,Color("fff3db"),34)
    var by=CAST.get(who,"Sunnyvale") if signed_by==null else signed_by
    if by=="":by="The note"
    text(p,by,256,17,720,47,26,HONEY,false,true)
    var body=text(p,msg,256,65,754,116,29 if msg.length()<90 else 25,INK,false,true,true)
    var face_pic=pic(p,portrait,10,5,230,257)
    var choices=reply if reply is Array else [{"label":reply if reply else ("Continue" if s.queue.size()>1 else "Back to town")}]
    var w=754.0/choices.size()
    for i in choices.size():
        var c=choices[i]
        var size_px=18 if choices.size()>2 or c.label.length()>24 else 22
        var span=minf(340,w-7)
        btn(p,c.label,256+(w*i if choices.size()>1 else 754-span),196,span,73,advance.bind(i),"green" if i==0 else "blue",size_px)
    if s.done.is_empty():
        text(p,"MERGE KEEPER",256,202,376,54,18,HONEY,false,true)
    if s.done.is_empty():
        btn(modal,"Garden Tour",20,20,211,58,start_tour,"green",19,art.ui.sparkle)
        btn(modal,"Skip intro",1088,20,171,58,skip_intro,"blue",19)
    if not s.calm:
        var anim=create_tween().set_parallel()
        p.position.y+=16
        anim.tween_property(p,"position:y",472,.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
        face_pic.pivot_offset=Vector2(115,240)
        face_pic.scale=Vector2(.92,.92)
        anim.tween_property(face_pic,"scale",Vector2.ONE,.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func skip_intro():
    s.queue=[]
    advance(0)
func advance(i):
    if not s.queue.is_empty():
        if "Ring the bell" in str(s.queue.front()):
            sound("fanfare")
            garden.burst(garden.spot("town6"))
        m.answer(i)
    if s.queue.is_empty():
        overlay=""
        if s.done.is_empty():split=true
    change()
func tabs(p,items):
    var w=974.0/items.size()
    for i in items.size():
        btn(p,items[i],27+i*w,85,w-8,58,open.bind(overlay,i),"green" if i==page else "blue",19)
func row(p,i,y=154,h=83):
    return box(p,26,y+i*(h+6),980,h,Color("f7dfb4") if i%2==0 else Color("ffeaca"),16,Color("d4a36a"),1)
func line_item(r,img,name_str,detail,action_str,fn,color="green"):
    if img:pic(r,img,11,4,73,r.size.y-8)
    text(r,name_str,101,5,595,34,21,INK,false,true)
    text(r,detail,101,39,606,r.size.y-42,17,HONEY,false,false,true)
    if action_str:btn(r,action_str,727,(r.size.y-59)/2,239,59,fn,color,19)
func pagination(p,items,n):
    var num=max(1,ceili(float(items.size())/n))
    page=clampi(page,0,num-1)
    if page:btn(p,"Previous",32,633,177,62,open.bind(overlay,page-1))
    if page+1<num:btn(p,"Next",823,633,177,62,open.bind(overlay,page+1))
    text(p,"%d / %d"%[page+1,num],330,636,372,53,22,HONEY,true,true)
    return items.slice(page*n,page*n+n)
# The tour is a visual override, separate from the loaded campaign.
func tour_list():
    var spots=[]
    for z in db.zones:spots.append(z.id)
    return spots+["town","market"]
func start_tour():
    replaying=false
    if toast_box:
        toast_box.queue_free()
        toast_box=null
    tour_id=s.zone
    return_overlay=overlay
    overlay=""
    garden.restored=true
    garden.tour_sky=1
    garden.tour_rain=false
    draw_all()
func toggle_replay():
    garden.end_help()
    garden.neighborhood.cancel()
    if replaying and garden.restored:
        advance_replay()
        return
    if garden.stage<0 or (garden.restored and not replaying):
        garden.set_stage(0)
        replay_left=1.35
        replaying=true
    else:
        replaying=not replaying
    draw_all()

func advance_replay():
    if garden.stage>=garden.sections.groups.size():
        replaying=false
        garden.stage=-1
    else:
        garden.set_stage(garden.stage+1)
        replay_left=1.85
        sound("taskdone")
    draw_all()

func tour_step(amount):
    replaying=false
    if garden.stage>=0:garden.restored=true
    var areas=tour_list()
    tour_id=areas[posmod(areas.find(tour_id)+amount,areas.size())]
    draw_all()
func tour_close():
    replaying=false
    tour_id=""
    overlay=return_overlay
    draw_all()
func tour_toggle(key):
    match key:
        "sky":garden.tour_sky=1+garden.tour_sky%3
        "rain":garden.tour_rain=not garden.tour_rain
        "restore":
            replaying=false
            garden.restored=not garden.restored
            garden.set_stage(-1)
            if garden.restored:garden.burst(garden.vector([50,55]))
    draw_all()
func render_tour():
    var names=tour_list()
    var i=names.find(tour_id)
    var title=m.zones[tour_id].name if tour_id in m.zones else ("Town Square" if tour_id=="town" else "Market")
    var label=box(hud,21,19,365,65,Color("5c3524"),24,Color("3c231a"))
    text(label,"%02d / %02d"%[i+1,names.size()],10,5,96,55,20,Color("ffdb88"),true,true)
    text(label,title,111,4,243,56,24,Color("fff7dc"),false,true)
    btn(hud,"Wide" if garden.inspect else "Closer",1096,96,156,56,change_view,"blue",19)
    btn(hud,"Center",1096,158,156,56,home_view,"green",19)
    btn(hud,"Back to game",1044,18,213,67,tour_close,"orange",21)
    if not replaying:
        var local=btn(hud,"Meet locals",399,18,211,67,garden.neighborhood.meet,"blue",21,art.portraits[garden.locals[0].node.name])
        local.get_child(0).material=ShaderMaterial.new()
        local.get_child(0).material.shader=preload("res://cameo.gdshader")
        btn(hud,"Help out",617,18,211,67,garden.help_out,"orange",21,art.ui.hammer)
    var replay_label="Play rebuild"
    if replaying:replay_label="Finish" if garden.restored else "Pause"
    elif garden.stage>=0 and not garden.restored:replay_label="Resume"
    btn(hud,replay_label,837,18,200,67,toggle_replay,"green",21)
    if garden.stage>=0:
        var status=box(hud,387,614,506,64,Color("422b1deb"),25,Color("ffcd74"),2)
        var step=garden.stage
        var moments=garden.sections.moments
        var line=moments[step-1] if step>0 else "Before restoration"
        text(status,"%d / %d"%[step,moments.size()],6,2,94,58,21,Color("ffdb88"),true,true)
        text(status,line,102,2,394,58,21,Color.WHITE,false,true)
    var panel=box(hud,128,693,1024,88,Color("5c3524"),28,Color("3c231a"))
    btn(panel,"‹  Previous",10,10,178,68,tour_step.bind(-1),"blue",21)
    var indoor=tour_id=="bigbarn"
    var sky=["","Day","Dusk","Night"][garden.tour_sky]
    btn(panel,sky,194,10,151,68,tour_toggle.bind("sky"),"blue",21)
    btn(panel,"Indoors" if indoor else ("Rain" if garden.tour_rain else "Clear"),351,10,157,68,Callable() if indoor else tour_toggle.bind("rain"),"grey" if indoor else "blue",21,art.ui.cloud if not indoor else "")
    var state="Show before" if garden.restored else "Show restored"
    btn(panel,state,515,10,311,68,tour_toggle.bind("restore"),"green",21,art.ui.hammer)
    btn(panel,"Next  ›",833,10,180,68,tour_step.bind(1),"orange",21)

func map_panel(p):
    btn(p,"Garden Tour",609,12,321,65,start_tour,"green",22,art.ui.sparkle)
    for i in db.zones.size():
        var z=db.zones[i]
        var x=24+(i%3)*330
        var y=89+floori(i/3.0)*87
        var ids=m.by_zone[z.id]
        var ok=m.unlocked(z.id)
        var reason="Level %d"%z.level
        if not s.owned.has(z.land):reason="Deed  •  Level %d"%db.areas[z.land].level
        elif m.prev_zone[z.id] and not m.complete(m.by_zone[m.prev_zone[z.id]]):reason="Finish "+m.zones[m.prev_zone[z.id]].name
        var action_fn=visit.bind(z.id) if ok else (open.bind("market") if not s.owned.has(z.land) else toast.bind(reason))
        var b=btn(p,"",x,y,324,82,action_fn,"green" if ok else "grey")
        pic(b,art.thumbnails[z.id] if ok else art.ui.lock,12,5,75,66)
        text(b,z.name,90,4,218,36,19,Color.WHITE if ok else INK,false,true)
        var sub="%d / %d"%[m.count(ids),ids.size()] if ok else reason
        text(b,sub,90,38,217,30,16,Color.WHITE if ok else INK,false,true)
    btn(p,"Town Square",32,623,313,72,visit.bind("town"),"orange",22,art.buildings.town)
    btn(p,"Market",360,623,308,72,visit.bind("market"),"orange",22,art.buildings.market)
    btn(p,"Boards",686,623,309,72,open.bind("boards"),"blue",22,art.ui.merge)
func visit(z):
    s.zone=z
    s.focus=m.best(z)
    if m.zones.has(z):s.land=m.zones[z].land
    elif s.land=="fair":s.land="barn"
    split=false
    overlay=""
    chosen=-1
    change()
    if z=="market":open("market")
func boards(p):
    var i=0
    for land in db.areas:
        var a=db.areas[land]
        var ok=s.owned.has(land)
        var r=row(p,i,89,79)
        var detail=a.desc if ok else "Unlocks at level %d"%a.level
        line_item(r,art.buildings[land],a.name,detail,"Play" if ok else "Deeds",start_board.bind(land) if ok else open.bind("market"),"green" if ok else "blue")
        i+=1
    var theme=db.themes[int(s.fair)%4]
    btn(p,theme.name+"   •   Country Fair" if s.level>=7 else "Country Fair    •    Level 7",219,612,590,77,start_board.bind("fair") if s.level>=7 else Callable(),"orange" if s.level>=7 else "grey",21,art.ui.trophy)
func fair_card():
    var p=box(hud,12,604,705,178)
    pic(p,art.ui.trophy,12,23,114,114)
    text(p,"Country Fair   •   %d points"%s.score,140,11,520,42,26,INK,false,true)
    var goal="All prizes won"
    for r in db.milestones:
        if s.score<r[0]:
            goal="At %d points   •   "%r[0]+reward_label(r[1])
            break
    text(p,goal,140,55,520,52,21,HONEY,false,true)
    text(p,"Merge entries for points. A new contest starts Monday.",35,108,635,52,18,GREEN,true,true)
func job_list(p):
    text(p,"%d of %d restored   •   Level %d   •   %d XP"%[s.done.size(),db.jobs.size(),s.level,s.xp],34,72,911,47,21,HONEY)
    var available=[]
    var rest=[]
    for id in m.active:
        if m.ready(id):available.append(id)
        else:rest.append(id)
    var list=pagination(p,available+rest,5)
    if list.is_empty():text(p,"Every home has its family back.",30,212,972,220,30,GREEN,true,true)
    for i in list.size():
        var id=list[i]
        var t=db.jobs[id]
        var r=row(p,i,126,91)
        var zone=m.place(id)
        var place_name=m.zones[zone].name if zone in m.zones else zone.capitalize()
        pic(r,art.portraits[t.who],7,5,78,78)
        text(r,t.name,97,5,376,47,20,INK,false,true,true)
        text(r,place_name+"   •   %d XP"%t.xp+("    •    Story" if id in db.beats else ""),97,53,380,30,17,HONEY)
        need_strip(r,id,477,4)
        btn(r,"Go to job" if m.ready(id) else "Track",744,13,220,65,show_job.bind(id),"green" if m.ready(id) else "blue",21)
func orders(p):
    var j=0
    for land in s.owned:
        var o=m.order(land)
        var ok=m.spots(o).size()>0
        var detail="%s   •   %d coins   •   %d XP"%[db.areas[land].name,o.pay,o.tier]
        var r=row(p,j,86,86)
        line_item(r,need_icon(o),CAST[o.who]+" wants a "+need_name(o),detail,"Deliver" if ok else "Merge",hand_in.bind(land) if ok else start_board.bind(land),"green" if ok else "blue")
        j+=1
    text(p,"Items handed in here are used up, including items in your bag.",25,640,979,51,19,HONEY,true)
func hand_in(land):
    m.deliver(land)
    garden.props()
    chosen=-1
    sound("coin")
    change()
func reward_label(v):
    var parts=[]
    for k in ["money","gems","energy","part","timeSkip"]:
        if v.has(k):parts.append(("%d "%v[k])+{"money":"coins","gems":"gems","energy":"energy","part":"part level","timeSkip":"skip"}[k])
    if v.has("chest"):parts.append(v.chest.capitalize()+" chest")
    if v.has("item"):parts.append("5 min "+("fast producers" if v.item.type=="charger" else "free energy"))
    return "  +  ".join(parts)
func market(p):
    tabs(p,["Land deeds","Supplies","Daily deals"])
    if page==0:
        var tip="Need more room? Pick a deed."
        for pair in db.shop:
            if s.done.has(pair[0]):
                tip=pair[1]
                break
        pic(p,art.portraits.shopkeeper,28,148,80,80)
        text(p,tip,124,144,865,82,20,HONEY,false,true,true)
        var j=0
        for land in db.areas:
            if land=="barn":continue
            var a=db.areas[land]
            var owned=s.owned.has(land)
            var ok=s.level>=a.level and s.money>=a.cost
            var action_str="Visit" if owned else ("Buy" if ok else ("Orders" if s.level>=a.level else "Level %d"%a.level))
            var fn=visit.bind(m.by_zone_of(land)) if owned else (action.bind(land+"1") if ok else open.bind("orders"))
            var detail=a.desc if owned else "%d coins   •   Level %d"%[a.cost,a.level]
            line_item(row(p,j,230,86),art.buildings[land],a.name,detail,action_str,fn,"green" if ok or owned else "blue")
            j+=1
    elif page==1:
        var l=s.land if s.land!="fair" else "barn"
        var gg=guide_price(false)
        var mm=guide_price(true)
        line_item(row(p,0),art.props.upgrade,"Growth Guide   •   Tier %d"%s.guides,"Raises the merge limit for every farm board.",("%d coins"%gg) if gg else "Complete",purchase.bind("guides",gg) if gg else Callable())
        line_item(row(p,1),art.props.manuals[0],"Workshop Manual   •   Tier %d"%s.manual,"Raises the limit for tools and craft goods.",("%d coins"%mm) if mm else "Complete",purchase.bind("manual",mm) if mm else Callable())
        line_item(row(p,2),art.producers[l][0],"Two producer parts","Merge them on the "+db.areas[l].name+" board.","250 coins",purchase.bind("parts",250))
        line_item(row(p,3),art.ui.energy,"Energy pack","100 energy","5 gems",buy_energy,"orange")
        line_item(row(p,4),art.ui.inventory,"Inventory   •   %d spaces"%s.slots,"Store items here and return them to their board.","Open bag",open.bind("bag"),"blue")
        line_item(row(p,5),art.ui.gem,"Coin exchange","250 coins","10 gems",purchase.bind("exchange",10),"orange")
    else:
        var l=s.land if s.land!="fair" else "barn"
        for i in 4:
            var tier=i+1
            var price=[12,28,55,105][i]
            var bought=i in s.deals
            var n={"item":l,"tier":tier}
            line_item(row(p,i),need_icon(n),need_name(n),db.areas[l].name,"Sold" if bought else "%d coins"%price,deal.bind(l,i,price) if not bought else Callable(),"grey" if bought else "green")
        line_item(row(p,4),art.ui.gift,"Wishing well","One free wish each day.","Make a wish" if s.well!=s.day else "Tomorrow",wish if s.well!=s.day else Callable(),"orange")
func guide_price(tool):
    var lv=int(s.manual if tool else s.guides)
    var prices=[250,750,3000,9000] if tool else [300,800,6000,15000,30000,55000,85000,130000]
    return prices[lv-3] if lv-3<prices.size() else 0
func buy_energy():
    if s.gems<5:
        toast("You need 5 gems. Energy also refills over time.")
        return
    s.gems-=5
    s.energy+=100
    change()
func purchase(k,cost):
    if k=="exchange":
        if s.gems<cost:
            toast("You need more gems.")
            return
        s.gems-=cost
        s.money+=250
    else:
        if s.money<cost:
            toast("Earn more coins from jobs or town orders.")
            return
        if k=="parts":
            if s.land=="fair" or m.grid().count(null)<2:
                toast("You need two open slots on a farm board.")
                return
            for i in 2:m.grid()[m.grid().find(null)]={"type":"shop","level":1}
        else:s[k]+=1
        s.money-=cost
    sound("buy")
    change()
func deal(land,i,price):
    var b=s.grid[land]
    if s.money<price or not b.has(null):
        toast("Check your coins and board space.")
        return
    b[b.find(null)]=m.item(land,i+1)
    s.money-=price
    s.deals.append(i)
    change()
func wish():
    s.well=s.day
    var r=[{"money":150},{"gems":5},{"energy":30},{"chest":"blue"}].pick_random()
    m.reward(r)
    toast(reward_label(r))
    change()
func bag(p):
    for i in int(s.slots):
        var x=39+(i%5)*193
        var y=103+floori(i/5.0)*123
        var b=box(p,x,y,181,114,Color("edd5b3"),19,Color("c68a52"),2)
        if i<s.bag.size():
            var slot=s.bag[i]
            pic(b,icon(slot.x,slot.land),30,0,121,65)
            btn(b,"Return",13,64,155,47,restore_item.bind(i),"green",17)
    if s.slots<20:
        var price=db.stash[int(s.slots)-7]
        btn(p,"Add a slot    •    %d coins"%price,258,614,518,73,purchase.bind("slots",price),"orange",21)
func journal(p):
    tabs(p,["Clues","Suspects","Conversation"])
    if page==0:
        text(p,"Chapter %d    •    "%(s.chapter+1)+db.chapters[int(s.chapter)].title,40,155,950,44,23,HONEY,false,true)
        var found=[]
        var hint=""
        for c in db.clues:
            if c.has("map"):continue
            if s.done.has(c.task):found.append(c.text)
            elif not hint:hint=c.next
        found.append("Map pieces   %d / 4"%m.count(db.pieces))
        for i in found.size():
            var x=29+int(i/6)*485
            var y=210+(i%6)*59
            pic(p,art.ui.check,x,y+9,37,37)
            text(p,found[i],x+45,y,430,54,18,INK,false,false,true)
        text(p,hint if hint else "The mystery of the Golden Bell is solved.",42,579,945,95,21,GREEN,false,true,true)
    elif page==1:
        var j=0
        for suspect in db.suspects:
            if not s.done.has(suspect.from):continue
            var solved=s.done.has(suspect.end)
            line_item(row(p,j),art.portraits[suspect.who],suspect.name,suspect.endNote if solved else suspect.note,"",Callable())
            j+=1
        if not j:text(p,"Look under the bridge planks for your first lead.",47,228,935,103,23,HONEY,true,true)
        if s.guess:text(p,"Your guess    •    "+("Marigold" if s.guess=="marigold" else CAST[s.guess]),44,614,913,59,22,GREEN,true,true)
    else:
        var area=ScrollContainer.new()
        area.position=Vector2(35,158)
        area.size=Vector2(958,527)
        area.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
        p.add_child(area)
        var journal_text=""
        for i in range(s.log.size()-1,-1,-1):
            var l=s.log[i]
            journal_text+=CAST.get(l[0],"Sunnyvale")+"    •    "+l[1]+"\n\n"
        var l=text(area,journal_text if journal_text else "Your next conversation will appear here.",0,0,920,480,21,INK,false,false,true)
        l.custom_minimum_size.x=919
func gifts(p):
    tabs(p,["Daily gifts","Goals","Season"])
    if page==0:
        var available=s.gift!=s.day
        var index=int(s.streak)%7 if available else int(s.streak)-1
        line_item(row(p,0),art.ui.daily,"Day %d"%[index+1],reward_label(db.awards[index])+" + Piggy bank","Claim" if available else "Tomorrow",claim.bind("daily") if available else Callable(),"green" if available else "grey")
        var k=s.crates[0] if s.crates.size() else ""
        var frame=art.ui.gift
        if k.begins_with("part"):frame=art.producers.barn[0]
        elif k:frame=art.special[k if k=="piggy" else "chest_"+k][0]
        line_item(row(p,1),frame,"Reward box    •    %d waiting"%s.crates.size(),k.capitalize() if k else "Earn chests by doing jobs.","Open" if k else "Empty",claim.bind("chest") if k else Callable(),"green" if k else "grey")
        line_item(row(p,2),art.ui.jar,"Gem jar   •   %d / 200"%s.jar,"Fill the jar by merging and repairing.","Collect 10 gems" if s.jar>=200 else "Filling",claim.bind("jar") if s.jar>=200 else Callable(),"orange" if s.jar>=200 else "grey")
        line_item(row(p,3),art.ui.energy,"Next refill",seconds(120-(m.now()-int(s.clock))) if s.energy<100 else "Energy is full","Market",open.bind("market",1),"blue")
        line_item(row(p,4),art.ui.trophy,"Country Fair","Enter the weekly contest from level 7.","Boards",open.bind("boards"),"orange")
        var goal="%d / %d XP"%[s.xp,db.levels[int(s.level)-1]] if s.level<=db.levels.size() else "Max level"
        line_item(row(p,5),art.ui.star,"Level %d"%s.level,goal,"Jobs",open.bind("jobs"),"blue")
    elif page==1:
        var goals=daily_goals()
        var n=0
        for i in 3:
            var g=goals[i]
            var value=s.daystats.get(g.stat,0)
            if value>=g.n:n+=1
            line_item(row(p,i),art.ui.star,g.label.replace("⚡","energy ").replace("⭐",""),"%d / %d"%[min(value,g.n),g.n],"Done" if value>=g.n else "Working",Callable(),"green" if value>=g.n else "grey")
        var last=int(s.claims)
        line_item(row(p,4),art.ui.gift,"Complete daily goals for rewards",reward_label(db.prizes[last]) if last<3 else "All rewards collected","Claim" if n>last else "Locked",claim.bind("goals") if n>last else Callable(),"green" if n>last else "grey")
    else:
        text(p,"%d points    •    Earn 5 points per job and extra points by merging."%s.points,38,156,959,68,21,INK,true,true)
        for i in 5:
            var j=int(s.paid)+i
            if j>=db["pass"].size():break
            var pts=20*(j+1)
            var ok=i==0 and s.points>=pts
            line_item(row(p,i,237),art.ui.gift,"Stage %d   •   %d points"%[j+1,pts],reward_label(db["pass"][j][0]),"Claim" if ok else "Locked",claim.bind("pass") if ok else Callable(),"green" if ok else "grey")
        if s.paid>=db["pass"].size():text(p,"Season complete!",60,255,912,90,28,GREEN,true,true)
func daily_goals():
    var available=db.missions.filter(func(g):return g.get("level",1)<=s.level)
    var index=int(s.day)%available.size()
    return [available[index],available[(index+2)%available.size()],available[(index+5)%available.size()]]
func claim(k):
    if k=="daily":m.gift()
    if k=="chest":m.chest()
    if k=="jar":
        s.jar=0
        s.gems+=10
    if k=="goals":
        m.reward(db.prizes[int(s.claims)])
        s.claims+=1
    if k=="pass":
        m.reward(db["pass"][int(s.paid)][0])
        s.paid+=1
    sound("coin")
    change()
func graphics():
    var lite=s.get("lite",false)
    get_viewport().msaa_3d=Viewport.MSAA_DISABLED if lite else Viewport.MSAA_2X
    get_viewport().scaling_3d_scale=.78 if lite else 1.
    garden.island.sun.shadow_enabled=not lite
    if garden.island.env:garden.island.env.glow_enabled=not lite

func settings(p):
    var prefs=[["light","Light",["Local time","Day","Dusk","Night"][int(s.light)]],["weather","Weather",["Auto","Clear","Rain"][int(s.weather)]],["mute","Sound and music","Off" if s.mute else "On"],["calm","Reduce motion","On" if s.calm else "Off"],["mode","Producer power","×%d"%s.mode if s.level>=10 else "Level 10"],["lite","3D graphics","Light" if s.get("lite",false) else "Full"]]
    for i in prefs.size():
        var v=prefs[i]
        var r=row(p,i,96,76)
        text(r,v[1],35,5,475,65,23,INK,false,true)
        btn(r,v[2],605,6,344,63,setting.bind(v[0]),"blue")
    text(p,"Saved on this device. The original game keeps its own progress.",25,587,984,47,19,HONEY,true)
    btn(p,"Save and close game",325,640,383,61,leave,"orange",19)
func setting(key):
    if key=="lite":
        s.lite=not s.get("lite",false)
        graphics()
    elif key=="light":s.light=(int(s.light)+1)%4
    elif key=="weather":s.weather=(int(s.weather)+1)%3
    elif key=="mode":
        if s.level>=10:s.mode={1:2,2:4,4:1}[int(s.mode)]
    else:s[key]=not s[key]
    music()
    change()
func _exit_tree():
    if m:
        m.save()
    if is_instance_valid(get_node_or_null("Music")):
        $Music.stop()
        $Music.stream=null
        $Effects.stop()
        $Effects.stream=null

func leave():
    if closing:return
    closing=true
    m.save()
    $Music.stop()
    $Effects.stop()
    $Music.stream=null
    $Effects.stream=null
    # Give the mixer a final buffer before the engine shuts down.
    await get_tree().create_timer(.25).timeout
    get_tree().quit()

func recipe(p):
    var need=missing(s.focus)
    if not need or not need.has("item"):return
    var key=need.item
    var land=m.board(key)
    var producer_name=db.tools[key].name if db.tools.has(key) else db.producers[land].names[3]
    var producer_icon=art.toolProducers[key] if db.tools.has(key) else art.producers[land][3]
    var desc=row(p,0,89,99)
    line_item(desc,producer_icon,"Start at the "+producer_name,"Tap it on the "+db.areas[land].name+" board. Merge two matches to move up one tier.","Go to board",start_board.bind(land),"green")
    for i in range(int(need.tier)+1):
        var x=33+(i%5)*194
        var y=209+floori(i/5.0)*156
        var card=box(p,x,y,185,144,Color("d9efa9") if i==need.tier else Color("f5deb6"),16,Color("c68a52"),2)
        pic(card,art.items[key][i],48,0,90,90)
        text(card,db.names[key][i],6,90,174,50,17,INK,true,true,true)
        if i>m.top(key):pic(card,art.ui.lock,9,9,38,38)
    if need.tier>m.top(key):
        var book="Workshop Manual" if key in db.tools else "Growth Guide"
        text(p,"Unlock tier %d with the %s."%[m.top(key)+1,book],36,558,627,90,21,HONEY,false,true,true)
        btn(p,"Supplies",718,562,256,73,open.bind("market",1),"orange")
    else:
        text(p,"A match can also free a piece stuck under a web.",45,567,934,73,22,GREEN,true,true)
