extends RefCounted
## Rules and serializable progress. Art and text stay in campaign.json.
const DEFAULT_SAVE = "user://sunnyvale-1.json"
var SAVE = DEFAULT_SAVE
const CAP = 100
var db = JSON.parse_string(FileAccess.get_file_as_string("res://campaign.json"))
var s: Dictionary
var writes = true
var by_zone = {}
var by_land = {}
var zones = {}
var prev_zone = {}
var active = []
var notices = []
## What the last job or level paid, for the "Double it!" video. main.gd takes it.
var paid = {}
## Analytics events for main.gd to send ([name, details]), and whether an area or land was just
## restored (the moment for Google Play's rating card).
var events = []
var happy = false
const JOB_MARKS = [1, 3, 5, 10, 20, 35, 50, 75, 100, 150, 200, 300, 400]
func track(name, details = {}): events.append([name, details])
var changed = false

func _init(persist = true, location=""):
    if location:SAVE=location
    writes = persist
    var prev = {}
    for z in db.zones:
        zones[z.id] = z
        by_zone[z.id] = []
        prev_zone[z.id] = prev.get(z.land,"")
        prev[z.land] = z.id
    for t in db.jobs.values():
        if t.has("zone"): by_zone[t.zone].append(t.id)
        if not by_land.has(t.land): by_land[t.land] = []
        if not t.has("share"): by_land[t.land].append(t.id)
    s = initial()
    if writes:
        for path in [SAVE, SAVE+".bak"]:
            if not FileAccess.file_exists(path): continue
            var obj = JSON.parse_string(FileAccess.get_file_as_string(path))
            if valid_save(obj):
                s.merge(obj,true)
                break
    tick()
    refresh()
    save()

func now(): return int(Time.get_unix_time_from_system())
func initial():
    var b = db.boards.duplicate(true)
    for land in b:
        var cells = b[land]
        var pos = 1
        for key in db.tools:
            if db.tools[key].board == land:
                cells[pos] = {"type":"tool","chain":key}
                pos += 1
    var intro = []
    for line in db.intro: intro.append(["narrator",line.text,"",null,line.mood])
    intro.append(["mayor","Clara? Every key on this hook needs a family back. Will you help us find the bell?","I’ll help.",null,"calm"])
    return {"schema":1,"land":"barn","zone":"barnyard","focus":"barn1","grid":b,"owned":{"barn":true},
        "done":{},"stats":{},"base":{},"level":1,"xp":0,"energy":100,"money":100,"gems":100,"clock":now(),
        "bag":[],"slots":7,"queue":intro,"log":[],"guess":"","chapter":0,"met":false,"ended":false,"hints":[],
        "weather":0,"light":0,"mute":false,"calm":false,"guides":3,"manual":3,
        "day":-1,"gift":-1,"streak":0,"daystats":{},"claims":0,"season":-1,"points":0,"paid":0,
        "orders":{},"crates":[],"skip":0,"unlimited":0,"boost":0,"well":-1,"fair":-1,"score":0,"jar":0,"mode":1,"deals":[]}

func save():
    if not writes: return
    var f = FileAccess.open(SAVE+".tmp",FileAccess.WRITE)
    if f == null:
        notices.append("Could not save. Check free space.")
        return
    f.store_string(JSON.stringify(s,"",false))
    f.flush()
    var valid = f.get_error() == OK
    f.close()
    if valid:
        if FileAccess.file_exists(SAVE) and valid_save(JSON.parse_string(FileAccess.get_file_as_string(SAVE))):
            DirAccess.copy_absolute(SAVE,SAVE+".bak")
        if DirAccess.rename_absolute(SAVE+".tmp",SAVE)==OK: return
    notices.append("Could not write your save.")

func tick():
    var n = now()
    var day = floori(n/86400.0)
    if s.day != day:
        s.day = day
        s.daystats = {}
        s.claims = 0
        s.deals = []
    # Seasons follow the first game's Season Pass calendar, so a pass bought there runs its full 28 days.
    var season = floori((day-20458)/28.0)
    if s.season != season:
        s.season = season
        s.points = 0
        s.paid = 0
        s.golden_claimed = []
    var week = floori((day+3)/7.0)
    if s.fair != week:
        s.fair = week
        s.score = 0
        s.grid.fair = []
        s.grid.fair.resize(48)
        s.grid.fair[0] = {"type":"fair"}
    if s.energy >= CAP or s.clock > n: s.clock = n
    var gains = floori((n-s.clock)/120.0)
    if gains>0:
        s.energy = min(CAP,s.energy+gains)
        s.clock += gains*120
    for land in s.grid:
        for i in 48:
            var x = s.grid[land][i]
            if not x: continue
            if x.has("until") and (x.until<=n or s.boost>n):
                x.erase("until")
                x.erase("left")
            if x.get("bubble",0)>0 and x.bubble<=n: s.grid[land][i] = {"type":"coin","level":1}

