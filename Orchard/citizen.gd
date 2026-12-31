extends Node3D
## A common set of pivots animates the nine independent Blender models.
const SIZE={"clara":1.01,"hattie":1.035,"ruby":.99,"finn":.96,"mayor":1.02,"poppy":.86,"shopkeeper":.95,"crane":1.04,"rook":.95}
const WIDTH={"clara":1.,"hattie":1.18,"ruby":1.06,"finn":.98,"mayor":1.16,"poppy":.98,"shopkeeper":1.01,"crane":1.048,"rook":.966}
const EMOTIONS=["calm","happy","think","surprised","angry","sad","shy","scared","sly"]
var k
var who
var actor
var trunk
var head
var pelvis
var arms=[]
var elbows=[]
var hands=[]
var palms=[]
var grip=[Vector2.ZERO,Vector2.ZERO]
var thighs=[]
var calves=[]
var boots=[]
var hair_tail
var gear={}
var last_tool=""
var lamp
var move_mix=0.0
var turn=0.0
var action=""
var t_offset=0.
var view_height=1.74
var eyes=[]
var irises=[]
var gaze=Vector2.ZERO
var speech_energy=.0
var listening=.0
var face_shapes=Vector3.ZERO
var eye_window=[Vector3.ZERO,Vector3.ZERO]
var eye_size=Vector2.ONE
var lashes=[]
var brows=[]
var lips
var keys={}
var complexion
var cue="mio afe mo ue a "
var beat="m"
var syllable_start=0.
var voicing=false
var last_stamp=-1.
var previous_face=Vector2(-1.,-1.)
var palette=[]
var parts={}
var in_studio=false
var painted_dusk=-1.
var painted_rain=false
var headunit=.222
var playing=""
var cloth=[]
var apron

func build(kit,agent):
    actor=agent
    dress(kit,str(agent.name))
    actor.step_length=step_span*scale.x*80.
    tools()
    k.shadow(self,.069,-.042,.564,.424,.014)
    k.shadow(self,0,.056,.396,.251,.012)

func dress(kit,id):
    k=kit
    who=id
    in_studio=not is_instance_valid(actor)
    name=who.capitalize()
    scale=Vector3.ONE*.844*SIZE[who]
    view_height=1.735*SIZE[who]
    var gait=CHARACTER_STEP[who]
    step_span=minf(gait[0]*1.153,39.6/(scale.x*80.))
    stride_height=gait[1]
    transfer=gait[2]
    tempo=gait[3]
    t_offset=(abs(hash(who))%659)*.012
    headunit=.211 if who in ["hattie","ruby","mayor","crane"] else (.234 if who=="poppy" else .222)
    for i in 4:
        var material=ShaderMaterial.new()
        material.shader=preload("res://couture.gdshader")
        material.set_shader_parameter("surface",i)
        palette.append(material)
    var source=load("res://cast/%s.glb"%who).instantiate()
    for part in source.find_children("*","MeshInstance3D",true,false):
        parts[String(part.name)]=part.mesh
    source.free()
    var width=WIDTH[who]
    pelvis=k.node(self,"Hips",Vector3(0,.812,0))
    trunk=k.node(pelvis,"Torso")
    var seat=palette[0].duplicate()
    seat.set_shader_parameter("seat",true)
    palette.append(seat)
    put(pelvis,"Breeches",palette.size()-1)
    if who in ["poppy","shopkeeper"]:
        apron=palette[0].duplicate()
        apron.set_shader_parameter("has_skirt",true)
        palette.append(apron)
        put(trunk,"Jacket",palette.size()-1).extra_cull_margin=.41
    else:put(trunk,"Jacket")
    head=k.node(trunk,"Head",Vector3(.0,.844,.017))
    head.scale.x=1.+(width-1.)*.39
    complexion=palette[1].duplicate()
    complexion.set_shader_parameter("face_scale",headunit)
    palette.append(complexion)
    put(head,"Visage",palette.size()-1)
    if parts.has("Beauty"):put(head,"Beauty",palette.size()-1)
    put(head,"Mane",3)
    if parts.has("Plait"):
        hair_tail=put(head,"Plait",3)
        hair_tail.position=(Vector3(.42,-.183,-.652) if id=="clara" else Vector3(0,.298,-.864))*headunit
    var velvet=palette[2].duplicate()
    velvet.set_shader_parameter("face_scale",headunit)
    palette.append(velvet)
    lips=put(head,"Smile",palette.size()-1)
    for label in ["Grin","Oh","Worry","Talk","Beam"]:
        keys[label]=lips.find_blend_shape_by_name(label)
    for side in [-1,1]:
        var suffix="L" if side<0 else "R"
        var eye=put(head,"Lid"+suffix,2)
        eye.position=Vector3(side*.365,.008,.824)*headunit
        eyes.append(eye)
        var lens=ShaderMaterial.new()
        lens.shader=preload("res://cornea.gdshader")
        palette.append(lens)
        var iris=put(head,"Iris"+suffix,palette.size()-1)
        # Width and height from the actual mesh exported by Atelier/tailor.py.
        eye_size=Vector2(iris.mesh.get_aabb().size.x,iris.mesh.get_aabb().size.y)/(1.724*headunit)
        eye_size.x=eye.mesh.get_aabb().size.x/(2.*headunit*(1. if who in ["crane","ruby","hattie","mayor"] else 1.126))
        iris.position=eye.position
        iris.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        irises.append(iris)
        var lash=put(head,"Shut"+suffix,2)
        lash.position=eye.position
        lash.visible=false
        lashes.append(lash)
        var brow=put(head,"Brow"+suffix,3)
        brow.position=Vector3(side*.38,.314,.763)*headunit
        brows.append(brow)
        var arm=k.node(trunk,"Shoulder"+suffix,Vector3(.191*side*width,.491,0))
        arms.append(arm)
        var sleeve=put(arm,"Sleeve"+suffix)
        if who in ["clara","crane","mayor","rook","finn"]:sew(sleeve,.275)
        var elbow=k.node(arm,"Elbow",Vector3(0,-.275,0))
        elbows.append(elbow)
        put(elbow,"Cuff"+suffix)
        var hand=k.node(elbow,"Hand",Vector3(0,-.294,0))
        hands.append(hand)
        var skin=palette[1].duplicate()
        palms.append(skin)
        palette.append(skin)
        put(hand,"Hand"+suffix,palette.size()-1)
        var hip=k.node(pelvis,"Thigh"+suffix,Vector3(.108*side*width,0,0))
        thighs.append(hip)
        sew(put(hip,"Leg"+suffix),.35)
        var knee=k.node(hip,"Knee",Vector3(0,-.35,0))
        calves.append(knee)
        put(knee,"Calf"+suffix)
        var boot=k.node(knee,"Boot",Vector3(0,-.34,0))
        boots.append(boot)
        put(boot,"Shoe"+suffix)
    parts.clear()

