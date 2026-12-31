"""Opal / Sunnyvale character workshop. Original meshes based on the nine
existing residents in Orchard/assets/people. No external files required.
blender -b -t 4 --factory-startup --python-exit-code 1 --python Atelier/tailor.py
An optional -- clara mayor ... limits the batch to the listed residents.
The exported components use the pivot coordinates of citizen.gd. Y points up
and the actors look along +Z in the game. Head dimensions are in face units.
"""
from math import *
from mathutils import Vector as V, Matrix
from functools import lru_cache
import sys, os, bpy, random
bpy.ops.wm.read_factory_settings(use_empty=True)
OUT=os.path.abspath('Orchard/cast')
os.makedirs(OUT,exist_ok=True)
X,Y,Z=[V(v) for v in [(1,0,0),(0,1,0),(0,0,1)]]
@lru_cache(maxsize=256)
def rgb(code):return tuple(v/255 for v in bytes.fromhex(code))
def col(value):return rgb(value) if isinstance(value,str) else value
def mix(a,b,x):return tuple(v+(w-v)*x for v,w in zip(col(a),col(b)))
def tint(a,k):return tuple(min(1.,max(0.,v*k)) for v in col(a))
def sat(x):return min(1.,max(0.,x))
def smooth(a,b,t):
    v=sat((t-a)/(b-a))
    return v*v*(3.-2*v)
def curve(a,b,c,d,t):
    return b+((c-a)+(a*2-b*5+c*4-d+(b*3-a-c*3+d)*t)*t)*(.5*t)
def spline(points,q):
    u=sat(q)*(len(points)-1)
    i=min(len(points)-2,int(u))
    return curve(points[max(i-1,0)],points[i],points[i+1],points[min(i+2,len(points)-1)],u-i)
def angle(axis,t):return Matrix.Rotation(t,3,axis)
def axisrot(a,b,c):return angle('Z',c)@angle('Y',b)@angle('X',a)
unit=1.
pivot=V((0,0,0))
mesh=None
def part(key,scale=1.,origin=(0,0,0)):
    global mesh,unit,pivot
    mesh=parts.setdefault(key,[[],[],[],[]])
    unit=scale;pivot=V(origin)
def point(p,c):
    x,y,z=(V(p)-pivot)*unit
    mesh[0].append((x,-z,y))
    mesh[2].append(col(c))
    mesh[3].append((0.,0.))
def sheet(n,m,fn,swap=False,closed=True):
    ix=len(mesh[0]);cols=n if closed else n+1
    for j in range(m+1):
        for i in range(cols):point(*fn(2*pi*i/n if closed else i/n,j/m))
    for j in range(m):
        for i in range(n):
            a=ix+j*cols+i;b=ix+j*cols+(i+1)%cols
            idx=(a,b,b+cols,a+cols)
            mesh[1].append(idx[::-1] if swap else idx)
def ball(center,r,c,rot=None,n=12,m=8):
    cen=V(center);r=V(r if isinstance(r,(list,tuple,V)) else (r,r,r))
    def vertex(a,t):
        b=pi*(t-.5)
        v=r*V((sin(a)*cos(b),sin(b),cos(a)*cos(b)))
        if rot:v=rot@v
        return cen+v,tint(c,.835+.195*t)
    sheet(n,m,vertex)
def tube(coords,radii,c,n=8,steps=1,flat=1.,streak=0.,ref=None):
    path=[V(v) for v in coords]
    count=(len(path)-1)*steps
    if isinstance(radii,(float,int)):radii=[radii]*len(path)
    rings=[]
    last=None
    for i in range(count+1):
        t=i/count;p=spline(path,t)
        d=(spline(path,t+.0001)-spline(path,t-.0001)).normalized()
        start=V(ref) if ref else (Z if abs(d.z)<.88 else Y)
        a=(last if last is not None else start)
        a=(a-d*d.dot(a)).normalized()
        if a.length<.05:a=d.orthogonal().normalized()
        b=d.cross(a)
        last=a
        r=max(.00001,spline(radii,t))
        rings.append((p,a*r*flat,b*r))
    def vertex(a,u):
        p,v,w=rings[round(u*count)]
        r=1.+streak*.046*sin(a*4+u*2)
        return p+(v*cos(a)+w*sin(a))*r,tint(c,.96+streak*(.094*cos(4*a+u*2.)+.057*cos(7*a)-.119*cos(u*6.28)))
    start=len(mesh[0])
    sheet(n,count,vertex)
    if streak:
        # Store a vector around the fibre axis. The circular encoding gives
        # continuous interpolated coordinates as the section wraps around.
        for j in range(count+1):
            for i in range(n):
                theta=2*pi*i/n+.218*j/count
                mesh[3][start+j*n+i]=(cos(theta),sin(theta))
def loft(profile,c,n=24,steps=2,bend=None):
    rows=[V((v[0],v[1],v[2],v[3] if len(v)>3 else 0.)) for v in profile]
    def fn(a,t):
        y,w,d,z=spline(rows,t)
        pos=V((sin(a)*max(.0001,w),y,z+cos(a)*max(.0001,d)))
        co=c(a,t,pos) if callable(c) else c
        if bend:pos=bend(a,t,pos)
        return pos,co
    sheet(n,(len(rows)-1)*steps,fn)
def loop(cen,rx,ry,r,co,vertical=True,tilt=0,lift=0,power=1.,n=32):
    def pw(u):return copysign(abs(u)**power,u)
    def fn(a,t):
        s=pw(sin(a));v=pw(cos(a))
        p=(rx+r*cos(2*pi*t))*s
        q=(ry+r*cos(2*pi*t))*v
        h=r*sin(2*pi*t)+tilt*s+lift*s*s
        return V(cen)+V((p,q,h) if vertical else (p,h,q)),co
    sheet(n,7,fn,swap=vertical)
def pendant(cen,r,co):
    p=V(cen)
    ball(p,(r,r,r*.49),co)
    ball(p+V((-.24,.32,.4))*r,(r*.36,r*.19,r*.088),mix(co,'fff5ca',.77),n=8,m=5)
def flower(center,r,petal='ffc32c',core='713021',yaw=0,n=12):
    p=V(center);rot=angle('Y',yaw)
    for i in range(n):
        a=i*2*pi/n
        q=rot@angle('Z',a)
        ball(p+q@(Y*.663*r),(.153*r,.41*r,.137*r),tint(petal,.94+.08*sin(i*3.71)),q,n=7,m=5)
    ball(p+rot@(Z*.097*r),(r*.432,r*.432,r*.276),core,rot,n=11,m=5)
    for i in range(9):ball(p+rot@V((.28*sin(i*.698),.28*cos(i*.698),.293))*r,r*.052,tint(core,1.58),n=5,m=4)
def shade(m,key,colors):
    # Local ambient and contact occlusion baked once per component. No SSAO,
    # shadow maps or additional per-frame lights are needed for this pass.
    from mathutils.bvhtree import BVHTree
    if key not in ('Visage','Mane','Jacket','Breeches','SleeveL','SleeveR','ShoeL','ShoeR','HandL','HandR'):return colors
    xyz=[v.co for v in m.vertices];faces=[p.vertices[:] for p in m.polygons]
    # Bake contact shadows across neighbouring parts, in a common bind space.
    # Avoid the eye patch and retain room for moving features.
    def add(other,dx,dy,dz):
        vv,ff,_,_=parts[other]
        base=len(xyz)
        xyz.extend([(x+dx,y-dz,z+dy) for x,y,z in vv])
        faces.extend([tuple(base+j for j in f) for f in ff])
    if key=='Visage':
        add("Mane",0,0,0)
        for side in (-1,1):
            add("BrowL" if side<0 else "BrowR",headunit*side*.38,headunit*.314,headunit*.763)
    if key=='Jacket':
        add("Visage",0,.844,.017)
        add("Mane",0,.844,.017)
        add("Breeches",0,0,0)
    if key=='Breeches':add('Jacket',0,0,0)
    bvh=BVHTree.FromPolygons(xyz,faces)
    rays=96 if key=='Visage' else (48 if key in ['Mane','Jacket'] else 16)
    sphere=[]
    for i in range(rays):
        b=1.-2.*(i+.5)/rays;t=2.39996323*i
        sphere.append(V((cos(t)*sqrt(1-b*b),sin(t)*sqrt(1-b*b),b)))
    distance=.169 if key in ['Jacket','Visage'] else .107
    result=[]
    for vert,c in zip(m.vertices,colors):
        n=vert.normal
        origin=vert.co+n*.0011
        shade=0.
        for vec in sphere:
            weight=n.dot(vec)
            if weight<.01:continue
            depth=bvh.ray_cast(origin,vec,distance)[3]
            if depth!=None:shade+=weight*(1.-depth/distance)**1.35
        shadow=min(.55,shade*(2.25 if key=="Visage" else 3.32)/rays)
        result.append(tuple(v*(1-shadow*w) for v,w in zip(c,[.861,1.025,1.09])))
    return result
