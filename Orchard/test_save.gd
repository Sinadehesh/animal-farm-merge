extends SceneTree
# Isolated test directory prevents touching a player's save.
func _initialize():
    var path="user://testing-roundtrip-"+str(Time.get_ticks_usec())+".json"
    var a=preload("res://campaign.gd").new(true,path)
    a.s.queue.clear()
    a.spawn(0)
    a.spawn(0)
    a.slide(3,5)
    a.slide(5,13)
    if not a.finish("barn1"):push_error("Unable to repair")
    a.answer()
    a.s.light=3
    a.s.weather=2
    a.s.clock=a.now()-122
    a.save()
    var b=preload("res://campaign.gd").new(true,path)
    var ok=b.s.done.has("barn1") and b.s.light==3 and b.s.weather==2 and b.s.energy==99 and b.s.queue.size()==3 and b.s.queue[0][1]==a.s.queue[0][1] and b.grid()[13].tier==2
    b.s.queue.clear()
    ok=ok and b.slide(13,9)=="merge" and b.finish("barn2")
    b.gift()
    var k=b.s.money
    b.gift()
    ok=ok and k==b.s.money
    b.save()
    var f=FileAccess.open(path,FileAccess.WRITE)
    f.store_string("{}")
    f.close()
    var c=preload("res://campaign.gd").new(true,path)
    ok=ok and c.s.done.has("barn2") and not c.s.queue.is_empty()
    for ext in ["",".bak",".tmp"]:
        if FileAccess.file_exists(path+ext):DirAccess.remove_absolute(path+ext)
    print("Round trip, energy, one gift, backup recovery ",ok)
    quit(0 if ok else 1)
