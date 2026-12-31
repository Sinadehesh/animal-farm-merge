"""Bloom • architecture of Sunnyvale. Rebuild in Blender from the folder above Orchard.
blender -b -t 5 --factory-startup --python-exit-code 1 --python Atelier/districts.py
"""
exec(open("Atelier/mill.py").read().split("# A walk-in dairy")[0].replace('range(25)','range(10)').replace('/25;','/10;'))
import sys
only=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
def send(key):
    global B
    if not only or key in only:
        B.emit(key,True);glb(key)
    B=Batch()
oak='814626';wal='512c25';wine='a72345';turq='226969';moss='587732';jade='39887d';bl='344663';teal='285258';cream='e6d3ad';rose='e79086';stone='b9ac96'
def wheel(n):
    for i in range(n):
        a=i*2*pi/n
        yield V((sin(a),0,cos(a)))
def turn(p,profile,c,n=12):
    for i,((a,r),(b,s)) in enumerate(zip(profile,profile[1:])):
        tube(V(p)+Y*a,V(p)+Y*b,r,s,c[i%len(c)] if isinstance(c,list) else c,n)
def pearl(p,r,c):
    turn(p,[(-r,r*.09),(-r*.53,r*.85),(0,r),(.63*r,r*.81),(r,r*.13)],c,8)
def pinnacle(p,h,c=gold):
    turn(p,[(l*h,r*h) for l,r in [(0,.17),(.11,.18),(.14,.08),(.24,.075),(.32,.147),(.46,.101),(.54,.048),(.91,.02),(1,.001)]],[c,ink,c,c,c,c,c])
def column(x,z,h,r,c=cream,y=0):
    for d,w,v,co in [(0,2.7,.135,c),(.135,2.45,.171,tint(c,.86)),(.31,2.64,.065,gold),(h-.162,2.64,.173,c),(h-.22,2.37,.071,gold)]:
        box((x,y+d+v/2,z),(r*w,v,r*w),co)
    turn((x,y,z),[(.28,r*1.14),(.48,r),(.518,r*1.06),(.56,r*.85),(h-.46,r*.731),(h-.335,r*1.03),(h-.284,r*.88),(h-.175,r*1.163)],[c,c,gold,c,c,gold,c])
def bow(x,y,z,rx,ry,w,co,n=18,ta=-pi/2,tb=pi/2):
    def at(j):
        a=ta+(tb-ta)*j/n
        return (x+rx*sin(a),y+ry*cos(a),z)
    for i in range(n):tube(at(i),at(i+1),w,w,co,6)
def lamp(x,y,z,r):
    turn((x,y,z),[(0,.04*r),(.26*r,.26*r),(.4*r,.45*r),(.54*r,.382*r),(1.2*r,.531*r),(1.32*r,.62*r),(1.7*r,.14*r),(1.87*r,.04*r)],[gold,ink,gold,'ffe59a',gold,teal,gold],6)
    for u in wheel(6):tube(V((x,y+r*.43,z))+u*r*.36,V((x,y+r*1.28,z))+u*r*.55,r*.045,r*.056,ink,5)
def spire(x,y,z,r,h,c=turq,n=8,flared=False):
    prof=[(0,1.03),(.04,1.024),(.087,.84),(.19,.674),(.38,.47),(.67,.272),(1,.025)] if flared else [(0,1.),(.048,1.015),(.34,.932),(.584,.77),(.836,.481),(.987,.116),(1,.056)]
    pts=[(l*h,w*r) for l,w in prof]
    turn((x,y,z),pts,[gold]+[tint(c,i) for i in (.74,.86,.96,1.04,1.15)],n)
    for u in wheel(n):
        p=[V((x,y+l,z))+u*w for l,w in pts]
        for a,b in zip(p,p[1:]):tube(a,b,.021,.022,tint(c,1.52),5)
    pinnacle((x,y+h-.026,z),min(.96,r*.75))
def patio(x,z,w,d,h,c=cream,bottom=.01):
    for i in (-1,1):
        for j in (-1,1):
            xx=x+w*i;zz=z+d*j
            column(xx,zz,h-bottom,.128,c,bottom)
            line((xx,h-.83,zz),(xx-i*.78,h-.074,zz),.102,.122,c)
            line((xx,h-.83,zz),(xx,h-.074,zz-j*.71),.096,.124,c)
        box((x,h,z+i*d),(w*2+.38,.216,.263),c)
        box((x+i*w,h,z),(.216,.178,d*2+.36),c)
