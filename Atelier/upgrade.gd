extends SceneTree
# Run with a disposable XDG_DATA_HOME and two 4.8 packs, then optionally a third.
# A dedicated path is used in each process, separate from the real save.
func _initialize():
    var args=OS.get_cmdline_user_args()
    var path="user://opal-upgrade-check.json"
    if args.size()!=1 or args[0] not in ["create","continue","reopen"]:
        quit(2)
        return
    var create=args[0]=="create"
    if FileAccess.file_exists(path)==create:
        push_error("Use an empty temporary profile for create, then reuse it for continue and reopen.")
        quit(2)
        return
    var rules=load("res://campaign.gd")
    var ok=true
    var a=rules.new(true,path)
    if create:
        a.s.queue.clear()
        a.spawn(0)
        a.spawn(0)
        a.slide(3,5)
        a.slide(5,13)
        ok=a.finish("barn1")
        a.answer()
        a.s.lite=true
        a.s.weather=2
        a.s.light=3
        a.save()
    if args[0]!="reopen":
        ok=ok and a.s.done.has("barn1") and not a.s.done.has("barn2") and a.grid()[13].tier==2 and a.s.queue.size()==3 and a.s.energy==98
    if args[0]=="continue":
        a.s.queue.clear()
        ok=ok and a.slide(13,9)=="merge" and a.finish("barn2")
        a.save()
    if not create:ok=ok and a.s.done.has("barn2") and not a.s.queue.is_empty()
    ok=ok and a.s.lite and a.s.light==3 and a.s.weather==2 and FileAccess.file_exists(path)
    print("Transfer ",args[0]," done=",a.s.done.keys()," energy=",a.s.energy," queue=",a.s.queue.size()," OK=",ok)
    quit(0 if ok else 1)
