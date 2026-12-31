extends RefCounted
## Remnants of the old estate and light around the new landmarks.
## These are scene-local models. A replay hides exactly the damaged part
## which corresponds to the current job, even when jobs finish out of order.
const LIMESTONE=["9f927d","ab9b88","b4a691","9f998d"]
const TIMBER=["634638","77523e","79533e","604431"]
const VINES=["48612d","687930","47703b","6d882f"]
const BORDERS={
    "henhouse":["fff5d2","f6ba41"],"fieldgate":["de4b36","eb9a3a"],
    "berryrows":["d73456","f48594"],"orchard":["ede7d3","cb4956"],
    "meadow":["f4d284","e2d9e8"],"stables":["d78ba5","945bba"],
    "windmill":["a772c9","9666b6"],"leafpiles":["e5952d","b6472d"],
    "compostbins":["e99741","d56841"],"mushrooms":["ba74bd","edd6fe"],
    "muddyshore":["c9b9f1","e2b35c"],"lilypond":["f4a8ba","fff5dc"],
    "boatdock":["c78bb5","a7c7f7"],"gardengate":["e39032","ffe8c7"],
    "rosearch":["cc2644","ed7f96"],"greenhouse":["f8a365","ffeacb"],
    "town":["ad2855","f1766c"],"market":["e96b38","ffc765"]
}
func install(k):
    if k.river:
        crossing(k)
        return
    if k.indoor:return
    var colors=BORDERS[k.zone]
    # Varieties follow the local garden. Crown edges, blades and stems
    # are batched together in a single MultiMesh for each surface.
    var bed=k.node(k.yard,"BoundaryFlowers")
    for side in [-1,1]:
        var base=Vector3(k.rand(3.21,6.11)*side,0,k.rand(4.713,5.24))
        if k.lake:base.z-=.354
        if k.zone in ["market","town"]:base.z+=.281
        for i in 12:
            var u=(i-5.5)*.298
            var p=base+Vector3(u,0,.074*u*u+.116*sin(u*3.1)+k.rand(-.13,.14))
            var h=k.rand(.24,.554)
            k.shadow(bed,p.x,p.z,.511,.471)
            if i%2==0:
                k.piece(bed,"flint",p+Vector3(.03,.022,.265),Vector3(.366,.169,.221),k.pick(LIMESTONE),Vector3(0,k.rand(-.41,.41),0))
            for j in 4:
                var a=i+j*1.573
                var tip=p+Vector3(.21*cos(a),h*k.rand(.64,1.12),.171*sin(a))
                k.bar(bed,p,tip,.014,"4a6b27")
                k.piece(bed,"bud",p.lerp(tip,.429),Vector3(.249,.204,.272),k.pick(VINES),Vector3(0,a,.19))
                k.blossom(bed,tip,k.rand(.079,.143),colors[(i/4+j/3)%2],j==0)
            if i%4==0:k.piece(bed,"spear",p,Vector3(.693,.71,.593),"61782f")
    if k.lake:
        for i in 29:
            var x=-5.66+.397*i
            if absf(x+2.)<1.516:continue
            var z=-8.358+.256*sin(x*1.645)
            k.shadow(bed,x,z-.069,.628,.593)
            k.rock(bed,x,z,-.107,k.rand(.251,.653))
            if i%3==0:k.reeds(x,z+.416)
            if i%5==1:k.lily(x,z+.76)
            if i%4==3:k.flowers(bed,x,z-.534,1.09,colors[i%2])
    if k.zone in ["market","town"]:
        for side in [-1,1]:
            for i in 5:
                var root=k.node(bed,"Curb",Vector3(side*(2.589+.732*i),.0,4.646-i*.052))
                k.box(root,Vector3.ZERO,Vector3(.708,.163,.341),k.pick(LIMESTONE))
                if i%2==0:
                    k.cyl(root,Vector3.UP*.327,.077,.63,"324743")
                    k.cyl(root,Vector3.UP*.606,.107,.079,"c58238")
                    k.ball(root,Vector3.UP*.688,.092,"e4ac5d")
    # Old structures correspond to the same building footprints as the repaired work.
    var plan=preload("res://estates.gd").PLANS[k.zone][0]
    var before=k.select(k.world,plan[1],Vector3(plan[2],0,plan[3]),false)
    before.rotation.y=plan[4]
    before.scale=Vector3.ONE*plan[5]
    var remnant=k.node(before,"Remnant")
    match k.zone:
        "town":walls(k,remnant,2.38,-1.03,9)
        "market":
            for j in 3:
                var bay=k.node(remnant,"Footings",Vector3((j-1)*3.677,0,0))
                walls(k,bay,1.774,0,4+j)
        "fieldgate","gardengate","rosearch":
            var length=3.817 if k.zone=="gardengate" else 1.95
            for side in [-1,1]:
                var x=1.913*side
                pier(k,remnant,x,0,5 if side<0 else 3)
                for i in 5:
                    var p=Vector3(x+side*length*i/6.,0,-.394)
                    ivy(k,remnant,p,.584)
        "berryrows":rafters(k,remnant,1.981,-2.61,2.245)
        "meadow":
            walls(k,remnant,2.211,-1.287,4)
            rafters(k,remnant,2.218,-1.292,2.092)
        "orchard":
            walls(k,remnant,2.311,-.54,5)
            rafters(k,remnant,2.236,-.711,2.548)
        "leafpiles":
            pier(k,remnant,1.426,-1.11,4)
            pier(k,remnant,-1.426,-1.11,3)
            ivy(k,remnant,Vector3(1.386,.0,-.988),.761)
        "muddyshore","lilypond":
            for s in [-1,1]:
                if k.zone=="lilypond":
                    pier(k,remnant,1.51*s,0,6 if s==1 else 4)
                else:
                    for side in [-1,1]:
                        var at=Vector3(1.387*s,-.39,side*1.126)
                        k.bar(remnant,at,at+Vector3(.086*s,k.rand(1.281,2.343),.049),.161,k.pick(TIMBER))
                        k.reeds(at.x+plan[2],-7.856)
        "compostbins":
            k.box(remnant,Vector3(2.612,.256,1.631),Vector3(.772,.517,.681),k.pick(TIMBER),Vector3(0,.14,.091))
            ivy(k,remnant,Vector3(2.672,.0,1.731),.692)
        "mushrooms":
            for i in 12:
                var a=i*TAU/12
                var p=Vector3(1.418*cos(a),0,1.136*sin(a))
                k.rock(remnant,p.x,p.z,-.047,k.rand(.146,.33))
                if i%2==0:
                    k.cyl(remnant,p+Vector3.UP*.151,.092,.331,"ede2cc")
                    k.ball(remnant,p+Vector3.UP*.294,Vector3(.247,.178,.249),k.pick(["923b36","bd7151"]))
        "windmill":
            for s in [-1,1]:
                for j in 3:
                    var a=(.573+j*.532)*s
                    var u=Vector3(sin(a),0,cos(a))
                    k.bar(remnant,u*1.53+Vector3.UP*2.186,u*1.96+Vector3.UP*2.149,.066,k.pick(TIMBER))
        "greenhouse":
            for s in [-1,1]:ivy(k,remnant,Vector3(3.485*s,0,2.292),1.291)
        "boatdock":
            for side in [-1,1]:k.beam(remnant,Vector3(0,2.996,1.441),Vector3(side*1.776,2.137,1.441),.103,.122,"8b6241")
        "stables","henhouse":
            for s in [-1,1]:ivy(k,remnant,Vector3(s*2.361,0,2.01),1.19)
    # A lamp near each applied feature catches the posts after sunset.
    if k.zone in ["berryrows","meadow","leafpiles","orchard","market","town","lilypond","muddyshore","greenhouse","mushrooms","rosearch","gardengate"]:
        var after=k.select(k.world,plan[1],Vector3(plan[2],0,plan[3]))
        var light=OmniLight3D.new()
        light.light_color=Color("ffbb65")
        light.position=Vector3(.455,1.689,1.997)
        light.omni_range=3.728
        after.add_child(light)
        k.lamps.append(light)

