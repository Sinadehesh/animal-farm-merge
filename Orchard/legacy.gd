extends RefCounted
## Brings a farm over from the first Merge Keeper (the web game in the app's WebView).
## convert() is pure: it gets the old save, the old sales record, the time and the
## phone's time zone, and returns a save for campaign.gd. Nothing a player earned or
## paid for is dropped: what this game has no place for goes to the Reward box.

const SEASON_START_DAY = 20458 # 5 January 2026, where the old Season Pass calendar starts
const SKIP_HOURS = [1, 2, 4, 8]
const UNLIMITED_MINUTES = [5, 10, 20]
const CHARGER_SECONDS = 300 # what a Time Charger reward gives in this game, per level
const CURRENCY = {"coin": [1, 3, 8, 20, 50, 120], "gem": [1, 3, 8, 20], "energy": [2, 6, 16, 40, 100],
    "xp": [1, 3, 8, 20, 50], "season": [1, 3, 8, 20]}
const CHEST_DROPS = {"coin": [5, 9, 14], "energy": [5, 9, 14], "brown": [10, 22, 34, 48], "blue": [10, 22, 34, 48]}
const PIGGY_DROPS = [20, 33, 45, 70]
const MODES = [1, 2, 4] # Normal, Super, Hyper
## What the first game's chests and piggy banks hold: [what, level, weight], by level.
const CONTENTS = {
    "coin": [[["coin", 1, 40], ["coin", 2, 30], ["coin", 3, 20], ["coin", 4, 10]], [["coin", 2, 40], ["coin", 3, 30], ["coin", 4, 20], ["coin", 5, 10]],
        [["coin", 3, 40], ["coin", 4, 30], ["coin", 5, 20], ["coin", 6, 10]]],
    "energy": [[["energy", 1, 56], ["energy", 2, 31], ["energy", 3, 13]], [["energy", 2, 56], ["energy", 3, 31], ["energy", 4, 13]],
        [["energy", 2, 40], ["energy", 3, 40], ["energy", 4, 20]]],
    "brown": [[["part", 1, 57], ["coin", 1, 11], ["coin", 2, 7], ["coin", 3, 3], ["energy", 1, 11], ["energy", 2, 7], ["energy", 3, 3], ["tool", 1, 8]],
        [["part", 1, 26], ["part", 2, 15], ["coin", 1, 14], ["coin", 2, 8], ["coin", 3, 7], ["energy", 1, 14], ["energy", 2, 8], ["energy", 3, 7], ["tool", 1, 8], ["tool", 2, 5]],
        [["part", 1, 18], ["part", 2, 18], ["part", 3, 8], ["coin", 2, 12], ["coin", 3, 10], ["coin", 4, 6], ["energy", 2, 12], ["energy", 3, 10], ["energy", 4, 6], ["tool", 2, 8], ["tool", 3, 5]],
        [["part", 2, 22], ["part", 3, 12], ["part", 4, 4], ["coin", 3, 14], ["coin", 4, 10], ["coin", 5, 6], ["energy", 3, 14], ["energy", 4, 10], ["gem", 1, 8], ["tool", 3, 8], ["tool", 4, 5]]],
    "blue": [[["part", 1, 46], ["part", 2, 20], ["coin", 1, 9], ["coin", 2, 5], ["coin", 3, 3], ["energy", 1, 9], ["energy", 2, 5], ["energy", 3, 3], ["tool", 1, 8], ["tool", 2, 4]],
        [["part", 1, 23], ["part", 2, 19], ["part", 3, 7], ["coin", 1, 13], ["coin", 2, 9], ["coin", 3, 5], ["energy", 1, 13], ["energy", 2, 9], ["energy", 3, 5], ["tool", 2, 8], ["tool", 3, 4]],
        [["part", 2, 22], ["part", 3, 14], ["part", 4, 5], ["coin", 2, 12], ["coin", 3, 9], ["coin", 4, 6], ["energy", 2, 12], ["energy", 3, 9], ["energy", 4, 6], ["gem", 1, 5], ["tool", 3, 8], ["tool", 4, 4]],
        [["part", 3, 20], ["part", 4, 10], ["part", 5, 3], ["coin", 3, 13], ["coin", 4, 10], ["coin", 5, 7], ["energy", 3, 13], ["energy", 4, 10], ["gem", 1, 8], ["gem", 2, 6], ["tool", 4, 8], ["tool", 5, 5]]],
    "piggy": [[["coin", 2, 29], ["coin", 1, 26], ["coin", 3, 18], ["gem", 1, 15], ["coin", 4, 12]],
        [["coin", 2, 25], ["coin", 3, 25], ["gem", 1, 25], ["coin", 4, 18], ["coin", 5, 7]],
        [["gem", 1, 45], ["coin", 5, 20], ["coin", 3, 14], ["coin", 4, 14], ["coin", 6, 8]],
        [["gem", 1, 30], ["coin", 6, 24], ["coin", 5, 20], ["gem", 2, 20], ["coin", 4, 7]]],
}