def save(who):
    mat=bpy.data.materials.new('Pigment');mat.diffuse_color=(1,1,1,1)
    for key,(verts,faces,colors,flow) in parts.items():
        m=bpy.data.meshes.new(key);m.from_pydata(verts,[],faces);m.update()
        for p in m.polygons:p.use_smooth=True
        colors=shade(m,key,colors)
        if key=='Smile':
            uv=m.uv_layers.new(name="Lips")
            uv.data.foreach_set("uv",[v for loop in m.loops for v in (verts[loop.vertex_index][0]*5+.5,verts[loop.vertex_index][2]*3+.6)])
        if key in ['Mane','Plait','BrowL','BrowR']:
            uv=m.uv_layers.new(name="Strand")
            uv.data.foreach_set("uv",[v for loop in m.loops for v in flow[loop.vertex_index]])
        if key.startswith("Iris") or key.startswith("Lid"):
            w,h,tilt=eyeforms[key[-1]]
            uv=m.uv_layers.new(name="Lid")
            side=1 if key[-1]=='R' else -1
            def coords(i):
                a,_,b=verts[i]
                x=a*side/(headunit*w)
                # Godot flips the second UV component when importing glTF.
                return (x,1.-(b/headunit-tilt*x)/h)
            uv.data.foreach_set("uv",[v for loop in m.loops for v in coords(loop.vertex_index)])
        a=m.color_attributes.new(name='Enamel',type='BYTE_COLOR',domain='POINT')
        a.data.foreach_set('color_srgb',[x for c in colors for x in (*c,1.)])
        m.materials.append(mat)
        o=bpy.data.objects.new(key,m)
        bpy.context.collection.objects.link(o)
        if key=='Smile':
            o.shape_key_add(name="Basis")
            for label,positions in phonemes.items():
                assert len(positions)==len(m.vertices)
                block=o.shape_key_add(name=label,from_mix=False)
                block.data.foreach_set("co",[v for p in positions for v in p])
    print(who,len(parts),sum(len(v[0]) for v in parts.values()),'verts')
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,who+'.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_materials='EXPORT',export_morph=True,export_morph_normal=True,export_yup=True,export_cameras=False,export_lights=False)
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete()
    for coll in (bpy.data.meshes,bpy.data.materials):
        for it in list(coll):
            if not it.users:coll.remove(it)
# Identity colours follow the original game portraits.
people={
'clara':('ffbf95','a54920','90612c','fff1cd','316887','bb3c32','783c29',1.,1.),
'hattie':('eda579','9b4022','6c923e','bc3929','533d3b','b8773b','613329',1.18,1.13),
'ruby':('edab87','40252a','478c94','257d86','394f5f','8c4a2d','633627',1.06,1.04),
'finn':('c67e53','201827','753c21','ffbc23','253958','fff3d4','6b3940',.98,.967),
'mayor':('f4b790','d8d5cb','86422b','8e263c','51424a','cda044','452930',1.16,1.11),
'poppy':('995438','331b21','6c321e','ffca56','548851','edb126','a83631',.98,1.025),
'shopkeeper':('ffc29d','c44c1f','46893a','367f54','245544','ffebc1','7f432d',1.01,1.),
'crane':('e2a076','342028','417787','1c395e','24364c','e7eeed','362328',1.048,.99),
'rook':('edb48e','251b26','945e2c','473441','343346','ac2f27','4b2930',.966,.98)}
gold='efaf4c';cream='fff1ca';ink='28151c';white='fffbef';shoeink='301c25'
def soften(x,y):return exp(-x*x-y*y)
def face():
    part('Visage',headunit)
    # Continuous cranial, cheek, jaw, bridge and chin surface.
    jaw={'clara':.396,'crane':.521,'mayor':.455,'shopkeeper':.481,'hattie':.597,'ruby':.495,'poppy':.478,'rook':.352,'finn':.382}[who]
    profile=[(-1.003,.013,.028,.468),(-.957,.212,.356,.369),(-.861,jaw*.93,.617,.187),(-.695,.68 if man else .569,.754,.071),(-.492,.762 if man else .715,.826,.029),(-.288,.87 if man else .847,.902,-.016),(-.067,.926,.924,-.017),(.142,.94,.94,-.028),(.398,.944,.923,-.066),(.65,.863,.84,-.077),(.889,.687,.681,-.077),(1.064,.395,.464,-.087),(1.135,.015,.019,-.089)]
    def shape(a,t,p):
        x,y,z=p
        if z>0:
            s=smooth(0,.614,z)
            eye=soften((abs(x)-.362)/.27,(y-.026)/.182)
            nose=(.183 if man else .101)*soften(x/.128,(y+.108)/.321)+(.195 if who=='mayor' else (.16 if man else .132))*soften(x/.152,(y+.242)/.117)
            nose+=.084*soften((abs(x)-.096)/.061,(y+.292)/.056)
            nose+=.019*soften(x/.087,(y+.262)/.073)
            cheek=(.071 if man else .085)*soften((abs(x)-.464)/.286,(y+.29)/.167)
            cheek-=.024*soften((abs(x)-.364)/.093,(y+.496)/.105)
            cheek+=.041*soften((abs(x)-.353)/.312,(y-.281)/.144)
            if who in ('crane','mayor','hattie'):
                cheek-=.033*soften((abs(x)-.259+.423*(y+.425))/.041,(y+.45)/.134)
                cheek+=.042*soften((abs(x)-.417)/.27,(y+.164)/.074)
            if who=='mayor':cheek+=.063*soften((abs(x)-.451)/.235,(y+.568)/.189)
            pout=.074*soften(x/.293,(y+.516)/.176)+.068*soften(x/.281,(y+.814)/.099)
            # Sculpt a shallow oral recess beneath the teeth.
            pout-=.047*soften(x/.183,(y+.514)/.094)+.022*soften(x/.164,(y+.65)/.128)
            pout-=.022*soften(x/.197,(y+.663)/.034)
            pout+=.018*soften((abs(x)-.048)/.021,(y+.413)/.091)
            # Cupid bow, angled brow bone, nostril wings and the under-lip shelf.
            nose*=dict(crane=1.13,mayor=1.23,ruby=.87,poppy=1.08,rook=.89).get(who,1.)
            cheek+=.027*soften((abs(x)-.306)/.211,(y-.249-.099*abs(x))/.079)
            cheek-=.023*soften((abs(x)-.645)/.186,(y+.542)/.174)
            cheek+=.021*soften((abs(x)-.351)/.156,(y+.243)/.099)
            pout+=.023*soften(x/.223,(y+.825)/.094)
            p.z+=s*(nose+cheek+pout-.101*eye)
            if who in ['crane','mayor','hattie']:
                p.y-=.091*smooth(-.296,-.996,y)
                if who=='crane':p.x*=1.+.119*smooth(-.536,-.878,y)
            if who in ['clara','finn','rook']:p.x*=1.-.037*smooth(-.205,-.852,y)
            if who=='poppy':p.x*=1.+.075*smooth(-.037,-.6,y)
            if who=='shopkeeper':p.x*=1.+.061*smooth(-.064,-.6,y)
            if who=='rook':p.y-=.036*smooth(-.617,-.963,y)
            if who=='finn':p.x*=1.-.076*smooth(-.037,-.624,y)
            if who=='ruby':p.y-=.043*smooth(-.184,-.972,y)
            if who=='mayor':p.x*=1.+.104*smooth(-.092,-.493,y)
        return p
    def pigment(a,t,p):
        x,y,z=p
        face=max(0,cos(a))
        shade=1.-.211*smooth(.317,.82,y)-.143*smooth(-.536,-.952,y)-.181*(1.-face)
        shade-=.122*smooth(.15,.64,y) if who in ['clara','finn','hattie'] else 0.
        shade-=.111*soften((abs(x)-.412)/.235,(y-.234)/.093)
        shade-=.189*soften((abs(x)-.446)/.219,(y+.15)/.068)
        c=tint(skin,shade)
        cheek=soften((abs(x)-.513)/.202,(y+.289)/.159)
        socket=soften((abs(x)-.367)/.248,(y-.06)/.211)
        nose=soften(x/.119,(y+.306)/.106)
        c=mix(c,'dd5547',(.453*cheek+.237*nose)*face)
        c=mix(c,'c74e46',.186*face*soften((abs(x)-.236)/.41,(y+.299)/.112))
        c=mix(c,'ffdaa9',face*.167*soften((abs(x)-.403)/.145,(y+.191)/.044))
        c=mix(c,'923837',face*.18*soften((abs(x)-.364)/.226,(y-.219)/.046))
        c=mix(c,'8d3231',face*(.234*soften((abs(x)-.352)/.087,(y+.49)/.077)+.121*soften((abs(x)-.132)/.033,(y+.304)/.038)))
        c=mix(c,'fff2c6',face*.222*soften(x/.063,(y+.222)/.036))
        if who in ['mayor','crane']:
            for j in range(2):
                c=mix(c,'a4563f',.263*soften(x/.491,(y-.444-.09*j-.038*sin(x*5+.6*j))/.024)*face)
            c=mix(c,'913b2a',.273*soften((abs(x)-.275+.397*(y+.433))/.031,(y+.43)/.132)*face)
        c=mix(c,'a24639',.363*socket*face)
        c=mix(c,'942921',face*(.45*soften(x/.128,(y+.328)/.036)+.19*soften(x/.205,(y+.67)/.045)))
        if who in ['crane','mayor','hattie']:
            c=mix(c,'983d28',face*(.175*soften((abs(x)-.412)/.223,(y+.168+.649*(abs(x)-.412)**2)/.029)+.17*soften((abs(x)-.365)/.042,(y+.501)/.097)))
        if who=='crane':c=mix(c,'403139',.455*smooth(-.413,-.795,y)*smooth(.24,.45,abs(x)+.529*abs(y+.33)))
        return c
    loft(profile,pigment,140,8,shape)
    def depth_at(x,y):
        # Evaluate the sculpt at any point for surface-mounted details.
        lo,hi=0.,1.
        for j in range(15):
            mid=(lo+hi)*.5
            v=spline([V(e) for e in profile],mid)
            if v.x<y:lo=mid
            else:hi=mid
        return shape(0,0,V((x,y,v.w+v.z*sqrt(max(.001,1-(x/v.y)**2))))).z
    for s in (-1,1):
        # Ears with recessed concha and curved inner cartilage
        ball((1.015*s,-.169,.151),(.169,.234,.109),mix(skin,'e4806b',.157),angle('Z',-.257*s),16,10)
        ball((1.049*s,-.146,.24),(.092,.135,.031),mix(skin,'be5141',.47),angle('Z',-.27*s))
        tube([(1.022*s,-.232,.271),(.996*s,-.146,.279),(1.069*s,-.073,.277),(1.107*s,-.127,.254)],[.014,.028,.021,.004],skin,7,3)
        if not man:
            pendant((1.052*s,-.375,.211),.059,cream if who=='shopkeeper' else gold)
            if who in ['rook','clara','shopkeeper']:
                loop((1.055*s,-.428,.21),.041,.079,.011,gold,True,-.011*s,n=14)
                pendant((1.052*s,-.514,.212),.042,'d2e8de')
        ball((s*.086,-.319,depth_at(s*.086,-.319)),(.033,.014,.017),mix(skin,'55211f',.772),angle('Z',-.179*s),11,7)
        if who in ('clara','ruby','shopkeeper','rook'):
            for j in range(21):
                x=s*R(.198,.546);y=R(-.353,-.208)+.088*(abs(x)-.29)
                r=R(.005,.014)
                z=depth_at(x,y)
                part('Beauty',headunit)
                ball((x,y,z+.008),(r,r*.888,r*.821),mix(skin,'80311c',R(.204,.429)),n=7,m=4)
                part('Visage',headunit)
        if man:
            for j in range(2 if who in ('mayor','crane') else 1):
                tube([(s*.51,-.153-j*.035,.756),(s*.595,-.139-j*.036,.691),(s*.646,-.101-j*.049,.635)],[.001,.008,.001],tint(skin,.774),5,3)
        if who in ('crane','mayor'):
            for j in range(3):
                x0=.59+j*.009
                path=[]
                for u in range(6):
                    x=x0+.024*u
                    y=-.052-j*.043+u*(.012-.012*j)
                    path.append((x*s,y,depth_at(x,y)+.002))
                tube(path,[.001,.004,.004,.004,.003,.0001],tint(skin,.899),5)
        eyeside(s)
    brow=mix(hair,'371c1a',.229 if who=='mayor' else .411)
    for s in (-1,1):
        part('Brow'+('L' if s<0 else 'R'),headunit,(.38*s,.314,.763))
        tube([(s*.115,.279,.916),(s*.224,.342,.915),(s*.39,.374,.849),(s*.558,.342,.746),(s*.68,.255,.604)],[.021,.052 if man else .04,.061 if man else .046,.041,.003],brow,10,4,flat=.78)
        for strand in range(4):
            q=strand*.012
            tube([(s*.123,.259+q,.938),(s*.214,.308+q*1.6,.951),(s*.331,.353+q*1.35,.916),(s*.425,.364+q,.874),(s*.529,.332+q,.78)],[.001,.006,.005,.004,.001],tint(brow,1.05+.141*strand),6,3)
    mouth()
    if who=='poppy':glasses()