func walls(k,n,w,z,h):
    var cells=ceili(2*w/.571)
    for i in cells:
        var x=(i+.5)*w*2./cells-w
        var rows=1+int(absf(x/w)*absf(x/w)*h)
        for j in rows:
            k.box(n,Vector3(x,.159+.268*j,z),Vector3(.936*w*2./cells,.254,.462),k.pick(LIMESTONE),Vector3(0,.056*sin(i*j+2.17),0))
        if i%2==0:ivy(k,n,Vector3(x,0,z+.278),rows*.217)
    k.shadow(n,0,z,w+.948,1.184)

func pier(k,n,x,z,count):
    k.box(n,Vector3(x,.128,z),Vector3(.782,.267,.773),"908473")
    for i in count:
        k.box(n,Vector3(x,.39+.245*i,z),Vector3(.59,.229,.62),k.pick(LIMESTONE),Vector3(0,k.rand(-.084,.19),0))
    ivy(k,n,Vector3(x+.234,0,z+.293),.202+count*.229)

func ivy(k,n,p,h):
    for i in 8:
        var q=p+Vector3(.139*cos(2.56*i),i*h*.125,.119*sin(i*1.916))
        k.piece(n,"bud",q,Vector3(.224,.211,.251),k.pick(VINES),Vector3(.013,i,.33))
        k.bar(n,p,q,.017,"566632")
    k.shadow(n,p.x,p.z,.566,.419)