## Opens a chest brought over from the first game, as that game would have: coins, energy and
## gems go to the purse; producer parts (merged as far as they would go) and tools come back as
## Reward box entries for the chest's board.
static func roll(tools: Dictionary, k: Dictionary) -> Dictionary:
    var table: Array = CONTENTS.get(k.get("chest", "brown"), CONTENTS.brown)
    var contents: Array = table[clampi(int(k.get("level", 1)), 1, table.size()) - 1]
    var land: String = k.get("land", "barn")
    var got = {"money": 0, "energy": 0, "gems": 0, "crates": []}
    var parts := 0
    var chains := []
    for key in tools:
        if tools[key].board == land: chains.append(key)
    var total := 0
    for c in contents: total += c[2]
    for i in int(k.get("drops", 5)):
        var r := randi() % total
        var pick = contents[0]
        for c in contents:
            r -= c[2]
            if r < 0:
                pick = c
                break
        var level: int = pick[1]
        match pick[0]:
            "coin": got.money += CURRENCY.coin[level - 1]
            "energy": got.energy += CURRENCY.energy[level - 1]
            "gem": got.gems += CURRENCY.gem[level - 1]
            "part": parts += 1 << (level - 1)
            "tool":
                if chains.is_empty(): got.money += CURRENCY.coin[level - 1]
                else: got.crates.append({"land": land, "cell": {"tier": level - 1, "chain": chains.pick_random()}})
    # Parts as the player would have merged them: two of a level make one of the next.
    for level in range(8, 0, -1):
        var size := 1 << (level - 1)
        while parts >= size and (level < 8 or parts >= size):
            got.crates.push_front({"land": land, "cell": {"type": "shop", "level": level}})
            parts -= size
    return got
const STATS = ["merges", "delivered", "sold", "upgrades", "gifts", "boxes", "webs", "outOfEnergy",
    "energySpent", "jobs", "chestDrops", "xpEarned", "collected"]

var db: Dictionary
var now := 0
var today := 0 # this game's day: UTC
var local_today := 0 # the old game's day: the phone's calendar
var out: Dictionary
var crates: Array
var moves: Array

func _init(campaign_db: Dictionary):
    db = campaign_db