func sew(piece,offset):
    piece.material_override=palette[0].duplicate()
    piece.material_override.set_shader_parameter("seam",offset)
    palette.append(piece.material_override)
    piece.extra_cull_margin=.52
    cloth.append([piece.material_override,piece.get_parent(),"Elbow" if offset<.3 else "Knee"])

func bend():
    if apron:
        # Measure in the shirt's frame, so the hem also clears the legs
        # while gardening, leaning around a corner, or changing poses.
        var left=trunk.to_local(calves[0].global_position)
        var right=trunk.to_local(calves[1].global_position)
        apron.set_shader_parameter("knees",Vector4(left.z,right.z,left.x+.106,right.x-.106))
    for item in cloth:
        var q=item[1].get_node(item[2]).quaternion
        if q.w<0:q=-q
        item[0].set_shader_parameter("joint",Vector4(q.x,q.y,q.z,q.w))

func put(parent,key,material=0):
    var p=MeshInstance3D.new()
    p.name=key
    p.mesh=parts[key]
    p.material_override=palette[material]
    p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if in_studio or parent==head and key not in ["Visage","Mane","Plait"] else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
    parent.add_child(p)
    return p

func light(dusk,rain):
    if is_equal_approx(painted_dusk,dusk) and painted_rain==rain:return
    painted_dusk=dusk
    painted_rain=rain
    for material in palette:
        material.set_shader_parameter("dusk",dusk)
        material.set_shader_parameter("rain",1. if rain else 0.)