func rafters(k,n,w,z,h):
    for s in [-1,1]:
        var r=Vector3(w*s,h,z)
        k.beam(n,r,Vector3(w*s,0,z),.183,.178,k.pick(TIMBER))
        k.beam(n,r,r+Vector3(-s*w*.553,.691,0),.158,.204,k.pick(TIMBER))
        k.beam(n,r-Vector3.UP*.654,r-Vector3(.536*s,0,0),.096,.148,"64402e")
        ivy(k,n,Vector3(w*s,0,z+.129),h*.677)
    k.beam(n,Vector3(-w,h,z),Vector3(w,h,z),.161,.191,k.pick(TIMBER))

func crossing(k):
    # The green and brass leaf spandrels follow the original bridge curve.
    # Gaps remain above the rails to keep the player in view.
    for side in [-1,1]:
        for j in 4:
            var x=(j-1.5)*.948
            var center=Vector3(x,k.arch_height(x+4.2)+.415,side*1.006)
            var rose=k.node(k.bridge,"Pierced_brass_%d_%d"%[side,j],center)
            rose.rotation.z=-x*.17
            k.ring(rose,Vector3.ZERO,.152,"cb8937",Vector3(PI/2,0,0))
            for i in [-1,1]:
                k.bar(rose,Vector3(i*.377,-.061,0),Vector3(i*.133,.084,0),.022,"2d595a")
                k.ball(rose,Vector3(i*.253,.038,.019),Vector3(.104,.048,.043),"38776b",Vector3(0,0,.511*i))
            k.ball(rose,Vector3.ZERO,.056,"d6933c")
        for end in [-1,1]:
            var n=k.node(k.bridge,"Bank_basket_%d_%d"%[side,end],Vector3(end*1.858,.366,side*1.166))
            k.box(n,Vector3.ZERO,Vector3(.768,.226,.261),"725041")
            for j in 6:
                var p=Vector3(.116*(j-2.5),.179,0)
                k.piece(n,"bud",p,Vector3(.19,.168,.206),k.pick(VINES))
                k.blossom(n,p+Vector3.UP*(.108+.067*cos(j*2.)),.116,"ef4d69" if j%2==0 else "ffebac",true)