## live: the parsed `merge-farmstead-save-v1`. sales: the parsed `merge-farmstead-sales-v1` (or {}).
## now_s: unix seconds. bias_min: minutes east of UTC on the phone.
func convert(live: Dictionary, sales: Dictionary, now_s: int, bias_min: int) -> Dictionary:
    now = now_s
    today = floori(now / 86400.0)
    local_today = floori((now + bias_min * 60) / 86400.0)
    crates = []
    moves = []
    var version := int(num(live.get("version"), 1))
    out = {"schema": 1, "land": "barn", "zone": "barnyard", "focus": "barn1", "grid": {}, "owned": {"barn": true},
        "done": {}, "stats": {}, "base": {}, "level": 1, "xp": 0, "energy": 100, "money": 100, "gems": 100, "clock": now,
        "bag": [], "slots": 7, "queue": [], "log": [], "guess": "", "chapter": 0, "met": false, "ended": false, "hints": [],
        "weather": 0, "light": 0, "mute": false, "calm": false, "guides": 3, "manual": 3,
        "day": today, "gift": -1, "streak": 0, "daystats": {}, "claims": 0, "season": season_of(today), "points": 0, "paid": 0,
        "orders": {}, "crates": [], "skip": 0, "unlimited": 0, "boost": 0, "well": -1, "fair": -1, "score": 0, "jar": 0,
        "mode": 1, "deals": []}
    var res: Dictionary = dict(live.get("res"))
    for key in ["money", "gems", "energy"]:
        var v = res.get(key)
        if v is float or v is int:
            if is_finite(float(v)) and v >= 0: out[key] = int(v)
    var energy_at = num(live.get("energyAt"), 0)
    out.clock = clampi(int(energy_at / 1000.0) - 120, 0, now) if energy_at > 0 else now
    var quests: Dictionary = dict(live.get("quests"))
    out.level = maxi(1, int(num(quests.get("level"), 1)))
    out.xp = maxi(0, int(num(quests.get("xp"), 0)))
    if out.level > db.levels.size(): out.xp = 0
    out.guides = clampi(int(num(live.get("maxTier"), 3)), 3, 11)
    out.manual = clampi(int(num(live.get("toolTier"), max_tool_tier(live))), 3, 7)
    for land in dict(live.get("unlocks")):
        if db.areas.has(land) and live.unlocks[land] == true: out.owned[land] = true
    var restoration: Dictionary = dict(live.get("restoration"))
    for id in list(restoration.get("done")):
        if id is String and db.jobs.has(id): out.done[id] = true
    if version < 4:
        for land in out.owned:
            var first = first_job(land)
            if first != "": out.done[first] = true
    var baselines: Dictionary = dict(restoration.get("baselines"))
    for id in baselines:
        if not db.jobs.has(id) or out.done.has(id): continue
        var need = db.jobs[id].needs[0]
        if need.has("stat") and baselines[id] is Dictionary and baselines[id].has(need.stat):
            out.base[id] = int(num(baselines[id][need.stat], 0))
    var stats: Dictionary = dict(live.get("stats"))
    for key in STATS:
        if stats.has(key): out.stats[key] = int(num(stats[key], 0))
    var taps := 0
    for board in dict(stats.get("spawned")): taps += int(num(stats.spawned[board], 0))
    out.stats.taps = taps
    story(dict(live.get("story")))
    settings(dict(live.get("settings")))
    shop(dict(live.get("shop")))
    pass_and_dailies(live)
    boards(live, version)
    extras(sales)
    out.zone = pick_zone(live.get("lastBoard", "barn"))
    out.legacy = {"from": "web", "version": version, "at": now, "jobs": out.done.size()}
    return out

# --- small helpers: an old save can hold anything, so every read checks its type
func num(v, fallback):
    if (v is float or v is int) and is_finite(float(v)): return v
    return fallback
func dict(v) -> Dictionary: return v if v is Dictionary else {}
func list(v) -> Array: return v if v is Array else []
func season_of(day: int) -> int: return floori((day - SEASON_START_DAY) / 28.0)
## An old calendar day (the phone's) as this game's day (UTC), for "today" and "yesterday".
func to_today(old_day) -> int:
    if not (old_day is float or old_day is int): return -1
    return today - (local_today - int(old_day))
func first_job(land) -> String:
    for id in db.jobs:
        var t = db.jobs[id]
        if t.land == land and t.needs[0].has("own"): return id
    return ""
func max_tool_tier(live) -> int:
    var best := 3
    for cell in all_cells(live):
        if cell is Dictionary and not cell.has("type") and db.tools.has(cell.get("chain", "")):
            best = maxi(best, int(num(cell.get("tier"), 0)))
    return mini(best, 7)
func all_cells(live) -> Array:
    var cells := []
    for board in dict(live.get("grids")).values(): cells.append_array(list(board))
    for board in dict(live.get("crates")).values(): cells.append_array(list(board))
    for e in list(dict(live.get("inventory")).get("items")): cells.append(dict(e).get("item"))
    return cells