def eyeside(s):
    name='L' if s<0 else 'R'
    part('Lid'+name,headunit,(s*.365,.008,.824))
    # Almond lids and corneal dome, the iris follows the curvature of the white.
    w={'crane':.226,'hattie':.228,'ruby':.251,'clara':.263,'finn':.253,'mayor':.231,'shopkeeper':.248}.get(who,.261)
    h={'crane':.139,'hattie':.153,'clara':.201,'finn':.191,'ruby':.174,'shopkeeper':.178}.get(who,.208)
    if who=='mayor':h=.158
    if who=='poppy':w=.263
    if who=='rook':w=.286;h=.184
    eyeforms[name]=(w,h,.061 if who=='rook' else .019)
    def ep(a,b,extra=0):
        xx=.365+w*a; yy=.008+h*b+(.061 if who=="rook" else .019)*a
        z=.871-.497*(xx*xx-.133)-.017*b+.097*(1-a*a-b*b)
        return V((s*xx,yy,z+extra))
    def disk(u,v,r,ex,c,n=26,d=5):
        def fn(a,t):
            x=u+t*r*sin(a)*h/w;y=v+t*r*cos(a)
            return ep(x,y,ex),c(a,t) if callable(c) else c
        sheet(n,d,fn,swap=s<0)
    def eye(a,t):
        x=t*sin(a);y=t*cos(a)*(1.-.125*x*x)
        base=mix('fffdf6','bb7d72',sat(.164*y+.385*t*t+.202*max(.0,y)))
        base=mix(base,'614251',.383*smooth(.238,.989,y))
        return ep(x,y),base
    sheet(36,7,eye,swap=s<0)
    def grain(a,t):
        g=.65+.35*sin(a*13)*cos(3*a)
        base=mix(tint(iris,.456),tint(iris,1.618),sat(.42-.54*cos(a)+g*.247))
        base=mix(base,'251629',.541*smooth(-.145,.738,cos(a)))
        base=mix(base,'fcce70',.24*smooth(.582,.794,t)*(1-smooth(.794,.91,t))*max(0.,-cos(a)))
        return mix(base,'211421',smooth(.782,.994,t))
    # Each eye has a curved, independent iris, plus a curved lash edge
    # for closed eyes so the cornea stays entirely behind the eyelid.
    anchor=(s*.365,.008,.824)
    part('Iris'+name,headunit,anchor)
    disk(-.107,.046,.862,.015,grain,52,10)
    # A thin radial sunburst with a cool reflected crescent at the base.
    def ring(a,t):
        r=.572+t*.246
        co=mix(iris,'563348',.223+.67*max(0.,cos(a)))
        co=mix(co,'ffd988',.312*max(0.,-cos(a)))
        return ep(-.107+r*sin(a)*h/w,.046+r*cos(a),.018),tint(co,.847+.12*sin(23*a)+.135*sin(31*a+t*.59)+.129*sin(17*a))
    sheet(82,3,ring,swap=s<0)
    disk(-.107,.084,.589,.023,'201426',34)
    disk(-.109-s*.196,.396,.177,.036,'ffffff',18,3)
    disk(-.086+s*.244,-.269,.079,.031,'fdfaf5',11,2)
    disk(-.086-s*.413,.195,.065,.037,'f5ffff',10,2)
    part('Shut'+name,headunit,anchor)
    lid=[ep(x,.031-.24*x*x,.013) for x in [j/10 for j in range(-10,11)]]
    tube(lid,[.004+.019*sin(i*pi/20)**.65 for i in range(21)],ink,9)
    if not man:
        for i in range(3):
            u=.67+i*.13
            tube([ep(u,.031-.24*u*u,.028),ep(u+.13,.015-.24*u*u,.086),ep(u+.239,.133-.24*u*u,.151)],[.016,.009,.001],ink,7,2)
    part('Lid'+name,headunit,anchor)
    for j in [-1,1]:
        pts=[ep(-cos(i*pi/16),j*sin(i*pi/16)*(1.-.125*cos(i*pi/16)**2),.014) for i in range(17)]
        # A soft rolled lower lid, raised crease, lash bed and tear edge.
        fold=[p+V((.004*s,.024*j,-.005)) for p in pts]
        tube(fold,[.003+(.016 if j<0 else .032)*sin(i*pi/16) for i in range(17)],mix(skin,'c07055',.233 if j<0 else .427),10)
        if j>0:
            secondary=[p+V((.002*s,.043*sin(i*pi/16),-.006)) for i,p in enumerate(fold)]
            tube(secondary,[.0007+.007*sin(i*pi/16) for i in range(17)],tint(skin,.767),8)
        radii=[.003+(.006 if j<0 else .022)*(sin(i*pi/16)**.64) for i in range(17)]
        tube(pts,radii,tint(skin,.693) if j<0 else ink,8)
    if not man:
        for i in range(5):
            a=.494+i*.095
            tube([ep(a,sqrt(1-a*a)*.932,.015),ep(a+.226,sqrt(1-a*a)*1.054,.061),ep(a+.391,sqrt(1-a*a)*1.134,.124)],[.019,.016,.001],ink,7,2)