func record(key,n=1):
    s.stats[key]=s.stats.get(key,0)+n
    s.daystats[key]=s.daystats.get(key,0)+n

func count(ids):
    var n=0
    for id in ids:
        if s.done.has(id): n+=1
    return n

func complete(ids): return count(ids)==ids.size()
func unlocked(z):
    if z=="town" or z=="market": return true
    if not zones.has(z): return false
    var v = zones[z]
    return s.owned.has(v.land) and s.level>=v.level and (prev_zone[z]=="" or complete(by_zone[prev_zone[z]]))

func refresh():
    active.clear()
    var opened = {}
    for z in zones: opened[z]=unlocked(z)
    for t in db.jobs.values():
        if s.done.has(t.id): continue
        # Keep both guesses ahead of the reveal, even if land jobs finish out of order.
        if t.id=="town1" and s.chapter<3:continue
        if t.id in ["town5","town6","town7"] and s.chapter<4:continue
        if t.has("after") and not complete(t.after): continue
        if t.has("zone") and not opened[t.zone]: continue
        if t.has("share") and count(by_land[t.land])<t.share*by_land[t.land].size(): continue
        if t.needs[0].has("own"):
            if s.level<db.areas[t.land].level: continue
        elif t.land!="town" and not s.owned.has(t.land): continue
        if t.needs[0].has("stat") and not s.base.has(t.id):
            var stat=t.needs[0].stat
            s.base[t.id] = 0 if stat in ["upgrades","boxes","webs"] else s.stats.get(stat,0)
        active.append(t.id)
    if not active.has(s.focus): s.focus=best(s.zone)

func best(z):
    for id in active:
        if place(id)==z and ready(id): return id
    for id in active:
        if place(id)==z: return id
    for id in active:
        if ready(id): return id
    for id in active:
        var t=db.jobs[id]
        if not t.has("share") and not t.needs[0].has("own"): return id
    return active.front() if active.size() else ""

func place(id):
    var t=db.jobs[id]
    if t.has("zone"): return t.zone
    if t.land=="town": return "town"
    if t.needs[0].has("own"): return "market"
    return by_zone_of(t.land)
func by_zone_of(land):
    var prev="barnyard"
    for z in zones:
        if zones[z].land==land and unlocked(z):
            prev=z
            if not complete(by_zone[z]): return z
    return prev
func board(chain): return db.tools[chain].board if db.tools.has(chain) else chain
func grid(): return s.grid[s.land]
func cost(land): return int(db.areas[land].cost)
func item(chain,tier): return {"chain":chain,"tier":int(tier)}
func available(x): return x and not x.has("type") and not x.get("web",false) and not x.has("bubble")
func matches(x,need,land):
    return available(x) and x.get("chain",land)==need.item and x.tier==need.tier
func spots(need):
    var result=[]
    var l=board(need.item)
    if not s.owned.has(l): return result
    for i in 48:
        if matches(s.grid[l][i],need,l): result.append(i)
    for i in s.bag.size():
        if s.bag[i].land==l and matches(s.bag[i].x,need,l): result.append(-1-i)
    return result
func have(id,need):
    if need.has("own"): return int(s.money>=cost(need.own))
    if need.has("stat"):return s.stats.get(need.stat,0)-s.base.get(id,0)
    return spots(need).size()
func ready(id):
    if not active.has(id): return false
    for need in db.jobs[id].needs:
        if have(id,need)<need.get("n",1): return false
    return true

func consume(need):
    var found = spots(need).slice(0,int(need.n))
    found.sort()
    for i in found:
        if i<0: s.bag.remove_at(-1-i)
        else: s.grid[board(need.item)][i]=null

