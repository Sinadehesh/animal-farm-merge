extends Node3D
## Jointed miniature. Hands carry tool models. A two-link knee solver plants each
## boot in world space while distance advances the other leg into its swing.
const P={
# Skin, hair, shirt, trousers, accent, boots, scale
"clara":["ffba88","873921","fff0d4","326e98","e95343","763929",1.01],
"hattie":["e9a16e","84391b","bb4031","69473c","e29b46","4d2826",1.035],
"ruby":["e9a16d","472127","158e89","935737","d85b38","4f3030",.99],
"finn":["e39660","3e2427","ffbb34","294766","ff9e22","435346",.96],
"mayor":["ffbd8b","e9e3ce","a53340","453039","ffbd45","492126",1.02],
"poppy":["a95834","381f32","ffca4e","5a9c49","ffd33b","e6514a",.86],
"shopkeeper":["ffbb93","bd4c23","249664","267453","fff0cb","6a2c28",.95],
"crane":["f3b284","43212a","314564","24364d","fdf5db","301d21",1.04],
"rook":["e69e71","422328","71372a","3d3236","ca3234","4d2828",.95]}
var k
var who
var colors
var actor
var trunk
var head
var eyes
var pelvis
var arms=[]
var elbows=[]
var hands=[]
var thighs=[]
var calves=[]
var boots=[]
var hair_tail
var gear={}
var last_tool=""
var lamp
var blink_time=0.0
var move_mix=0.0
var turn=0.0
var action=""
var previous_pos=Vector3.ZERO
var roots=[]
var feet=[]
var walk_t=0.0
var distance=0.0
var last_cycle=-1
var foot_lift=0.0
var role=""
var t_offset=0.0
var plump
var rain_hat=false
var stance_time=0.
var arm_mix=0.
var view_height=2.3

