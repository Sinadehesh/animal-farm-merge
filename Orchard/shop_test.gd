extends SceneTree
## The first Merge Keeper's purchases, videos, analytics, reminders and update wall, as this game
## does them (sales.gd, tracker.gd, upkeep.gd), on a computer (native.gd stands in for the phone):
## run with  godot --headless --script res://shop_test.gd
const Tracker = preload("res://tracker.gd")
var game
var s
var fails := []

class FakePhone extends RefCounted:
	var values := ""
	var sent := []
	var enabled = null
	signal ads_consent(can, status, options)
	func on_phone(): return true
	func analytics_built(): return true
	func consent_values(): return values
	func analytics_enabled(on): enabled = on
	func analytics_event(name, params): sent.append([name, params])

class FakeGame extends RefCounted:
	var s := {}

func check(ok, label):
	if not ok:
		fails.append(label)
		print("FAIL ", label)

func _initialize():
	run.call_deferred()

func frames(n := 3):
	for i in n: await process_frame

func run():
	game = load("res://main.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	current_scene = game
	await frames(5)
	s = game.s
	var sales = game.sales
	var m = game.m
	check(sales.products().size() == 15, "15 Play products")
	check(sales.products().has("golden_pass_deluxe") and sales.products().has("gems_vault"), "product ids")

	# A gem pack, through the stand-in store: paid once per order, then used up.
	var gems := int(s.gems)
	sales.buy("gems_pouch")
	await frames()
	check(int(s.gems) == gems + 260, "Pouch of Gems gives 260")
	gems = int(s.gems)
	sales._purchased("gems_pouch", "tok-a", "GPA.1")
	sales._purchased("gems_pouch", "tok-a", "GPA.1")
	check(int(s.gems) == gems + 260, "one order pays once")
	var granted: int = s.granted.size()
	sales._purchased("not_a_product", "tok-b", "GPA.2")
	check(s.granted.size() == granted, "an unknown product is left unused")
	check(float(s.spent) > 0, "money spent is counted")

	# Special Offer, once.
	gems = int(s.gems)
	var coins := int(s.money)
	sales._purchased("special_offer", "tok-c", "GPA.3")
	check(s.offer_bought == true and int(s.gems) == gems + 100 and int(s.money) == coins + 100, "Special Offer")

	# Daily Basket: 10 gems today, 10 the next day, none after 30 days.
	var today := int(s.day)
	s.erase("basket")
	gems = int(s.gems)
	sales._purchased("daily_basket", "tok-d", "GPA.4")
	check(int(s.gems) == gems + 10 and sales.basket_days_left() == 30, "basket starts with today's gems")
	sales.tick()
	check(int(s.gems) == gems + 10, "basket pays once a day")
	s.day = today + 1
	sales.tick()
	check(int(s.gems) == gems + 20, "basket pays the next day")
	s.day = today + 31
	sales.tick()
	check(int(s.gems) == gems + 20 and sales.basket_days_left() == 0, "basket ends after 30 days")
	s.day = today

	# Gem Jar: all its gems.
	s.jar = 150
	gems = int(s.gems)
	sales._purchased("gem_jar", "tok-e", "GPA.5")
	check(int(s.gems) == gems + 150 and int(s.jar) == 0, "Gem Jar")

	# Golden Pass: this season, 5 gems a day, 5 more bag spaces, its own track.
	s.golden_gems = -1
	gems = int(s.gems)
	sales._purchased("golden_pass", "tok-f", "GPA.6")
	check(sales.golden() and int(s.gems) == gems + 5, "Golden Pass with today's gems")
	check(sales.bag_slots() == mini(20, int(s.slots) + 5), "Golden Pass bag spaces")
	s.points = 25
	gems = int(s.gems)
	game.claim_golden(0)
	game.claim_golden(0)
	check(int(s.gems) == gems + int(m.db["pass"][0][1].get("gems", 0)), "golden stage 1 claimed once")
	var points := int(s.points)
	sales._purchased("golden_pass_deluxe", "tok-g", "GPA.7")
	check(int(s.points) == points + 300, "Deluxe adds 300 points")

	# Timed offers open at their moment and pay out through the Reward box.
	s.offers = {}
	s.level = 5
	sales.tick()
	var open = sales.open_offers().map(func(o): return o.id)
	check(open.has("starter") and open.has("builder"), "Starter and Builder open at level 5: %s" % [open])
	var crates: int = s.crates.size()
	sales._purchased("starter", "tok-h", "GPA.8")
	check(s.crates.size() == crates + 2 and not sales.open_offers().map(func(o): return o.id).has("starter"), "Starter Pack")
	s.stats.outOfEnergy = int(sales.offer_state("energy_bundle").base) + 3
	sales.tick()
	check(sales.open_offers().map(func(o): return o.id).has("energy_bundle"), "Energy Bundle after 3 times out of energy")
	for i in 12: m.chest()
	check(s.crates.size() <= 1, "offer crates open (left %d)" % s.crates.size())

	# Videos (the stand-in plays them at once).
	var energy := int(s.energy)
	game.watch_energy()
	await frames()
	check(int(s.energy) == energy + 20, "video: +20 energy")
	game.short_gems(int(s.gems) + 4)
	check(sales.short == 4 and game.overlay == "market" and game.page == 3, "short of gems opens the Gems tab")
	gems = int(s.gems)
	game.watch_gems()
	await frames()
	check(int(s.gems) == gems + 4, "video covers a small gem shortfall")
	sales.offer_double("job", {"money": 40, "xp": 3})
	check(sales.double_ready(), "Double it! offered")
	coins = int(s.money)
	game.take_double()
	await frames()
	check(int(s.money) == coins + 40 and not sales.double_ready(), "Double it! pays again once")
	s.well = s.day
	var wishes := int(s.stats.get("wishes", 0))
	game.watch_wish()
	await frames()
	check(int(s.stats.get("wishes", 0)) == wishes + 1, "video: another wish")

	# Every screen draws.
	for pg in 4: game.open("market", pg)
	for pg in 3: game.open("gifts", pg)
	for o in ["settings", "bag", "remind", ""]: game.open(o)
	await frames()

	# Analytics follow Google's consent digits, as the first app did.
	check(Tracker.tidy("buy_gems-pouch!") == "buy_gems_pouch_", "event names tidied")
	check(Tracker.clean({"a": true, "b": 1.239, "c": "", "d": "x"}) == {"a": 1, "b": 1.24, "d": "x"}, "details cleaned")
	for case in [["1111", 3, true], ["2222", 3, false], ["1113", 1, true], ["", 1, true], ["", 2, false], ["4444", 1, true], ["4444", 3, false]]:
		var phone = FakePhone.new()
		var host = FakeGame.new()
		var t = Tracker.new(host, phone)
		t.built = true
		phone.values = case[0]
		t.event("early", {})
		t.consent(case[1])
		check(t.on == case[2], "consent %s status %d" % [case[0], case[1]])
		check(phone.sent.size() == (1 if case[2] else 0), "waiting events sent only with consent (%s)" % case[0])
		check(host.s.track == ("1" if case[2] else "0"), "answer remembered (%s)" % case[0])
		t.free()

	# Reminders: soonest first, 3 hours apart, 9:00 to 21:00, two a day at most.
	var up = game.upkeep
	s.energy = 10
	s.clock = up.now()
	var plan: Array = up.plan(up.now())
	check(plan.size() >= 3, "reminders planned: %d" % plan.size())
	var per_day := {}
	for i in plan.size():
		var r = plan[i]
		var h: int = up.local_hour(r.at)
		check(h >= 9 and h < 21, "reminder %s inside the day (%d h)" % [r.kind, h])
		check(r.at - up.now() >= 15 * 60, "reminder %s not too soon" % r.kind)
		if i: check(r.at - plan[i - 1].at >= 3 * 3600, "reminders 3 hours apart")
		var d := floori((r.at + up.bias()) / 86400.0)
		per_day[d] = per_day.get(d, 0) + 1
	for d in per_day: check(per_day[d] <= 2, "two reminders a day at most")

	# The update wall comes up over everything, and goes once Google Play has nothing newer.
	up.show_wall()
	check(is_instance_valid(up.update_wall), "update wall shown")
	up._update_state(1, 0, false)
	await frames()
	check(not is_instance_valid(up.update_wall), "update wall gone when up to date")

	print("Shop, videos, analytics and reminders ", "ok" if fails.is_empty() else "FAILED: %s" % [fails])
	quit(1 if fails.size() else 0)