func experience(n):
    s.xp+=n
    record("xpEarned",n)
    while s.level<=db.levels.size() and s.xp>=db.levels[int(s.level)-1]:
        s.xp-=db.levels[int(s.level)-1]
        s.level+=1
        s.gems+=5
        s.energy+=20
        s.crates.append("brown")
        notices.append("Level %d!   +5 gems   +20 energy"%s.level)
        paid={"place":"level","reward":{"gems":5,"energy":20}}
        track("level_up",{"level":int(s.level)})
    if s.level>db.levels.size(): s.xp=0

func queue(lines):
    if lines: s.queue.append_array(lines.duplicate(true))
func beat(id):
    if not db.beats.has(id): return []
    var lines=db.beats[id]
    if id in db.pieces: return lines[clampi(count(db.pieces)-1,0,3)]
    if lines is Dictionary:
        var mask=0
        for i in lines.flags.size():
            var flag=lines.flags[i]
            if (flag=="correct" and s.guess=="marigold") or s.done.has(flag): mask|=1<<i
        return lines.variants[str(mask)]
    return lines
func answer(index=0):
    if s.queue.is_empty(): return
    var line=s.queue.pop_front()
    s.log.append([line[0],line[1]])
    if s.log.size()>160:s.log.pop_front()
    if line.size()>2 and line[2] is Array:
        var choice=line[2][index]
        if choice.has("guess"): s.guess=choice.guess
        if choice.has("then"): s.guides=max(s.guides,4)
        s.queue=choice.get("reply",[])+s.queue
    save()

func finish(id):
    if not ready(id):return false
    var t=db.jobs[id]
    for need in t.needs:
        if need.has("item"): consume(need)
        elif need.has("own"):
            s.money-=cost(need.own)
            s.owned[need.own]=true
            track("land_buy_"+str(need.own),{"level":int(s.level)})
            s.land=need.own
    s.done[id]=true
    record("jobs")
    var coins = int(t.xp*13*pow(1.48,db.areas.get(t.land,{"level":10}).level/2.0))
    s.money+=coins
    experience(t.xp)
    s.points+=5
    s.jar=min(200,s.jar+3)
    reward(t.get("reward",{}))
    notices.append("%s   +%d XP   +%d coins"%[t.name,t.xp,coins])
    track("job_done",{"job":id,"land":t.land,"jobs":s.done.size(),"level":int(s.level)})
    if id=="barn1":track("tutorial_complete")
    if s.done.size() in JOB_MARKS or s.done.size()==db.jobs.size():track("jobs_%d"%s.done.size())
    if s.done.size()>3:
        var again=t.get("reward",{}).duplicate()
        again.money=int(again.get("money",0))+coins
        again.xp=t.xp
        paid={"place":"job","reward":again}
    if t.has("zone") and complete(by_zone[t.zone]):
        reward({"gems":5,"chest":"brown"})
        notices.append(zones[t.zone].name+" restored!   +5 gems")
        track("area_done",{"area":t.zone,"level":int(s.level)})
        happy=true
    if id=="town6" and s.guess=="marigold": s.gems+=25
    queue(beat(id))
    if s.done.has("barn6") and not s.met:
        s.met=true
        queue(db.welcome)
    if not t.has("share") and complete(by_land[t.land]) and db.lands.has(t.land):
        reward({"gems":10,"chest":"brown"})
        queue(db.lands[t.land])
        track("land_done",{"land":t.land,"level":int(s.level)})
        happy=true
    while s.chapter<4 and complete(db.chapters[int(s.chapter)].jobs):
        queue(db.chapters[int(s.chapter)].end)
        s.chapter+=1
        track("chapter_%d"%(int(s.chapter)+1))
        var ch=db.chapters[int(s.chapter)]
        queue([["narrator","Chapter %d    %s"%[s.chapter+1,ch.title]]])
        queue(ch.scene)
    if s.done.size()==db.jobs.size() and not s.ended:
        s.ended=true
        queue(db.ending)
        track("story_end")
    var old=active.duplicate()
    refresh()
    for other in active:
        if other not in old and db.orders.has(other):
            var ask=db.orders[other]
            queue([[ask[0],ask[1]],[ask[0],ask[2]]])
    if t.needs[0].has("own"):
        s.zone=by_zone_of(s.land)
        s.focus=best(s.zone)
    save()
    return true