func story(st: Dictionary):
    out.guess = st.get("guess", "") if st.get("guess") is String else ""
    out.met = st.get("met") == true or out.done.has("barn6")
    out.ended = st.get("ended") == true or out.done.size() == db.jobs.size()
    var chapter := 0
    while chapter < 4 and complete(db.chapters[chapter].jobs): chapter += 1
    out.chapter = chapter
    # Someone who never got past the opening keeps this game's opening.
    if out.done.is_empty() and st.get("intro") != true:
        for line in db.intro: out.queue.append(["narrator", line.text, "", null, line.mood])
        out.queue.append(["mayor", "Clara? Every key on this hook needs a family back. Will you help us find the bell?", "I’ll help.", null, "calm"])
func complete(ids) -> bool:
    for id in ids:
        if not out.done.has(id): return false
    return true

func settings(st: Dictionary):
    out.mode = MODES[clampi(int(num(st.get("charge"), 0)), 0, 2)]
    out.unlimited = maxi(0, int(num(st.get("unlimitedUntil"), 0) / 1000.0))
    out.mute = st.get("sound") == false and st.get("music") == false
    if st.get("reminders") is bool: out.reminders = st.reminders
    if st.get("remindAsk") is Array and st.remindAsk.size() == 2:
        out.remind_ask = [int(num(st.remindAsk[0], 0)), to_today(st.remindAsk[1])]
    if num(st.get("ratedAt"), 0) > 0: out.rated_at = int(st.ratedAt / 1000.0)
    if st.get("vibrate") == false: out.vibrate = false

func shop(sh: Dictionary):
    out.jar = clampi(int(num(sh.get("jar"), 0)), 0, 200)
    var granted := []
    for id in list(sh.get("granted")):
        if id is String: granted.append(id)
    out.granted = granted
    out.well_wishes = int(num(sh.get("wellWishes"), 0))
    out.offer_bought = sh.get("offerBought") == true
    out.offer_shown = sh.get("offerShown") == true
    var offers := {}
    for id in dict(sh.get("offers")):
        var o = dict(sh.offers[id])
        offers[id] = {"until": int(num(o.get("until"), 0) / 1000.0), "bought": o.get("bought") == true, "base": int(num(o.get("base"), 0))}
    out.offers = offers
    # The 30-day Daily Basket keeps running from the day it was bought.
    if num(sh.get("basketStart"), null) != null:
        var start := to_today(sh.basketStart)
        if today - start < 30:
            out.basket = {"start": start, "claimed": to_today(sh.get("basketClaimed"))}

func pass_and_dailies(live: Dictionary):
    var season_pass: Dictionary = dict(live.get("pass"))
    var season := season_of(today)
    if int(num(season_pass.get("season"), -999)) == season:
        out.points = maxi(0, int(num(season_pass.get("points"), 0)))
        var claimed: Dictionary = dict(season_pass.get("claimed"))
        var free := {}
        for n in list(claimed.get("free")): free[int(num(n, 0))] = true
        var paid := 0
        while paid < db["pass"].size() and free.has(paid + 1): paid += 1
        out.paid = paid
        if season_pass.get("golden") == true:
            out.golden = season
            var golden := []
            for n in list(claimed.get("golden")): golden.append(int(num(n, 0)))
            out.golden_claimed = golden
            out.golden_gems = to_today(season_pass.get("gemsDay"))
    var daily: Dictionary = dict(live.get("daily"))
    out.gift = to_today(daily.get("lastDay"))
    if out.gift < today - 1: out.gift = -1
    var streak := int(num(daily.get("streak"), 0))
    out.streak = (streak - 1) % 7 + 1 if streak > 0 else 0
    var goals: Dictionary = dict(live.get("dailyGoals"))
    if int(num(goals.get("day"), -1)) == local_today: out.claims = clampi(int(num(goals.get("claimed"), 0)), 0, 3)
    var fair: Dictionary = dict(live.get("fair"))
    var fair_day = num(fair.get("id"), null)
    if fair_day != null and floori((to_today(fair_day) + 3) / 7.0) == floori((today + 3) / 7.0):
        out.fair = floori((today + 3) / 7.0)
        out.score = maxi(0, int(num(fair.get("points"), 0)))
        out.fair_boost = int(num(fair.get("boostUntil"), 0) / 1000.0)

