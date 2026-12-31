"""Bloom | The swallows' loft. Run from the folder containing Orchard.
blender -b -t 4 --factory-startup --python Atelier/mill.py
All parts made at metre scale in the local coordinates used by the repair system.
"""
import bpy, math, mathutils, random, os
from math import sin,cos,pi,sqrt
from mathutils import Vector as V, Matrix
from mathutils.bvhtree import BVHTree
bpy.ops.wm.read_factory_settings(use_empty=True)
rng=random.Random(938)
R=rng.uniform
out=os.path.abspath('Orchard/atelier/')
def color(hex):
    if not isinstance(hex,str):return hex
    return tuple((i/255/12.92 if i<11 else ((i/255+.055)/1.055)**2.4) for i in bytes.fromhex(hex))
def tint(c,m):return tuple(min(1.,a*m) for a in color(c))
class Batch:
 def __init__(self):
    self.v=[];self.f=[];self.c=[]
 def face(self,points,c):
    start=len(self.v)
    self.f.append(tuple(range(start,start+len(points))))
    self.v.extend([(x,-z,y) for x,y,z in points])
    if isinstance(c,list):self.c.extend([color(a) for a in c])
    else:self.c.extend([color(c)]*len(points))
 def emit(self,name,bake=0):
    m=bpy.data.meshes.new(name)
    m.from_pydata(self.v,[],self.f)
    m.update()
    obj=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(obj)
    attr=m.color_attributes.new(name="Finish",type="BYTE_COLOR",domain="POINT")
    if bake:
        bvh=BVHTree.FromPolygons(self.v,self.f)
        dirs=[]
        for i in range(25):
            z=(i+.5)/25;r=sqrt(1-z*z)
            dirs.append(V((cos(i*2.4)*r,sin(i*2.4)*r,z)))
        for p in m.polygons:
            rot=p.normal.to_track_quat("Z","Y")
            cast=[rot@d for d in dirs]
            for i in p.vertices:
                base=V(self.v[i]).lerp(p.center,.036)+p.normal*.008
                dark=0.
                for axis in cast:
                    h=bvh.ray_cast(base,axis,.86)[3]
                    if h is not None:dark+=max(0.,1.-h/.86)
                self.c[i]=tint(self.c[i],(1.-.77*dark/len(dirs))*(.62+.38*min(1,max(0,base.z)*1.44)))
    for i,c in enumerate(self.c): attr.data[i].color=(*c,1.)
    print(name,len(self.f),len(self.v))
    mat=bpy.data.materials.new(name)
    mat.diffuse_color=(1.,1.,1.,1.)
    m.materials.append(mat)
    return obj