def gable(x,z,w,d,h,rise,c,trim=cream):
    for s in (-1,1):
        for i in range(9):
            count=12+i%2
            for j in range(count):
                def pt(t):return (x+s*t*w,h+(1-t)*rise+.023,z+((j+.5)/count-.5)*d*2)
                line(pt(i/9-.026),pt((i+1)/9),d*2/count-.003,.131,tint(c,R(.76,1.25)))
        for j in (-1,1):
            line((x,h+rise,z+d*j),(x+w*s,h,z+d*j),.134,.197,trim)
            line((x,h+rise+.09,z+d*j),(x+w*s,h+.09,z+d*j),.162,.041,gold)
        box((x+w*s,h-.08,z),(.116,.175,d*2+.139),trim)
    tube((x,h+rise+.126,z-d-.086),(x,h+rise+.126,z+d+.086),.109,.109,c)
def windowbox(x,y,z,w,c,flower):
    for i in range(3):box((x,y+.108*i,z),(w+i*.04,.103,.288+i*.047),tint(c,.8+i*.12))
    for j in range(13):
        px=x+R(-w*.5,w*.5);pz=z+R(-.183,.196);ht=y+R(.28,.47)
        pearl((px,ht,pz),R(.094,.162),tint(moss,R(.65,1.43)))
        if j%3!=1:pearl((px,ht+.112,pz+.066),.084,flower if j%2 else chalk)
def fan(x,y,z,r,c):
    bow(x,y,z,r,r,.06,c)
    bow(x,y,z+.04,r*.42,r*.42,.044,gold)
    for i in range(-5,6):
        a=i*.302
        line((x,y,z),(x+sin(a)*r,y+cos(a)*r,z),.054,.039,c)
    box((x,y,z),(r*2+.18,.083,.114),c)
def frieze(x,y,z,w,n,c):
    for i in range(n):
        u=x-w/2+w*(i+.5)/n
        bow(u,y,z,w/(2*n),w/(2*n),.032,c,7)
        if i:pearl((u-w/(2*n),y-.058,z),.062,gold)
def lanternhouse(x,y,z,r,h,c,roof,dome=False):
    for i,u in enumerate(wheel(8)):
        v=list(wheel(8))[(i+1)%8]
        a=V((x,y,z))+u*r;b=V((x,y,z))+v*r
        tube(a,a+Y*h,.052,.054,c,6)
        B.face([a,b,b+Y*h,a+Y*h],teal)
        for t in range(1,6):tube(a+h*Y*t/6,b+h*Y*t/6,.034,.034,c,5)
    for l in [0,h]:tube((x,y+l-.079,z),(x,y+l+.07,z),r*1.18,r*1.16,c)
    spire(x,y+h+.05,z,r*1.31,r*(1.12 if dome else 1.77),roof,8,not dome)
def crest(p,r,c):
    a=V(p)
    tube(a-Z*.177,a,r,r,c,28)
    arc(p,r,.049,gold)
    arc(a+Z*.019,r*.86,.019,cream)
def filigree(x,y,z,m,c):
    for s in [-1,1]:
        a=V((x,y,z))
        for i in range(24):
            t=i/24
            u=t*6.87
            b=V((x+s*m*(.56-(1-t*.86)*.56*cos(u)),y+m*(.86*t+.52*(1-t)*sin(u)),z))
            if i:tube(a,b,.032,.032,c,5)
            a=b
        pearl(a,.052,gold)
# Hen house. A louvered lantern and a gilded bantam on the front pediment.
lanternhouse(0,4.383,-.41,.626,.967,chalk,'9f3d37')
for s in [-1,1]:
    windowbox(s*1.83,.682,2.188,1.08,jade,'f45c4a')
    line((0,4.34,2.272),(2.796*s,2.476,2.272),.11,.13,cream)
    filigree(s*1.136,2.774,2.29,.49,chalk)