func expression(t,mood,speaking,still):
    if still:t=0.
    var blink=1. if still else .041+.959*smoothstep(.013,.109,absf(fposmod(t,4.173)-.539))
    var elapsed=clampf(t-last_stamp,.0,.137)
    var target="Rest"
    var raised=0.
    var angle=0.
    var squint=1.
    var offset=0.
    match mood:
        "happy":
            target="Grin"
            raised=.026
            squint=.918
        "think":
            raised=.03
            angle=-.213
            offset=.061
            squint=.918
        "surprised","scared":
            target="Oh"
            raised=.104
            angle=-.212 if mood=="scared" else -.047
            squint=1.091
        "angry":
            target="Worry"
            angle=.478
            raised=-.047
            squint=.729
        "sad","shy":
            target="Worry" if mood=="sad" else "Rest"
            angle=-.374
            raised=.015
            squint=.784
        "sly":
            raised=.037
            angle=.146
            squint=.816
            offset=.08
    var ease=1. if still or last_stamp<0. or t<=last_stamp else 1.-exp(-elapsed*18.)
    var lift=.0 if still else speech_energy*.041+listening*.021
    face_shapes=face_shapes.lerp(Vector3(raised+lift,angle,offset),ease)
    var attention=.0 if still else .036*tanh(8.*cos(t*1.541+t_offset))+.013*sin(t*.71)
    attention+=gaze.x
    var glance=gaze.y
    if mood=="think":attention-=.034;glance=.051
    if mood in ["sad","shy"]:glance=-.042
    if mood=="sly":attention+=.027
    for side in 2:
        var s=side*2-1
        var brow=brows[side]
        brow.position.y=(.314+face_shapes.x+s*face_shapes.z+.014*sin(3.43*t+s*.17)+s*lift*.469)*headunit
        brow.rotation.z=s*face_shapes.y
        var wink=1.
        if mood=="sly" and side==1:wink=.051+.949*smoothstep(.33,.56,fposmod(t,3.717))
        var aperture=maxf(.034,blink*squint*wink)
        eyes[side].scale.y=aperture
        eyes[side].position.y=(.008-.126*(1.-aperture)*eye_size.y)*headunit
        eyes[side].visible=aperture>.169
        lashes[side].visible=aperture<=.169
        var lens=irises[side]
        lens.visible=eyes[side].visible
        # Rotate on the sclera and move the aperture instead of pinching the pupil.
        var yaw=clampf(attention,-.187,.187)*.561
        var pitch=-clampf(glance,-.131,.131)*.696
        lens.rotation=Vector3(pitch,yaw,0)
        var shift=Vector2(.463*yaw,-.321*pitch)
        lens.position=(Vector3(.365*s,.008,.824)+Vector3(.34*yaw,-.219*pitch,-.116*s*yaw+.006))*headunit
        eye_window[side]=Vector3(s*shift.x/eye_size.x,shift.y/eye_size.y,aperture)
        lens.material_override.set_shader_parameter("opening",eye_window[side])
    # Animate one continuous surface. A smiling speaker can round the mouth
    # without a frame where lips or teeth abruptly vanish.
    var weights={"Grin":0.,"Oh":0.,"Worry":0.,"Talk":0.,"Beam":0.}
    var amount=1.
    if mood=="happy":amount=.864+.106*sin(t*3.1)
    if target!="Rest":weights[target]=amount
    if mood=="sly":weights.Beam=.653
    if mood=="shy":weights.Beam=.261
    var dt=clampf(t-last_stamp,0.,.143)
    if speaking and not still:
        if not voicing:
            syllable_start=t
        var age=t-syllable_start
        var i=clampi(floori(age*12.7),0,cue.length()-1)
        var mark=cue[i]
        if mark in ["a","e","i","o","u","m","f"," "]:
            beat=mark
        elif i%2==1:beat="a"
        if beat!=" ":
            for k1 in weights:weights[k1]*=.23
            if beat=="o" or beat=="u":weights.Oh+=.732
            elif beat=="i" or beat=="e":weights.Beam+=.648
            elif beat=="f":weights.Beam+=.357
            elif beat!="m":weights.Talk+=.766
        else:
            for k1 in weights:weights[k1]*=.294
    speech_energy=lerpf(speech_energy,clampf(weights.Oh+weights.Talk+weights.Beam*.49,0.,1.) if speaking and not still else .0,ease)
    voicing=speaking
    var blend=1. if still or last_stamp<0. or t<last_stamp else 1.-exp(-dt*(27. if speaking else 15.))
    playing=target
    last_stamp=t
    for label in weights:
        var channel=keys[label]
        var prior=lips.get_blend_shape_value(channel)
        var value=lerpf(prior,weights[label],blend)
        if absf(prior-value)>.0001:lips.set_blend_shape_value(channel,value)
    var grin=lips.get_blend_shape_value(keys.Grin)
    var shape=Vector2(grin+.56*lips.get_blend_shape_value(keys.Beam)-.45*lips.get_blend_shape_value(keys.Worry),grin+.5*lips.get_blend_shape_value(keys.Talk)+lips.get_blend_shape_value(keys.Oh))
    if shape.distance_squared_to(previous_face)>.00001:
        previous_face=shape
        complexion.set_shader_parameter("affect",shape)
        lips.material_override.set_shader_parameter("affect",shape)
        
func script_line(words):
    # Approximate letter groups, including closed pauses at punctuation.
    var text=words.to_lower()
    var sequence=""
    var last=""
    for ch in text:
        var value="a"
        if ch in ["a","e","i","o","u"]:value=ch
        elif ch in ["b","m","p"]:value="m"
        elif ch in ["f","v"]:value="f"
        elif ch in [".","!","?"]:value="    "
        elif ch in [",","…"]:value="  "
        elif ch==" ":value=" "
        elif last!="":continue
        if last!=value:sequence+=value
        last=value
    cue=sequence+"  " if not sequence.is_empty() else "am euf aie "
    voicing=false
    return clampf(cue.length()/12.7,1.02,6.8)

func fingers(i,curl,index=0.,speed=1.):
    var aim=Vector2(curl,index)
    var next=grip[i].lerp(aim,speed)
    if grip[i].is_equal_approx(next):return
    grip[i]=next
    palms[i].set_shader_parameter("grip",Vector3(i*2-1,next.x,next.y))

# Place a wrist relative to the chest. The elbow pole specifies which side
# of the shoulder-to-wrist line should carry the weight of the gesture.
func reach(i,wrist,pole,twist,extension):
    var start=arms[i].position
    var u=(wrist-start).normalized()
    var d=clampf(wrist.distance_to(start),.066,.564)
    var reach_length=(.275*.275-.294*.294+d*d)/(2.*d)
    var h=sqrt(maxf(0.,.275*.275-reach_length*reach_length))
    var elbow=u*reach_length+pole.slide(u).normalized()*h
    var forward=(d*u-elbow).normalized()
    var down=elbow.normalized()
    # Local -Y is the hanging arm axis. Local X is the elbow hinge.
    var x=forward.cross(down).normalized()
    var y=-down
    arms[i].basis=Basis(x,y,x.cross(y)).orthonormalized()
    elbows[i].rotation=Vector3(-acos(clampf(forward.dot(down),-1.,1.)),0.,0.)
    hands[i].rotation=Vector3(extension,twist,.038*(2*i-1))

