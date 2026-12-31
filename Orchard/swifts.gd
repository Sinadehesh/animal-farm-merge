extends RefCounted
## A pair takes a low figure eight around the bridge. The outer wing
## follows the wrist a little later than the inner wing when beating.
var flock=[]
var offset=0.
func build(k):
    var perch=k.bridge if k.river else k.yard
    offset=4.2 if k.river else 0.
    for i in 2:
        var body=k.node(perch,"Swallow")
        var hue="263454" if i==0 else "384663"
        k.ball(body,Vector3.ZERO,Vector3(.082,.083,.194),hue)
        k.ball(body,Vector3(0,-.041,.033),Vector3(.078,.059,.139),"f5ead7")
        k.ball(body,Vector3(0,.026,.148),.083,hue)
        k.ball(body,Vector3(0,-.008,.187),.061,"c74b1f")
        k.bar(body,Vector3(0,.024,.201),Vector3(0,.016,.287),.032,"d39645","cone")
        var hinges=[]
        for s in [-1,1]:
            k.bar(body,Vector3(s*.021,0,-.103),Vector3(s*.132,.018,-.43),.034,hue,"cone")
            k.ball(body,Vector3(s*.059,.042,.197),.013,"151522")
            var shoulder=k.node(body,"Shoulder",Vector3(.049*s,.021,.022))
            var wrist=k.node(shoulder,"Wrist",Vector3(s*.222,0,.027))
            k.ball(shoulder,Vector3(.107*s,.0,0),Vector3(.164,.031,.086),hue,Vector3(0,-s*.089,0))
            for j in 4:
                var a=Vector3(-.049*s,0,.061-.041*j)
                var b=Vector3(s*(.29-.052*j),0,-.106-.036*j)
                k.bar(wrist,a,b,.032,hue if j!=2 else "445679","cone")
            hinges.append([s,shoulder,wrist])
        flock.append([body,hinges])
func flight(t,night,storm,calm):
    for i in flock.size():
        var bird=flock[i][0]
        bird.visible=night<.65 and not storm and not calm
        if not bird.visible:continue
        var a=.553*t+i*.479+.193
        var p=Vector3(4.05*sin(a),2.654+.684*cos(a*2.0+i*.516),1.29*sin(2.*a)+.43*i)
        if offset>0.:
            p.x-=2.227
            p.y+=.946
        else:p.z+=.566
        bird.position=p
        var velocity=Vector3(4.05*cos(a),-1.368*sin(2.*a+i*.516),2.58*cos(2.*a))
        bird.basis=Basis.looking_at(velocity,Vector3.UP,true)
        bird.rotate_object_local(Vector3.BACK,.452*sin(a))
        var phase=25.*t+i*1.77
        var amount=.091+.651*smoothstep(-.4,.65,sin(a*4.))
        for hinge in flock[i][1]:
            hinge[1].rotation.z=hinge[0]*(.186+amount*sin(phase))
            hinge[2].rotation.z=hinge[0]*(-.176+amount*.596*sin(phase-.768))
