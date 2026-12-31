extends SceneTree
## Farms from the first Merge Keeper, made by playing the live web game (tests/legacy/*.json),
## come over whole: run with  godot --headless --script res://legacy_test.gd
const Legacy = preload("res://legacy.gd")
const Rules = preload("res://campaign.gd")
var failures = []

func check(ok, what):
    if not ok: failures.append(what)

func _initialize():
    var db = JSON.parse_string(FileAccess.get_file_as_string("res://campaign.json"))
    var dir = "res://tests/legacy/"
    var names = Array(DirAccess.get_files_at(dir)).filter(func(n): return n.ends_with(".json"))
    check(names.size() >= 4, "test farms missing")
    var now = int(Time.get_unix_time_from_system())
    for name in names:
        var stored = JSON.parse_string(FileAccess.get_file_as_string(dir + name))
        var live = JSON.parse_string(stored["merge-farmstead-save-v1"])
        var sales = JSON.parse_string(stored.get("merge-farmstead-sales-v1", "{}"))
        var save = Legacy.new(db).convert(live, sales, now, 0)
        var tag = name.get_basename() + ": "
        var path = "user://legacy-test-" + str(Time.get_ticks_usec()) + ".json"
        var f = FileAccess.open(path, FileAccess.WRITE)
        f.store_string(JSON.stringify(save))
        f.close()
        var m = Rules.new(true, path)
        check(m.valid_save(save), tag + "not a valid save")
        var s = m.s
        # Nothing earned is lost.
        check(s.done.size() == live.restoration.done.size(), tag + "jobs %d vs %d" % [s.done.size(), live.restoration.done.size()])
        check(s.money >= int(live.res.money) and s.gems == int(live.res.gems), tag + "purse")
        check(s.level == int(live.quests.level), tag + "level")
        for land in live.unlocks:
            if live.unlocks[land]: check(s.owned.has(land), tag + "land " + land)
        check(s.chapter <= 4 and s.zone in db.art.thumbnails, tag + "place")
        # Every tool producer, once, on its own board; every cell drawable.
        var tools = {}
        for land in s.grid:
            for x in s.grid[land]:
                if not x: continue
                if x.get("type") == "tool":
                    tools[x.chain] = tools.get(x.chain, 0) + 1
                    check(db.tools[x.chain].board == land, tag + "tool off its board " + x.chain)
                check(drawable(db, x, land), tag + "odd cell on %s: %s" % [land, x])
        for e in s.bag: check(drawable(db, e.x, e.land), tag + "odd bag item %s" % e)
        for k in s.crates:
            if k is Dictionary and k.has("cell"):
                check(drawable(db, k.cell, k.land), tag + "odd crate %s" % k)
                if k.cell.get("type") == "tool": tools[k.cell.chain] = tools.get(k.cell.chain, 0) + 1
        for e in s.bag:
            if e.x.get("type") == "tool": tools[e.x.chain] = tools.get(e.x.chain, 0) + 1
        for key in db.tools: check(tools.get(key, 0) >= 1, tag + "no producer for " + key)
        check(s.bag.size() == live.inventory.items.size() or s.bag.size() <= s.slots, tag + "bag")
        # Playable: tap, merge, open every reward box, finish a job if one is ready.
        var before = s.crates.size()
        var guard = 0
        while s.crates.size() and guard < 300:
            var front = s.crates[0]
            m.chest()
            guard += 1
            if s.crates.size() and is_same(s.crates[0], front):
                # Only an item waiting for room may stay.
                check(front is Dictionary and front.has("cell"), tag + "reward box would not open %s" % [front])
                break
        for id in m.active:
            if m.ready(id): check(m.finish(id), tag + "could not finish " + id)
            break
        m.tick()
        m.save()
        var again = Rules.new(true, path)
        check(again.s.done.size() >= live.restoration.done.size(), tag + "reload")
        for ext in ["", ".bak", ".tmp"]:
            if FileAccess.file_exists(path + ext): DirAccess.remove_absolute(path + ext)
        print(tag, "jobs ", s.done.size(), " lands ", s.owned.keys(), " bag ", s.bag.size(), " crates ", before, " coins ", s.money, " points ", s.points, " golden ", s.get("golden", "-"))
    # Odd and old saves never stop the game.
    for odd in [{}, {"version": 1}, {"res": "x", "grids": {"barn": [1, "a", null]}, "inventory": {"items": [null, 3]}},
            {"version": 1, "unlocks": {"hay": true}, "grids": {"barn": fill({"type": "shop", "level": 2, "drops": 3})}}]:
        var save = Legacy.new(db).convert(odd, {}, now, 120)
        check(Rules.new(false).valid_save(save), "odd save %s" % [odd])
    var v1 = Legacy.new(db).convert({"version": 1, "unlocks": {"hay": true}, "grids": {"barn": fill({"type": "shop", "level": 2, "drops": 3})}}, {}, now, 0)
    check(v1.grid.barn[0].level == 5 and v1.done.has("hay1") == (Legacy.new(db).first_job("hay") == "hay1"), "version 1 producers and land")
    print("Legacy carry-over ", "ok" if failures.is_empty() else "FAILED")
    for f in failures: print("  ", f)
    quit(0 if failures.is_empty() else 1)

func fill(x):
    var a = []
    for i in 48: a.append(x.duplicate())
    return a

func drawable(db, x, land) -> bool:
    if not x is Dictionary: return false
    match x.get("type", ""):
        "":
            var chain = x.get("chain", land)
            return db.names.has(chain) and int(x.tier) >= 0 and int(x.tier) < db.names[chain].size()
        "shop": return int(x.level) >= 1 and int(x.level) <= 8
        "tool": return db.tools.has(x.chain)
        "box": return drawable(db, x.hidden, land) if x.hidden.has("tier") else true
        "coin", "gem", "energy", "xp": return int(x.level) >= 1
        "fair": return true
    return false