frieze(0,2.394,2.264,2.81,10,chalk)
crest((0,3.319,2.281),.655,teal)
for j in range(4):bow(-.321,3.217,2.335,.142+j*.058,.389-.04*j,.047,gold,10,-1.277,1.62)
turn((.041,3.18,2.378),[(-.194,.041),(-.079,.238),(.124,.252),(.25,.113)],gold)
pearl((.241,3.496,2.364),.144,gold)
tube((.3,3.515,2.363),(.511,3.459,2.362),.074,.003,cream)
for j in range(3):pearl((.156+.07*j,3.613,2.361),.063,wine)
send('bantam')
# Storeroom return walls and a coffered oak beam, permanently present.
for s in [-1,1]:
    for j in range(19):
        x=s*8.46;z=-4.89+.524*j;h=4.62-min(3.43,max(0,j-6)*.46)
        box((x,h/2,z),(.229,h,.51),tint(oak,R(.76,1.14)))
        box((x,h,z),(.342,.184,.523),wal)
    for j in range(13):
        x=s*(.346+.65*j)
        box((x,4.457,-4.905),(.636,.624,.235),wal)
        box((x,4.456,-4.788),(.537,.512,.083),oak)
        box((x,4.456,-4.719),(.277,.277,.051),copper,Matrix.Rotation(.785,3,'Z'))
        pearl((x,4.456,-4.675),.059,gold)
    for j in range(3):
        x=s*(2.559+2.873*j)
        column(x,-4.723,4.25,.169,wal)
        for i in [-1,1]:line((x,3.576,-4.767),(x+.675*i,4.214,-4.767),.156,.194,wal)
for h,t,c in [(4.137,.139,copper),(4.756,.14,gold),(4.933,.23,wal)]:box((0,h,-4.894),(17.16,t,.55),c)
for s in [-1,1]:
    for j in range(24):
        x=(j-11.5)*.638;z=1.096+s*1.474
        box((x,.063,z),(.63,.026,.338),wal)
        box((x,.081,z),(.19,.026,.19),cream,Matrix.Rotation(pi/4,3,'Y'))
        for i in [-1,1]:box((x,.081,z+i*.15),(.64,.032,.036),gold)
send('panelling')
for s in [-1,1]:
    x=3.41*s;z=-2.36
    line((x,4.65,-4.76),(x,4.65,z),.163,.126,wal)
    line((x,3.6,-4.772),(x,4.6,z-.61),.129,.161,copper)
    turn((x,3.01,z),[(0,.08),(.194,.241),(.32,.156),(.827,.057),(1.61,.032)],[gold,copper,gold,ink])
    for u in wheel(7):
        a=V((x,3.25,z))
        tube(a,a+u*.536-Y*.106,.039,.037,gold,6)
        tube(a+u*.536-Y*.106,a+u*.734+Y*.114,.039,.039,copper,6)
        lamp(x+u.x*.734,3.276,z+u.z*.734,.261)
send('chandeliers')
# Monumental wheat gateway
for s in [-1,1]:
    x=s*1.821
    column(x,0,3.126,.237,stone)
    pinnacle((x,3.32,0),.78)
    lamp(x,1.946,.389,.39)
    for i in range(5):box((x,.154+i*.283,0),(.68,.27,.68),tint(stone,R(.74,1.21)))
    for i in range(6):
        xx=x+s*(.424+i*.316)
        h=2.78-i*.253
        tube((xx,.029,0),(xx,h,0),.042,.035,ink)
        pinnacle((xx,h,0),.276)
    for i in range(2):line((x,2.695-i*.39,0),(x+s*2.08,1.08-i*.39,0),.064,.083,ink)
    filigree(.921*s,2.873,.042,.784,ink)
bow(0,2.737,0,1.835,1.345,.114,wal)
bow(0,2.737,.015,1.953,1.486,.049,gold)
box((0,2.753,0),(4.378,.242,.448),wal)
frieze(0,2.473,0,3.147,9,oak)
fan(0,2.891,.028,1.132,gold)
crest((0,3.499,.238),.735,teal)
for s in [-1,1]:
    for i in range(5):
        d=.097*i
        tube((0,3.132+d,.292),(.238*s,3.357+d,.292),.086-.006*i,.009,gold,7)
line((0,3.011,.292),(0,3.893,.292),.047,.047,gold)
send('harvest')
# Berry cannery and seed sign
patio(0,-1.344,1.996,1.26,3.265,'f2dbab')
gable(0,-1.335,2.306,1.72,3.315,1.219,wine)
frieze(0,3.18,.419,4.086,15,chalk)
for s in [-1,1]:
    line((0,4.511,.441),(s*1.91,3.341,.441),.118,.11,chalk)
    for i in range(9):box((s*(.12+i*.22),3.35+.556-i*.063,-.41),(.213,1.33-i*.127,.163),rose)
    lamp(s*1.973,2.358,.162,.369)
