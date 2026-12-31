extends Node
## Google Analytics for Firebase, as the first Merge Keeper did it (Track in its game.js): the same
## event names, the same consent rules. Collection starts off (the manifest) and is turned on only
## once Google's consent step allows it: the last of the four consent digits is 1 (yes) or 3 (no
## need to ask), or nothing is set up and the player needn't be asked. Until the answer is in,
## events wait in a short queue. The answer is remembered in the save ("track") for the next start.
## Nothing is sent from a computer or from a build without the Firebase file.

const NOT_REQUIRED := 1 # Google's ConsentInformation.ConsentStatus

var main
var native
var on = null # null: not known yet (events wait), true: sending, false: not sending
var built := false
var waiting := []

func _init(game, phone):
	main = game
	native = phone

func start():
	var was = main.s.get("track", null)
	if not native.on_phone() or was == "0": on = false
	native.ads_consent.connect(func(_can, status, _options): consent(status))
	if not native.on_phone(): return
	built = native.analytics_built()
	var values: String = native.consent_values()
	var a := values.substr(3, 1)
	if not built: decide(false)
	elif was == "1" and on == null and a != "2" and a != "0": decide(true)

## Google's consent step is through.
func consent(status: int):
	if not native.on_phone(): return
	var a: String = str(native.consent_values()).substr(3, 1)
	decide(a == "1" or a == "3" or ((a == "" or a == "4") and status == NOT_REQUIRED))

func decide(yes: bool):
	on = yes and built
	if built:
		main.s.track = "1" if on else "0"
		native.analytics_enabled(on)
	var held = waiting
	waiting = []
	if on:
		for e in held: native.analytics_event(e[0], e[1])

func event(name: String, details := {}):
	if on == false: return
	var e = [tidy(name), clean(details)]
	if on: native.analytics_event(e[0], e[1])
	elif waiting.size() < 60: waiting.append(e)

## Google takes letters, digits and _ in names (40 at most), and text or numbers as details.
static func tidy(name) -> String:
	var out := ""
	for ch in str(name):
		out += ch if (ch >= "a" and ch <= "z") or (ch >= "A" and ch <= "Z") or (ch >= "0" and ch <= "9") or ch == "_" else "_"
	return out.left(40)

static func clean(details: Dictionary) -> Dictionary:
	var out := {}
	for key in details.keys().slice(0, 25):
		var v = details[key]
		if v is bool: out[tidy(key)] = 1 if v else 0
		elif v is int: out[tidy(key)] = v
		elif v is float and is_finite(v): out[tidy(key)] = round(v * 100) / 100.0
		elif v is String and v != "": out[tidy(key)] = v.left(100)
	return out
