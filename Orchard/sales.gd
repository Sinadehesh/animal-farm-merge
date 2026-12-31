extends Node
## What the first Merge Keeper sold, and its rewarded videos, in this game: the same 15 Google
## Play products (gem packs, Special Offer, Daily Basket, Gem Jar, four timed offers, Golden Pass
## and Deluxe) and the same video spots. Google takes the payment; the reward is given once Google
## approves it, once per order (s.granted), and then the purchase is used up so it can be bought
## again. The phone side is native.gd.

const GEM_PACKS = [
	{"id": "gems_handful", "name": "Handful of Gems", "gems": 100, "usd": 2.49},
	{"id": "gems_pouch", "name": "Pouch of Gems", "gems": 260, "usd": 4.99},
	{"id": "gems_pile", "name": "Pile of Gems", "gems": 570, "usd": 11.99},
	{"id": "gems_cask", "name": "Cask of Gems", "gems": 1250, "usd": 23.99, "tag": "Popular"},
	{"id": "gems_barrel", "name": "Barrel of Gems", "gems": 3400, "usd": 59.99},
	{"id": "gems_vault", "name": "Vault of Gems", "gems": 7500, "usd": 119.99, "tag": "Best value"},
]
const SPECIAL = {"id": "special_offer", "name": "Special Offer", "usd": 3.49}
const BASKET = {"id": "daily_basket", "name": "30 Day Daily Basket", "usd": 1.99, "per_day": 10, "days": 30}
const JAR = {"id": "gem_jar", "name": "Gem Jar", "usd": 2.99, "min": 100}
const GOLDEN = {"id": "golden_pass", "name": "Golden Pass", "usd": 4.99}
const DELUXE = {"id": "golden_pass_deluxe", "name": "Golden Pass Deluxe", "usd": 9.99, "points": 300}
const GOLDEN_GEMS = 5
const GOLDEN_SLOTS = 5
## Timed offers: each opens when its moment comes and lasts `hours`. `again`: days before it can
## come back (once only without it).
const OFFERS = [
	{"id": "starter", "name": "Starter Pack", "usd": 2.99, "hours": 48,
		"note": "100 gems, 100 energy, a Blue Chest and a level 3 producer part."},
	{"id": "energy_bundle", "name": "Energy Bundle", "usd": 1.99, "hours": 24, "again": 7,
		"note": "400 energy and 10 minutes of free taps."},
	{"id": "fair_pack", "name": "Fair Pack", "usd": 3.99, "hours": 24, "again": 4,
		"note": "300 energy and an hour of double Fair points."},
	{"id": "builder", "name": "Builder Pack", "usd": 4.99, "hours": 24,
		"note": "200 gems, a working producer and a Time Charger."},
]
const AD_ENERGY = 20
const CHEST_ART = "assets/ui/gift.webp"

var main
var s: Dictionary:
	get: return main.s
var native
var ad_loaded := false
var privacy_options := false # Google's consent form says this player can change their ad choices
var short := 0 # gems missing at the last thing the player couldn't afford
var ad_waiting := {} # placement → what to do once the video was watched
## The last reward a video could double: {"place", "reward", "until"}.
var double_offer := {}

func _init(game, phone):
	main = game
	native = phone

func start():
	for key in ["granted", "offers"]:
		if not s.has(key): s[key] = [] if key == "granted" else {}
	native.purchased.connect(_purchased)
	native.purchase_failed.connect(_failed)
	native.purchase_pending.connect(func(_p): main.toast("Payment pending. Your reward comes once it goes through."))
	native.billing_ready.connect(func(_ok, _prices): main.draw_all())
	native.ad_ready.connect(func(loaded, code):
		ad_loaded = loaded
		if not loaded: main.track("ad_load_failed", {"code": code}))
	native.ad_start_failed.connect(func(step, why): main.track("ad_start_failed", {"step": step, "why": why.left(90)}))
	native.ads_consent.connect(func(_can, _status, options):
		privacy_options = options
		main.draw_all())
	native.ad_finished.connect(_ad_finished)
	native.ad_failed.connect(_ad_failed)
	native.store_start(products())
	tick()