crest((0,3.955,.58),.719,cream)
turn((0,3.992,.646),[(-.544,.042),(-.234,.29),(.076,.444),(.223,.373),(.284,.154)],'d32334',14)
for i in range(7):
    a=(i-3)*.417
    tube((0,4.249,.761),(.524*sin(a),4.169+.255*cos(a),.871),.105,.007,moss)
for i in range(3):
    for j in range(i+2):pearl(((j-(i+1)/2)*.154,3.799+i*.154,.935+i*.083),.026,chalk)
send('preserves')
# Cider house and copper vat
for s in [-1,1]:
    windowbox(1.829*s,.653,2.131,1.15,wal,'d33e30')
    column(1.26*s,2.907,2.471,.121,wal)
    line((1.26*s,1.791,2.907),(.56*s,2.424,2.907),.106,.108,wal)
    lamp(1.26*s,1.373,3.111,.29)
gable(0,2.32,1.558,.974,2.521,.741,'557c62',wal)
crest((0,3.178,3.421),.459,teal)
for s in [-1,1]:
    pearl((s*.098,3.126,3.47),.209,'ce3724')
    tube((0,3.297,3.48),(.26*s,3.478,3.489),.079,.009,'95ae48')
x=-3.216
turn((x,0,-.331),[(0,.862),(.227,.81),(1.28,.894),(2.41,.81),(2.466,.81)],oak,18)
for h in [.146,.421,1.844,2.324]:
    r=.835+sin(h*1.2)*.093
    tube((x,h,-.331),(x,h+.136,-.331),r,r,ink,18)
spire(x,2.477,-.331,.994,.684,copper,12)
for i in range(17):
    d=list(wheel(17))[i]
    line(V((x,.23,-.33))+d*.81,V((x,1.34,-.33))+d*.898,.042,.046,wal)
    line(V((x,1.34,-.33))+d*.898,V((x,2.4,-.33))+d*.814,.042,.046,wal)
send('cider')
# Lambing fold with a steep uneven straw roof, stone foundations and wool bale emblem
patio(0,0,2.231,1.26,2.179,wal)
for i in range(18):box(((i-8.5)*.263,1.11,-1.301),(.245,2.223,.166),tint(oak,R(.6,1.06)))
for s in [-1,1]:
    for j in range(5):
        for i in range(6):box((s*2.231,.131+.238*j,-1.081+i*.446),(.348,.221,.441),tint(stone,R(.59,1.1)))
    for i in range(80):
        z=-1.786+i*.045
        line((0,3.909,z),(s*R(2.57,2.73),R(2.042,2.133),z),.131,.282,tint('ba813b',R(.74,1.44)))
    for i in range(8):
        line((0,3.984,-1.589+i*.457),(s*2.696,2.244,-1.589+i*.457),.036,.075,wal)
    line((0,3.88,1.747),(2.684*s,2.126,1.747),.162,.193,wal)
    line((0,3.881,1.417),(0,2.219,1.417),.182,.147,wal)
    windowbox(s*1.779,1.894,1.466,.864,wal,'e5892d')
crest((0,2.784,1.858),.638,ink)
for d in wheel(9):pearl((d.x*.281,2.767+d.z*.268,1.91),.179,cream)
pearl((0,2.812,1.991),.249,chalk)
pearl((.236,2.812,2.139),.144,wal)
send('croft')
# Steeple on the horse barn and double horseshoe.
lanternhouse(0,4.241,0,.775,1.29,cream,bl)
for s in [-1,1]:
    line((0,4.521,2.27),(s*2.948,2.493,2.27),.14,.167,cream)
    box((s*1.296,1.353,2.18),(.131,2.716,.222),wal)
    line((s*1.64,2.766,2.23),(s*.876,3.818,2.23),.116,.136,cream)
    lamp(s*1.343,1.654,2.416,.312)
    windowbox(s*1.82,.687,2.18,.949,bl,'cb3958')
