extends SceneTree
var errors=0
func verify(ok,label):
    if not ok:
        print("FAILED ",label)
        errors+=1
func _initialize():
    var m=preload("res://campaign.gd").new(false)
    var s=m.s
    verify(m.active==["barn1"],"start "+str(m.active))
    m.spawn(0)
    m.spawn(0)
    verify(m.slide(3,5)=="merge","feed")
    verify(m.slide(5,13)=="merge","web")
    verify(s.stats.boxes>=2 and s.stats.webs==1,"crate")
    verify(m.ready("barn1"),"job ready")
    verify(m.finish("barn1"),"first job")
    verify(not m.finish("barn1"),"no duplicate")
    verify(m.slide(13,9)=="merge" and m.ready("barn2"),"chicken")
    m.finish("barn2")
    m.spawn(1)
    var a=m.grid().find(null)
    m.spawn(1)
    print("first chain passed, open ",m.active)
    for k in m.db.jobs:
        var t=m.db.jobs[k]
        for need in t.needs:
            if need.has("item"):
                verify(m.db.areas.has(m.board(need.item)) and m.db.art.items[need.item].size()>need.tier,"tier "+k)
    for run in 2:
        m=preload("res://campaign.gd").new(false)
        s=m.s
        s.guides=11
        s.manual=7
        s.money=9999999
        var guesses=0
        var scenes=0
        var visited={}
        var progress=[]
        for i in m.db.jobs.size():
            var picked=""
            var list=m.active.duplicate()
            if run: list.shuffle()
            for id in list:
                var valid=true
                for n in m.db.jobs[id].needs:
                    if n.has("item") and not s.owned.has(m.board(n.item)):valid=false
                if valid:
                    picked=id
                    break
            if picked=="":
                print("blocked at ",i," ",m.active," level ",s.level)
                break
            var t=m.db.jobs[picked]
            visited[m.place(picked)]=true
            for n in t.needs:
                if n.has("stat"):m.record(n.stat,n.n)
                elif n.has("item"):
                    var b=s.grid[m.board(n.item)]
                    for j in int(n.n):
                        var q=b.find(null)
                        verify(q>=0,"space")
                        b[q]=m.item(n.item,n.tier)
            verify(m.ready(picked),"ready "+picked)
            verify(m.finish(picked),"finish "+picked)
            if picked in ["town1","town6","town7","hay27"]:progress.append([picked,s.chapter+1,i])
            if picked in m.db.beats:scenes+=1
            while s.queue.size():
                var l=s.queue.front()
                if l.size()>2 and l[2] is Array and l[2][0].has("guess"):
                    guesses+=1
                    m.answer(0 if run else 3)
                else:m.answer()
        verify(s.ended and s.done.size()==504,"all tasks")
        verify(scenes==87,"scenes")
        verify(guesses==2,"both guesses")
        print("completed=",s.done.size()," scenes=",scenes," guesses=",guesses," places=",visited.size()," story=",progress)
    print("errors=",errors)
    quit(min(errors,1))