# Poses for conversations and the inspection screen, with the same meshes,
# wrist pivots and face components that appear along the footpaths.
func pose(t,mood,speaking=false,still=false):
    if still:t=0.
    pelvis.position=Vector3(0.,.831,0.)
    var breathe=sin(2.42*t)
    var look=.052*sin(1.33*t)
    var tilt=.027*sin(2.12*t)
    var nod=.018*breathe
    var twist=.0
    var gesture=.075*sin(3.*t)
    var wrist=[0.,0.]
    var stance=0.
    var character=(int(t_offset*107.)%11-5)*.021
    look+=character
    twist-=character*.7
    tilt+=character*.42
    if speaking:
        nod+=.031*sin(8.47*t)*sin(2.1*t)+.063*speech_energy
        tilt+=.037*speech_energy*sin(t*2.568)
        twist+=.061*speech_energy
    if not still:
        stance+=.014*sin(t*1.4+t_offset)
        look+=.014*sin(t*2.1+t_offset)
    var a=[Vector3(.122,0,-.166),Vector3(-.006,0,.226)]
    var b=[Vector3(-.294,0,.041),Vector3(-.352,0,-.03)]
    match mood:
        "happy":
            tilt+=.126
            nod-=.104
            wrist[1]=1.462
            stance=.126
            twist+=.081
            a[1]=Vector3(-.52,0,1.149)
            b[1]=Vector3(-.241,0,1.539+gesture*2.7)
            a[0]=Vector3(.294,0,-.747)
            b[0]=Vector3(-.744,0,1.392)
        "think","sly":
            tilt-=.135
            nod+=.126
            look-=.194
            a[1]=Vector3(-1.133,0,.043)
            b[1]=Vector3(-1.817,-.609,-.348)
            a[0]=Vector3(-.265,.23,-.27)
            b[0]=Vector3(-.89,-.42,1.541)
            if mood=="sly":
                nod-=.13
                twist-=.267
                look+=.347
                a[0]=Vector3(.29,0,-.783)
                b[0]=Vector3(-.761,0,1.376)
                stance=.092
        "surprised","scared":
            for i in 2:
                var s=i*2-1
                a[i]=Vector3(-.838,0,.561*s)
                b[i]=Vector3(-1.71,-s*.309,.514*s+gesture)
                wrist[i]=s*1.355
            nod-=.071
            if mood=="scared":
                tilt+=.191
                twist=-.207
                a[0]=Vector3(-.653,0,-.244)
                b[0]=Vector3(-1.394,0,1.09)
                a[1]=Vector3(-.676,0,.261)
                b[1]=Vector3(-1.269,0,-.888)
        "angry":
            nod+=.12
            twist=.111
            for i in 2:
                var s=i*2-1
                a[i]=Vector3(.26,0,.745*s)
                b[i]=Vector3(-.641,0,-1.34*s)
        "sad","shy":
            tilt+=.114
            if mood=="shy":
                twist=.367
                look-=.542
                stance=-.028
            nod+=.18
            for i in 2:
                var s=i*2-1
                a[i]=Vector3(-.192,0,s*.164)
                b[i]=Vector3(-.33,.32*s,-.682*s)
    var formal=who in ["crane","mayor"]
    var spark=who in ["poppy","finn","rook"]
    var energy=1. if spark else (.36 if formal else .64)
    var accent=sin(t*3.13+t_offset)*energy if not still else .0
    var settle=sin(1.831*t+t_offset)*energy if not still else .0
    if mood=="surprised":
        # The arms lead the reaction at different heights.
        a[0].z+=.164+.167*energy
        a[1].x-=.116+.09*energy
        b[1].z-=.113+.104*energy
        tilt+=.079*energy
        twist-=.119
    if mood=="happy":
        stance+=.047*energy
        tilt+=.047*settle
        look+=.123*accent
        twist-=.219 if formal else .128*settle
    if mood in ["sad","angry"]:
        twist+=.176 if formal else -.121
        stance+=.052
    if mood=="calm":
        twist+=.089*settle
        nod+=.031*accent
    head.rotation=Vector3(nod,look,tilt)
    if hair_tail:hair_tail.rotation=Vector3(.039*sin(t*1.88),0.,.068*sin(t*2.39))
    trunk.rotation=Vector3(.008*breathe,twist+.013*breathe,-.036)
    trunk.position.y=.006*breathe
    for i in 2:
        arms[i].rotation=a[i]+Vector3(gesture*.341,0,0)
        elbows[i].rotation=b[i]
        hands[i].rotation=Vector3(-.063,wrist[i],.092*(i*2-1))
        thighs[i].rotation=Vector3(-.057 if i==0 else .058,(-1+2*i)*.16,(.045+stance*float(i))*(2*i-1))
        calves[i].rotation=Vector3.ZERO
        boots[i].rotation=Vector3.ZERO
        boots[i].rotation.x=-thighs[i].rotation.x
        boots[i].rotation.z=-thighs[i].rotation.z
    # Small, readable differences in how residents greet the player.
    var left=Vector3(-.84,-1.,-.1)
    var right=Vector3(.84,-1.,-.1)
    var open=.04 if mood in ["happy","surprised","scared"] else .203
    var ease=1. if still or last_stamp<0. or t<last_stamp else 1.-exp(-22.*clampf(t-last_stamp,.0,.195))
    var curls=[open,open]
    var pointing=.0
    if mood=="angry":curls=[.89,.89]
    if mood in ["think","sly"]:
        curls=[.39,.88]
        pointing=.98
        var chin=.51 if who in ["hattie","mayor"] else .556
        if mood=="sly":chin-=.057
        reach(1,Vector3(.087,chin+.008*settle,.251),right,.406,.153)
    if mood=="happy":
        match who:
            "hattie":
                # Bram nods with one hand over his braces.
                reach(1,Vector3(.138,.392+.019*accent,.217),right,-.176,-.084)
                curls=[.36,.33]
                head.rotation.x+=.107*accent
            "ruby":
                # Ellis raises a small fist.
                reach(1,Vector3(.386,.663+.055*accent,.163),right,.605,.006)
                curls=[.313,.972]
            "poppy":
                for i in 2:
                    var side=i*2-1
                    reach(i,Vector3(side*.336,.596+side*.046*accent,.24),left if i==0 else right,side*.88,-.02)
                curls=[.709,.76]
            "finn":
                reach(1,Vector3(.274,.691+.027*settle,.206),right,1.37,.063)
                curls=[.3,.07]
            "crane","mayor":
                if who=="crane":
                    reach(0,Vector3(-.197,.153,-.204),left,.04,-.04)
                    reach(1,Vector3(.38,.39+.033*accent,.351),right,-.321,-.191)
                    curls=[.42,.24]
                else:
                    reach(1,Vector3(.097,.36+.029*accent,.233),right,.318,.074)
                    reach(0,Vector3(-.321,.412+.028*settle,.321),left,-1.183,.111)
                    curls=[.18,.33]
            "rook":
                reach(1,Vector3(.338,.633+.02*accent,.181),right,.273,-.041)
                curls=[.279,.941]
                pointing=.955
            "shopkeeper":
                reach(1,Vector3(.037,.415+.016*accent,.203),right,.046,-.019)
                reach(0,Vector3(-.063,.284,.215),left,.2,.11)
                curls=[.309,.14]
            _:
                hands[1].rotation.z+=.193*sin(t*9.41)
                curls=[.36,.032+.024*accent]
    if mood=="calm" and formal:
        reach(0,Vector3(-.147,.092,-.198),left,.213,.043)
        curls[0]=.371
    if mood=="shy":
        reach(0,Vector3(-.048,.04,.198),left,-.317,.12)
        reach(1,Vector3(.02,.094,.239),right,.191,.12)
        curls=[.53,.39]
    for i in 2:fingers(i,curls[i],pointing if i==1 else 0.,ease)
    bend()
    expression(t,mood,speaking,still)