crest((0,3.518,2.384),.787,bl)
for r in [.43,.52]:bow(0,3.523,2.453,r,r,.064,gold,24,.848,2*pi-.848)
for i in range(9):pearl((.477*sin(.841+.574*i),3.523+.477*cos(.841+.574*i),2.521),.038,wal)
send('bridle')
# Cantilevered gallery round mill tower. The sail plane is 2.30 m forward.
ring=list(wheel(24))
for i,u in enumerate(ring):
    v=ring[(i+1)%24];a=u*2.071;b=v*2.071
    line(a+Y*2.21,b+Y*2.21,.097,.171,wal)
    line(a+Y*2.829,b+Y*2.829,.102,.056,cream)
    line(a+Y*2.541,b+Y*2.541,.061,.049,cream)
    line(a+Y*2.27,a+Y*2.86,.075,.075,cream)
    line(u*1.556+Y*1.399,a+Y*2.181,.089,.129,oak)
    B.face([u*1.529+Y*2.264,v*1.529+Y*2.264,b+Y*2.264,a+Y*2.264],tint(oak,R(.72,1.34)))
    if i%2==0:
        tube(u*1.677+Y*4.452,u*.147+Y*5.927,.037,.026,zinc,6)
        tube(u*1.312+Y*4.389,u*1.661+Y*4.518,.088,.083,wal,6)
for i in range(8):
    r=1.669-i*.196
    tube((0,4.474+.18*i,0),(0,4.684+.18*i,0),r,r-.173,tint(bl,.8+.065*i),24)
for h in [.137,.331,2.173,4.43]:tube((0,h,0),(0,h+.115,0),1.902-.113*h,1.886-.113*h,stone,24)
send('miller')
# The maple shrine. Swept ridges, bronze bells and vermilion rails.
def pagoda(x,y,z,r,h,c,trim):
    for i in range(4):
        t=i*pi/2
        u=V((cos(t),0,sin(t)));v=u.cross(Y)
        def at(j,k):
            s=j/14*2-1;d=1-k/9
            return V((x,y+h*((1-d)**1.68+.262*s*s*d*d),z))+r*d*(u+v*s)
        for j in range(14):
            for k in range(9):
                a,b,e,d=at(j,k),at(j+1,k),at(j+1,k+1),at(j,k+1)
                B.face([a,b,e,d],tint(c,R(.82,1.26)))
                if k==0:tube(a,b,.089,.092,trim)
                if j%2==0:tube(a,d,.049 if not j else .022,.03,tint(c,1.6),5)
        lamp(*list(at(0,0)-Y*.677),.343)
        line(at(0,0),at(0,0)+Y*.234,.057,.058,gold)
    pinnacle((x,y+h,z),.793)
patio(0,0,1.408,1.129,3.319,'a73323')
pagoda(0,3.423,0,1.972,1.547,bl,'982e1f')
for s in [-1,1]:
    box((1.398*s,.812,0),(.137,.124,2.284),'b64722')
    for j in range(7):box((1.398*s,.466,-.923+j*.307),(.092,.894,.084),'982e1f')
    box((1.398*s,3.026,0),(.214,.163,2.667),gold)
    lamp(1.411*s,2.713,1.341,.278)
frieze(0,2.989,1.164,2.845,7,copper)
send('maple')
# Potting school. Sawtooth roof with clerestory, ornamental drain and watering tank
patio(0,0,2.224,1.19,2.981,teal)
for j in range(22):
    x=-2.395+j*.228
    line((x,4.121,-1.481),(x,3.053,1.563),.217,.129,tint('447e77',R(.73,1.39)))
    line((x-.114,4.214,-1.481),(x-.114,3.131,1.59),.041,.051,jade)
    box((x,3.477,-1.266),(.215,1.007,.064),zinc if j%4 else teal)
for s in [-1,1]:
    box((s*2.39,3.053,0),(.122,.144,3.176),cream)
    line((s*2.437,4.184,-1.484),(s*2.437,3.129,1.614),.135,.145,cream)
    box((s*2.25,3.384,-1.28),(.128,1.23,.153),teal)
    for j in range(6):
        x=s*(.22+j*.371)
        line((x-.171,2.942,1.222),(x+.162,2.529,1.222),.051,.055,jade)
        line((x-.171,2.52,1.222),(x+.162,2.933,1.222),.051,.055,jade)
    box((0,2.54,1.22),(4.487,.073,.117),cream)
