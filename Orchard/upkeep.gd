extends Node
## The first Merge Keeper's care for its players, on the phone: reminders (with their yes), Google
## Play's rating card after a happy moment, and required updates. The same rules and analytics
## event names as its game.js (Reminders, maybeAskRating, AppUpdates). The phone side is native.gd.

const KINDS = ["energy", "chest", "gift", "fair", "story", "miss"] # a reminder's number is its place + 1
const SOONEST := 15 * 60 # nothing sooner than this after the player leaves
const GAP := 3 * 3600 # never two within this long
const PER_DAY := 2 # or more than this many in a day
const HOURS = [9, 21] # only between these hours, by the phone's clock
const ASK_AFTER := 180 # play this long before the game asks at all
const ASK_ANYWAY := 480 # by now, a quiet moment on the map will do
const ASK_SETTLE := 60 # but not in the first minute after the game opens
const ASKS := 2 # asked this many times at most
const ASK_DAYS := 7 # this many days apart
const ASK_LINES = {
	"energy": "Out of energy? I can tell you when it is full again!",
	"map": "I can tell you when your energy is full, or when a gift is ready!",
}
const RATE_AFTER := 600 # play this long first
const RATE_EVERY := 60 * 86400 # then at most this often
const RATE_WITHIN := 600 # of the happy moment
const UPDATE_AGAIN := 60 # asks Google Play at most this often
const UPDATE_WAITING = [2, 3] # UpdateAvailability: UPDATE_AVAILABLE, DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS

var main
var native
var opened_at := 0
var away_at := 0
var ask_why := ""
var happy_at := 0
var update_asked := -1000
var update_wall: Control

func _init(game, phone):
	main = game
	native = phone

var s: Dictionary:
	get: return main.s

func now() -> int: return int(Time.get_unix_time_from_system())

func start():
	opened_at = now()
	native.notify_permission.connect(_permission)
	native.update_state.connect(_update_state)
	native.update_declined.connect(func(code):
		main.track("update_declined", {"code": code})
		show_wall())
	back()
	get_tree().create_timer(1.5).timeout.connect(check_update)

# --- reminders
## The phone's local clock: seconds into its day, and its day number.
func bias() -> int: return int(Time.get_time_zone_from_system().get("bias", 0)) * 60
func local_hour(at: int) -> int: return int(posmod(at + bias(), 86400) / 3600)

## A time moved out of the night: before 9:00 it waits for 9:00, from 21:00 for 9:00 the next day.
func by_day(at: int) -> int:
	var h := local_hour(at)
	if h >= HOURS[0] and h < HOURS[1]: return at
	var midnight := at - posmod(at + bias(), 86400)
	if h >= HOURS[1]: midnight += 86400
	return midnight + HOURS[0] * 3600

## About the same time of day, some days on, kept inside the day (9:00 to 20:00).
func days_on(at: int, days: int) -> int:
	var t := at + days * 86400
	var h := local_hour(t)
	var midnight := t - posmod(t + bias(), 86400)
	if h < HOURS[0]: return midnight + HOURS[0] * 3600
	if h >= HOURS[1] - 1: return midnight + (HOURS[1] - 1) * 3600
	return t

## What to remind about if the game closed now, soonest first: [{kind, at, title, body}].
func plan(n: int = now()) -> Array:
	var list := []
	var add = func(kind, at, title, body):
		if at - n >= SOONEST: list.append({"kind": kind, "at": by_day(at), "title": title, "body": body})
	var cap: int = main.Rules.CAP
	if int(s.energy) <= cap / 2:
		var full := (cap - int(s.energy)) * 120 - (n - int(s.clock))
		if full > 0: add.call("energy", n + full, "⚡ Your energy is full!", "The farm is ready. Come and merge!")
	add.call("gift", days_on(n, 1), "🎁 Your daily gift is here!", "Come and get it!")
	if int(s.level) >= 7:
		# A new Fair opens each Monday.
		var day := floori(n / 86400.0)
		var monday := day + posmod(4 - day, 7)
		if monday == day: monday += 7
		add.call("fair", monday * 86400 - bias() + 10 * 3600, "🎪 A new Fair has begun!", "Come and win prizes this week!")
	if not s.get("ended", false): add.call("story", days_on(n, 3), "📖 Back in Sunnyvale...", "The Lost Golden Bell is still out there. Come and find out more!")
	add.call("miss", days_on(n, 7), "🐔 The hens miss you!", "Your farm is waiting. Come back and merge!")
	list.sort_custom(func(a, b): return a.at < b.at)
	var kept := []
	var per_day := {}
	for r in list:
		var d := floori((r.at + bias()) / 86400.0)
		if kept.size() and r.at - kept[-1].at < GAP: continue
		if per_day.get(d, 0) >= PER_DAY: continue
		per_day[d] = per_day.get(d, 0) + 1
		kept.append(r)
	return kept

