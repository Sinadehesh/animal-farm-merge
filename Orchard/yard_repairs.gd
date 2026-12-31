extends RefCounted
## Locations are in metres. Keep dependent work on the same physical prop.
## The builder is temporary, so these references do not retain a previous area.
var kit

func site(id,x,z,ready=true):
    var at=Vector3(x,0,z)
    kit.marks[id]=at
    return kit.select(kit.world,id,at,ready)

func install(owner):
    kit=owner
    clearing()
    feed()
    barrow()
    pump()
    livestock()
    handiwork()
    borders()

func clearing():
    var weeds=site("barn2",-1.28,.22,false)
    for i in 12:
        var a=i*2.4
        var root=Vector3(.44*cos(a),0,.28*sin(a))
        var tip=root+Vector3(.13*cos(a),.34+.055*(i%5),.11*sin(a))
        kit.bar(weeds,root,tip,.027,"716327")
        kit.ball(weeds,tip,Vector3(.067,.157,.062),"978735",Vector3(.2,a,-.53))
        for s in [-1,1]:
            kit.ball(weeds,root+Vector3(.10*s,.17,0),Vector3(.069,.195,.061),"5e7723",Vector3(0,a,.74*s))
    var branch=site("barn3",1.54,2.05,false)
    var base=Vector3(-.72,.15,.02)
    kit.bar(branch,base,Vector3(.62,.19,-.12),.113,"724029")
    kit.bar(branch,base,base+Vector3(-.02,0,0),.097,"edb572")
    for s in [-1,1]:
        var stem=Vector3(.14,.16,-.08)
        var tip=Vector3(.56,.34,.44*s)
        kit.bar(branch,stem,tip,.063,"724029")
        kit.bar(branch,tip,tip+Vector3(-.08,.14,.12*s),.026,"724029")
        kit.ball(branch,tip,Vector3(.16,.05,.091),"ba8127",Vector3(.1,-s*.72,.28))
    var debris=site("barn8",-7.13,.536,false)
    for i in 5:
        kit.box(debris,Vector3(0,.084+i*.092,0),Vector3(.95,.12,.19),"986240",Vector3(.15,i*1.08,-.13))
    kit.ring(debris,Vector3(-.43,.28,.27),.309,"65554b",Vector3(1.05,0,0))
    var leaves=site("barn20",-2.24,1.30,false)
    for i in 24:
        var a=i*2.4
        kit.ball(leaves,Vector3(cos(a)*(.18+.05*i),.071,sin(a)*.56),Vector3(.156,.028,.081),
            ["aa5325","cd7925","8e8034"][i%3],Vector3(0,a,0))

func feed():
    for fixed in [false,true]:
        var bin=site("barn4",-6.256,-1.12,fixed)
        var paint="2b8e88" if fixed else "866145"
        for side in [-1,1]:
            kit.box(bin,Vector3(.47*side,.41,0),Vector3(.083,.78,.74),paint)
            for j in 3:
                var slipped=not fixed and side==1 and j>0
                kit.box(bin,Vector3(0,.18+j*.24-(.09 if slipped else 0),.34*side),
                    Vector3(.94,.218,.088),paint,Vector3(0,0,.32 if slipped else 0.))
        kit.box(bin,Vector3(0,.45 if not fixed else .71,0),Vector3(.88,.095,.64),"69472a")
        if fixed:
            for j in 14:
                kit.ball(bin,Vector3(.36*cos(j*2.4),.785+.04*sin(j),.23*sin(j*2.4)),.076,"ffca55")
            kit.box(bin,Vector3(0,.435,.399),Vector3(.52,.27,.055),kit.CREAM)
            for j in 3:kit.ball(bin,Vector3((j-1)*.12,.44,.433),Vector3(.046,.092,.03),kit.GOLD,Vector3(0,0,.35))
        else:
            kit.box(bin,Vector3(.19,.12,.69),Vector3(.95,.12,.22),paint,Vector3(0,.38,.04))
        kit.shadow(bin,0,0,.83,.68)
    var trough=site("barn16",-5.03,4.05)
    var dirty=site("barn16",-5.03,4.05,false)
    for n in [trough,dirty]:
        for side in [-1,1]:
            kit.box(n,Vector3(0,.234,side*.226),Vector3(1.47,.378,.095),kit.WOOD)
            kit.box(n,Vector3(.709*side,.232,0),Vector3(.105,.412,.58),kit.DARK)
        kit.box(n,Vector3(0,.33,0),Vector3(1.31,.062,.36),"5ecad9" if n==trough else "71612f")
    for i in 8:
        kit.ball(dirty,Vector3(.6*cos(i*2.4),.389,.15*sin(i*2.4)),Vector3(.125,.081,.099),"928233")