tube((-2.492,3.062,1.618),(2.643,3.062,1.618),.093,.092,copper)
tube((2.643,3.062,1.618),(2.643,.89,1.618),.087,.079,copper)
turn((2.736,0,1.611),[(0,.466),(.181,.531),(1.376,.568),(1.546,.497),(1.596,.586)],[wal,turq,jade,copper],16)
for j in range(4):tube((2.736,.19+j*.356,1.611),(2.736,.26+j*.356,1.611),.568,.568,copper,16)
for i in [-1,1]:windowbox(i*1.684,2.312,1.426,.894,oak,'d76998')
send('raincatcher')
# Mushroom post office. Pair of dormers embedded in the cap and a bent stovepipe.
for s in [-1,1]:
    x=s*1.117
    tube((x,2.986,.531),(x,2.986,1.683),.41,.395,wal,20)
    tube((x,2.986,1.684),(x,2.986,1.698),.35,.35,'ffc854',18)
    arc((x,2.986,1.709),.382,.056,cream)
    box((x,2.986,1.717),(.057,.742,.048),wal)
    box((x,2.986,1.717),(.742,.057,.048),wal)
    bow(x,2.986,1.781,.51,.525,.084,'b0382a')
    windowbox(x,2.452,1.719,.752,moss,'c05ab8')
for a,b in [((.563,3.154,-.364),(.626,4.041,-.367)),((.626,4.041,-.367),(1.032,4.394,-.367)),((1.032,4.394,-.367),(.976,4.81,-.367))]:tube(a,b,.213,.211,copper)
turn((.976,4.801,-.367),[(0,.297),(.098,.309),(.149,.175),(.251,.19),(.287,.393),(.534,.03)],[gold,ink,ink,copper,'863524'])
for i,u in enumerate(wheel(44)):
    tube(Y*1.654+u*.676,Y*2.218+u*2.148,.033,.066,tint(cream,R(.78,1.13)),6)
send('morel')
for s in [-1,1]:
    column(s*.628,.088,.972,.091,wal)
    lamp(s*.748,.826,.298,.205)
    for j in range(5):pearl((s*(.682+R(.012,.331)),.126+j*.124,.114),.192,tint(moss,R(.65,1.03)))
bow(0,.874,.075,.644,.874,.123,wal)
bow(0,.874,.151,.621,.846,.041,gold)
for i in range(11):
    a=1.529*(i-5)/5
    pearl((.743*sin(a),.911+.873*cos(a),.19),.084,rose if i%2 else cream)
send('knocker')
# Marsh observation hide on piles, with external stairs and paired binoculars.
for s in [-1,1]:
    for j in [-1,1]:
        turn((s*1.387,-.349,j*1.126),[(0,.18),(2.413,.155),(4.38,.116)],wal)
        line((s*1.388,.022,j*1.126),(-s*1.39,2.136,j*1.126),.136,.119,oak)
        line((s*1.388,.022,j*1.126),(s*1.39,2.136,-j*1.126),.136,.119,oak)
    line((s*.619,.153,2.846),(s*.619,1.968,1.093),.104,.126,wal)
    line((s*.619,1.046,2.846),(s*.619,2.861,1.093),.074,.095,wal)
    for i in range(5):line((s*.619,.17+i*.45,2.846-i*.441),(s*.619,1.046+i*.45,2.846-i*.441),.083,.076,oak)
    for i in range(10):box((s*(.762+.12*i),2.573,1.207),(.111,1.097,.105),tint('866344',R(.67,1.1)))
    for i in range(6):box((s*1.52,2.572,-1.204+i*.456),(.105,1.067,.43),tint(oak,R(.78,1.2)))
    box((s*1.216,3.136,1.2),(1.24,.099,.232),wal)
    tube((s*.109,3.181,1.218),(s*.129,3.377,1.691),.093,.122,ink)
    tube((s*.129,3.377,1.691),(s*.131,3.406,1.748),.127,.137,gold)
for i in range(9):box((0,.176+i*.217,2.963-i*.209),(1.372,.117,.274),tint(oak,R(.79,1.32)))
box((0,2.,0),(3.637,.186,2.869),wal)
gable(0,0,2.04,1.673,4.174,1.228,'60754c',oak)
for i in range(14):box((i*.227-1.482,3.21,-1.331),(.217,2.311,.123),tint(teal,R(.5,.91)))
fan(0,4.166,1.539,.976,oak)
send('osprey')
# A water lily pavilion at the far bridge landing.
patio(0,0,1.624,1.147,3.019,chalk,.067)
pagoda(0,3.102,0,2.085,1.949,turq,jade)
for i in [-1,1]:
    filigree(i*.858,2.384,1.184,.668,cream)
    lamp(1.616*i,1.697,1.349,.415)
    windowbox(1.612*i,.437,1.276,.924,teal,'f474a5')
    line((1.608*i,.996,1.088),(1.608*i,.996,-1.173),.128,.134,chalk)