func build(kit,agent):
    k=kit
    actor=agent
    who=str(agent.name)
    name=who.capitalize()
    colors=P[who]
    var skin=colors[0]
    var hair=colors[1]
    var shirt=colors[2]
    var pants=colors[3]
    var trim=colors[4]
    var shoe=colors[5]
    plump=1.19 if who in ["hattie","mayor"] else 1.0
    scale=Vector3.ONE*colors[6]
    t_offset=(hash(who)%686)*.01
    view_height=2.36*colors[6]
    pelvis=k.node(self,"Hips",Vector3(0,.8,0))
    trunk=k.node(pelvis,"Torso")
    k.ball(pelvis,Vector3(0,.01,0),Vector3(.249*plump,.18,.196),pants)
    k.ball(trunk,Vector3(0,.28,0),Vector3(.249*plump,.347,.183*plump),shirt)
    k.cyl(trunk,Vector3(0,.53,0),.132,.21,skin)
    k.ball(trunk,Vector3(0,.077,0),Vector3(.257*plump,.165,.203*plump),pants)
    var apron=who in ["clara","poppy","ruby","shopkeeper"]
    if apron:
        var fabric=trim if who=="shopkeeper" else pants
        k.box(trunk,Vector3(0,.246,.15),Vector3(.344,.313,.087),fabric)
        for side in [-1,1]:
            k.beam(trunk,Vector3(.153*side,.49,-.015),Vector3(.113*side,.316,.199),.062,.044,fabric)
            k.beam(trunk,Vector3(.157*side,.49,-.025),Vector3(-.073*side,.109,-.15),.066,.037,fabric)
            k.ball(trunk,Vector3(side*.119,.354,.205),.029,"fdb944")
        k.box(trunk,Vector3(0,.222,.2),Vector3(.157,.097,.022),Color(fabric).lightened(.15))
        if who in ["poppy","shopkeeper"]:
            k.cyl(trunk,Vector3(0,.012,0),.326,.29,pants,Vector3.ZERO,"pot")
            k.box(trunk,Vector3(0,.04,.235),Vector3(.33,.31,.053),fabric)
    else:
        k.ball(trunk,Vector3(0,.32,.115),Vector3(.158,.24,.079),trim)
        for i in 3:k.ball(trunk,Vector3(0,.187+.089*i,.219),.021,"f9bc56")
        k.cyl(trunk,Vector3(0,.114,0),.236*plump,.069,"5a2d21")
        k.box(trunk,Vector3(0,.1,.232*plump),Vector3(.115,.083,.031),"ffc44a")
        for side in [-1,1]:
            k.box(trunk,Vector3(side*.146,.3,.155*plump),Vector3(.105,.373,.063),"8a502a" if who=="hattie" else shirt,Vector3(0,0,-.214*side))
    if who in ["clara","hattie","rook","finn","mayor"]:
        var cloth=trim if who in ["rook","clara"] else ("b61c28" if who!="finn" else "fff4dd")
        k.cyl(trunk,Vector3(0,.511,0),.161,.074,cloth)
        k.ball(trunk,Vector3(.056,.474,.16),.052,cloth)
        k.ball(trunk,Vector3(.102,.424,.188),Vector3(.048,.084,.026),cloth,Vector3(0,0,.4))
    head=k.node(trunk,"Head",Vector3(0,.935,.025))
    k.piece(head,"face",Vector3.ZERO,Vector3(.443,.452,.417),skin)
    k.ball(head,Vector3(0,-.098,.124),Vector3(.40,.325,.322),skin)
    k.ball(head,Vector3(0,-.115,.45),Vector3(.056,.045,.045),skin)
    eyes=k.node(head,"Eyes",Vector3(0,-.03,0))
    for side in [-1,1]:
        k.ball(head,Vector3(side*.434,-.073,-.015),Vector3(.08,.107,.079),skin)
        k.ball(head,Vector3(side*.258,-.139,.359),Vector3(.075,.035,.021),Color(skin).lerp(Color("f75754"),.55),Vector3(0,.5*side,0))
        var anchor=k.node(eyes,"Iris",Vector3(side*.169,0,.382),side*.255)
        k.ball(anchor,Vector3(0,.001,0),Vector3(.094,.121,.045),"532427")
        k.ball(anchor,Vector3(0,-.009,.008),Vector3(.091,.109,.046),"fff3de")
        k.ball(anchor,Vector3(-side*.006,-.007,.027),Vector3(.078,.103,.041),"2c1f28")
        k.ball(anchor,Vector3(-side*.006,-.056,.059),Vector3(.054,.039,.011),"89421f" if who!="clara" else "2c796b")
        k.ball(anchor,Vector3(-.026,.035,.068),.027,"ffffff")
        k.ball(anchor,Vector3(.025,-.054,.071),.011,"ffffff")
        k.ball(head,Vector3(.181*side,.128,.371),Vector3(.094,.024,.027),hair,Vector3(0,.35*side,-.16*side))
        if who in ["clara","poppy","rook","shopkeeper","finn"]:
            k.bar(anchor,Vector3(.06*side,.047,.015),Vector3(.119*side,.085,.012),.013,"41242a")
        if who=="poppy":k.ring(anchor,Vector3(0,0,.062),.132,"f0ac49",Vector3(PI/2,0,0))
    for i in 6:
        var x=(i-3)*.035
        k.bar(head,Vector3(x,-.232+3.3*x*x,.422-x*x),Vector3(x+.035,-.232+3.3*(x+.035)*(x+.035),.422-(x+.035)*(x+.035)),.012,"9b4537")
    k.ball(head,Vector3(0,.098,-.163),Vector3(.481,.478,.4),hair)
    if who in ["poppy","ruby"]:
        for i in 14:
            var a=i*.45
            k.ball(head,Vector3(cos(a)*.432,.139+sin(a)*.335,-.05),Vector3(.177,.19,.21),hair)
    if who=="hattie":
        k.ball(head,Vector3(0,-.234,.063),Vector3(.429,.252,.369),hair)
    if who in ["mayor","hattie"]:
        for side in [-1,1]:
            k.ball(head,Vector3(.118*side,-.177,.43),Vector3(.144,.079,.065),hair,Vector3(.0,.0,.27*side))
    if who=="shopkeeper":k.ball(head,Vector3(0,.51,-.24),.258,hair)
    for i in 7:
        var x=(i-3)*.117
        var root=Vector3(x,.346-absf(x)*.39,.242-x*x)
        k.ball(head,root,Vector3(.171,.15+.04*cos(i*4.),.153),hair,Vector3(.0,.0,.36))
        k.ball(head,root+Vector3(.041,.045,.064),Vector3(.095,.064,.109),Color(hair).lightened(.086),Vector3(.0,.0,.36))
    for side in [-1,1]:
        k.ball(head,Vector3(.39*side,.079,.094),Vector3(.101,.19,.12),hair,Vector3(.21,.1,.23*side))
    if who in ["clara","rook","finn"]:
        hair_tail=k.node(head,"Braid",Vector3(.22,-.058,-.323))
        for i in 6:k.ball(hair_tail,Vector3(.047*cos(i*PI),-i*.11,-.045*i),.145-.010*i,hair)
        k.ball(hair_tail,Vector3(0,-.571,-.228),.081,trim)
    if who in ["clara","hattie","finn","rook"]:
        var hat=k.node(head,"Hat",Vector3(0,.314,-.06))
        hat.rotation=Vector3(-.23,0,-.094)
        var felt={"clara":"f6b445","hattie":"a96735","finn":"ffbb25","rook":"5b2b21"}[who]
        if who!="rook":
            k.ball(hat,Vector3.ZERO,Vector3(.683,.067,.60),felt)
            k.ball(hat,Vector3(0,.142,0),Vector3(.445,.266,.418),felt)
            k.cyl(hat,Vector3(0,.113,.002),.437,.101,"c7352b" if who=="clara" else "7c411f")
        else:
            k.ball(hat,Vector3(0,.017,0),Vector3(.493,.293,.447),felt)
            for s in [-1,1]:
                k.ball(hat,Vector3(s*.167,.073,.399),Vector3(.157,.13,.063),"e19d49")
                k.ball(hat,Vector3(s*.167,.078,.426),Vector3(.127,.104,.05),"356373")
    if who in ["clara","poppy"]:
        var p=Vector3(.405,.357,.30)
        for i in 9:
            var v=Vector3(cos(i*.698),sin(i*.698),0)
            k.ball(head,p+v*.112,Vector3(.05,.088,.034),"ffce35",Vector3(0,0,i*.698-PI/2))
        k.ball(head,p+Vector3(0,0,.044),.082,"884020")
    for side in [-1,1]:
        var arm=k.node(trunk,"Shoulder",Vector3(.252*side*plump,.423,0))
        arms.append(arm)
        k.ball(arm,Vector3(0,-.08,0),Vector3(.103,.15,.105),shirt)
        k.cyl(arm,Vector3(0,-.18,0),.097,.05,Color(shirt).lightened(.18))
        var elbow=k.node(arm,"Elbow",Vector3(0,-.215,0))
        elbows.append(elbow)
        k.ball(elbow,Vector3(0,-.082,0),Vector3(.074,.161,.079),skin if apron else shirt)
        var hand=k.node(elbow,"Hand",Vector3(0,-.225,0))
        hands.append(hand)
        k.ball(hand,Vector3.ZERO,Vector3(.091,.104,.092),skin)
        k.ball(hand,Vector3(-.053*side,.011,.058),.045,skin)
        var hip=k.node(pelvis,"Thigh",Vector3(.13*side,0,0))
        thighs.append(hip)
        k.ball(hip,Vector3(0,-.155,0),Vector3(.121,.24,.126),pants)
        var knee=k.node(hip,"Knee",Vector3(0,-.35,0))
        calves.append(knee)
        k.ball(knee,Vector3(0,-.128,0),Vector3(.111,.207,.114),pants)
        k.cyl(knee,Vector3(0,-.246,0),.119,.185,shoe)
        k.cyl(knee,Vector3(0,-.17,0),.126,.058,Color(shoe).lightened(.17))
        var boot=k.node(knee,"Boot",Vector3(0,-.34,0))
        boots.append(boot)
        k.ball(boot,Vector3(0,-.015,.057),Vector3(.134,.124,.198),shoe)
        k.box(boot,Vector3(0,-.11,.057),Vector3(.248,.056,.326),"422631")
    tools()
    k.shadow(self,0,0,.55,.336,.037)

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

