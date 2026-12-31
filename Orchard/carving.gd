extends RefCounted
## Small, reusable geometry for the courtyard. All normals and colours live
## in mesh space, including the green shading down inside each branch.
var points=PackedVector3Array()
var normals=PackedVector3Array()
var colors=PackedColorArray()
var indices=PackedInt32Array()
var rng=RandomNumberGenerator.new()
func v(p,n,c):
    points.append(p)
    normals.append(n.normalized())
    colors.append(c)
func tri(i,j,l):
    indices.append(i)
    indices.append(j)
    indices.append(l)
func face(a,b,c,d,na,nb,nc,nd,ca,cb,cc,cd):
    var i=points.size()
    v(a,na,ca)
    v(b,nb,cb)
    v(c,nc,cc)
    v(d,nd,cd)
    tri(i,i+1,i+2)
    tri(i,i+2,i+3)
func asset(key):
    rng.seed=hash(key)
    match key:
        "portrait":portrait()
        "curl":curl()
        "denim":profile([[-.411,.008,.008,0],[-.365,.086,.084,0],[-.312,.102,.107,0],[-.21,.111,.114,0],[-.052,.124,.125,0],[.019,.103,.106,0],[.068,.005,.006,0]],14)
        "shirt":profile([[-.048,.154,.132,0],[.041,.234,.18,0],[.154,.218,.173,.006],[.336,.25,.185,0],[.416,.27,.15,0],[.486,.224,.128,0],[.535,.092,.084,0]],20)
        "bough":bough(65)
        "bough_far":bough(19)
        "spear":foliage(8)
        "bud":rose()
        "asters":asters()
        "slate":slate()
        "flint":stone()
    var arrays=[]
    arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=points
    arrays[Mesh.ARRAY_NORMAL]=normals
    arrays[Mesh.ARRAY_COLOR]=colors
    arrays[Mesh.ARRAY_INDEX]=indices
    var m=ArrayMesh.new()
    m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    return m

func rand(a,b):return rng.randf_range(a,b)
func radial(a):return Vector3(sin(a),0,cos(a))

func leaf(p,forward,across,n,c):
    var i=points.size()
    var h=forward.length()
    var base=c*Color(.52,.61,.62)
    var light=c.lerp(Color.WHITE,.31)
    v(p,n,base)
    v(p+forward*.36-across*.83,n-across.normalized()*.38,c)
    v(p+forward*.528+n*h*.134,n,light)
    v(p+forward*.36+across*.83,n+across.normalized()*.38,c*.89)
    v(p+forward+n*h*.087,n+forward.normalized()*.12,light)
    tri(i,i+1,i+2)
    tri(i+2,i+3,i)
    v(p+forward*.724-across*.779+n*h*.074,n-across.normalized()*.27,c)
    v(p+forward*.724+across*.779+n*h*.074,n+across.normalized()*.27,c*.87)
    tri(i+1,i+5,i+2)
    tri(i+5,i+4,i+2)
    tri(i+2,i+4,i+6)
    tri(i+2,i+6,i+3)

func bough(amount):
    # A scalloped solid at the heart of the spray hides the gaps and
    # provides deep shade. The leaf tips make the silhouette.
    var sides=8 if amount<30 else 12
    for row in 8:
        var t=PI*(row/7.-.5)
        for j in sides:
            var a=j*TAU/sides
            var n=radial(a)*cos(t)+Vector3.UP*sin(t)
            var p=n*(.783+.063*sin(a*4.+t*3.)+.056*cos(a*3.-t*4.))
            v(p,n,Color(.25,.42,.49).lerp(Color(.78,.89,.73),.5+.5*n.y))
            if row:
                var b=row*sides+j
                var c=row*sides+(j+1)%sides
                tri(b-sides,b,c)
                tri(b-sides,c,c-sides)
    for j in amount:
        var h=rand(-.91,.997)
        var a=j*2.39996
        var n=radial(a)*sqrt(1.-h*h)+Vector3.UP*h
        var tangent=radial(a+PI/2.)
        var dir=tangent.cross(n)
        var p=n*(.791+.084*sin(a*4.+h*3.)+.073*cos(a*3.-h*4.))
        var size=rand(.24,.422) if amount>=30 else rand(.32,.54)
        var col=Color(.21,.435,.47).lerp(Color(1.,.992,.769),clampf(.55+.55*h+rand(-.19,.13),0.,1.))
        if j%5==1:col*=Color(.77,.91,.96)
        var roll=rand(-1.27,1.27)
        var d=dir*cos(roll)+tangent*sin(roll)
        var axis=tangent*cos(roll)-dir*sin(roll)
        leaf(p-d*.11,(d*.92+n*.55)*size,axis*size*.391,(n+Vector3.UP*.43).normalized(),col)
        if j%2==0:
            leaf(p-d*.14,(d*.31-axis*.81+n*.64)*size,(-d*.8-axis*.36)*size*.38,n+Vector3.UP*.31,col)
func foliage(amount):
    for i in amount:
        var a=i*2.39996
        var dir=radial(a)
        var vertical=rand(.288,.966)
        var n=Vector3.UP-dir*vertical*.72
        leaf(Vector3.ZERO,dir*(1.12-.65*vertical)+Vector3.UP*vertical,radial(a+PI/2.)*rand(.122,.221),n,Color(.45,.69,.65).lerp(Color(.94,.99,.757),vertical))