func products() -> Array:
	var ids = []
	for p in GEM_PACKS: ids.append(p.id)
	ids.append_array([SPECIAL.id, BASKET.id, JAR.id])
	for o in OFFERS: ids.append(o.id)
	ids.append_array([GOLDEN.id, DELUXE.id])
	return ids

func usd(id: String) -> float:
	for list in [GEM_PACKS, OFFERS, [SPECIAL, BASKET, JAR, GOLDEN, DELUXE]]:
		for p in list:
			if p.id == id: return p.usd
	return 0.0

## Google's price in the player's money, or the US price until the store has answered.
func price(id: String) -> String:
	var p = native.prices.get(id)
	if p is Dictionary and p.get("price", "") != "": return p.price
	return "$%.2f" % usd(id)

func buy(id: String):
	if native.on_phone() and not native.store_ready:
		main.toast("The store isn't ready yet. Try again in a moment.")
		native.store_start(products())
		return
	main.track("shop_tap", {"product": id})
	native.buy(id)

func _failed(product: String, code: int, message: String):
	if code == 1: return # the player closed Google's payment sheet
	main.toast("The purchase didn't go through. " + (message if message else "Please try again."))
	main.track("buy_failed", {"product": product, "code": code})

func _purchased(product: String, token: String, order: String):
	var key = order if order else token
	if not key in s.granted:
		var words = grant(product)
		if words == "":
			# Not a product of this game: leave it unused so nothing is lost.
			return
		s.granted.append(key)
		if s.granted.size() > 200: s.granted = s.granted.slice(-200)
		var spent = float(s.get("spent", 0.0)) + usd(product)
		s.spent = spent
		main.track("buy_" + product, {"value": usd(product), "currency": "USD"})
		main.m.save()
		main.toast("Thank you!   " + words)
		main.sound("fanfare")
		main.draw_all()
	native.consume(token)

## What a product gives. Looked up by id, so a payment Google approves later still pays out.
func grant(id: String) -> String:
	for p in GEM_PACKS:
		if p.id == id:
			s.gems += p.gems
			return "+%d gems" % p.gems
	match id:
		"special_offer":
			s.offer_bought = true
			s.gems += 100
			s.money += 100
			s.energy += 100
			return "+100 gems  +100 coins  +100 energy"
		"daily_basket":
			s.basket = {"start": int(s.day), "claimed": -1}
			claim_basket()
			return BASKET.name + " started"
		"gem_jar":
			var gems = int(s.jar)
			s.gems += gems
			s.jar = 0
			return "+%d gems from the jar" % gems
		"golden_pass", "golden_pass_deluxe":
			s.golden = int(s.season)
			if id == DELUXE.id: s.points = int(s.points) + DELUXE.points
			claim_golden_gems()
			return (DELUXE.name if id == DELUXE.id else GOLDEN.name) + " for this season"
		"starter":
			offer_state(id).bought = true
			s.gems += 100
			s.energy += 100
			s.crates.append({"chest": "blue", "level": 1, "drops": 10, "land": board()})
			s.crates.append({"land": board(), "cell": {"type": "shop", "level": 3}})
			return "Starter Pack: see your Reward box"
		"energy_bundle":
			offer_state(id).bought = true
			s.energy += 400
			s.crates.append({"boost": "unlimited", "level": 2})
			return "+400 energy, free taps in your Reward box"
		"fair_pack":
			offer_state(id).bought = true
			s.energy += 300
			s.fair_boost = maxi(int(s.get("fair_boost", 0)), now()) + 3600
			return "+300 energy, double Fair points for an hour"
		"builder":
			offer_state(id).bought = true
			s.gems += 200
			s.crates.append({"land": board(), "cell": {"type": "shop", "level": 4}})
			s.crates.append({"boost": "charger", "level": 2})
			return "+200 gems, producer and charger in your Reward box"
	return ""

func now() -> int: return main.m.now()
func board() -> String: return s.land if s.land != "fair" else "barn"