def mouth():
    # One surface with identical topology for every sound or expression.
    # Shape keys are relative to the resting smile. Conform the entire lip
    # and the gum line to this character's chin as it opens and closes.
    global phonemes
    phonemes={}
    rose=mix(skin,'85222d',.819 if not man else .604)
    low=mix(skin,'ee5457',.737 if not man else .461)
    for name,r,lift,gap,teeth,purse in [
        ('Rest',.293,.043,.019,.032,0.),('Grin',.366,.091,.224,.36,0.),
        ('Oh',.131,.013,.234,.017,.044),('Worry',.229,-.072,.026,.057,.003),
        ('Talk',.239,.009,.118,.315,.014),('Beam',.331,.072,.097,.873,.0)]:
        r*={'crane':.943,'shopkeeper':.956,'poppy':1.074,'hattie':1.031,'mayor':.96,'finn':.94}.get(who,1.)
        gap*=.871 if who in ['crane','shopkeeper','mayor'] else (.977 if who=='clara' else 1.)
        part(name,headunit)
        def boundary(t):
            f=2*t-1.
            b=max(.0,1.-f*f)**.775
            peak=.018*exp(-((abs(f)-.236)*4)**2)*b
            arc=lift*(f*f+{'rook':.221,'crane':-.17,'clara':.112,'shopkeeper':-.09}.get(who,.046)*f)
            top=-.519+peak*.643+arc
            if name=='Oh':top+=b*.047
            if name=='Talk':top+=b*.018
            return r*f,top,top-gap*b-.01*b,b
        def at(x,y,z):
            # Curved dental arch sits directly in the smile, with a slight
            # projecting edge on the lips. Compensate for heavier male chins.
            q=1 if not man else (1.048 if who=='ruby' else 1.029)
            h=y+.518
            depth=.917-.841*x*x+.195*h-.649*h*h+.022*smooth(-.11,-.246,h)
            depth+=.009*smooth(-.097,-.268,h)+purse*(1.-(x/r)**2)
            return V((x,q*y,depth+z))
        def inside(t,v):
            x,a,b,j=boundary(t)
            c=mix('391320','9b353e',.541*pow(1.-v,3))
            return at(x,b+(a-b)*v,.014),c
        sheet(30,8,inside,closed=False)
        def tongue(t,v):
            x,a,b,j=boundary(t*.674+.163)
            return at(x,b+(a-b)*.307*(sin(pi*t)**.77)*v,.0235),mix('8c2c38','f4807d',v)
        sheet(16,3,tongue,closed=False)
        def enamel(t,v):
            x,a,b,j=boundary(t*.86+.07)
            y=a-teeth*(a-b)*(.976+.024*cos(26.*t))*(1.-v)
            lum=1.-.093*(.5+.5*cos(t*8.*pi))**9*(1-v)
            return at(x,y,.024),tint(mix('fffef4','bc7b69',v*v*.524+.491*(1-j)),lum)
        sheet(36,5,enamel,closed=False)
        for side in (-1,1):
            def lip(t,v):
                x,a,b,j=boundary(t)
                base=a if side>0 else b
                depth=.031+.022*sin(pi*v)*j-.051*pow(v,3.)
                y=base+side*((v-.09)*(.058 if side==1 else .068)*j+.002*v)
                c=mix(rose if side>0 else low,skin,pow(v,2.4))
                return at(x,y,depth),tint(c,.73+.257*sin(v*pi)+.171*v)
            sheet(32,8,lip,swap=side<0,closed=False)
        def shine(t,v):
            x,a,b,j=boundary(.257+.342*t)
            return at(x,b-.019-.007*v*sin(pi*t),.054),mix(low,'ffdfc8',.392*sin(t*pi))
        sheet(14,2,shine,closed=False)
        if name!='Rest':
            phonemes[name]=parts.pop(name)[0]
    parts['Smile']=parts.pop('Rest')

def glasses():
    part('Visage',headunit)
    for s in [-1,1]:
        loop((.391*s,.002,1.031),.326,.296,.034,'ac2831',tilt=-s*.136,power=.91)
        tube([(.706*s,.088,.901),(.828*s,.086,.583),(.947*s,.025,.084)],.026,'c12f38')
        pendant((.698*s,.112,.933),.047,gold)
    tube([(-.092,.039,1.092),(0,.078,1.128),(.092,.039,1.092)],.022,'b92b29',8,3)
def lock(points,width,c,depth=.68,detail=1):
    tube(points,width,c,18 if detail else 12,5 if detail else 4,depth,1.)
    if detail:
        path=[V(v) for v in points]
        shift=[V((v.x*.372,.125,v.z*.74+.38)).normalized()*max(.001,r) for v,r in zip(path,width)]
        for i in [-1,1]:
            pts=[v+u*depth*.879+X*r*i*.362 for u,v,r in zip(shift,path,width)]
            tube(pts,[.046*w for w in width],tint(c,1.35 if i<0 else .719),5,3)
