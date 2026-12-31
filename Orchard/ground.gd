extends AudioStreamPlayer
## Short generated contact sounds. A soft heel and a brighter toe follow the gait.
## The same small samples are reused on every trip.
var cache={}
var garden
var seed_stream=RandomNumberGenerator.new()
var silent=false
const RATE=22050

func setup(world):
    garden=world
    silent=DisplayServer.get_name()=="headless"
    if silent:return
    max_polyphony=2
    seed_stream.seed=730
    for surface in ["stone","soil","wood","wet"]:
        cache[surface]=make_step(surface)

func make_step(surface):
    var stream_data=AudioStreamWAV.new()
    stream_data.mix_rate=RATE
    stream_data.format=AudioStreamWAV.FORMAT_16_BITS
    var buffer=PackedByteArray()
    var count=int(.174*RATE)
    buffer.resize(count*2)
    var bass={"soil":93,"stone":135,"wood":178,"wet":102}[surface]
    var air={"soil":.19,"stone":.125,"wood":.105,"wet":.31}[surface]
    var voice=0.0
    var phase=0.0
    var damp=34 if surface=="wood" else 45
    for j in count:
        var t=j/float(RATE)
        phase+=TAU*bass*(1.0+.61*exp(-62*t))/RATE
        var grain=seed_stream.randf_range(-1,1)
        voice=lerpf(voice,grain,.23)
        var strike=(.38*sin(phase)+.36*voice)*exp(-t*damp)
        if surface=="wood":strike+=.16*sin(phase*2.7)*exp(-t*48)
        var toe=maxf(0,t-.039)
        if toe>0:strike+=air*(grain+voice)*minf(1,toe*260)*exp(-toe*34)
        var amp=clampf(strike*minf(1,t*490)*(1-t/.174),-1,1)
        buffer.encode_s16(j*2,roundi(amp*32000))
    stream_data.data=buffer
    return stream_data

func contact(left):
    if silent or garden.m.s.mute or garden.m.s.calm or garden.get_parent().overlay:return
    var p=garden.clara.position
    var wood=garden.scene_id in ["bigbarn","boatdock"] or (garden.scene_id=="barnyard" and p.x>875) or (garden.scene_id=="muddyshore" and p.y<400)
    var field=garden.scene_id in ["orchard","meadow","leafpiles","muddyshore","berryrows","mushrooms","stables"]
    var surface="wood" if wood else ("wet" if garden.rain else ("soil" if field else "stone"))
    if stream!=cache[surface]:stream=cache[surface]
    pitch_scale=(.98 if left else 1.05)+seed_stream.randf_range(-.035,.035)
    volume_db=-19.5 if left else -21.0
    play()