func extras(sales: Dictionary):
    out.played = int(num(sales.get("playedSec"), 0))
    out.spent = float(num(sales.get("spent"), 0))

# --- boards, bag and gift crates
func boards(live: Dictionary, version: int):
    var grids: Dictionary = dict(live.get("grids"))
    for land in db.boards:
        var cells = list(grids.get(land))
        var board := []
        board.resize(48)
        if cells.size() == 48:
            for i in 48:
                var c = cell(cells[i], land, version)
                if c != null: board[i] = c
        else:
            board = db.boards[land].duplicate(true)
        out.grid[land] = board
    if out.fair >= 0:
        var fair_board := []
        fair_board.resize(48)
        var old := list(grids.get("fair"))
        if old.size() == 48:
            for i in 48:
                var x = old[i]
                if x is Dictionary and not x.has("type") and x.has("tier"):
                    fair_board[i] = {"chain": "fair", "tier": clampi(int(num(x.tier, 0)), 0, 6)}
        var spot := 0 if fair_board[0] == null else fair_board.find(null)
        if spot >= 0: fair_board[spot] = {"type": "fair"}
        out.grid.fair = fair_board
    var inv: Dictionary = dict(live.get("inventory"))
    out.slots = clampi(int(num(inv.get("slots"), 7)), 7, 20)
    for e in list(inv.get("items")):
        var entry := dict(e)
        var land = entry.get("mode", "barn")
        if not db.boards.has(land): continue # Fair items were never stored
        var c = cell(entry.get("item"), land, version, true)
        if c != null: moves.append([home(c, land), c, "bag"])
    for land in dict(live.get("crates")):
        if not db.boards.has(land): continue
        for x in list(live.crates[land]):
            var c = cell(x, land, version)
            if c != null: crates.append({"land": home(c, land), "cell": c})
    for mv in moves:
        var where: String = mv[0]
        var c = mv[1]
        if mv.size() > 2 and out.bag.size() < out.slots: out.bag.append({"land": where, "x": c})
        elif not put(where, c): crates.append({"land": where, "cell": c})
    # Every board has its tool producers in this game, owned or not.
    for key in db.tools:
        var land = db.tools[key].board
        if has_tool(key): continue
        var c = {"type": "tool", "chain": key}
        if not put(land, c): crates.append({"land": land, "cell": c})
    out.crates = crates

## The board an item belongs on: tools and other chains go to their own board.
func home(c: Dictionary, land: String) -> String:
    var chain = c.get("chain", "")
    if chain is String and db.tools.has(chain): return db.tools[chain].board
    if chain is String and db.boards.has(chain): return chain
    return land
func put(land: String, c) -> bool:
    var i = out.grid[land].find(null)
    if i < 0: return false
    out.grid[land][i] = c
    return true
func has_tool(key) -> bool:
    for land in out.grid:
        for x in out.grid[land]:
            if x is Dictionary and x.get("type") == "tool" and x.get("chain") == key: return true
    for e in out.bag:
        if e.x.get("type") == "tool" and e.x.get("chain") == key: return true
    for e in crates:
        if e.has("cell") and e.cell.get("type") == "tool" and e.cell.get("chain") == key: return true
    return false