func barrow():
    for fixed in [false,true]:
        var n=site("barn6",-4.67,-.685,fixed)
        n.rotation.y=.19
        n.scale=Vector3.ONE*.866
        var frame=kit.node(n,"Barrow",Vector3(0,.06 if not fixed else .0,0))
        if not fixed:frame.rotation.z=.42
        kit.shadow(n,0,0,1.07,.62)
        for side in [-1,1]:
            kit.beam(frame,Vector3(-.64,.35,.184*side),Vector3(.92,.74,.24*side),.093,.083,kit.WOOD)
            kit.box(frame,Vector3(.36,.3,.2*side),Vector3(.079,.57,.079),kit.DARK)
            kit.box(frame,Vector3(.027,.754,.311*side),Vector3(1.113,.352,.075),"ca4834",Vector3(.33*side,0,0))
            kit.box(frame,Vector3(.548*side,.756,0),Vector3(.072,.35,.669),"f47443",Vector3(0,0,-.27*side))
        kit.box(frame,Vector3(0,.58,0),Vector3(1.08,.089,.581),"862d2a")
        var wheel=kit.node(n,"Wheel",Vector3(-.579,.303,0) if fixed else Vector3(-.51,.114,.559))
        if not fixed:wheel.rotation.x=1.38
        for i in 4:kit.box(wheel,Vector3.ZERO,Vector3(.063,.524,.061),kit.GOLD,Vector3(0,0,PI*i/4.))
        kit.cyl(wheel,Vector3.ZERO,.088,.26,kit.WOOD,Vector3(PI/2,0,0))
        if fixed:
            kit.marks.barn18=Vector3(-5.08,0,-.58)
            var flat=kit.select(wheel,"barn18",Vector3.ZERO,false)
            flat.scale=Vector3(1.05,.79,1)
            flat.position.y=-.062
            kit.ring(flat,Vector3.ZERO,.31,"684339",Vector3(PI/2,0,0))
            kit.ring(kit.select(wheel,"barn18"),Vector3.ZERO,.31,"353740",Vector3(PI/2,0,0))
        else:kit.ring(wheel,Vector3.ZERO,.31,"684339",Vector3(PI/2,0,0))

