extends Node2D
var wet := false
var drops: Array[Vector2] = []
func _ready() -> void:
    for i in 115:
        drops.append(Vector2(randf()*1280, randf()*800))
    set_process(false)

func rain(on: bool) -> void:
    wet = on
    set_process(wet)
    queue_redraw()

func _process(delta: float) -> void:
    for i in drops.size():
        var p := drops[i] + Vector2(-150, 770) * delta * (1.0 + .12*(i%3))
        drops[i] = Vector2(wrapf(p.x,0,1280),wrapf(p.y,0,800))
    queue_redraw()

func _draw() -> void:
    if wet:
        draw_rect(Rect2(0,0,1280,800),Color(.16,.27,.54,.15))
        for p in drops:
            draw_line(p,p+Vector2(-3,16),Color(.80,.94,1,.5),1.2,true)
