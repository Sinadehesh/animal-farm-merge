extends SceneTree
# Automated player. Fast-forward waits only. Every resource comes from play.
var game
var m
var s
var pending=[]
var turns=0
var waits=0
var sold=0
var jobs=0
var fail=""
var current=""
var guesses=0
func _initialize():
    call_deferred("go")
func go():
    seed(95701)
    game=load("res://main.tscn").instantiate()
    game.test_mode=true
    root.add_child(game)
    current_scene=game
    m=game.m
    s=m.s
    drain()
    m.spawn(0)
    m.spawn(0)
    m.slide(3,5)
    m.slide(5,13)
    for it in m.db.jobs.size():
        var id=""
        for possible in m.active:
            var ok=true
            for n in m.db.jobs[possible].needs:
                if n.has("item") and not s.owned.has(m.board(n.item)):ok=false
            if ok:
                id=possible
                break
        if id=="":
            fail="No eligible jobs"
            break
        current=id
        var t=m.db.jobs[id]
        for n in t.needs:
            if n.has("item"):
                s.land=m.board(n.item)
                var tool=n.item in m.db.tools
                var key="manual" if tool else "guides"
                while n.tier>s[key] and not fail:
                    var cost=game.guide_price(tool)
                    if cost<=0:fail="guide";break
                    earn(cost)
                    s.money-=cost
                    s[key]+=1
                s.land=m.board(n.item)
                while m.spots(n).size()<n.n and not fail:
                    var idx=craft(n.item,int(n.tier))
                    if idx<0:break
                    # Reserve exact items on the board just until this job consumes them.
                    pending.append([s.land,idx])
            elif n.has("own"):
                earn(m.cost(n.own))
            else:
                s.land=t.land if t.land!="town" else "barn"
                while m.have(id,n)<n.n and not fail:
                    match n.stat:
                        "sold":
                            var idx=produce(s.land)
                            if idx>=0:m.sell(idx)
                        "upgrades":
                            earn(250)
                            s.money-=250
                            var a=space()
                            m.grid()[a]={"type":"shop","level":1}
                            var b=space()
                            m.grid()[b]={"type":"shop","level":1}
                            m.slide(a,b)
                        "boxes","webs":
                            if not clear_web():fail="No available "+n.stat
        if fail or not m.finish(id):
            if not fail:fail="Could not submit "+id
            break
        pending.clear()
        jobs+=1
        drain()
        m.notices.clear()
        if jobs%50==0:print("Reached ",id,"   ",jobs," jobs, ",turns," drops, level ",s.level)
    print("RESULT jobs=",jobs," last=",current," taps=",s.stats.taps," merges=",s.stats.merges," accelerated waits=",waits," guesses=",guesses," ending=",s.ended," error=",fail)
    quit(0 if s.ended and jobs==504 and not fail and guesses==2 else 1)
func drain():
    while s.queue.size():
        var l=s.queue.front()
        if l.size()>2 and l[2] is Array and l[2][0].has("guess"):
            guesses+=1
            m.answer(3)
        else:m.answer()
func earn(cost):
    if s.money>=cost:return
    var prev=s.land
    s.land="barn"
    while s.money<cost and not fail:
        var o=m.order("barn")
        if not m.spots(o).size():
            if craft("barn",int(o.tier))<0:break
        m.deliver("barn")
        m.notices.clear()
    s.land=prev
func space():
    var b=m.grid()
    var i=b.find(null)
    if i>=0:return i
    for q in 48:
        if [s.land,q] in pending:continue
        if m.sale(q):
            m.sell(q)
            return q
    fail="no board space, "+s.land
    return -1
func produce(chain):
    var b=m.grid()
    var producer=-1
    for i in 48:
        var x=b[i]
        if x and m.producer(x) and x.get("chain",s.land)==chain:
            producer=i
            break
    if producer<0:
        fail="no producer"
        return -1
    while not fail:
        turns+=1
        if turns>1500000:
            fail="too many turns"
            break
        if s.energy<1 or b[producer].has("until"):
            # Advance the clock by the equivalent of a rest, skip rendering.
            s.clock-=120*100
            b[producer].until=1
            m.tick()
            waits+=1
        var i=space()
        if i<0:return -1
        var err=m.spawn(producer)
        if err:
            fail=err
            break
        if m.available(b[i]):return i
        m.sell(i)
    return -1
func craft(chain,tier):
    if fail:return -1
    var b=m.grid()
    for i in 48:
        if m.available(b[i]) and b[i].get("chain",s.land)==chain and b[i].tier==tier and [s.land,i] not in pending:
            return i
    if tier==0:
        while not fail:
            var idx=produce(chain)
            if idx<0 or b[idx].tier==0:return idx
            m.sell(idx)
        return -1
    var first=craft(chain,tier-1)
    if first<0:return -1
    pending.append([s.land,first])
    var other=-1
    for k in 48:
        var v=b[k]
        if v and v.get("web",false) and m.compatible(b[first],v):
            other=k
            break
    if other<0:other=craft(chain,tier-1)
    if other<0:return -1
    pending.pop_back()
    if m.slide(first,other)!="merge":
        fail="bad merge "+chain+" "+str(tier)
        return -1
    if b[first] and b[first].has("bubble"):m.sell(first)
    return other
func clear_web():
    var b=m.grid()
    for i in 48:
        var v=b[i]
        if v and not v.has("type") and v.get("web",false) and v.tier<m.top(v.get("chain",s.land)):
            var idx=craft(v.get("chain",s.land),int(v.tier))
            if idx<0:return false
            m.slide(idx,i)
            return true
    return false