def headwear():
    part('Mane',headunit)
    # A full hair cap with a higher hairline in front.
    def scalp(a,t):
        side=cos(a)
        crown=1.268+(.16 if who=='poppy' else 0)
        base=-.798+1.316*smooth(-.32,.951,side)+.035*sin(6*a)
        u=acos((base-.15)/(crown-.15))*(1-t)
        g=(1.+.014*cos(21*a+u*1.52))*sin(u)
        return (1.017*g*sin(a),.15+(crown-.15)*cos(u),1.062*g*cos(a)-.105),tint(hair,.584+.381*t+.059*sin(26*a+u*1.52))
    cap=len(mesh[0])
    sheet(84,19,scalp)
    for j in range(20):
        for i in range(84):
            theta=2*pi*i*4/84+j*.093
            mesh[3][cap+j*84+i]=(cos(theta),sin(theta))
    for s in [-1,1]:
        for i in range(4):
            q=.573*i
            lock([(s*.36,1.011,-.51),(s*(.811-.051*i),.578,.292-q*.51),(s*(.96-.087*i),.046,.241-q*.55),(s*(.89-.121*i),-.344,.065-q*.46),(s*(.671-.086*i),-.68,-.276-.25*q)], [.13,.25,.191,.197,.025],tint(hair,.762+.064*i),.869,0)
    if who=='poppy':
        for j in range(4):
            for i in range(13-j*2):
                a=(i+.55*j)*2*pi/(13-2*j)
                d=.989-.052*j*j
                x=d*sin(a);z=d*cos(a)-.229
                y=-.276+.49*j+.101*cos(i*1.96)+1.062*max(0,cos(a))**1.74*(1.-j/3.)
                if y<.64 and z>.189 and abs(x)<.79:y+=.221
                ball((x,y,z),R(.286,.417),tint(hair,R(.792,1.25)),n=11,m=7)
                for k in range(3):
                    a2=k*2.094+i*.23
                    p=V((x,y,z))+V((sin(a)*.282+.146*cos(a2),.148*sin(a2),cos(a)*.266))
                    pts=[p+V((sin(t*.753),cos(t*.753),.061*t))*(.145-.009*t) for t in range(9)]
                    tube(pts,[.082,.083,.073,.068,.063,.071,.061,.049,.008],tint(hair,R(.893,1.337)),8,2,.924,1.)
        flower((.764,.985,.796),.435,'ffc12d','7e4024',.292,16)
        flower((-.793,.762,.757),.212,white,gold,-.226,10)
        flower((-.556,1.184,.728),.148,white,gold,-.221,11)
        flower((.427,1.403,.659),.149,white,gold,.12,10)
        return
    if who=='ruby':
        for i in range(15):
            a=2*pi*i/15
            p=V((.802*sin(a),.746+.258*cos(2*a),.491*cos(a)))
            d=V((cos(a),0,-sin(a)))
            u=V((sin(a),0,cos(a)))
            lock([p-.29*Y,p+.234*u+d*.184,p+.318*Y+.241*u,p+.135*Y+.475*u-.169*d,p+.202*Y+.53*u+.065*d],[.163,.251,.281,.119,.007],tint(hair,R(.857,1.29)),.946)
        loop((0,.533,-.035),.934,.877,.132,'b0341c',False,tilt=.131,n=38)
        for i in [-1,0,1]:
            lock([(.306*i,1.24,.429),(.411*i+.226,.901,.845),(.401*i+.037,.687,.941),(.407*i-.132,.766,.908)], [.106,.182,.098,.006],tint(hair,1.16))
        tube([(-1.031,-.018,.341),(-1.22,.911,.685)],.051,'f4b745')
        tube([(-1.213,.856,.665),(-1.244,1.043,.739)],.054,'ce655b')
        tube([(-1.199,.789,.641),(-1.216,.882,.672)],.058,'b7cbcd')
        return
    if who in ('clara','finn','rook','shopkeeper'):
        # Long asymmetric side part, split into softly ridged locks.
        for s in [-1,1]:
            for i in range(4):
                width=1.-.097*i
                partx=-.225 if who!='rook' else .17
                pts=[(partx,.996+.044*i,.457-.074*i),(partx+s*.345,.819+.061*i,.763-.069*i),(s*(.59+.038*i),.534+.112*i,.755-i*.087),(s*(.848+.041*i),.325+.096*i,.478-.091*i),(s*(.954+.038*i),.214+.113*i,.123-.063*i)]
                lock(pts,[.053,.189*width,.194*width,.153*width,.011],tint(hair,1.169-.088*i))
            if who in ['clara','rook','shopkeeper','finn']:
                for i in range(3 if who=='clara' else 2):
                    q=.041*i
                    end=-.575+.184*i
                    lock([(.701*s,.489,.59),((.852+q)*s,.283,.479),((.989+q)*s,.017,.369),((.894+q)*s,-.198,.407),((.935+q)*s,end+.103,.417),((1.001+q)*s,end-.018,.436),((.953+q)*s,end-.104,.54)],[.034,.061,.056,.043,.034,.022,.002],tint(hair,1.008+.097*i),.573)
            if who in ['clara','shopkeeper','finn','rook']:
                # Fine loose curls near the temples and ears.
                for j in range(5):
                    a=j/5
                    lock([(.557*s,.619,.836),((.729+.073*a)*s,.42,.711),((.788+.069*a)*s,.343,.654),((.817+.055*a)*s,.146,.614),((.781+.141*a)*s,-.039-.137*a,.598),((.905+.035*a)*s,-.154-.164*a,.508)],[.004,.016,.018,.012,.007,.0008],tint(hair,1.357-a*.421),.72)
            if who in ['clara','rook']:
                lock([(.718*s,.438,.45),(.85*s,.252,.493),(.89*s,-.013,.418),(.804*s,-.236,.368),(.863*s,-.446,.351),(.977*s,-.514,.452),(.945*s,-.687,.433),(.879*s,-.634,.471)],[.108,.164,.114,.098,.083,.067,.041,.002],tint(hair,1.139),.746)
            if who=='rook':
                for i in range(3):
                    lock([(s*.886,.385,.276-i*.222),(s*.925,-.39,.206-i*.229),(s*.862,-.982,.143-i*.231),(s*(.742+.134*i),-1.42,.197-.19*i)],[.154,.193,.162,.024],tint(hair,1.-.096*i))
            if who=='finn':
                pendant((s*.922,-.371,.188),.091,gold)
                loop((s*.957,-.436,.119),.095,.141,.015,gold)
        if who=='shopkeeper':
            for j in range(10):
                a=j*2*pi/10
                lock([(.12*sin(a),1.041,-.391),(.368*sin(a),1.254,-.33+.31*cos(a)),(.417*sin(a),1.492,-.263+.354*cos(a)),(.196*sin(a),1.729,-.254+.183*cos(a)),(.0,1.735,-.26)],[.12,.167,.177,.147,.079],tint(hair,R(.834,1.198)),.936)
            tube([(-.489,1.12,-.391),(.764,1.674,-.276)],.043,'bf7d33')
            pendant((.76,1.679,-.281),.081,gold)
        if who in ('clara','finn'):
            # Secondary motion pivot where the plait meets the nape.
            base=(.42,-.183,-.652) if who=='clara' else (0,.298,-.864)
            part('Plait',headunit,base)
            p=V(base)
            if who=='clara':
                for i in range(7):
                    a=p+V((.123*(1-exp(-i))+.069*cos(i*pi),-.176*i,-.083*i))
                    r=.246-i*.018
                    ball(a,(r*.914,r*1.37,r),tint(hair,.928+.081*sin(i*1.97)),angle('Z',.537*cos(i*pi)))
                    tube([a+V((.91*cos(i*pi),.722,.2))*r,a+V((.756*cos(i*pi),0,.678))*r,a+V((-.592*cos(i*pi),-.513,.692))*r],[.017,.041,.009],tint(hair,1.323),7,3)
                loop((.54,-1.343,-1.183),.113,.116,.052,trim,False)
            else:
                for i in range(7):
                    a=i*.898
                    lock([p,p+V((.204*sin(a),.174,-.372)),p+V((.286*sin(a),-.786,-.656+.23*cos(a))),p+V((.321*sin(a),-1.751,-.927+.29*cos(a))),p+V((.489*sin(a),-1.864,-1.148+.34*cos(a)))],[.082,.213,.178,.134,.009],tint(hair,.996+.147*cos(a)))
    else:
        for i in range(6):
            a=i/5.
            lock([(.529-.269*a,.52+.167*a,.785-.127*a),(.152-.348*a,.75+.291*a,.854-.136*a),(-.561,.693+.445*a,.684-.216*a),(-.853-.086*a,.399+.315*a,.491-.316*a),(-1.01,.066+.226*a,.178-.287*a),(-1.11,.02+.11*a,.029-.217*a)],[.031,.153,.197,.154,.094,.008],tint(hair,.928+.177*cos(a*7.)))
            lock([(.251+.079*a,.578+.237*a,.799-.121*a),(.626,.793+.111*a,.661-.224*a),(.91,.408+.231*a,.468-.236*a),(.996,.18+.084*a,.181-.261*a),(1.132,.047,.061-.269*a)],[.048,.163,.136,.096,.008],tint(hair,.826+.237*sin(a*7)))
        if who=='crane':
            for j in range(7):
                u=j/6.
                lock([(-.584+.096*u,.614,.699-.038*u),(-.376+.606*u,1.119+.174*u,.811-.162*u),(.08+.63*u,1.378-.258*u,.247),(.301+.496*u,1.139-.298*u,-.306)],[.034,.235,.232,.057],tint(hair,1.243-.307*u),.869)
            for s in [-1,1]:
                for j in range(4):lock([(s*.767,.317,.529-j*.109),(s*.957,.256,.328-j*.089),(s*.926,.04,.166-j*.063)],[.018,.059,.006],'756761')
        if who=='mayor':
            for s in [-1,1]:
                for j in range(4):
                    d=.215*j
                    lock([(.944*s,.093,.233-d),(.987*s,-.177,.056-d),(.903*s,-.319,-.184-d),(.937*s,-.368,-.353-d)],[.068,.106,.094,.009],tint(hair,1.05-.036*j))
        if who in ['hattie','mayor']:
            if who=='hattie':
                for i in range(-9,10):
                    a=i*.159;u=sin(a)
                    lock([(.913*u,-.228-.466*(1.-abs(u))**2,.799*cos(a)-.014),(.838*u,-.827+.34*abs(u),.741*cos(a)+.059),(.66*u,-.957+.211*abs(u),.771*cos(a)+.042),(.511*u,-1.126+.21*abs(u),.681*cos(a)+.028)],[.095,.166,.142,.017],tint(hair,R(.782,1.209)),.896)
            for s in [-1,1]:
                for j in range(4):
                    lock([(s*.035,-.431+.022*j,1.014),(s*.156,-.399+.019*j,1.016),(s*.344,-.44+.029*j,.942),(s*.534,-.389+.031*j,.779),(s*.582,-.281+.047*j,.741)],[.069,.075,.069,.048,.006],tint(hair,.819+.087*j),1.)
    part('Mane',headunit)
    if who in ['clara','hattie','finn']:
        # Tuck the crown inside the brim, including the back locks.
        for i,(x,nz,y) in enumerate(mesh[0]):
            # Vertices in the buffer are already in metres.
            brimline=.61*headunit+x*(.085 if who!='hattie' else -.081)-nz*.146
            q=smooth(brimline-.118*headunit,brimline+.067*headunit,y)
            mesh[0][i]=(x*(1.-.17*q),nz*(1.-.178*q),y*(1.-.067*q))
        western=who=='hattie'
        rain=who=='finn'
        straw='eca643' if who=='clara' else ('ad6e35' if western else 'ffb91e')
        brim=1.359 if rain else (1.636 if western else 1.531)
        def curvehat(a,t,p):
            p.y+=p.x*(.085 if not western else -.081)+p.z*.146+(.136 if western else .018)*p.x*p.x
            return p
        def hcolor(a,t,p):
            return tint(straw,.811+.179*smooth(.0,.229,t)+.056*sin(t*92)+.023*cos(24*a+12*t))
        loft([(.568,.01,.01),(.562,brim-.042,brim*.855),(.59,brim,brim*.862),(.624,brim-.069,brim*.835),(.655,1.138,1.184),(.815,1.091,1.162),(1.074,1.031,1.081),(1.29,.87,.866),(1.411,.649,.699),(1.462,.011,.01)],hcolor,46,3,curvehat)
        rim=[curvehat(a,0,V((brim*sin(a),.586,brim*.861*cos(a)))) for a in [i*2*pi/52 for i in range(53)]]
        tube(rim,.027,tint(straw,.766),6)
        # A return seam under the brim, with a second contrasting binding.
        for j in range(2):
            piping=[curvehat(a,0,V(((brim-.029-j*.035)*sin(a),.619+j*.011,(brim-.029-j*.035)*.86*cos(a)))) for a in [i*2*pi/72 for i in range(73)]]
            tube(piping,.012 if j==0 else .008,cream if not western else 'e6ad65',6)
        if rain:
            seam=[curvehat(a,0,V((1.121*sin(a),.735,1.198*cos(a)))) for a in [i*pi/32 for i in range(65)]]
            tube(seam,.061,'2c5a70',8)
            # Enamel droplet on Mira's rain hat.
            ball((-.583,.971,1.016),(.148,.147,.079),'ac621f',angle('Y',-.412),20,9)
            ball((-.607,.973,1.057),(.122,.122,.082),'fff0ac',angle('Y',-.412),20,9)
            tube([(-.63,1.068,1.125),(-.643,.975,1.122),(-.65,.929,1.121),(-.65,.904,1.122)],[.001,.053,.05,.002],'266d96',11,4)
        if not rain:
            # Braided edge and two rows of saddle stitching on the hatband.
            for row in [0,1]:
                path=[]
                for i in range(97):
                    a=i*pi/48
                    p=V(((1.16-.06*row)*sin(a),.695+.152*row,(1.227-.052*row)*cos(a)))
                    path.append(curvehat(a,0,p))
                tube(path,.009,'f9c267' if not western else 'dd9a53',6)
            ribbon='b43725' if not western else '6b3b27'
            loft([(.673,1.156,1.212),(.74,1.133,1.206),(.869,1.091,1.165)],ribbon,42,2,curvehat)
            if western:
                tube([(-.891,.922,.636),(-1.167,1.367,.351),(-1.461,1.642,.186)],[.044,.149,.007],'553328',9,5,.296)
                tube([(-.898,.908,.696),(-1.17,1.367,.407),(-1.443,1.628,.221)],.014,cream,6,3)
            else:
                for j in range(2):
                    tube([(-.885,.867,.903),(-.926-.159*j,1.027+.069*j,.797),(-.947-.219*j,1.259-.162*j,.719)],[.002,.087,.001],['669750','9eaf35'][j],9,4,.593)
                flower((-.855,.858,.886),.317,'ffca32','733208',-.461)
                flower((-.593,.856,1.106),.116,'fff8dc','fabe38',-.293,8)
                flower((-1.043,.739,.725),.138,'ffe3cc','be7233',-.681,8)
    if who=='hattie':
        # Brass acorn clasp on the felt band.
        ball((-.791,.935,.906),(.136,.17,.073),'f5ac51',angle('Y',-.51),16,10)
        tube([(-.902,.953,.884),(-.811,1.008,.965),(-.728,.977,1.027)],.031,'764025',8,3)
    if who=='rook':
        loft([(.444,.989,.935,-.096),(.483,1.06,1.002,-.096),(.735,.978,.908,-.092),(1.088,.726,.701,-.081),(1.284,.491,.397,-.071),(1.347,.003,.003)],'472934',34,3)
        loop((0,.564,-.036),1.032,.946,.085,'261c29',False)
        for s in [-1,1]:
            ball((s*.424,.774,.797),(.379,.357,.132),'684332',angle('Y',s*.294))
            loop((s*.424,.782,.926),.346,.313,.048,gold,True,-.114*s)
            ball((.424*s,.782,.935),(.324,.302,.115),'354654',angle('Y',s*.304))
            tube([(.424*s-.15,.89,1.038),(.424*s-.025,.991,1.022),(.424*s+.126,.962,.979)],[.009,.034,.002],'8bb7c8',6,3)