func tool(key):
    var n=k.node(hands[1],key.capitalize())
    gear[key]=n
    n.visible=false
    return n

func tools():
    var n=tool("lamp")
    k.ring(n,Vector3(0,-.085,.0),.108,"663322",Vector3(PI/2,0,0))
    k.cyl(n,Vector3(0,-.18,.0),.145,.096,"84452b",Vector3.ZERO,"pot")
    k.piece(n,"shine",Vector3(0,-.304,0),Vector3(.11,.132,.11),"ffed86")
    k.cyl(n,Vector3(0,-.43,0),.122,.053,"a75625")
    for x in [-.09,.09]:k.cyl(n,Vector3(x,-.3,0),.015,.227,"a55423")
    lamp=OmniLight3D.new()
    lamp.light_color=Color("ffad48")
    lamp.omni_range=2.35
    lamp.light_energy=2.05
    lamp.position=Vector3(0,-.26,.14)
    n.add_child(lamp)
    if who=="clara":
        n=tool("hammer")
        k.cyl(n,Vector3(0,.176,0),.044,.582,"a65c31")
        k.box(n,Vector3(0,.45,0),Vector3(.116,.127,.314),"435064")
        k.cyl(n,Vector3(0,.45,.166),.082,.071,"abbbca",Vector3(PI/2,0,0))
        n=tool("sweep")
        k.cyl(n,Vector3(0,-.173,0),.033,1.66,"ac6127")
        k.cyl(n,Vector3(0,-1.043,0),.172,.34,"e3a331",Vector3.ZERO,"pot")
        k.cyl(n,Vector3(0,-.93,0),.137,.052,"c3442b")
    if who in ["clara","poppy"]:
        n=tool("plant")
        k.cyl(n,Vector3(0,-.06,.08),.177,.235,"d5653f",Vector3(PI,0,0),"pot")
        k.cyl(n,Vector3(0,.038,.08),.19,.065,"fc9960")
        k.cyl(n,Vector3(0,.077,.08),.16,.024,"593d24")
        for i in 6:
            k.ball(n,Vector3(.08*cos(i),.18,.08+.08*sin(i)),Vector3(.073,.157,.057),"7da42b" if i%2 else "b6c82d",Vector3(0,-i,-.79))
        n=tool("water")
        k.ring(n,Vector3(0,-.095,0),.164,"198986",Vector3(PI/2,0,0))
        k.cyl(n,Vector3(0,-.264,0),.191,.298,"33bcb9")
        k.cyl(n,Vector3(0,-.13,0),.198,.04,"18766e")
        k.bar(n,Vector3(0,-.318,0),Vector3(0,-.14,.453),.049,"0e8e87")
        k.ball(n,Vector3(0,-.14,.46),.08,"ffbb4a")
    if who=="clara":return
    n=tool("task")
    match who:
        "ruby":
            k.box(n,Vector3(0,.03,.046),Vector3(.162,.684,.081),"e99348",Vector3(0,0,.33))
            for i in 2:k.box(n,Vector3(0,.034,.086),Vector3(.083,.012,.007),"894720")
        "hattie","shopkeeper":
            k.ring(n,Vector3(0,-.12,0),.142,"a45821",Vector3(0,0,PI/2))
            k.ball(n,Vector3(0,-.21,0),Vector3(.231,.11,.26),"b65a2a")
            for i in 4:
                k.ball(n,Vector3(.094*cos(i*1.6),-.137,.14*sin(i*1.6)),Vector3(.075,.106,.074),"ffebbb" if who=="hattie" else "ef9932")
        "finn":
            for j in 4:k.ring(n,Vector3(0,-.16,.025*j),.18,"f4c679",Vector3(PI/2,0,0))
        _:
            k.box(n,Vector3(0,.047,.067),Vector3(.34,.45,.033),"ab5828")
            k.box(n,Vector3(0,.047,.045),Vector3(.29,.384,.02),"fff5c3")
    if who=="finn":
        n=tool("detail")
        k.ball(n,Vector3(0,-.243,0),Vector3(.106,.212,.09),"65baba")
        k.cyl(n,Vector3(0,-.08,0),.09,.15,"267683",Vector3.ZERO,"pot")
        k.ball(n,Vector3(.092,-.302,0),.027,"213449")

