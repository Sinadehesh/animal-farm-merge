extends Node2D
var wet := false
var dusk_level := 0.0
var drops: Array[Vector2] = []
var far_drops: Array[Vector2] = []
var splashes: Array = []

func _ready() -> void:
	for i in 105:
		drops.append(Vector2(randf()*1280., randf()*800.))
	for i in 55:
		far_drops.append(Vector2(randf()*1280., randf()*800.))
	for i in 16:
		splashes.append([Vector2(randf()*1280., 220.+randf()*540.), randf()])
	set_process(false)

func rain(on: bool) -> void:
	wet = on
	set_process(wet)
	queue_redraw()

func mood(dusk_val: float) -> void:
	if absf(dusk_level - dusk_val) > .01:
		dusk_level = dusk_val
		queue_redraw()

func _process(delta: float) -> void:
	for i in drops.size():
		var p := drops[i] + Vector2(-165., 820.) * delta * (1.0 + .14*(i%3))
		drops[i] = Vector2(wrapf(p.x,0.,1280.),wrapf(p.y,0.,800.))
	for i in far_drops.size():
		var p := far_drops[i] + Vector2(-95., 520.) * delta * (1.0 + .1*(i%3))
		far_drops[i] = Vector2(wrapf(p.x,0.,1280.),wrapf(p.y,0.,800.))
	for s in splashes:
		s[1] += delta * 2.1
		if s[1] >= 1.0:
			s[0] = Vector2(randf()*1280., 220.+randf()*540.)
			s[1] = 0.0
	queue_redraw()

func _draw() -> void:
	var warm = (1.0 - absf(dusk_level * 2.0 - 1.0)) * .08
	if warm > .005 and not wet:
		draw_rect(Rect2(0,0,1280,800), Color(1.0, .66, .34, warm))
	if wet:
		draw_rect(Rect2(0,0,1280,800), Color(.14, .24, .48, .16))
		for p in far_drops:
			draw_line(p, p + Vector2(-2., 10.), Color(.78, .92, 1., .26), 1.0, true)
		for p in drops:
			draw_line(p, p + Vector2(-3.5, 19.), Color(.84, .95, 1., .52), 1.35, true)
		for s in splashes:
			var t: float = s[1]
			var r := 3.0 + t * 14.0
			var col := Color(.86, .96, 1., (1.0 - t) * .42)
			draw_arc(s[0], r, 0., TAU, 12, col, 1.2, true)