## The game goes to the background: this pause's reminders are set (with the player's yes and
## the phone's permission).
func away():
	if not native.on_phone() or now() - away_at < 2: return
	away_at = now()
	if s.get("reminders") != true or not tutorial_done() or not native.notify_allowed(): return
	for r in plan():
		native.notify_schedule(KINDS.find(r.kind) + 1, r.title, r.body, r.at - now())

## The game is back on screen: nothing left to remind about.
func back():
	if not native.on_phone(): return
	var id: int = native.reminder_opened()
	if id >= 1 and id <= KINDS.size(): main.track("reminder_open_" + KINDS[id - 1])
	if s.get("reminders") == true: native.notify_cancel_all()

func tutorial_done() -> bool: return s.done.size() >= 3

## The game's own question, at a moment a reminder would help. Twice at most, a week apart.
func offer(why: String) -> bool:
	if not native.on_phone() or s.get("reminders") != null or not tutorial_done(): return false
	if main.overlay != "" or not s.queue.is_empty() or int(s.get("played", 0)) < ASK_AFTER: return false
	var asked = s.get("remind_ask", [0, 0])
	if not asked is Array or asked.size() != 2: asked = [0, 0]
	if int(asked[0]) >= ASKS or (int(asked[0]) > 0 and int(s.day) - int(asked[1]) < ASK_DAYS): return false
	s.remind_ask = [int(asked[0]) + 1, int(s.day)]
	main.track("reminder_ask", {"why": why, "level": int(s.level)})
	ask_why = why
	main.open("remind")
	return true

func answer(yes: bool):
	main.track("reminder_yes" if yes else "reminder_no")
	main.open("")
	if yes: native.notify_ask()

func _permission(granted: bool):
	s.reminders = granted
	main.track("reminder_allowed" if granted else "reminder_denied")
	main.toast("Reminders are on!" if granted else "No reminders. You can allow them in your phone's settings.")
	main.change()

## Settings: on (the phone may ask) or off.
func toggle():
	if s.get("reminders") != true:
		native.notify_ask()
		return
	s.reminders = false
	main.track("reminder_off")
	native.notify_cancel_all()
	main.change()

# --- every second
func tick():
	if native.on_phone() and s.get("reminders") == null and int(s.get("played", 0)) >= ASK_ANYWAY \
			and now() - opened_at >= ASK_SETTLE and not main.split and main.overlay == "" and not main.garden.busy:
		offer("map")
	rate_tick()

# --- the rating card, after an area or a land is restored
func happy():
	happy_at = now()

func rate_tick():
	if not native.on_phone() or happy_at == 0: return
	if now() - happy_at > RATE_WITHIN:
		happy_at = 0
		return
	if now() - happy_at < 4 or main.overlay != "" or main.garden.busy or not s.queue.is_empty() or not main.m.notices.is_empty(): return
	happy_at = 0
	if int(s.get("played", 0)) < RATE_AFTER or now() - int(s.get("rated_at", 0)) < RATE_EVERY: return
	s.rated_at = now()
	main.track("rate_ask", {"jobs": s.done.size(), "level": int(s.level)})
	native.review()

# --- required updates: Google Play's update screen at the start and on coming back
func check_update():
	if not native.on_phone() or now() - update_asked < UPDATE_AGAIN: return
	update_asked = now()
	native.update_check()

func _update_state(availability: int, version_code: int, started: bool):
	if not availability in UPDATE_WAITING:
		if is_instance_valid(update_wall): update_wall.queue_free()
		return
	main.track("update_required", {"from": native.version_code(), "to": version_code})
	if started: return
	native.open_store()
	show_wall()

## Over everything, and nothing behind it can be tapped: only Update.
func show_wall():
	if is_instance_valid(update_wall): return
	update_wall = ColorRect.new()
	update_wall.color = Color("281c17e6")
	update_wall.size = Vector2(1280, 800)
	update_wall.mouse_filter = Control.MOUSE_FILTER_STOP
	main.top_layer.add_child(update_wall)
	var card = main.box(update_wall, 340, 200, 600, 400)
	main.text(card, "Time to update!", 30, 30, 540, 70, 36, main.INK, true, true)
	main.text(card, "A new version of the game is ready.\nUpdate to keep playing!", 40, 110, 520, 140, 24, main.HONEY, true, false, true)
	main.btn(card, "Update", 150, 280, 300, 80, func():
		update_asked = -1000
		check_update(), "green", 26)