def glb(name):
    bpy.ops.export_scene.gltf(filepath=os.path.join(out,name+'.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_materials='EXPORT',export_yup=True,export_cameras=False,export_lights=False)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
X,Y,Z=[V(v) for v in [(1,0,0),(0,1,0),(0,0,1)]]
def box(p,d,c,rot=None):
    ax=[X,Y,Z] if rot is None else [rot@a for a in (X,Y,Z)]
    u,v,w=[axis*l*.5 for axis,l in zip(ax,d)]
    P=V(p)
    for i,j,k in ((u,v,w),(v,w,u),(w,u,v)):
        B.face([P+i-j-k,P+i+j-k,P+i+j+k,P+i-j+k],c)
        B.face([P-i-j-k,P-i-j+k,P-i+j+k,P-i+j-k],c)
def line(a,b,w,h,c):
    a,b=V(a),V(b);delta=b-a
    box((a+b)*.5,(w,h,delta.length),c,delta.to_track_quat('Z','Y').to_matrix() if abs(delta.z)>.0001 else Matrix.Rotation(math.atan2(delta.y,delta.x),3,'Z')@Matrix.Rotation(pi/2,3,'Y'))
def tube(a,b,r,s,c,n=8):
    a,b=V(a),V(b);dr=(b-a).normalized()
    x=dr.orthogonal().normalized();y=dr.cross(x)
    ring=[x*cos(i*2*pi/n)+y*sin(i*2*pi/n) for i in range(n)]
    for i,v in enumerate(ring):
        u=ring[i-1]
        B.face([a+r*u,a+r*v,b+s*v,b+s*u],c)
    B.face([b+s*u for u in ring],c)
def arc(cen,r,thick,c):
    for i in range(32):
        def point(i):return V(cen)+r*(X*sin(i*pi/16)+Y*cos(i*pi/16))
        tube(point(i),point(i+1),thick,thick,c,6)
B=Batch()
chalk='f6f1db'; ash='cad8d3'; ink='273945';copper='b47a4f'; zinc='516479'; gold='ebb567';cedar='748fa3'
# A walk-in dairy, with vertical board-and-batten siding.
front=1.915; back=-4.89;mid=(front+back)*.5;depth=front-back
def rise(u):
    x=abs(u)
    return 5.225-x*.425 if x<1.835 else 4.445-(x-1.835)*1.714
for s in [-1,1]:
    face=front if s==1 else back
    box((0,1.49,face-.088*s),(5.16,2.95,.13),ink)
    for j in range(32):
        l=-2.56+j*.16;r=l+.156
        yy=rise(l);zz=rise(r)
        p=[(l,.34,face),(r,.34,face),(r,zz,face),(l,yy,face)]
        B.face(p if s>0 else p[::-1],tint(cedar,R(.862,1.105)))
        if j%2==0:
            h=rise(l)
            box((l,(h+.31)/2,face),(.034,h-.31,.058),'8ea7b8')
    for i in [-1,1]:
        box((i*2.541,1.535,face),( .14,3.065,.194),chalk)
    for y,h,c in [(.402,.073,ash),(2.77,.172,ash),(2.84,.054,chalk)]:
        box((0,y,face+.043*s),(5.34,h,.143),c)
    for j in range(40):
        z=back+(j+.5)*depth/40
        box((s*2.533,1.68,z),(.125,2.702,depth/40-.003),tint(cedar,R(.82,1.1)))
        if j%2==0:box((s*2.599,1.656,z-.075),(.035,2.65,.038),'99b0bc')
    box((2.61*s,2.76,mid),(.158,.193,depth+.07),ash)
    for j in range(15):
        box((s*2.657,2.627,back+.185+j*.455),(.4,.193,.094),chalk)
    for j in range(3):
        y=.06+.126*j
        for i in range(20):
            z=back+.15+i*.333+(j%2)*.135
            box((2.56*s,y,z),(.208,.118,.322),tint('9d6051',R(.64,1.2)))
        for i in range(15):
            x=(i-7)*.345+(j%2)*.142
            if abs(x)>1.16 or s<0:box((x,y,face),(.337,.118,.189),tint('97554a',R(.77,1.2)))
    # Paired slopes with standing seams and stepped fascia.
    for j,(a,b) in enumerate([(0,1.835),(1.835,2.893)]):
        p=V((s*a,rise(a),mid));q=V((s*b,rise(b),mid))
        normal=V((s*(p.y-q.y),b-a,0)).normalized()
        def panel(off,width,h,col):
            line(p+Z*off+normal*h,q+Z*off+normal*h,width,.053,col)
        panel(0,depth+.728,0,ink)
        for i in range(31):
            w=(depth+.719)/31;z=(i-15)*w
            panel(z,w-.005,.055,tint('697d92' if j==0 else '526780',R(.855,1.028)))
            panel(z+w*.5,.019,.084,'8697a4')
        for side in [-1,1]:
            z=side*(depth/2+.359)
            line(p+Z*z,q+Z*z,.114,.198,chalk)
            line(p+Z*(z+.037*side)-normal*.112,q+Z*(z+.037*side)-normal*.112,.063,.041,ash)
    tube((s*2.902,2.536,back-.32),(s*2.902,2.536,front+.318),.068,.068,'775640')
    tube((s*2.716,.04,1.637),(s*2.716,2.452,1.637),.049,.049,copper)
    tube((s*2.716,2.452,1.637),(s*2.902,2.533,1.637),.049,.049,copper)
tube((0,5.291,back-.448),(0,5.291,front+.448),.092,.092,ash,10)
# Hayloft doors, rolling rail, hoist and round attic light
for s in [-1,1]:
    box((s*.413,3.555,1.974),(.819,1.301,.11),chalk)
    for i in range(5):box((s*(.116+.143*i),3.55,2.036),(.138,1.11,.054),tint('516e80',R(.89,1.13)))
    line((s*.761,3.018,2.08),(s*.058,4.104,2.08),.068,.092,ash)
    box((.076*s,3.511,2.11),(.046,.19,.05),ink)
    for x in [.101,.611]:box((s*x,4.197,2.081),(.059,.151,.093),ink)
    for x in [1.525]:
        box((s*x,3.539,1.98),(.669,.894,.08),ash)
        box((s*x,3.539,2.024),(.537,.733,.074),ink)
        for i in range(7):box((s*x,3.247+i*.094,2.069),(.503,.064,.066),'465e6a',Matrix.Rotation(-.36,3,'X'))
box((0,4.262,2.094),(3.511,.058,.068),ink)
box((0,4.307,2.123),(3.583,.057,.127),ash)
box((0,2.925,2.091),(1.908,.084,.359),chalk)
tube((0,4.73,1.887),(0,4.73,2.02),.279,.279,'243f52',32)
arc((0,4.73,2.052),.281,.042,chalk)
for n in [X,Y]:line(V((0,4.73,2.035))-.28*n,V((0,4.73,2.035))+.28*n,.032,.031,ash)
# Cross-sloped shelter with braces at the west feeding rail
for z in [-3.96,-2.31,-.66,.99]:
    box((-3.701,1.076,z),(.135,2.152,.135),ash)
    box((-3.701,.213,z),(.202,.426,.206),'8b6656')
    line((-3.7,1.651,z),(-3.304,2.129,z),.096,.125,chalk)
for i in range(24):
    z=-4.18+i*.239
    line((-2.607,2.59,z),(-3.921,2.02,z),.237,.109,tint(zinc,R(.85,1.18)))
    line((-2.592,2.65,z),(-3.921,2.076,z),.021,.038,ash)
for z in [-4.298,1.436]:line((-2.607,2.59,z),(-3.921,2.02,z),.091,.161,chalk)
box((-3.91,2.006,-1.426),(.081,.132,5.788),chalk)
for z in [-3.96,-.66]:box((-3.691,.674,z+.825),(.099,.082,1.633),'987058')
# Ventilated lantern, scalloped copper hood, ball finial and swallow vane mount
for z in [-.52,-3.11]:
    for y,w,h,c in [(5.155,1.172,.268,ink),(5.311,1.194,.126,ash),(5.71,1.,.79,chalk),(6.067,1.143,.108,chalk),(6.151,1.219,.07,ink)]:
        box((0,y,z),(w,h,w),c)
    for i in range(4):
        T=Matrix.Rotation(pi*.5*i,3,'Y');p=V((0,5.701,z))
        box(p+T@(Z*.488),(.74,.584,.054),ink,T)
        for j in range(6):
            box(p+T@(Z*.529+Y*(j-2.5)*.084),(.741,.057,.059),'718691',T@Matrix.Rotation(-.48,3,'X'))
        rim=[T@V(v)+V((0,0,z)) for v in [(-.68,6.178,.68),(.68,6.178,.68),(.327,6.42,.327),(-.327,6.42,.327),(0,6.831,0)]]
        B.face(rim[:4],'437676')
        B.face(rim[2:][::-1],'3c6567')
        tube(rim[0],rim[3],.019,.021,'94b1a3')
        tube(rim[3],rim[4],.02,.022,'8bb1a3')
    tube((0,6.788,z),(0,6.971,z),.036,.028,copper)
    tube((0,6.937,z),(0,7.004,z),.046,.072,gold)
    tube((0,7.,z),(0,7.083,z),.072,.009,gold)
B.emit("SwallowLoft",True)
glb('loft')

# Leaves kept as modelled surfaces, arranged on sprays. No view-facing cards.
# Reuse one mesh per detail level, with colour/silhouette variation in the game.
def leaf(p,d,l,w,c):
    tangent=d.cross(Y).normalized()
    t=p+d*l*.49+Y*.018
    m=tangent*w
    B.face([p,t+m,p+d*l,t-m],[tint(c,.6),c,tint(c,1.4),tint(c,.98)])
def tuft(o,sz,c,steps):
    dx,h,dz=sz
    def point(a,y,r):
        width=r*sqrt(max(0,1.-y*y))
        return o+V((dx*cos(a)*width,h*y,dz*sin(a)*width))
    # shadowed heart visible between shoots
    ring=9
    for j in range(4):
        for i in range(ring):
            a=i*2*pi/ring
            p=[]
            for di,dj in [(0,0),(0,1),(1,1),(1,0)]:
                y=(j+dj)*.455-.91
                p.append(point(a+di*2*pi/ring,y,.78+.07*cos(3*a)))
            B.face(p,tint(c,.22+j*.106))
    for j in range(steps):
        a=j*2.39996; y=R(-.88,.97)
        base=point(a,y,R(.73,1.065))
        pale=tint(c,R(.75,1.15)*(.77+y*.53))
        for i in range(6):
            rot=a+(i-2.5)*.713+R(-.31,.31)
            d=V((cos(rot),R(-.88,.1)+.52*y,sin(rot)))
            ln=R(.177,.327)*(1.26 if steps<25 else 1.)
            leaf(base,d,ln,ln*R(.25,.467),tint(pale,R(.72,1.35)))
def build_tree(kind):
    global B
    B=Batch()
    shrub=kind=="thicket"; small=kind=="grove"
    seed=42 if small else 314
    rng.seed(seed)
    o=V((0,0,0))
    if not shrub:
        tube(o-Y*.15,V((.116,1.371,-.095)),.221,.133,'62412a',11)
        tube(V((.116,1.338,-.095)),V((-.164,3.54,.06)),.146,.053,'6e492f')
        for i in range(7):
            a=2*pi*i/7
            tube(o+Y*.32, V((cos(a)*.475,.006,sin(a)*.426)),.139,.027,'725037',6)
        for i in range(11):
            a=2.39996*i; r=R(.93,1.47)*(1. if i<7 else .662)
            axis=V((cos(a),0,sin(a)))
            base=axis*r+Y*(1.986+.184*i+R(-.21,.23))
            v1=Y*(1.04+.136*i)+X*.07
            v2=v1+axis*(r*.54)+Y*R(.182,.529)
            tube(v1,v2,.102,.069,'66432b',6)
            tube(v2,base,.073,.021,'704d30',6)
            for j in range(1 if small else 2):
                aim=base+V((cos(a+j*1.954)*.426,.32*j+.14,sin(a+j*1.954)*.446))
                tube(base-Y*.118,aim,.036,.014,'865731',5)
                tuft(aim,(R(.777,1.11),R(.617,.85),R(.76,1.119)),tint('709937',R(.67,1.)*(.81+.037*i)),21 if small else 46)
        tuft(Y*4.186,(1.12,.816,1.11),'82a536',25 if small else 61)
    else:
        for i in range(5):
            a=i*1.645
            tuft(V((cos(a)*.504,.233+i*.081,sin(a)*.311)),(.56,.449,.521),tint('739931',R(.67,1.13)),23)
    B.emit(kind)
    glb(kind)
for kind in ['crabapple','grove','thicket']:build_tree(kind)

B=Batch()
for i in range(74):
    x=R(-.51,.51);z=R(-.232,.232);a=R(0,pi*2);height=R(.11,.41)
    base=V((x,0,z))
    for j in range(3):
        ax=V((sin(a),0,cos(a)))
        wd=ax.cross(Y)*R(.01,.021)
        tip=base+Y*height*R(.7,1.3)+ax*R(.072,.18)
        c=tint('96b351',R(.67,1.22))
        B.face([base-wd,base+wd,tip],[tint(c,.29),tint(c,.54),tint(c,1.64)])
        a+=2.1
B.emit('tufts')
glb('tufts')