## One old cell in this game's shape. Things that have no cell here go to the Reward box or
## straight into the purse; tools on the wrong board are moved home afterwards.
func cell(x, land: String, version: int, stored := false):
    if not x is Dictionary: return null
    var kind = x.get("type", "")
    var web: bool = x.get("web") == true
    var c = null
    match kind:
        "":
            var chain = x.get("chain", land)
            if not (chain is String and db.names.has(chain)) or chain == "fair": return null
            c = {"tier": clampi(int(num(x.get("tier"), 0)), 0, db.names[chain].size() - 1)}
            if chain != land: c.chain = chain
            if home(c, land) != land and not stored:
                moves.append([home(c, land), c])
                return null
        "shop":
            var level := clampi(int(num(x.get("level"), 1)) + (3 if version < 2 else 0), 1, 8)
            c = {"type": "shop", "level": level}
            timers(c, x, level >= 4, stored)
        "toolbox":
            var chain = x.get("chain", "")
            if not db.tools.has(chain): return null
            c = {"type": "tool", "chain": chain}
            timers(c, x, true, stored)
            if db.tools[chain].board != land and not stored:
                if web: c.web = true
                moves.append([db.tools[chain].board, c])
                return null
        "box":
            var hidden = cell(x.get("hidden"), land, version)
            if hidden == null or hidden.has("bubble"): hidden = {"type": "coin", "level": 1}
            return {"type": "box", "hidden": hidden}
        "coin", "gem", "energy", "xp":
            c = {"type": kind, "level": clampi(int(num(x.get("level"), 1)), 1, CURRENCY[kind].size())}
        "season":
            out.points += CURRENCY.season[clampi(int(num(x.get("level"), 1)), 1, 4) - 1]
            return null
        "skip", "charger", "unlimited":
            var level := clampi(int(num(x.get("level"), 1)), 1, 4 if kind != "unlimited" else 3)
            var until := int(num(x.get("until"), 0) / 1000.0)
            if kind == "charger" and until > now: out.boost = maxi(int(out.boost), mini(until, now + CHARGER_SECONDS * level))
            elif kind == "unlimited" and until > now: out.unlimited = maxi(int(out.unlimited), until)
            else: crates.append({"boost": kind, "level": level})
            return null
        "chest":
            var chest = x.get("kind", "brown")
            if not CHEST_DROPS.has(chest): chest = "brown"
            var level := clampi(int(num(x.get("level"), 1)), 1, CHEST_DROPS[chest].size())
            var drops: int = int(num(x.get("drops"), CHEST_DROPS[chest][level - 1]))
            if drops > 0: crates.append({"chest": chest, "level": level, "drops": drops, "land": land})
            return null
        "piggy":
            var level := clampi(int(num(x.get("level"), 1)), 1, 4)
            var drops := int(num(x.get("drops"), PIGGY_DROPS[level - 1]))
            if drops > 0: crates.append({"chest": "piggy", "level": level, "drops": drops, "land": land})
            return null
        "bubble":
            var inner = cell(x.get("inner"), land, version)
            if inner == null or inner.has("type"): return {"type": "coin", "level": 1}
            var until := int(num(x.get("until"), 0) / 1000.0)
            if until <= now: return {"type": "coin", "level": 1}
            inner.bubble = until
            if x.get("ad") == true: inner.ad = true
            return inner
        _:
            return null
    if web and c != null: c.web = true
    return c

## Producer charges: the old taps left and recharge time, in this game's seconds.
func timers(c: Dictionary, x: Dictionary, works: bool, stored: bool):
    if not works: return
    var paused := int(num(x.get("pausedLeft"), 0) / 1000.0)
    var ready := int(num(x.get("readyAt"), 0) / 1000.0)
    var left := int(num(x.get("drops"), -1))
    if left > 0:
        c.left = left
    elif stored and paused > 0:
        c.left = 0
        c.until = now + paused
    elif left == 0 and ready > now:
        c.left = 0
        c.until = ready

# --- where the player is: the land they last used and its first unfinished area
func pick_zone(last_board) -> String:
    var land = last_board if last_board is String and db.boards.has(last_board) and out.owned.has(last_board) else "barn"
    out.land = land
    var prev := "barnyard"
    var before := ""
    for z in db.zones:
        if z.land != land: continue
        var open: bool = out.level >= z.level and (before == "" or zone_done(before))
        before = z.id
        if not open: break
        prev = z.id
        if not zone_done(z.id): return z.id
    return prev
func zone_done(z: String) -> bool:
    for id in db.jobs:
        if db.jobs[id].get("zone", "") == z and not out.done.has(id): return false
    return true