# --- what runs every second: the basket, the Golden Pass gems, offers opening
func tick():
	claim_basket()
	claim_golden_gems()
	for o in OFFERS:
		var st = offer_state(o.id)
		if int(st.get("until", 0)) > now(): continue
		if st.get("bought", false) and not o.has("again"): continue
		if not o.has("again") and int(st.get("until", 0)) > 0: continue
		if o.has("again") and int(st.get("until", 0)) + o.again * 86400 > now(): continue
		if not offer_due(o.id, st): continue
		st.until = now() + o.hours * 3600
		st.bought = false
		st.base = int(s.stats.get("outOfEnergy", 0))
		main.toast("New offer: %s   (Market → Gems)" % o.name)
		main.track("offer_open", {"offer": o.id})

func offer_state(id: String) -> Dictionary:
	if not s.offers.has(id): s.offers[id] = {"until": 0, "bought": false, "base": int(s.stats.get("outOfEnergy", 0))}
	return s.offers[id]

func offer_due(id: String, st: Dictionary) -> bool:
	match id:
		"starter": return int(s.level) >= 3
		"energy_bundle": return int(s.stats.get("outOfEnergy", 0)) - int(st.get("base", 0)) >= 3
		"fair_pack": return int(s.level) >= 7
		"builder": return int(s.level) >= 5
	return false

func open_offers() -> Array:
	var list = []
	for o in OFFERS:
		var st = offer_state(o.id)
		if int(st.get("until", 0)) > now() and not st.get("bought", false): list.append(o)
	return list

func basket_days_left() -> int:
	var b = s.get("basket")
	if not b is Dictionary: return 0
	return maxi(0, BASKET.days - (int(s.day) - int(b.start)))

func claim_basket():
	if basket_days_left() <= 0 or int(s.basket.get("claimed", -1)) == int(s.day): return
	s.basket.claimed = int(s.day)
	s.gems += BASKET.per_day
	main.m.notices.append("Daily Basket: +%d gems   (%d more days)" % [BASKET.per_day, basket_days_left() - 1])

func golden() -> bool:
	return int(s.get("golden", -1)) == int(s.season)

func claim_golden_gems():
	if not golden() or int(s.get("golden_gems", -1)) == int(s.day): return
	s.golden_gems = int(s.day)
	s.gems += GOLDEN_GEMS
	main.m.notices.append("Golden Pass: +%d gems" % GOLDEN_GEMS)

func bag_slots() -> int:
	return mini(20, int(s.slots) + (GOLDEN_SLOTS if golden() else 0))

# --- rewarded videos, at the first game's spots: energy, recharge, gems, gift, level, job,
# well and bubble. (Its chest spot took time off an unlocking chest; chests here open at once.)
func ad_ready() -> bool:
	return native.ad_is_ready()

func watch(place: String, on_reward: Callable):
	if not native.ad_is_ready():
		main.toast("No video is ready yet. Try again in a minute!")
		main.track("ad_not_ready", {"place": place, "level": int(s.level)})
		return
	ad_waiting[place] = on_reward
	main.pause_music(true)
	native.show_ad(place)

func _ad_finished(place: String, rewarded: bool):
	main.pause_music(false)
	var fn: Callable = ad_waiting.get(place, Callable())
	ad_waiting.erase(place)
	if not rewarded or not fn.is_valid(): return
	main.track("ad_watched_" + place, {"level": int(s.level)})
	fn.call()
	main.change()

func _ad_failed(place: String, message: String):
	main.pause_music(false)
	ad_waiting.erase(place)
	main.toast("The video couldn't play. Try again in a minute!")
	main.track("ad_show_failed", {"place": place, "code": message.left(90)})

## After a job or a level: a video doubles what it paid, for a little while.
func offer_double(place: String, reward: Dictionary):
	if reward.is_empty(): return
	double_offer = {"place": place, "reward": reward, "until": now() + 20}

func double_ready() -> bool:
	return not double_offer.is_empty() and int(double_offer.until) > now() and native.ad_is_ready()

func take_double():
	var d = double_offer
	double_offer = {}
	watch(d.place, func():
		var r = d.reward.duplicate()
		var xp = int(r.get("xp", 0))
		r.erase("xp")
		main.m.reward(r)
		if xp: main.m.experience(xp)
		main.toast("Doubled!   " + main.reward_label(d.reward)))