func reward(r):
    for k in ["money","gems","energy"]: s[k]+=r.get(k,0)
    if r.has("chest"):s.crates.append(r.chest)
    if r.has("part"): s.crates.append("part"+str(int(r.part)))
    s.skip+=r.get("timeSkip",0)
    if r.has("item"):
        var k="boost" if r.item.type=="charger" else "unlimited"
        s[k]=max(s[k],now())+300
func special(x): return x.get("type","")
func producer(x):return special(x) in ["tool","fair"] or (special(x)=="shop" and x.level>=4)
func top(chain):
    if chain=="fair":return 7
    return min(db.names[chain].size()-1,s.manual if db.tools.has(chain) else s.guides)
func compatible(a,b):
    if not a or not b or a.get("web",false) or a.has("bubble") or b.has("bubble"):return false
    var kind=special(a)
    if kind!=special(b):return false
    if kind=="shop":return a.level==b.level and a.level<8
    if kind in ["coin","xp","gem","energy"]:return a.level==b.level and a.level<db.art.special[kind].size()
    if kind!="":return false
    return a.get("chain",s.land)==b.get("chain",s.land) and a.tier==b.tier and a.tier<top(a.get("chain",s.land))

func slide(i,j):
    var b=grid()
    if i==j or i<0 or j<0 or i>=48 or j>=48:return ""
    var a=b[i]
    var x=b[j]
    if not a or a.get("web",false) or a.has("bubble") or special(a)=="box":return ""
    if not compatible(a,x):
        if x and (x.get("web",false) or special(x)=="box" or x.has("bubble")):return "locked"
        b[i]=x
        b[j]=a
        return "move"
    var kind=special(a)
    b[i]=null
    if x.get("web",false):record("webs")
    x.erase("web")
    if kind=="":
        x.tier+=1
        if s.land=="fair":
            var before=s.score
            s.score+=x.tier*(2 if int(s.get("fair_boost",0))>now() else 1)
            for m in db.milestones:
                if before<m[0] and s.score>=m[0]:reward(m[1])
            if x.tier==7:b[j]=null
        else:
            if x.tier>=4:experience(1)
            if x.tier>=3 and randf()<min(0.35,0.05*(x.tier-2)) and s.done.size()>1:
                b[i]=x.duplicate()
                b[i].bubble=now()+60
                if randf()<.4:b[i].ad=true
    else:
        x.level+=1
        x.erase("left")
        x.erase("until")
        if kind=="shop":record("upgrades")
    record("merges")
    s.jar=min(200,s.jar+1)
    if randf()<0.1:s.points+=1
    for q in [j-6,j+6,j-1,j+1]:
        if q<0 or q>=48 or abs(j%6-q%6)>1:continue
        if b[q] and special(b[q])=="box":
            b[q]=b[q].hidden
            record("boxes")
    return "merge"

func spawn(i):
    var b=grid()
    var x=b[i]
    if not x or not producer(x) or x.has("until") or x.get("web",false):return "Wait for a refill"
    var j=b.find(null)
    if j<0:return "Board full. Sell or store an item."
    var strength=int(s.mode) if s.level>=10 and s.land!="fair" else 1
    if s.energy<strength and s.unlimited<=now():
        record("outOfEnergy")
        track("energy_out",{"times":int(s.stats.outOfEnergy),"level":int(s.level),"minutes":int(s.get("played",0))/60})
        return "Out of energy. Watch a video or visit the Market."
    if s.unlimited<=now():
        if s.energy>=CAP:s.clock=now()
        s.energy-=strength
        record("energySpent",strength)
    record("taps")
    var kind=special(x)
    var chain=x.get("chain",s.land)
    var tier=0
    if kind!="fair":
        var tool=kind=="tool"
        var charge=8
        var minutes=db.tools[chain].minutes if tool else db.producers[chain].minutes
        var odds=[0.75,0.22,0.03]
        if not tool:
            var lvl=int(x.level)-4
            var row=db.producers[chain].levels[lvl]
            charge=int(row[0]*row[1])
            odds=db.odds[lvl]
        var roll=randf()
        for k in odds.size():
            roll-=odds[k]
            if roll<=0:
                tier=k
                break
        x.left=x.get("left",charge)-1
        if x.left<=0:
            x.until=now()+max(2,int(minutes*(15 if s.level<5 else 60)))
            track("producer_out",{"board":chain,"tool":tool,"level":int(s.level)})
        if strength>1:tier+=1 if strength==2 else 2
    b[j]=item(chain,min(top(chain),tier))
    if kind=="shop" and s.done.size()>=2 and randf()<0.01:b[j]={"type":"shop","level":1}
    return ""