# Each step is measured along the path. Stance targets stay at the same
# distance on the curve as the origin advances, even through corners.
const CHARACTER_STEP={
    "clara":[.477,.121,.043,2.52],"hattie":[.458,.098,.067,2.16],
    "ruby":[.511,.148,.037,2.79],"poppy":[.438,.133,.042,2.57],
    "finn":[.503,.139,.034,2.71],"mayor":[.414,.082,.056,1.98],
    "crane":[.532,.107,.035,2.19],"shopkeeper":[.425,.109,.049,2.31],
    "rook":[.507,.141,.029,2.86]}
var step_span=.45
var stride_height=.11
var transfer=.043
var tempo=2.5
var planted=[false,false]
var contact=[Vector3.ZERO,Vector3.ZERO]
var heel_world=[Vector3.ZERO,Vector3.ZERO]
var curl_velocity=Vector3.ZERO
var last_heading=.0
var lean_amount=.0
var heading_lead=.0
var head_target=Vector2.ZERO
var notice=.0
var looking_at=""
var anchors=[null,null]
var foot_heading=[.0,.0]
var corrections=[.0,.0]

func look_ahead(dt,t):
    # Paths are in the same 80 unit grid as the ground. Look through
    # bends, then shift the eyes to an approaching neighbour before turning.
    var a=actor
    var people=k.g.neighborhood
    var yaw=.0
    var elevation=.0
    var focus=null
    if a.walking and not a.calm:
        var s=minf(a.previous+42.,a.path.get_baked_length())
        var future=a.path.sample_baked(s)-a.position
        if future.length_squared()>4.:
            yaw=clampf(angle_difference(turn,atan2(future.x,future.y)),-.556,.556)
        elevation=.082
    heading_lead=lerpf(heading_lead,yaw,1.-exp(-dt*11.)) if not a.calm else .0
    if people and people.pair.size()==2 and a in people.pair and not a.walking:
        focus=people.pair[1-people.pair.find(a)]
    elif people and not a.calm and a.stance in ["","walk"]:
        var best=212.
        for other in people.actors:
            if other==a:continue
            if not (a.walking or other.walking):continue
            var delta=other.position+other.aside-a.position-a.aside
            var gap=delta.length()
            if gap<best and absf(angle_difference(turn,atan2(delta.x,delta.y)))<1.949:
                best=gap
                focus=other
    if focus:
        var gap=focus.position+focus.aside-a.position-a.aside
        yaw=clampf(angle_difference(turn,atan2(gap.x,gap.y)),-.784,.784)
        var rise=focus.rig.view_height-view_height
        elevation=clampf(.189-atan2(rise,maxf(gap.length()*.0125,1.)),-.079,.417)
    if a.stance in ["plant","sweep","water","hammer"]:
        elevation=.419
        yaw=.162
    looking_at=str(focus.name) if focus else ""
    var desire=Vector2(yaw,elevation)
    var scale_head=1.-exp(-dt*7.4)
    if a.calm:
        gaze=Vector2.ZERO
        head_target=Vector2.ZERO
        notice=.0
    else:
        notice=lerpf(notice,1. if focus else .0,scale_head)
        gaze=gaze.lerp(Vector2(clampf(yaw*.24,-.151,.151),-elevation*.36),1.-exp(-dt*19.))
        head_target=head_target.lerp(desire,scale_head)


func footpoint(i,advance):
    var dx=thighs[i].position.x
    if in_studio or not actor.walking:return Vector3(dx,0.,advance)
    var s=clampf(actor.previous+advance*scale.x*80.,0.,actor.path.get_baked_length())
    var target=actor.path.sample_baked(s)
    var ahead=(actor.path.sample_baked(s+4.)-actor.path.sample_baked(maxf(s-4.,0.))).normalized()
    target+=Vector2(ahead.y,-ahead.x)*dx*scale.x*80.+actor.aside
    var wp=k.g.floor_point(target)
    wp.y=position.y
    return to_local(wp)

func floor_delta(goal):
    if in_studio:return 0.
    var ground=k.g.deck(to_global(goal))+.038
    return clampf((ground-position.y)/scale.y,-.116,.132)