def wardrobe():
    lady=not man
    p=bodywidth
    over=who in ['clara','poppy','shopkeeper']
    coat=who in ['crane','mayor','rook','finn']
    part('Jacket')
    # Slightly tucked front with shoulder and back volume.
    w=.222*p
    def woven(a,t,v):
        c=shirt
        if who=='hattie':
            check=1. if cos(a*12.)>.251 else .72
            weft=1. if cos(v.y*48)>.05 else .83
            c=tint(c,check*weft)
        if who=='finn' and abs(sin(a))<.393 and cos(a)>.1:c=pants
        if who=='crane' and abs(sin(a))<.27+.193*t and cos(a)>.1:c='f4ece2'
        if who=='mayor' and abs(sin(a))<.317 and cos(a)>.1:c='d7aa53'
        return tint(c,.789+.16*t+.12*sin(2.62*t)+.024*sin(a*22.+t*9.))
    loft([(.023,.16*p,.123),(.046,w,.155),(.102,w*.934,.153),(.174,w*.814 if lady else w*.961,.124 if lady else .163),(.314,w*.826 if lady else w,.136 if lady else .17),(.405,w*.95,.166,.014),(.473,w*.938,.151,.006),(.526,w*1.012,.121),(.566,w*.739,.108),(.586,.103,.086),(.579,.04,.04)],woven,32,3)
    loft([(.436,.106,.08),(.575,.083,.073),(.596,.073,.068),(.689,.079,.075),(.786,.112,.102)],lambda a,t,q:tint(skin,1-.34*t),18,2)
    if over:
        apron=pants if who!='shopkeeper' else trim
        def bib(u,t):
            x=(u-.5)*(.292-.061*t)
            d=spline([.158,.148,.141,.154,.181,.17],t)
            return (x,.093+t*.371,d*sqrt(1-.79*(x/w)**2)+.012),tint(apron,.84+.142*t)
        sheet(14,15,bib,closed=False)
        for side in (-1,1):
            strap=[(.102*side,.453,.159),(.146*side,.535,.096),(.142*side,.564,-.009),(.132*side,.491,-.112),(.03*side,.28,-.143),(-.097*side,.114,-.129)]
            tube(strap,.034,apron,14,4,.392,0,Z)
            # Contrast topstitching and brass overall clips.
            seam=tint(apron,1.388) if who!='shopkeeper' else 'cd8555'
            for edge in [-1,1]:
                tube([((.102+edge*.024)*side,.451,.17),((.146+edge*.024)*side,.535,.106),((.142+edge*.024)*side,.576,-.009),((.132+edge*.024)*side,.493,-.124)],.00195,seam,6,6)
            loop((side*.11,.466,.163),.03,.024,.0043,gold,True,-side*.006,power=.532,n=18)
            pendant((side*.101,.441,.168),.014,gold)
            tube([(.094*side,.211,.145),(.089*side,.329,.152),(.099*side,.414,.166)],.0035,tint(apron,1.411),5,3)
        tube([(-.077,.332,.164),(0,.311,.181),(.078,.332,.164)],.0052,tint(apron,1.39),6,4)
        if who!='clara':
            loft([(-.267,.265,.199,.009),(-.259,.286,.206,.009),(-.218,.278,.205,.009),(.005,.235,.191),(.126,.212,.167)],lambda a,t,q:tint(apron,.957+.063*cos(a*14.)),32,2)
            loop((0,-.224,.01),.28,.205,.009,shirt,False)
            # Ribbon around the waist and a tied sash at the back. The
            # skirt and all its trim flex together over the knees.
            sash='f6b337' if who=='poppy' else 'cd6234'
            loft([(.079,.213,.174),(.086,.221,.184),(.118,.218,.178),(.131,.212,.174)],sash,32,1)
            for h in [.087,.118]:loop((0,h,0),.219,.181,.003,gold,False,n=28)
            for s in [-1,1]:
                tube([(.005*s,.104,-.184),(.078*s,.132,-.194),(.112*s,.104,-.189),(.108*s,.077,-.192),(.019*s,.097,-.186)],.021,sash,10,3,.52)
                tube([(.012*s,.106,-.188),(.059*s,.004,-.212),(.071*s,-.067,-.205),(.11*s,-.104,-.199)],[.018,.025,.02,.025],sash,8,2,.341)
            ball((0,.097,-.192),(.033,.035,.029),sash)
            # Piped patch pocket and embroidered motif.
            def pocket(u,v):
                x=.108+(u-.5)*(.111+.021*v)
                y=-.136+.128*v+.023*sin(pi*u)*(v-1)
                z=.215*sqrt(1-.917*(x/.264)**2)+.012-.024*v
                return (x,y,z),tint(apron,.89+.107*v)
            sheet(9,8,pocket,closed=False)
            for v in [.88,1.]:tube([pocket(i/10,v)[0] for i in range(11)],.0045,sash,7,2)
            flower((.095,-.074,.211),.024,'fff3b3' if who=='poppy' else 'd24834','cc6d22',.0,7)
        if who=='clara':
            flower((.056,.367,.194),.028,'ffcc3c','823122',0,11)
            tube([(.057,.357,.191),(.053,.342,.191),(.046,.314,.181)],.0032,'72972c')
            ball((.037,.342,.191),(.014,.007,.004),'92ad40',angle('Z',-.377))
        if who=='shopkeeper':
            for j in range(3):
                tube([(-.03+j*.031,.319,.189),(-.043+j*.037,.381,.201),(-.039+j*.04,.418-.009*j,.202)],.003,'8b6735')
                for i in range(4):
                    ball((-.039+j*.04+.005*cos(i*pi),.42-.009*(j+i),.203),(.006,.011,.005),'ed9a2c',angle('Z',.597*cos(i*pi)))
        if who=='poppy':
            for j in range(3):
                flower((-.043+j*.043,.362+.017*sin(2*j),.198),.019,'fff2e1' if j!=1 else 'ffb91e','a34d1d',.0,9)
    if not over:
        if who in ['hattie','ruby']:
            # Buckles at the front of the work braces.
            for j in [-1,1]:
                loop((j*.145,.383,.166),.031,.026,.0048,'e3a850',True,-.008*j,power=.46,n=22)
                tube([(j*.142,.359,.176),(j*.146,.398,.171)],.0046,gold)
        if who=='mayor':
            loop((0,.452,.196),.029,.026,.0053,gold,n=26)
            pendant((0,.452,.203),.022,'358f89')
            tube([(.054,.275,.189),(.11,.229,.173),(.178,.26,.136),(.211,.324,.11)],.0035,'f1bc53',7,7)
        if who=='crane':
            tube([(-.169,.391,.161),(-.092,.381,.196)],.0052,'142741')
            ball((.123,.429,.169),(.013,.027,.004),gold,angle('Z',-.619))
        if who=='rook':
            for j in range(4):
                loop((-.171+j*.028,.432-j*.052,.147+j*.011),.009,.01,.0036,'cc945a',n=12)
        if who=='finn':
            for j in [-1,1]:
                tube([(.097*j,.529,.125),(.127*j,.477,.168),(.116*j,.367,.184)],.0042,'ffe0a2',7,6)
                pendant((.116*j,.367,.185),.009,'b44f1c')
        for i in range(4):
            h=.222+i*.086
            pendant((0,h,([.166,.173,.18,.176] if man else [.129,.144,.165,.183])[i]),.011,cream if not coat else gold)
        if who in ['hattie','ruby']:
            for side in [-1,1]:
                tube([(.174*side,.096,.107),(.151*side,.287,.156),(.143*side,.433,.15),(.152*side,.541,.102),(.135*side,.562,-.037),(.091*side,.353,-.157),(.047*side,.113,-.16)],.031,trim,10,3,.312,0,Z)
                pendant((.145*side,.364,.152),.017,gold)
                tube([(.062*side,.59,.071),(.118*side,.541,.113),(.074*side,.456,.177),(.016*side,.536,.154)],[.028,.051,.003,.008],tint(shirt,1.15),8,3,.431)
        if coat:
            lapel=trim if who=='finn' else tint(shirt,1.266)
            for s in [-1,1]:
                tube([(.087*s,.592,.023),(.146*s,.541,.114),(.141*s,.503,.133),(.12*s,.477,.167),(.013*s,.203,.183)],[.014,.055,.03,.048,.002],lapel,9,2,.341,0,Z)
                tube([(.086*s,.565,.119),(.029*s,.491,.174),(.004*s,.457,.183)],[.027,.023,.003],cream if man else lapel,7,3)
                pendant((s*.139,.493,.162),.012,gold)
            if man:
                neck='325467' if who=='crane' else cream
                tube([(0,.552,.134),(0,.5,.161),(0,.462,.18),(0,.275,.189),(0,.227,.185)],[.038,.052,.026,.057,.003],neck,11,2,.355)
                if who=='crane':
                    for i in range(2):tube([(-.163+.042*i,.383,.146),(-.144+.035*i,.433+i*.015,.154)],[.037,.001],cream,8)
            else:
                for s in [-1,1]:tube([(.104*s,.551,.034),(.221*s,.535,-.108),(.132*s,.431,-.213),(.0,.362,-.206)],.057,shirt,8,4)
    if who in ['clara','rook','mayor']:
        scarf=cream if who=='mayor' else trim
        for j in range(4):
            path=[V((sin(a)*(.129-.0067*j),.544+j*.017+.022*sin(a+.43*j)-.014*cos(2*a+.41*j),(.123-.006*j)*cos(a))) for a in [i*2*pi/36. for i in range(37)]]
            tube(path,.023-j*.001,tint(scarf,.816+.091*j),9,2)
            if j==3:tube([v+Y*.018 for v in path],.0032,'ffeac4' if who=='mayor' else 'eda148',6,2)
        ball((.045,.535,.134),(.042,.036,.03),scarf)
        if who!='mayor':
            loop((.047,.54,.146),.037,.033,.005, 'ffb848' if who=='clara' else 'c69658',n=23)
            tube([(.04,.53,.127),(.091,.501,.153),(.137,.441,.18),(.131,.413 if who=='clara' else .102,.167)],[.016,.036,.038,.009],scarf,9,3,.36)
            tube([(.045,.538,.138),(.11,.546,.131),(.167,.528,.133)],[.017,.031,.003],scarf,8,3,.479)
    if who=='poppy':
        for s in [-1,1]:ball((.044*s,.533,.111),(.078,.079,.023),pants,angle('Z',.472*s))
    if who=='shopkeeper':loop((0,.547,0),.121,.114,.015,trim,False)
    # Trim and personal keepsakes are part of the garment meshes.
    if who=='clara':
        # Overalls have a patch pocket with rolled, double-stitched edges.
        def front(u,v):
            x=(u-.5)*.198
            y=.189+.118*v+.029*abs(2*u-1)*(1-v)
            z=.155+.021*v+.009*sin(pi*u)-.015*(2*u-1)**2
            return (x,y,z),tint(pants,1.064+.052*v)
        sheet(14,8,front,closed=False)
        for t in [.0,.865,1.]:
            tube([front(i/16,t)[0] for i in range(17)],.0031,'d59a53',6)
        for x in [-.089,.089]:pendant((x,.293,.165),.007,gold)
        tube([(.053,.302,.187),(.002,.312,.194),(-.02,.377,.189)],.0026,'78a450')
        flower((-.024,.375,.202),.02,'fff5cb','ef9834',0,8)
    if who in ['mayor','crane']:
        # A locket, weight chain and pocket welt follow the curvature of the coat.
        for s in [-1,1]:
            tube([(.076*s,.173,.166),(.146*s,.187,.134),(.201*s,.202,.094)],.009,tint(shirt,1.413),7,3)
        for j in range(17):
            t=j/16
            loop((.026+.138*t,.279-.081*t-.041*sin(t*pi),.188-.039*t*t),.008,.005,.0027,'ffcc71',True,.002*cos(j*pi),n=10)
        if who=='mayor':
            loop((-.139,.361,.151),.033,.036,.005,gold,True,.018)
            ball((-.139,.361,.151),(.03,.033,.011),'224b4e',angle('Y',-.471))
            tube([(-.153,.359,.159),(-.139,.376,.162),(-.123,.352,.173)],.0046,'f4be6c')
    if who=='ruby':
        tube([(-.123,.249,.144),(-.086,.216,.165),(-.04,.221,.172),(-.035,.316,.171),(-.112,.31,.16),(-.123,.249,.144)],.006,tint(shirt,1.71),6,2)
        for i in range(2):
            tube([(-.077-.023*i,.291,.163),(-.081-.024*i,.366-.016*i,.177)],.008,'ffcc54' if i==0 else 'df7054')
    if who=='finn':
        for s in [-1,1]:
            tube([(.135*s,.125,.112),(.17*s,.189,.078)],.014,'cf6628',8)
        for i in range(2):tube([(-.191,.255+.031*i,.077),(-.148,.244+.031*i,.12),(-.085,.246+.031*i,.143)],.007,cream,6,3)
    if who=='rook':
        for j in range(3):
            tube([(.062,.319-j*.018,.178),(.12-j*.009,.334-j*.018,.16),(.177-j*.02,.38-j*.025,.131)],.0041,gold,6,4)
        pendant((.067,.312,.188),.017,gold)
    part('Breeches')
    loft([(-.129,.118,.107),(-.074,.211*p,.156),(.023,.221*p,.162),(.105,.214*p,.145)],pants,22,3)
    if not over or who=='clara':
        loft([(.047,w*.983,.158),(.054,w*1.013,.167),(.101,w*1.013,.165),(.107,w*.971,.155)],shoe,28,1)
        loop((0,.077,.17),.042,.024,.007,gold,power=.488,n=20)
        for s in [-1,1]:
            tube([(s*.139,.045,.131),(s*.136,.114,.137)],.014,pants)
    for s in [-1,1]:
        side='L' if s<0 else 'R'
        sleeve=shirt
        part('Sleeve'+side)
        upper=[(-.244,.07,.07),(-.198,.071,.074),(-.074,.081,.082),(-.002,.087,.089),(.052,.073,.064),(.071,.037,.036),(.078,.001,.001)]
        lower=[(-.541,.047,.046),(-.516,.057,.058),(-.487,.062,.061),(-.461,.057,.054),(-.371,.071,.072),(-.327,.067,.068),(-.304,.066,.067),(-.275,.069,.069)] if coat or who=='clara' else [(-.333,.004,.003),(-.311,.038,.045),(-.281,.071,.068)]
        loft(lower+upper,lambda a,t,q:tint(sleeve,.903+.097*t+.033*cos(a*7-t*9)+.027*sin(q.y*114.)*soften((q.y+.281)/.079,0)),20,3)
        part('Cuff'+side)
        if coat or who=='clara':
            for j in range(3):loop((0,-.229+j*.011,0),.059,.059,.006,cream if man else tint(sleeve,.87+.073*j),False,n=16)
            pendant((s*.047,-.217,.041),.008,gold)
        else:
            loft([(-.266,.036,.039),(-.219,.042,.041),(-.096,.059,.056),(.01,.062,.062),(.043,.027,.02)],skin,14,2)
            loft([(-.069,.062,.061),(-.062,.081,.079),(-.038,.086,.084),(-.006,.082,.08),(.013,.078,.078),(.053,.046,.048),(.068,.005,.005)],tint(shirt,1.19),16,2)
            loop((0,-.036,0),.085,.084,.004,tint(shirt,.824),False,n=16)
        part('Hand'+side)
        loft([(-.041,.027,.039,.012),(-.023,.036,.059,.009),(.018,.041,.06,.008),(.059,.038,.038),(.096,.037,.036)],skin,14)
        for j in range(4):
            z=-.032+.029*j;d=[.084,.097,.113,.099][j]
            tube([(s*.009,-.014,z),(.009*s,-.047,z),(-s*.003,-d+.012,z+(j-1)*.008),(-s*.014,-d,z+(j-1)*.01),(-s*.019,-d-.007,z+(j-1)*.011),(-s*.021,-d-.009,z+(j-1)*.011)],[.016,.015,.013,.012,.008,.001],tint(skin,1.-.018*(3-j)),9,3)
        tube([(-.021*s,.039,.037),(-.034*s,.009,.061),(-.044*s,-.021,.052),(-.045*s,-.031,.043),(-.045*s,-.034,.041)],[.023,.022,.017,.012,.003],skin,10,3)
        for j in range(4):
            z=-.032+.029*j;d=[.084,.097,.113,.099][j]
            ball((s*.0007,-d+.007,z+(j-1)*.009),(.003,.012,.009),mix(skin,'e6907e',.31),angle('Z',-.461*s),9,5)
        part('Leg'+side)
        loft([(-.642,.065,.069),(-.589,.061,.066),(-.547,.067,.077),(-.475,.079,.095,-.009),(-.424,.078,.092,-.008),(-.379,.08,.086),(-.354,.081,.094,.003),(-.336,.08,.089),(-.247,.084,.098),(-.093,.106,.132),(-.031,.109,.137),(.027,.104,.111),(.058,.093,.083)],lambda a,t,q:tint(pants,.813+.181*sin(t*3.14)+.058*cos(a*4)+.034*sin(q.y*138)*soften((q.y+.373)/.064,0)),22,3)
        tube([(.066*s,-.559,.001),(.08*s,-.458,0),(.082*s,-.346,0),(.086*s,-.219,0),(.111*s,-.038,0)],.0032,tint(pants,1.351),5,6)
        for i in range(2):
            tube([(.074*s,-.145-i*.011,.082),(.038*s,-.144-i*.012,.121),(-.021*s,-.135-i*.011,.126),(-.053*s,-.106-i*.01,.102)],.0027,tint(pants,1.42),6,4)
        for j in range(3):
            edge=[(.051*s,-.341+.018*j,.064),(.033*s,-.34+.017*j,.08),(-.022*s,-.326+.012*j,.091),(-.051*s,-.318+.017*j,.068)]
            tube(edge,[.0001,.004,.005,.0001],tint(pants,.971+.087*j),6,4)
        part('Calf'+side)
        for j in range(2):loop((0,-.21+j*.019,0),.071,.078,.015,tint(pants,1.237-.159*j),False,n=18)
        loft([(-.368,.076,.085),(-.296,.071,.083),(-.237,.082,.082),(-.219,.081,.09)],shoe,15,2)
        part('Shoe'+side)
        loft([(-.142,.02,.061,.053),(-.14,.084,.153,.053),(-.115,.086,.154,.053),(-.1,.084,.145,.05)],shoeink,17,1)
        loft([(-.113,.086,.149,.052),(-.094,.089,.148,.055),(-.063,.084,.139,.054),(-.043,.081,.109,.022),(.012,.076,.082,.002),(.056,.074,.081),(.086,.048,.054)],shoe,18,2)
        loop((0,-.104,.053),.085,.148,.004,tint(shoe,1.4),False,n=21)
        for i in range(3):
            tube([(-.042,-.014-i*.012,.076+i*.014),(.041,-.015-i*.011,.076+i*.014)],.0045,tint(shoe,1.78),6)
        pendant((s*.072,.012,.02),.013,gold)
        tube([(.073*sin(a),-.063-.005*cos(a),.12+.071*cos(a)) for a in [-1.4+j*.14 for j in range(21)]],.003,tint(shoe,1.54),5)
        for j in [-1,1]:
            for i in range(3):
                pendant((.046*j,-.011-i*.011,.076+i*.014),.006,gold)
for who,profile in people.items():
    only=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    if only and who not in only:continue
    skin,hair,iris,shirt,pants,trim,shoe,bodywidth,facewidth=profile
    parts={}
    eyeforms={}
    man=who in ['hattie','ruby','mayor','crane']
    headunit=.211 if man else (.234 if who=='poppy' else .222)
    R=random.Random(384+sum(map(ord,who))).uniform
    face();headwear();wardrobe();save(who)