func pump():
    for clean in [false,true]:
        var p=site("barn7",.323,-2.78,clean)
        var iron="218780" if clean else "80613a"
        kit.cyl(p,Vector3(0,.1,0),.49,.21,"b5966a")
        kit.cyl(p,Vector3(0,.92,0),.209,1.564,iron)
        for h in [.296,1.257,1.65]:kit.cyl(p,Vector3(0,h,0),.267,.101,kit.GOLD if clean else kit.DARK)
        kit.ball(p,Vector3(0,1.717,0),Vector3(.251,.222,.251),iron)
        kit.bar(p,Vector3(0,1.45,0),Vector3(.62,1.394,0),.102,iron)
        kit.bar(p,Vector3(.59,1.395,0),Vector3(.59,1.183,0),.104,iron)
        kit.bar(p,Vector3(0,1.78,0),Vector3(-.64,1.23,0),.052,"474444")
        kit.ball(p,Vector3(-.65,1.23,0),.111,kit.WOOD)
        kit.shadow(p,.13,0,.87,.61)
        if clean:
            var cover=kit.select(p,"barn14",Vector3(0,.91,0))
            kit.marks.barn14=kit.marks.barn7
            for i in 7:kit.cyl(cover,Vector3(0,(i-3)*.075,0),.24,.083,[kit.PINK,kit.CREAM,"f87744"][i%3])
            kit.bar(p,Vector3(.59,1.18,0),Vector3(.59,.37,0),.034,"90e3ee")
        else:
            for i in 7:kit.ball(p,Vector3(.19*sin(i),.5+i*.15,.15*cos(i)),.103,"6f792f")
    for full in [false,true]:
        var buckets=site("barn23",.913,-2.78,full)
        for i in 2:
            var at=Vector3(-.27*i,0,i*.7)
            kit.cyl(buckets,at+Vector3.UP*.203,.251,.409,"977044",Vector3(PI,0,0),"pot")
            kit.ring(buckets,at+Vector3.UP*.41,.283,kit.DARK)
            kit.cyl(buckets,at+Vector3.UP*.415,.216,.018,"5bc4dd" if full else "624327")
            if full:kit.ball(buckets,at+Vector3(.083,.434,0),Vector3(.075,.017,.041),"b9ffff")

func livestock():
    # Keep one moving ewe. Shearing takes the fleece off its existing rig.
    kit.animal(kit.world,Vector3(-.563,.042,-.932),"sheep",.223)
    var calf=kit.node(kit.world,"Calf",Vector3(6.88,0,3.20),-.55)
    calf.scale=Vector3.ONE*.816
    kit.marks.barn26=calf.position
    kit.shadow(calf,0,0,.81,.99)
    kit.ball(calf,Vector3(0,.61,0),Vector3(.424,.362,.652),"ab5e32")
    kit.ball(calf,Vector3(0,.87,.61),Vector3(.371,.388,.342),kit.CREAM)
    kit.ball(calf,Vector3(0,.737,.88),Vector3(.281,.164,.124),"ee9c81")
    for s in [-1,1]:
        kit.ball(calf,Vector3(.147*s,.94,.916),.047,"2e2627")
        kit.ball(calf,Vector3(.109*s,.756,1.001),.026,kit.DARK)
        kit.ball(calf,Vector3(.361*s,1.06,.582),Vector3(.188,.088,.093),"8c4c31",Vector3(0,0,.31*s))
        for end in [-1,1]:
            kit.cyl(calf,Vector3(s*.23,.244,end*.36),.084,.433,kit.CREAM)
            kit.cyl(calf,Vector3(s*.23,.068,end*.36),.091,.119,kit.DARK)
    var cloth=kit.select(calf,"barn26",Vector3(0,.617,-.075))
    for j in 9:
        var a=(j-4)*.372
        kit.box(cloth,Vector3(.438*sin(a),.38*cos(a),0),Vector3(.182,.06,.862),
            ["286e85","38b6ba","faf4c5"][j%3],Vector3(0,0,-a))