func step_cycle(p,amount,low,jump):
    var hipshift=-transfer*amount*sin(p*PI-.103)
    var hip=.821-(.033+.009*cos(p*TAU-.69))*amount-low
    var targets=[Vector3.ZERO,Vector3.ZERO]
    var tilts=[0.,0.]
    for i in 2:
        var side=i*2-1
        var f=fposmod((p+i)*.5,1.0)
        var v=clampf((f-.53)/.47,0,1)
        var stride=step_span
        var start=(.53-2.*f)*stride
        var a=footpoint(i,start)
        var target=a
        if v>0.:
            var finish=footpoint(i,start+2.*stride)
            target=a.lerp(finish,smoothstep(.0,1.,v))
            target.x+=side*.036*sin(PI*v)
        var base=Vector3(thighs[i].position.x,0.,low*.063)
        target=base.lerp(target,amount)
        target.x=clampf(target.x,base.x-.122,base.x+.122)
        target.z=clampf(target.z,-.339,.339)
        # Keep the supporting foot fixed through small evasive movements.
        # Release the anchor progressively at toe-off or on a large re-route.
        corrections[i]=.0
        if not in_studio and amount>.97 and f<.525:
            if anchors[i]==null:
                anchors[i]=to_global(target)
                foot_heading[i]=rotation.y
            var fixed=to_local(anchors[i])
            fixed.y=target.y
            var far=target.distance_to(fixed)
            var influence=(1.-smoothstep(.392,.522,f))*(1.-smoothstep(.064,.209,far))
            target=target.lerp(fixed,influence)
            corrections[i]=clampf(angle_difference(rotation.y,foot_heading[i]),-.25,.25)*influence
        else:anchors[i]=null
        # Toe comes up at heel strike, rolls through push-off, and settles
        # on the inclined boards instead of intersecting the bridge.
        var slope=atan2(floor_delta(target+Vector3.BACK*.093)-floor_delta(target+Vector3.FORWARD*.093),.186)
        var lift=sin(PI*v)
        var roll=.221*smoothstep(.375,.536,f)*(1.-smoothstep(.0,.44,v))-.127*(1.-smoothstep(.0,.104,f))-.127*smoothstep(.789,1.,v)
        roll+=.289*lift*sin((v+.11)*TAU)
        var pitch=-slope+roll*amount
        var height=.141+maxf(.0,roll*.141)*amount+stride_height*lift*(1.12-.31*v)*amount+.048*jump
        target.y=height+floor_delta(target)
        # The knee is allowed to yield on landings. Never stretch a leg.
        var reach=Vector2(target.x-base.x-hipshift,target.z).length_squared()
        hip=minf(hip,target.y+sqrt(maxf(.02,.687*.687-reach)))
        targets[i]=target
        tilts[i]=pitch
        planted[i]=amount>.97 and f>.074 and f<.394
    pelvis.position=Vector3(hipshift,hip+jump,0.)
    for i in 2:
        var target=targets[i]
        var delta=target-pelvis.position-thighs[i].position+Vector3.UP*jump
        var drop=Vector2(delta.x,delta.y).length()
        var d=clampf(delta.length(),.119,.6897)
        var flex=acos(clampf((d*d-.35*.35-.34*.34)/(.7*.34),-1,1))
        var upper=-atan2(delta.z,drop)-atan2(.34*sin(flex),.35+.34*cos(flex))
        thighs[i].basis=Basis(Vector3.BACK,atan2(delta.x,-delta.y))*Basis(Vector3.RIGHT,upper)
        calves[i].rotation=Vector3(flex,0.,0.)
        var shoe=Basis(Vector3.UP,.086*(2*i-1)+corrections[i])*Basis(Vector3.RIGHT,tilts[i])
        boots[i].basis=(thighs[i].basis*calves[i].basis).inverse()*shoe
        contact[i]=to_global(target)
        heel_world[i]=boots[i].global_position

func try_stride(t,mood,quiet):
    var p=t*tempo if not quiet else .315
    var seconds=t if not quiet else 0.
    step_cycle(p,1.,0.,0.)
    var swing=cos(PI*(p-.033))
    var sway=sin(PI*p)
    trunk.position.y=0.
    trunk.rotation=Vector3(.046,.158*swing,.032*sway)
    head.rotation=Vector3(-.052+.022*sin(TAU*p),-.101*swing+.129*sin(seconds*1.55),-.024*sway)
    for i in 2:
        var side=i*2-1
        arms[i].rotation=Vector3(.113-.44*side*swing,0.,side*(.167+.022*cos(p*TAU)))
        elbows[i].rotation=Vector3(-.349-.172*side*swing,0.,-.057*side)
        hands[i].rotation=Vector3(.077*side*sin(p*PI),.226*side,.052*side)
        fingers(i,.281+.065*side*swing)
    if hair_tail:hair_tail.rotation=Vector3(.073+.121*(1.-cos(TAU*p-.775)),.0,.186*sin(PI*p-.329))
    expression(seconds,mood,false,quiet)
    bend()

func trail_hair(dt,target):
    if not hair_tail:return
    var step=minf(dt,.089)
    while step>.00001:
        var h=minf(.012,step)
        curl_velocity+=((target-hair_tail.rotation)*196.-curl_velocity*17.)*h
        hair_tail.rotation+=curl_velocity*h
        step-=h

