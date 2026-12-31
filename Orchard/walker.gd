extends Node2D
## The path is planar. Height, joints and foot placement belong to the 3D rig.
signal reached
signal footfall(left:bool)
@export_range(30, 240) var walk_speed: float = 112.0
@export_range(55, 215) var height: float = 104.0
var path := Curve2D.new()
var duration := 0.0
var elapsed := 0.0
var walking := false
var direction := 1
var away := false
var hold := 0.0
var calm := false
var aside := Vector2.ZERO
var step_length := 50.4
var phase := 0.0
var clock := 0.0
var previous := 0.0
var dist := PackedFloat32Array()
var times := PackedFloat32Array()
var carry := 0.0
var heading=0.
var rig
var stance=""
var held_time=0.
func step_aside(wish:Vector2,dt:float):
    aside=aside.move_toward(wish,dt*132)
func face(other:Vector2):
    if absf(other.x-position.x)>4:direction=1 if other.x>position.x else -1
    var d=(other-position).normalized()
    heading=atan2(d.x,d.y*.72+.35)
func stop():
    walking=false
    hold=0.
    held_time=0.
    stance=""
func act(kind:String,seconds:float):
    stop()
    hold=seconds
    stance=kind
    if kind not in ['wave','cheer','jump']:heading=direction*.79

func greet(seconds: float) -> void:
    act("wave",seconds)

func follow(points: PackedVector2Array) -> void:
    if points.size()<2:return
    var continuing=walking
    var old_heading=Vector2.ZERO
    if walking:old_heading=(path.sample_baked(previous+9)-position).normalized()
    stop()
    path.clear_points()
    path.bake_interval=2.0
    for i in points.size():
        var tangent=Vector2.ZERO
        if i>0 and i+1<points.size():
            var a=points[i]-points[i-1]
            var b=points[i+1]-points[i]
            tangent=(a.normalized()+b.normalized()).normalized()*minf(21,minf(a.length(),b.length())*.38)
        path.add_point(points[i],-tangent,tangent)
    var length=path.get_baked_length()
    if length<.1:
        reached.emit()
        return
    # Build a time-to-distance table to ease through corners.
    dist=PackedFloat32Array([0])
    times=PackedFloat32Array([0])
    var start=(points[1]-points[0]).normalized()
    carry=.13 if continuing and start.dot(old_heading)>.45 else 0
    if carry==0:phase=0
    for j in range(1,ceili(length/9.0)+1):
        var d=minf(j*9,length)
        var pt=path.sample_baked(d)
        var before=(pt-path.sample_baked(maxf(d-32,0))).normalized()
        var after=(path.sample_baked(minf(d+32,length))-pt).normalized()
        var slope=1.0
        var bend=1.0-.28*clampf(1-before.dot(after),0,1)
        var depth=1.0
        times.append(times[-1]+(d-dist[-1])/(walk_speed*depth*bend*slope))
        dist.append(d)
    duration=times[-1]+.20-carry
    elapsed=0
    previous=0
    walking=true

func _process(delta:float):
    if calm:return
    if not walking:
        if hold>0:
            hold-=delta
            held_time+=delta
            if hold<=0:stop()
        return
    elapsed+=delta
    var t=clampf(elapsed/duration,0,1)
    var a=minf(.25,maxf(.0,.19-carry)/duration)
    var b=minf(.28,.21/duration)
    var u=t-a*.5
    if t<a:u=t*t/(2*a)
    elif t>1-b:u=1-.5*(a+b)-(1-t)*(1-t)/(2*b)
    var stamp=clampf(u/(1-.5*(a+b)),0,1)*times[-1]
    var j=clampi(times.bsearch(stamp),1,times.size()-1)
    var d=lerpf(dist[j-1],dist[j],inverse_lerp(times[j-1],times[j],stamp))
    position=path.sample_baked(d)
    var tangent=(path.sample_baked(d+13)-path.sample_baked(maxf(d-8,0))).normalized()
    heading=atan2(tangent.x,tangent.y)
    direction=1 if tangent.x>0 else -1
    var stride=step_length
    var old_step=floori(phase+.5)
    phase+=(d-previous)/stride
    if floori(phase+.5)!=old_step:footfall.emit(old_step%2==0)
    previous=d
    if t>=1:
        position=path.get_point_position(path.point_count-1)
        stop()
        heading=direction*.61
        reached.emit()