func handiwork():
    var yarn=site("barn13",-1.855,4.163)
    kit.cyl(yarn,Vector3(0,.171,0),.391,.332,"b2612f",Vector3(PI,0,0),"pot")
    kit.ring(yarn,Vector3.UP*.343,.423,"edab61")
    for i in 3:
        var p=Vector3(.172*cos(i*2.094),.432,.172*sin(i*2.094))
        kit.ball(yarn,p,.18,[kit.PINK,kit.CREAM,"4da7a3"][i])
        kit.ring(yarn,p,.184,"ffc49c",Vector3(.32,i,.61))
    for side in [-1,1]:
        kit.bar(yarn,Vector3(0,.403,0),Vector3(.22*side,.957,-.134),.018,kit.DARK)
    var scarecrow=kit.node(kit.world,"Scarecrow",Vector3(6.73,0,-.655),-.34)
    kit.marks.barn19=scarecrow.position
    kit.cyl(scarecrow,Vector3.UP*.68,.059,1.36,kit.WOOD)
    kit.box(scarecrow,Vector3.UP*1.194,Vector3(1.37,.144,.143),kit.WOOD)
    kit.box(scarecrow,Vector3.UP*1.045,Vector3(.48,.545,.31),"416d8a")
    kit.ball(scarecrow,Vector3.UP*1.604,.326,"f2bd6d")
    kit.cyl(scarecrow,Vector3.UP*1.872,.48,.074,"c48a38")
    kit.cyl(scarecrow,Vector3.UP*1.97,.291,.242,"f3b73e",Vector3.ZERO,"pot")
    for s in [-1,1]:
        kit.ball(scarecrow,Vector3(.113*s,1.637,.304),.036,kit.DARK)
        kit.box(scarecrow,Vector3(.354*s,1.201,0),Vector3(.383,.221,.245),"507d9a")
    var scarf=kit.select(scarecrow,"barn19",Vector3.UP*1.366)
    kit.ring(scarf,Vector3.ZERO,.328,"e23544")
    kit.box(scarf,Vector3(-.19,-.173,.242),Vector3(.151,.438,.057),"e23544",Vector3(.04,0,-.33))
    var seat=site("barn27",-6.962,-2.83)
    seat.rotation.y=.345
    for side in [-1,1]:
        for end in [-1,1]:kit.box(seat,Vector3(.62*side,.251,end*.198),Vector3(.094,.50,.092),kit.DARK)
        kit.box(seat,Vector3(.62*side,.715,-.213),Vector3(.095,.82,.091),kit.DARK)
    for i in 3:
        kit.box(seat,Vector3(0,.519,.198*(i-1)),Vector3(1.74,.092,.183),"d78943")
    for i in 2:kit.box(seat,Vector3(0,.809+.222*i,-.232),Vector3(1.74,.183,.091),"40a89a")
    kit.shadow(seat,0,0,1.21,.677)

func borders():
    var wood=site("barn21",-6.97,3.956)
    for j in 3:
        for i in 4-j:
            var at=Vector3((i-(3.-j)/2.)*.305,.154+j*.256,0)
            kit.cyl(wood,at,.148,.739,kit.DARK,Vector3(PI/2,0,0))
            kit.cyl(wood,at+Vector3.BACK*.372,.124,.012,"e0a268",Vector3(PI/2,0,0))
            kit.ball(wood,at+Vector3.BACK*.386,.036,kit.WOOD)
    var marigolds=site("barn24",-3.424,4.027)
    for i in 3:kit.flowers(marigolds,(i-1)*.471,0,1.17,["ff9521","ffc52e","ff7920"][i])
    var feeder=site("barn25",1.14,3.71)
    kit.cyl(feeder,Vector3.UP*.826,.051,1.653,kit.DARK)
    kit.bar(feeder,Vector3(0,1.643,0),Vector3(.572,1.643,0),.049,kit.DARK)
    kit.bar(feeder,Vector3(.517,1.648,0),Vector3(.517,1.407,0),.019,kit.WOOD)
    var tray=kit.node(feeder,"Feeder",Vector3(.517,1.41,0))
    kit.sway.append([tray,1.,.112])
    kit.cyl(tray,Vector3(0,-.124,0),.313,.291,kit.BRICK,Vector3.ZERO,"cone")
    kit.cyl(tray,Vector3(0,-.579,0),.284,.076,kit.WOOD)
    for s in [-1,1]:kit.cyl(tray,Vector3(s*.174,-.38,0),.033,.339,kit.CREAM)
    for i in 7:kit.ball(tray,Vector3(.115*cos(i),-.514,.123*sin(i)),.052,kit.GOLD)