func sale(i):
    var x=grid()[i]
    if not x or x.get("web",false) or producer(x) or special(x)=="box":return 0
    if x.has("bubble"):return 1
    if special(x)=="shop":return 5*int(x.level)
    if special(x)!="":return 0
    return int(db.prices[int(x.tier)])
func sell(i):
    var price=sale(i)
    if price<=0:return
    s.money+=price
    grid()[i]=null
    record("sold")
func order(land):
    if not s.orders.has(land):
        var who=["ruby","hattie","poppy","finn","mayor"].pick_random()
        var tier=randi_range(1,min(top(land),max(2,s.level/2+1)))
        s.orders[land]={"who":who,"item":land,"tier":tier,"n":1,"pay":int(pow(2,tier)*db.areas[land].pay*1.25)}
    return s.orders[land]
func deliver(land):
    var o=order(land)
    if spots(o).is_empty():return
    consume(o)
    s.money+=o.pay
    experience(o.tier)
    record("delivered")
    s.orders.erase(land)
    refresh()
    notices.append("Delivered!   +%d coins"%o.pay)
func gift(twice=false):
    if s.gift==s.day:return
    s.streak=(int(s.streak)%7+1) if s.gift==s.day-1 else 1
    s.gift=s.day
    reward(db.awards[int(s.streak)-1])
    if twice:reward(db.awards[int(s.streak)-1])
    s.crates.append("piggy")
    track("daily_gift",{"day":int(s.streak),"streak":int(s.streak),"twice":twice})
const SKIP_TOKENS=[1,2,4,8]
const UNLIMITED_MINUTES=[5,10,20]
func chest():
    if not s.crates.size() or s.land=="fair":return
    var k=s.crates[0]
    if k is Dictionary:
        if not open_carried(k):return
    elif k.begins_with("part"):
        var j=grid().find(null)
        if j<0:
            notices.append("Make room on the board first.")
            return
        grid()[j]={"type":"shop","level":int(k.right(1))}
    else:
        var n=7 if k=="blue" else 5
        for i in n:
            var type=["money","energy","money","gems"].pick_random()
            s[type]+=1 if type=="gems" else (5 if type=="energy" else 30)
            record("collected")
        if k!="piggy":s.crates.append("part1")
        record("chestDrops",n)
        notices.append("Collected %d drops"%n)
    s.crates.pop_front()

## Things brought over from the first game that this game keeps in the Reward box:
## items waiting for room on their board, chests, piggy banks and boosters.
func open_carried(k)->bool:
    if k.has("cell"):
        var land=k.get("land","barn")
        if not s.grid.has(land):land="barn"
        var j=s.grid[land].find(null)
        if j<0:
            notices.append("Make room on the %s board first."%db.areas[land].name)
            return false
        s.grid[land][j]=k.cell
        notices.append("Sent to the %s board"%db.areas[land].name)
    elif k.has("chest"):
        var n=int(k.get("drops",5))
        var got=preload("res://legacy.gd").roll(db.tools,k)
        s.money+=got.money
        s.energy+=got.energy
        s.gems+=got.gems
        s.crates.append_array(got.crates)
        record("collected",n)
        record("chestDrops",n)
        notices.append("Collected %d drops"%n)
    elif k.has("boost"):
        var level=int(k.get("level",1))
        match k.boost:
            "skip":
                s.skip+=SKIP_TOKENS[clampi(level,1,4)-1]
                notices.append("Time skips added")
            "charger":
                s.boost=max(s.boost,now())+300*clampi(level,1,4)
                notices.append("Producers are ready right away for a while")
            "unlimited":
                s.unlimited=max(s.unlimited,now())+60*UNLIMITED_MINUTES[clampi(level,1,3)-1]
                notices.append("Free taps for a while")
    return true

func valid_save(obj):
    if not (obj is Dictionary and obj.get("schema")==1 and obj.get("grid") is Dictionary and obj.get("done") is Dictionary):return false
    if not obj.get("land","") in obj.grid or not obj.get("zone","") in db.art.thumbnails:return false
    for land in db.areas:
        if not obj.grid.get(land) is Array or obj.grid[land].size()!=48:return false
    return true