for i in range(3):box((0,.048+i*.091,0),(4.46-.31*i,.116,3.383-.336*i),tint(stone,1+i*.08))
for i in range(7):
    a=(i-3)*.417
    tube((0,2.764,1.361),(.912*sin(a),2.777+.887*cos(a),1.344),.16,.007,rose if i%2 else chalk)
send('lotus')
# Marine clock lantern, ship wheel, rail and gingerbread trim
lanternhouse(0,2.923,-.212,.591,.889,chalk,teal,True)
for s in [-1,1]:
    column(s*1.761,1.606,2.212,.118,chalk)
    line((0,3.186,1.663),(s*2.184,2.126,1.663),.13,.14,chalk)
    lamp(s*1.706,1.512,1.747,.296)
    for j in range(4):
        line((s*2.098,1.42,-1.257+j*.794),(s*2.098,.131,-1.257+j*.794),.104,.123,chalk)
    for h in (1.047,1.416):box((s*2.104,h,0),(.077,.067,2.83),chalk)
frieze(0,1.991,1.62,3.593,12,cream)
crest((0,2.628,1.796),.46,teal)
arc((0,2.628,1.862),.298,.039,gold)
for i in range(8):tube((0,2.628,1.857),(.382*cos(i*pi/4),2.628+.382*sin(i*pi/4),1.857),.021,.021,gold,6)
send('marina')
# Italianate orangery gate. Paired fanlights and espalier urns.
for s in [-1,1]:
    for x,h in [(1.851,3.26),(4.69,2.483)]:
        column(s*x,0,h,.284,cream)
        box((x*s,h+.081,0),(.914,.183,.864),stone)
        turn((x*s,h+.164,0),[(0,.29),(.166,.184),(.231,.311),(.476,.458),(.791,.326),(.853,.383),(.924,.354)],[cream,stone,cream,cream,gold,cream])
        for u in wheel(7):pearl(V((s*x,h+1.11,0))+u*.277,.203,tint(moss,R(.75,1.42)))
        pearl((s*x,h+1.285,0),.288,moss)
    box((s*3.252,.251,0),(2.693,.506,.414),stone)
    box((s*3.242,.526,0),(2.856,.101,.513),cream)
    fan(s*3.264,1.946,0,1.176,teal)
    filigree(3.239*s,.669,.024,1.126,ink)
    for j in range(9):
        x=s*(2.191+j*.267)
        tube((x,.594,0),(x,1.937,0),.028,.03,teal,5)
    lamp(s*1.829,1.723,.392,.424)
bow(0,3.014,0,1.844,1.337,.119,stone)
bow(0,3.014,.042,1.844,1.491,.04,gold)
filigree(0,3.79,.084,.625,gold)
pinnacle((0,4.398,0),.672)
send('lemon')
# Rose gallery with scallops, green ribs and swags.
for j in range(3):
    z=-.21-1.598*j
    for s in [-1,1]:
        column(s*1.824,z,2.839,.148,chalk)
        box((s*1.816,2.859,-1.814),(.164,.126,3.674),cream)
        for i in range(6):
            a=s*1.841+.141*cos(i*1.348)
            pearl((a,2.793-.148*i,z+.124),.186,moss)
            pearl((a+.088,2.781-i*.151,z+.264),.117,wine if (i+j)%3 else rose)
    bow(0,2.776,z,1.829,1.673,.112,chalk)
    bow(0,2.778,z,1.823,1.893,.034,gold)
    pinnacle((0,4.636,z),.312)
for i in range(13):
    a=pi*(i-6)/12
    x=1.856*sin(a);y=2.783+1.726*cos(a)
    line((x,y,-3.591),(x,y,.046),.094,.067,jade)
    for j in range(8):
        if R(0,1)>.55 and abs(i-6)<5:continue
        pos=V((x,y,-j*.493))
        pearl(pos,.192,tint(moss,R(.72,1.24)))
        if j%2==0:pearl(pos+V((sin(a)*.154,cos(a)*.143,.159)),.122,rose if (i+j)%3==0 else wine)