func leg(i,h,forward,lift,roll):
    var dy=h-.144-lift
    var d=clampf(sqrt(dy*dy+forward*forward),.13,.689)
    var flex=acos(clampf((d*d-.35*.35-.34*.34)/(.7*.34),-1,1))
    var upper=-atan2(forward,dy)-atan2(.34*sin(flex),.35+.34*cos(flex))
    thighs[i].rotation.x=upper
    calves[i].rotation.x=flex
    boots[i].rotation.x=-upper-flex+roll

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
    var h=.785-.026*b*pulse-low
    pelvis.position=Vector3(.029*b*sin(p*PI),h+jump,0)
    for i in 2:
        var f=fposmod((p+i)*.5,1.0)
        var v=clampf((f-.52)/.48,0,1)
        var ahead=.31-.62*minf(1.,f/.52)+.62*smoothstep(.0,1.,v)
        leg(i,h,ahead*b+.05*low,.162*sin(v*PI)*b+.05*jump,.30*sin(v*PI)*b)
    var bend=.105*b+low+.155*wave*int(active in ["water","sweep"])
    trunk.rotation=Vector3(bend-.009*cos(t*3),.15*b*cos(p*PI),.032*b*sway+.013*sin(2*t))
    head.rotation=Vector3(-.22+.029*sin(t*2.35)+(.044*sin(t*13) if talking else 0.),-.14*b*cos(p*PI)+.084*sin(t*1.37),.026*sin(1.7*t)-.024*sway*b)
    if hair_tail:hair_tail.rotation=Vector3(.06+.21*b*(.6-pulse),0,.23*sway*b)
    eyes.scale.y=.09 if not a.calm and fposmod(t,4.27)<.114 else 1.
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
        var swing=-side*.675*b*cos(PI*p)
        var upper=.115+swing
        var outward=side*(.205+.025*cos(t*2.0))
        var elbow=-.32-.125*b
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
        elbows[i].rotation.x=lerpf(elbows[i].rotation.x,elbow,rate)
    if tool_key:
        gear[tool_key].basis=(trunk.basis*arms[1].basis*elbows[1].basis).inverse()*Basis(Vector3.RIGHT,hand_angle)
    action=active