func rose():
    # Three rows of overlapping, cupped petals curl back towards the light.
    for layer in 3:
        var num=8-layer*2
        for j in num:
            var az=j*TAU/num+layer*.49
            var edge=rand(.875,1.071)-.262*layer
            var i=points.size()
            for row in 3:
                var u=row*.5
                for s in 4:
                    var q=s/1.5-1.
                    var dir=radial(az+q*PI*1.35/num+u*.14)
                    var p=dir*edge*(.207+.91*u-.16*u*u-.137*q*q)
                    p.y=(-.34+u*.88+.122*layer+.16*sin(PI*u)-.179*q*q*u)
                    var n=(dir*(u-.48)+Vector3.UP*(.27+.71*u)).normalized()
                    var col=Color(.43,.119,.32).lerp(Color(1.,.98,.93),.16+.84*u)
                    col*=1.-.094*layer
                    v(p,n,col)
                    if row and s:
                        var t=i+row*4+s
                        tri(t-5,t-4,t)
                        tri(t-5,t,t-1)
func asters():
    for i in 9:
        var a=i*TAU/9
        leaf(Vector3.ZERO,radial(a)*rand(.827,1.04)+Vector3.UP*.171,radial(a+PI/2.)*.334,Vector3.UP,Color.WHITE)
func stone():
    var levels=[[-.69,.583],[-.12,.969],[.39,.909],[.689,.67],[.767,.025]]
    for i in 5:
        for j in 9:
            var a=j*TAU/9
            var dir=radial(a)
            var h=levels[i][0]+rand(-.08,.08)
            var pos=dir*(levels[i][1]*(1.+.117*sin(a*3.+1.72))+rand(-.045,.04))
            pos.y=h
            var normal=(dir+Vector3.UP*[-.91,-.14,.36,1.51,8.][i]).normalized()
            v(pos,normal,Color(.51,.46,.58).lerp(Color.WHITE,i/4.))
            if i:
                var b=i*9+j
                var c=i*9+(j+1)%9
                tri(b-9,b,c)
                tri(b-9,c,c-9)
func slate():
    # One tile along +X. The narrow end lies underneath the preceding course.
    var rows=[[-.61,-.3],[-.12,-.07],[.28,.21],[.44,.235],[.5,.15],[.5,-.51]]
    for i in rows.size():
        for j in 7:
            var u=(j-3)/3.
            var p=Vector3(rows[i][0]-.157*pow(abs(u),3.)*max(float(i-1)/3.,0.),rows[i][1]+.104*(1.-u*u),u*.5)
            var n=Vector3(.07 if i<4 else .954,1. if i<5 else 0.,u*.187)
            var col=[.38,.69,.98,1.,.92,.427][i]*(1.-.128*pow(abs(u),3.))
            v(p,n,Color(col,col,col))
            if i and j:
                var t=i*7+j
                tri(t-8,t-7,t)
                tri(t-8,t,t-1)

# Elliptical sections connect into a single silhouette. Each row gives the
# height, half-width, half-depth and forward shift from the current joint.
func profile(rows,sides=28):
    for i in rows.size():
        var row=rows[i]
        var prev=rows[maxi(0,i-1)]
        var following=rows[mini(i+1,rows.size()-1)]
        for j in sides:
            var a=j*TAU/sides
            var p=Vector3(sin(a)*row[1],row[0],row[3]+cos(a)*row[2])
            var around=Vector3(cos(a)*row[1],0,-sin(a)*row[2])
            var along=Vector3(sin(a)*(following[1]-prev[1]),following[0]-prev[0],following[3]-prev[3]+cos(a)*(following[2]-prev[2]))
            v(p,around.cross(along),Color.WHITE)
            if i:
                var b=i*sides+j
                var c=i*sides+(j+1)%sides
                tri(b-sides,b,c)
                tri(b-sides,c,c-sides)

func portrait():
    profile([[-.431,.001,.001,.099],[-.414,.108,.122,.109],[-.367,.214,.236,.093],[-.302,.316,.329,.064],[-.223,.383,.373,.046],[-.161,.412,.397,.036],[-.086,.431,.407,.013],[0.,.442,.416,.0],[.107,.436,.416,-.007],[.219,.407,.389,-.017],[.33,.327,.316,-.035],[.434,.16,.164,-.055],[.462,.001,.001,-.059]],40)

func curl():
    # A tapered lock swept diagonally across the forehead.
    for i in 12:
        var u=i/11.
        var p=Vector3(.279-.699*u,.397-.277*u+.036*sin(PI*u),.157+.172*sin(PI*u)-.007*u)
        var r=.007+.144*pow(sin(u*PI),.65)
        for j in 12:
            var a=j*TAU/12
            var n=Vector3(-.338*cos(a),cos(a),sin(a))
            v(p+n*r,n,Color(.65,.48,.43).lerp(Color.WHITE,.54+.46*cos(a)))
            if i:
                var b=i*12+j
                var c=i*12+(j+1)%12
                tri(b-12,b,c)
                tri(b-12,c,c-12)