send('garland')
# Conservatory cresting and the fan window over the entrance.
for s in [-1,1]:
    for j in [-1,1]:
        column(3.616*s,2.193*j,3.126,.149,teal)
        pinnacle((s*3.614,3.032,j*2.182),.968)
        line((0,4.824,2.249*j),(3.684*s,3.036,2.249*j),.137,.109,'245448')
        line((0,4.95,2.258*j),(3.674*s,3.164,2.258*j),.039,.039,gold)
    column(s*.918,2.394,2.981,.111,teal)
    lamp(s*.939,1.819,2.591,.359)
    windowbox(s*2.374,.321,2.403,1.923,teal,'ba2c51')
    frieze(s*2.322,2.497,2.341,2.427,9,teal)
    filigree(1.934*s,3.049,2.332,.794,gold)
    for j in range(4):filigree(2.61*s,1.839-j*.374,2.342,.438,teal)
    pinnacle((0,4.916,s*2.208),1.148)
fan(0,2.987,2.369,1.404,teal)
bow(0,2.987,2.411,1.283,1.263,.043,gold)
box((0,4.846,0),(.148,.152,4.559),teal)
for i in range(13):
    z=(i-6)*.313
    tube((0,4.886,z),(0,5.319,z),.042,.022,teal)
    pearl((0,5.322,z),.063,gold)
    if i<12:
        for j in [-1,1]:line((0,5.109+.168*j,z),(0,5.109-.168*j,z+.313),.037,.041,teal)
send('wintergarden')
# Sunnyvale clock hall. Keep the clock and bell aperture clear.
for s in [-1,1]:
    column(s*.918,.726,4.878,.139,chalk)
    column(s*.918,-.726,4.878,.139,chalk)
    lamp(s*.967,1.331,1.01,.356)
    for j in [-1,1]:
        box((s*1.596,1.334,-.398),(.916,2.641,.193),cream)
        column(s*(1.744+.396*j),-.232,2.622,.099,chalk)
    box((s*1.726,2.602,-.283),(1.56,.234,.602),chalk)
    pinnacle((s*2.21,2.719,-.283),.917)
    windowbox(s*1.764,.773,.015,1.041,teal,'d94a61')
    filigree(s*1.568,2.672,-.214,.694,copper)
    line((s*1.227,2.136,.943),(0,2.551,.943),.126,.112,chalk)
arc((0,3.,.926),.72,.035,wal)
for i in range(4):box((0,.064+.071*i,1.036),(2.726-i*.187,.098,1.199-.211*i),tint(stone,1+.059*i))
spire(0,4.879,0,1.386,1.633,turq,12)
lanternhouse(0,6.263,0,.446,.559,chalk,teal,True)
send('belfry')
# Covered market. Three brick bays and a glass ridge with a guild crest.
for i in range(4):
    x=-5.516+i*3.677
    column(x,0,3.518,.178,'af6345')
    box((x,3.69,0),(.642,.516,.574),cream)
    pinnacle((x,3.955,0),.781)
    lamp(x,2.274,.278,.339)
    if i<3:
        bow(x+1.836,2.664,0,1.843,1.724,.222,'ab5744')
        bow(x+1.836,2.664,.122,1.716,1.601,.094,cream)
        fan(x+1.834,2.856,.035,1.392,teal)
        for j in range(9):
            a=(j-4)*.36
            line((x+1.837+1.78*sin(a),2.664+1.681*cos(a),.175),(x+1.837+2.087*sin(a),2.664+1.989*cos(a),.175),.184,.142,cream)
        for j in range(8):
            box((x+.227+j*.451,1.521,-1.631),(.433,3.06,.116),tint(teal,R(.54,1.04)))
box((0,3.486,-1.113),(11.524,.294,2.009),bl)
for i in range(39):line((-5.61+i*.294,3.449,-.132),(-5.61+i*.294,4.287,-2.163),.291,.159,tint(jade,R(.8,1.11)))
crest((0,4.134,.315),.619,teal)
for i in range(8):
    a=i*pi/4
    tube((0,4.141,.406),(.526*sin(a),4.134+.526*cos(a),.406),.123,.006,gold)
pearl((0,4.136,.418),.174,gold)
send('loggia')