func update(dt,point,seconds,talking):
    position=point
    var t=seconds+t_offset
    var a=actor
    var active=a.stance
    var angle=a.heading
    if a.calm:turn=angle
    else:turn=lerp_angle(turn,angle,1.0-exp(-dt*12.5))
    rotation.y=turn
    move_mix=move_toward(move_mix,1.0 if a.walking else 0.,dt*8) if not a.calm else 0.
    var p=a.phase
    var sway=sin(p*PI)
    var pulse=cos(p*TAU)
    var b=move_mix
    var seq=clampf(a.held_time/maxf(.001,a.held_time+a.hold),0,1)
    var wave=sin(seq*PI)
    var low=wave*(.31 if active=="plant" else (.17 if active=="hammer" else 0.))
    var jump=.42*wave if active=="jump" else 0.
    step_cycle(p,b,low,jump)
    look_ahead(dt,t)
    var speed=angle_difference(last_heading,turn)/maxf(.008,dt)
    last_heading=turn
    lean_amount=lerpf(lean_amount,clampf(speed*.034,-.131,.131)*b,1.-exp(-dt*7.9)) if not a.calm else .0
    var bend=.105*b+low+.155*wave*int(active in ["water","sweep"])
    trunk.rotation=Vector3(bend-.009*cos(t*3),.15*b*cos(p*PI),.032*b*sway+.013*sin(2*t)-lean_amount)
    head.rotation=Vector3(-.22+.029*sin(t*2.35)+(.044*sin(t*13) if talking else 0.),-.106*b*cos(p*PI)+.084*sin(t*1.37)+1.2*lean_amount,.026*sin(1.7*t)-.024*sway*b)
    var ease_off=1.-b
    var rock=sin(t*1.352+.37)*ease_off*(1.-wave)
    head.rotation.y+=head_target.x*.719
    head.rotation.x+=head_target.y+notice*.046*sin(t*4.167)
    head.rotation.z+=.038*notice*cos(2.849*t)+.019*rock
    trunk.rotation.y+=.136*head_target.x+.018*rock
    trunk.rotation.z+=.022*rock
    if a.calm:
        if hair_tail:hair_tail.rotation=Vector3.ZERO
        curl_velocity=Vector3.ZERO
    else:trail_hair(dt,Vector3(.048+.183*b*(.79-pulse)+low*.63,.0,.237*sway*b+lean_amount*1.87))
    var feeling="calm"
    if notice>.63 and b>.44:feeling="happy"
    if active in ["jump","cheer","wave"]:feeling="happy"
    if active in ["plant","hammer","sweep","water"]:feeling="think"
    if talking and not voicing and is_instance_valid(k.g.neighborhood.speech):script_line(k.g.neighborhood.speech.text)
    expression(t,feeling,talking,a.calm)
    light(k.dusk,k.g.rain)
    trunk.position.y=0. if a.calm else .009*(sin(t*2.7)+.33*sin(t*4.3))*(1.-b)
    var tool_key=active
    if active=="task" and who=="poppy":tool_key="plant"
    if active=="detail" and who=="poppy":tool_key="water"
    if active=="detail" and not gear.has("detail") and who!="poppy":tool_key="task"
    if not gear.has(tool_key):tool_key=""
    if last_tool!=tool_key:
        if last_tool:gear[last_tool].visible=false
        if tool_key:gear[tool_key].visible=true
        last_tool=tool_key
    var hand_angle=0.
    for i in 2:
        var side=i*2-1
        var swing=-side*.458*b*cos(PI*(p-.048))
        var upper=.115+swing+.037*side*rock
        var outward=side*(.205+.025*cos(t*2.0))
        var elbow=-.318-.114*b+.242*swing
        if active in ["jump","cheer"]:
            upper=-.39
            outward=side*(1.85+.61*wave)
            elbow=-.25
        elif i==1:
            match tool_key:
                "hammer":
                    var strike=(1.-cos(a.held_time*TAU*3.25))*.5
                    upper=-.85+.83*strike
                    elbow=-1.05+.77*strike
                    hand_angle=-.28+2.72*strike
                "sweep":
                    var stroke=sin(a.held_time*TAU*1.7)
                    upper=-.28-.28*stroke
                    elbow=-.73
                    hand_angle=-.38-.122*stroke
                "plant":
                    upper=-.32+.25*wave
                    elbow=-1.01+.64*wave
                "water":
                    upper=-.50
                    elbow=-.79
                    hand_angle=wave*.80
                "lamp":
                    upper=-.32
                    elbow=-.55
                    outward=.62
                    hand_angle=.053*sin(t*3.3)
                "task","detail":
                    upper=-.25
                    elbow=-1.07-.14*sin(t*3.)
                    hand_angle=-.2
                _:
                    if active=="wave":
                        outward=1.81+.30*sin(16*a.held_time)
                        elbow=-.47
                        upper=-.53
        var rate=1. if a.calm else 1.-exp(-dt*18.)
        arms[i].rotation=arms[i].rotation.lerp(Vector3(upper,0,outward),rate)
        var wrist=Vector3(.097*b*side*sin(p*PI-.463),.224*side,.069*side+.067*side*lean_amount)
        if i==1 and active=="wave":wrist=Vector3(.04,1.44,.24*sin(a.held_time*14.))
        var curl=.18+.104*b+.039*side*b*sway
        if active=="wave" or active=="cheer":curl=.025
        if tool_key and i==1:
            wrist=Vector3.ZERO
            curl=.61 if tool_key in ["plant","task"] else .944
        fingers(i,curl,.0,rate)
        hands[i].rotation=hands[i].rotation.lerp(wrist,rate)
        elbows[i].rotation.x=lerpf(elbows[i].rotation.x,elbow,rate)
    if tool_key:
        gear[tool_key].basis=(trunk.basis*arms[1].basis*elbows[1].basis*hands[1].basis).inverse()*Basis(Vector3.RIGHT,hand_angle)
    for i in 2:
        var dir=i*2-1
        var wave_bend=dir*(.995+.282*cos(12.*a.held_time)) if active=="wave" and i==1 else 0.
        elbows[i].rotation.z=lerpf(elbows[i].rotation.z,wave_bend,1. if a.calm else 1.-exp(-dt*17.))
    bend()
    action=active
