extends "res://workshop.gd"
## Garden & conservatory scenes: Garden Gate, Rose Arch and Greenhouse.
## Every job uses dedicated 3D props with order-independent upgrades.
var k
var world
const OAK="97522f"
const HONEY="df9145"
const IVORY="fff0c7"
const RED="cf4835"
const TEAL="237d78"
const INK="56342c"
const BRASS="fbb13e"
const ROSE="ed3862"
const BLUSH="ff96b6"
const LAVENDER="9b72db"
const LEAF="4d9a39"
const EMERALD="24826e"

func install(owner):
	k=owner
	world=k.world
	batches=k.batches
	seedling.seed=hash(k.zone)
	match k.zone:
		"gardengate":garden_gate()
		"rosearch":rose_arch()
		"greenhouse":greenhouse()
	k.count+=count

func site(id,x,z,after=true):
	var at=Vector3(x,0,z)
	k.marks[id]=at
	return k.select(world,id,at,after)

func attached(parent,id,at,after=true):
	k.marks[id]=parent.to_global(at)
	return k.select(parent,id,at,after)

func weeds_patch(id,x,z,dead=false):
	var w=site(id,x,z,false)
	for i in 14:
		var p=Vector3(rand(-.72,.72),0,rand(-.36,.36))
		var tip=p+Vector3(rand(-.28,.28),rand(.26,.68),0)
		bar(w,p,tip,.028,INK if dead else "556c2a")
		if not dead:ball(w,tip,Vector3(.08,.20,.06),"738c34",Vector3(.2,i,-.5))

func watering_can(n,p,col=TEAL,yaw=0.):
	var wc=node(n,"Can",p,yaw)
	cyl(wc,Vector3(0,.22,0),.20,.38,col)
	ring(wc,Vector3(-.18,.28,0),.15,col,Vector3(0,0,PI/2))
	bar(wc,Vector3(.16,.14,0),Vector3(.48,.40,0),.042,col)
	ball(wc,Vector3(.50,.42,0),.075,BRASS)

func honey_jar(n,p,col=BRASS):
	cyl(n,p+Vector3(0,.18,0),.15,.34,col)
	cyl(n,p+Vector3(0,.37,0),.13,.07,RED)
	cyl(n,p+Vector3(0,.20,0),.155,.11,IVORY)

func rose_bush(n,p,c=ROSE,s=1.):
	var b=node(n,"RoseBush",p)
	b.scale=Vector3.ONE*s
	for i in 5:
		var a=i*1.257
		ball(b,Vector3(cos(a)*.26,.34+rand(-.04,.08),sin(a)*.24),.28,pick(["468c32","5ca33a","3c7d34"]))
	for i in 6:
		var a=i*TAU/6.
		k.blossom(b,Vector3(cos(a)*.34,.52+rand(0,.14),sin(a)*.32),.18,c,i%2==0)

func fairy_strand(n,p0,p1,sag=.35,count_bulbs=7):
	var prev=p0
	for i in range(1,count_bulbs+1):
		var u=float(i)/count_bulbs
		var pt=p0.lerp(p1,u)-Vector3.UP*sin(u*PI)*sag
		bar(n,prev,pt,.014,INK)
		if i<count_bulbs:
			piece(n,"shine",pt-Vector3.UP*.07,Vector3(.065,.085,.065),["ffeb8a","ffadc7","aef7ff"][i%3])
		prev=pt
	var glow=OmniLight3D.new()
	glow.position=(p0+p1)*.5-Vector3.UP*sag
	glow.light_color=Color("ffd07a")
	glow.omni_range=4.2
	glow.light_energy=0.
	n.add_child(glow)
	k.lamps.append(glow)

func pennants(n,x1,x2,y,z):
	for s in [x1,x2]:cyl(n,Vector3(s,y*.5,z),.046,y,TEAL)
	var last=Vector3(x1,y,z)
	for i in 10:
		var u=(i+1)*.1
		var tip=Vector3(lerpf(x1,x2,u),y-.40*sin(PI*u),z)
		bar(n,last,tip,.015,INK)
		k.cloth_sail(n,[last,tip,(last+tip)*.5-Vector3.UP*.38],k.COLS[i%5])
		last=tip

# ── GARDEN GATE · 27 jobs ────────────────────────────────────────────────────
func garden_gate():
	for i in 2:k.tree(world,-6.32+i*12.934,-5.089,.99,false,true)
	# Cleanup: broken pots (flower6), weeds in beds (flower9), weeds on path (flower44)
	var bpots=site("flower6",-5.25,.18,false)
	for i in 6:
		box(bpots,Vector3(rand(-.55,.55),.07,rand(-.35,.35)),Vector3(.24,.06,.18),"c85633",Vector3(.2,i*1.1,.4))
	weeds_patch("flower9",3.85,-1.92)
	weeds_patch("flower44",-.62,1.52)

	# Permanent gate posts + picket fence (flower7 before/after), gate (flower8 before/after), paint gate (flower32)
	var gate_at=Vector3(-2.88,0,-2.44)
	for s in [-1,1]:
		box(world,gate_at+Vector3(s*1.46,1.12,0),Vector3(.28,2.24,.28),IVORY)
		ball(world,gate_at+Vector3(s*1.46,2.30,0),.18,BRASS)
	for fixed in [false,true]:
		var pfence=site("flower7",-6.25,-2.52,fixed)
		if fixed:
			k.fence(pfence,0,0,3.82,.14)
			k.fence(pfence,6.55,-.06,3.68,-.14)
		else:
			for j in 5:box(pfence,Vector3((j-2)*.78,.42,0),Vector3(.16,.88,.14),OAK,Vector3(.15,0,(j%2*2-1)*.38))
			for j in 4:box(pfence,Vector3(6.55+(j-1.5)*.82,.42,-.06),Vector3(.16,.84,.14),OAK,Vector3(-.12,0,.34))
		var gdoor=site("flower8",gate_at.x,gate_at.z,fixed)
		for s in [-1,1]:
			var leaf=node(gdoor,"GateLeaf",Vector3(s*1.32,0,0),-s*1.18 if fixed else 0.)
			if not fixed:leaf.rotation.z=.22*s
			for j in 5:box(leaf,Vector3(-s*(.18+j*.22),.68,0),Vector3(.14,1.28,.09),IVORY if fixed else OAK)
			for h in [.38,1.02]:box(leaf,Vector3(-s*.62,h,.06),Vector3(1.24,.11,.09),IVORY if fixed else OAK)
	var gpaint=site("flower32",gate_at.x,gate_at.z)
	for s in [-1,1]:
		box(gpaint,Vector3(s*1.46,1.12,.16),Vector3(.30,2.16,.05),TEAL)
		ball(gpaint,Vector3(s*1.46,2.32,0),.21,BRASS)
	box(gpaint,Vector3(0,2.52,0),Vector3(3.16,.16,.24),TEAL)

	# Hedges (flower31 before/after neatly clipped), letterbox (flower38 before/after)
	for neat in [false,true]:
		var hd=site("flower31",-5.42,-3.32,neat)
		for i in 4:
			if neat:box(hd,Vector3((i-1.5)*.92,.58,0),Vector3(.88,1.16,.76),"4d9132")
			else:k.hedge(hd,(i-1.5)*.92,0,1.18,"6c8c30")
		var lbox=site("flower38",-1.22,-2.32,neat)
		if not neat:lbox.rotation.z=.45
		box(lbox,Vector3(0,.62,0),Vector3(.11,1.24,.11),OAK)
		box(lbox,Vector3(0,1.22,0),Vector3(.40,.38,.52),TEAL if neat else "7a5a44")
		box(lbox,Vector3(.24,1.46,0),Vector3(.05,.40,.05),RED)

	# Gravel path (flower34), dug beds (flower10), daisies (flower2), tulips (flower3), lavender (flower33), fence roses (flower36), wildflower strip (flower39), herbs (flower46)
	var gpath=site("flower34",-2.88,-4.15)
	for j in 6:box(gpath,Vector3(0,.035,-j*.68+1.5),Vector3(1.56,.07,.62),"d4b087")
	var dug=site("flower10",4.42,-1.92)
	box(dug,Vector3(0,.10,0),Vector3(3.52,.20,1.12),"663a24")
	for i in 5:box(dug,Vector3((i-2)*.66,.22,0),Vector3(.42,.08,.96),"542e1b")
	var daisies=site("flower2",4.42,-1.92)
	for i in 7:k.flowers(daisies,(i-3)*.50,0,1.05,IVORY,.22)
	var tulips=site("flower3",-5.68,-1.52)
	k.bed(tulips,0,0,RED,5)
	var lav=site("flower33",-5.55,2.72)
	k.bed(lav,0,0,LAVENDER,5)
	var frose=site("flower36",.32,-2.42)
	for i in 3:rose_bush(frose,Vector3((i-1)*1.08,0,0),ROSE,.92)
	var wild=site("flower39",5.72,2.75)
	for i in 8:k.flowers(wild,(i-3.5)*.46,(i%2-.5)*.42,1.05,k.COLS[i%5])
	var hpots=site("flower46",-1.62,2.85)
	for i in 4:
		var x=(i-1.5)*.56
		cyl(hpots,Vector3(x,.18,0),.19,.34,"c85633",Vector3(PI,0,0),"pot")
		for l in 4:ball(hpots,Vector3(x+cos(l*1.57)*.09,.44,sin(l*1.57)*.09),.11,pick(["429642","62b243","36803e"]))

	# Welcome bench (flower12), bird bath (flower35), watering cans (flower11, flower43), hanging basket (flower37), trellis (flower41) + sweet peas (flower42), garden arch (flower45)
	var wbench=site("flower12",1.85,2.92)
	k.bench(wbench,Vector3.ZERO,-.12,.92)
	box(wbench,Vector3(0,1.02,-.42),Vector3(2.04,.44,.12),IVORY)
	var bath=site("flower35",2.05,-3.22)
	cyl(bath,Vector3(0,.46,0),.16,.92,IVORY)
	cyl(bath,Vector3(0,.94,0),.54,.16,IVORY,Vector3(PI,0,0),"pot")
	cyl(bath,Vector3(0,1.02,0),.46,.04,"65d4e8")
	var can1=site("flower11",2.95,-1.15)
	watering_can(can1,Vector3.ZERO,TEAL,.4)
	var cans=site("flower43",4.85,-.75)
	watering_can(cans,Vector3(-.36,0,0),BRASS,-.2)
	watering_can(cans,Vector3(.38,0,.14),RED,.5)
	var hbasket=site("flower37",-.85,-2.52)
	cyl(hbasket,Vector3(0,1.15,0),.05,2.30,INK)
	bar(hbasket,Vector3(0,2.24,0),Vector3(.55,2.24,0),.04,INK)
	var hb=node(hbasket,"Basket",Vector3(.52,2.22,0))
	k.sway.append([hb,1.7,.08])
	bar(hb,Vector3(0,0,0),Vector3(0,-.48,0),.018,INK)
	k.pot(hb,Vector3(0,-.72,0),.78,BLUSH)
	var trellis=site("flower41",.55,-4.45)
	for s in [-1,1]:box(trellis,Vector3(s*1.05,1.15,0),Vector3(.10,2.30,.10),IVORY)
	for r in 5:bar(trellis,Vector3(-1.05,.35+r*.44,0),Vector3(1.05,.35+r*.44,0),.035,IVORY)
	for c in 4:bar(trellis,Vector3((c-1.5)*.56,.15,0),Vector3((c-1.5)*.56,2.25,0),.03,IVORY)
	var peas=site("flower42",.55,-4.35)
	for i in 9:
		var pt=Vector3(rand(-.9,.9),rand(.45,2.05),.06)
		ball(peas,pt,.16,LEAF)
		k.blossom(peas,pt+Vector3(0,0,.12),.15,pick([BLUSH,LAVENDER,IVORY]),true)
	var garch=site("flower45",-2.88,-2.44)
	for i in 16:
		var r=i*PI/16.
		var p0=Vector3(cos(r)*1.46,2.14+sin(r)*1.42,0)
		var p1=Vector3(cos(r+.20)*1.46,2.14+sin(r+.20)*1.42,0)
		beam(garch,p0,p1,.22,.22,IVORY)
		if i%2==0:k.blossom(garch,p0+Vector3(0,0,.22),.20,BRASS,true)

	# Beehives (flower30), Mayor's honey stand (flower40), open garden day (flower47)
	var hives=site("flower30",4.32,-4.05)
	for i in 3:k.hive(hives,(i-1)*1.24,0)
	var honey=site("flower40",6.22,-1.52)
	k.bench(honey,Vector3.ZERO,-.22,.82)
	for i in 4:honey_jar(honey,Vector3((i-1.5)*.38,.82,0),BRASS)
	var openday=site("flower47",-2.72,2.95)
	pennants(openday,-2.5,2.5,2.55,0)
	k.picnic(openday,Vector3(0,0,.45))

# ── ROSE ARCH · 27 jobs ──────────────────────────────────────────────────────
func rose_arch():
	for i in 2:
		k.fence(world,-6.27+i*6.60,-2.51-i*.07,3.78,.16 if i==0 else -.14)
		k.tree(world,-6.32+i*12.934,-5.089,.99,false,true)
	# Cleanup: dead stems (flower13), thorny brambles (flower14), swept brick path (flower18 before/after)
	weeds_patch("flower13",-4.42,-1.32,true)
	weeds_patch("flower14",-.25,-1.58,false)
	for clean in [false,true]:
		var bpath=site("flower18",-2.88,-4.15,clean)
		for j in 7:
			for s in [-1,0,1]:
				box(bpath,Vector3(s*.44,.04,-j*.56+1.6),Vector3(.40,.07,.50),"c8694e" if clean else "7e6250")
		if not clean:
			for i in 12:ball(bpath,Vector3(rand(-.65,.65),.10,rand(-1.8,1.8)),Vector3(.12,.04,.08),"6b543a")

	# Permanent arch bases so arch frame (flower4), climbers (flower17, flower20, flower49), fairy lights (flower59) work independently
	var arch_pos=Vector3(-2.884,0,-2.444)
	for s in [-1,1]:box(world,arch_pos+Vector3(s*1.464,.23,0),Vector3(.52,.47,.54),"b99174")
	var frame=site("flower4",arch_pos.x,arch_pos.z)
	for s in [-1,1]:box(frame,Vector3(s*1.464,1.15,0),Vector3(.26,2.18,.27),IVORY)
	for i in 18:
		var r=i*PI/18.
		beam(frame,Vector3(cos(r)*1.46,2.12+sin(r)*1.41,0),Vector3(cos(r+.178)*1.46,2.12+sin(r+.178)*1.41,0),.26,.27,IVORY)
	var climb=site("flower17",arch_pos.x,arch_pos.z)
	for s in [-1,1]:
		for i in 6:
			var at=Vector3(s*1.46+cos(i*2.7)*.10,.58+i*.32,.19)
			ball(climb,at,.22,LEAF)
			k.blossom(climb,at+Vector3(0,0,.18),.21,ROSE,true)
	var trained=site("flower20",arch_pos.x,arch_pos.z)
	for i in 15:
		var r=i*PI/14.
		var p0=Vector3(cos(r)*1.46,2.12+sin(r)*1.41,.14)
		ball(trained,p0,.30,pick(["497d28","6ca830","548831"]))
		k.blossom(trained,p0+Vector3(0,.04,.28),.24,pick([ROSE,BLUSH,IVORY]),true)
	var ties=site("flower49",arch_pos.x,arch_pos.z)
	for s in [-1,1]:
		for h in [.95,1.65,2.25]:
			ring(ties,Vector3(s*1.46,h,.04),.22,BRASS)
			ball(ties,Vector3(s*1.46,h,.26),.08,RED)
	var flites=site("flower59",arch_pos.x,arch_pos.z)
	fairy_strand(flites,Vector3(-1.46,2.25,.24),Vector3(1.46,2.25,.24),-.95,9)

	# Fountain: cracked dry base before/after (flower15), basin clean (flower53), water fill + animated spray (flower19), painted trim (flower63)
	var fpos=Vector3(3.262,0,-3.645)
	cyl(world,fpos+Vector3(0,.24,0),1.71,.46,"c59772")
	for fixed in [false,true]:
		var fbody=site("flower15",fpos.x,fpos.z,fixed)
		ring(fbody,Vector3(0,.55,0),1.82,IVORY if fixed else "9c8570")
		cyl(fbody,Vector3(0,.99,0),.30,1.04,"f1c992" if fixed else "9e8b76",Vector3.ZERO,"pot")
		cyl(fbody,Vector3(0,1.48,0),.82,.38,IVORY if fixed else "8e7d6c",Vector3(PI,0,0),"pot")
		ball(fbody,Vector3(0,1.80,0),.23,BRASS if fixed else "7a6b5e")
		if not fixed:
			for c in 4:bar(fbody,Vector3(cos(c*1.6)*1.65,.12,sin(c*1.6)*1.65),Vector3(cos(c*1.6)*1.65,.58,sin(c*1.6)*1.65),.04,INK)
		var basin=site("flower53",fpos.x,fpos.z,fixed)
		if not fixed:
			for i in 10:ball(basin,Vector3(rand(-1.1,1.1),.52,rand(-1.1,1.1)),Vector3(.22,.05,.18),"5a7432")
		else:
			ring(basin,Vector3(0,.54,0),1.48,"d8f0f2")
	var fill=site("flower19",fpos.x,fpos.z)
	cyl(fill,Vector3(0,.575,0),1.48,.06,"58c6d5")
	cyl(fill,Vector3(0,1.688,0),.758,.082,"70cfe7")
	for j in 8:
		var axis=Vector3(cos(j*PI/4.),0,sin(j*PI/4.))
		for l in 6:
			var drop=node(fill,"Droplet")
			piece(drop,"dot",Vector3.ZERO,Vector3(.041,.102,.041),"b3f6ff")
			k.splashes.append([drop,axis,l/6.+j*.216])
	var fpaint=site("flower63",fpos.x,fpos.z)
	ring(fpaint,Vector3(0,.46,0),1.86,TEAL)
	ring(fpaint,Vector3(0,1.48,0),.86,BRASS)

	# Rose beds, feeding, pruning, bushes, lilies, forget-me-nots, petals
	var feed=site("flower48",-5.25,-1.52)
	for i in 3:rose_bush(feed,Vector3((i-1)*.85,0,0),BLUSH,.98)
	var bushes=site("flower50",1.05,-1.65)
	for i in 4:rose_bush(bushes,Vector3((i-1.5)*.82,0,(i%2-.5)*.28),pick([ROSE,RED,BLUSH]),.92)
	for neat in [false,true]:
		var old_roses=site("flower57",-5.85,2.75,neat)
		for i in 3:rose_bush(old_roses,Vector3((i-1)*.92,0,0),ROSE if neat else "8f454c",.88 if neat else 1.24)
	var lilies=site("flower54",5.62,-1.55)
	for i in 5:k.flowers(lilies,(i-2)*.52,0,1.12,IVORY)
	var forget=site("flower61",-3.52,2.95)
	k.bed(forget,0,0,"5996f5",5)
	var pcollect=site("flower51",-.85,2.85)
	k.basket(pcollect,Vector3.ZERO)
	for i in 9:ball(pcollect,Vector3(rand(-.24,.24),.44,rand(-.24,.24)),.09,pick([ROSE,BLUSH]))
	var petals=site("flower21",-.45,1.25)
	for i in 32:ball(petals,Vector3(rand(-2.2,2.2),.035,rand(-.72,.72)),Vector3(.11,.02,.08),pick([ROSE,BLUSH,"ff6b96"]),Vector3(0,i,0))

	# Pergola (flower56), mosaic (flower55), hedge maze (flower58), love seat (flower60), honey (flower52), candles (flower62), bird feeder (flower64), rose festival (flower65)
	var pergola=site("flower56",-6.12,-4.42)
	for s in [-1,1]:
		for e in [-1,1]:box(pergola,Vector3(s*1.05,1.15,e*.82),Vector3(.14,2.30,.14),IVORY)
	for j in 5:box(pergola,Vector3(0,2.34,(j-2)*.42),Vector3(2.45,.12,.10),IVORY)
	for j in 6:k.blossom(pergola,Vector3(rand(-1.,1.),2.44,rand(-.6,.6)),.20,ROSE)
	var mosaic=site("flower55",.15,2.95)
	cyl(mosaic,Vector3(0,.035,0),.95,.05,IVORY)
	for i in 8:
		var a=i*TAU/8.
		box(mosaic,Vector3(cos(a)*.52,.06,sin(a)*.52),Vector3(.30,.04,.24),[ROSE,TEAL,BRASS,BLUSH][i%4],Vector3(0,-a,0))
	cyl(mosaic,Vector3(0,.07,0),.28,.04,BRASS)
	var maze=site("flower58",6.35,-3.65)
	box(maze,Vector3(0,.58,-1.1),Vector3(2.4,1.16,.48),"478a32")
	box(maze,Vector3(1.1,.58,0),Vector3(.48,1.16,2.4),"478a32")
	box(maze,Vector3(-.4,.58,.8),Vector3(1.6,1.16,.48),"569c3a")
	var loveseat=site("flower60",2.35,2.88)
	k.bench(loveseat,Vector3.ZERO,-.15,.84)
	box(loveseat,Vector3(0,1.00,-.40),Vector3(1.88,.44,.12),ROSE)
	for s in [-1,1]:box(loveseat,Vector3(s*.88,.76,0),Vector3(.12,.42,.74),IVORY)
	var rhoney=site("flower52",4.45,2.85)
	k.bench(rhoney,Vector3.ZERO,.12,.76)
	for i in 3:honey_jar(rhoney,Vector3((i-1)*.38,.76,0),"f5829a")
	var rcandles=site("flower62",5.85,2.82)
	for i in 4:
		var pt=Vector3((i-1.5)*.34,0,(i%2-.5)*.24)
		cyl(rcandles,pt+Vector3(0,.22,0),.12,.42,[ROSE,BLUSH,IVORY,ROSE][i])
		piece(rcandles,"shine",pt+Vector3(0,.48,0),Vector3(.05,.09,.05),"ffe878")
	var bfeed=site("flower64",5.95,-1.22)
	cyl(bfeed,Vector3(0,.92,0),.05,1.84,INK)
	cyl(bfeed,Vector3(0,1.72,0),.32,.26,ROSE,Vector3.ZERO,"cone")
	cyl(bfeed,Vector3(0,1.34,0),.28,.07,IVORY)
	var fest=site("flower65",-.32,-1.18)
	pennants(fest,-5.4,5.4,2.88,0)
	for x in [-5.84,.45,6.13]:
		k.lantern(fest,Vector3(x,0,-.12))
		k.pot(fest,Vector3(x+.52,0,-.15),.96,ROSE)

# ── GREENHOUSE · 27 jobs ─────────────────────────────────────────────────────
func greenhouse():
	var at=Vector3(-1.527,0,-4.463)
	var frame=node(world,"Winter_garden",at)
	var coat="268775"
	k.tree(world,6.158,-5.431,1.033,false,true)
	for s in [-1,1]:
		box(frame,Vector3(3.616*s,1.516,0),Vector3(.156,3.129,4.41),coat)
		for i in 7:box(frame,Vector3((.78+i*.47)*s,.381,2.169),Vector3(.488,.791,.271),"3fa98a")
		for j in 5:beam(frame,Vector3(3.616*s,2.97,-2.15+j*1.085),Vector3(0,4.735,-2.15+j*1.085),.14,.146,"a3d486")
		for side in [-1,1]:
			for i in 5:box(frame,Vector3((.716+i*.724)*s,1.49,side*2.175),Vector3(.112,3.02,.134),coat)
			for h in [1.894,2.988]:box(frame,Vector3(2.16*s,h,side*2.197),Vector3(3.01,.094,.14),coat)
	box(frame,Vector3(0,4.73,0),Vector3(.157,.17,4.5),coat)

	# Cleanup & gate: broken glass (flower22), boarded entrance + indoor weeds (flower23 gates entry!)
	var shards=site("flower22",-1.52,-1.45,false)
	for i in 14:box(shards,Vector3(rand(-1.1,1.1),.04,rand(-.55,.55)),Vector3(.22,.02,.18),"a8ebf5",Vector3(.08,i*1.1,.15))
	var blocked_door=attached(frame,"flower23",Vector3(0,0,2.24),false)
	for i in [-1,0,1]:box(blocked_door,Vector3(0,1.37+i*.54,0),Vector3(1.74,.31,.12),OAK,Vector3(0,0,.16*i))
	for i in 9:bar(blocked_door,Vector3(rand(-.7,.7),0,.28),Vector3(rand(-.7,.7),.48,.28),.03,"546e2b")
	var doorway_trim=attached(frame,"flower23",Vector3(0,0,2.32))
	for s in [-1,1]:box(doorway_trim,Vector3(.76*s,1.55,0),Vector3(.19,3.10,.19),"fbe386")
	box(doorway_trim,Vector3(0,3.08,0),Vector3(1.92,.20,.23),"fbe386")

	# Glass panes (flower24), clean glass dust (flower67 before/after), vents (flower68 before/after), repaint frame (flower80)
	var panels=attached(frame,"flower24",Vector3.ZERO)
	var glass=StandardMaterial3D.new()
	glass.albedo_color=Color(.424,.87,.94,.361)
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.cull_mode=BaseMaterial3D.CULL_DISABLED
	var panel_mesh=BoxMesh.new()
	for s in [-1,1]:
		for side in [-1,1]:
			var panel=MeshInstance3D.new()
			panel.mesh=panel_mesh
			panel.material_override=glass
			if side==1:
				panel.position=Vector3(2.139*s,1.726,2.16)
				panel.scale=Vector3(2.931,2.494,.052)
			else:
				panel.position=Vector3(1.81*s,3.831,0)
				panel.rotation.z=-s*.456
				panel.scale=Vector3(3.95,.072,4.339)
			panels.add_child(panel)
	for clean in [false,true]:
		var glaze=attached(frame,"flower67",Vector3(0,1.8,2.24),clean)
		for s in [-1,1]:
			if not clean:
				for i in 5:ball(glaze,Vector3(s*(1.3+i*.42),rand(-.6,.6),0),Vector3(.26,.18,.04),"8b9c7a")
			else:
				for i in 2:bar(glaze,Vector3(s*(1.4+i*.8),-.3,.04),Vector3(s*(1.8+i*.8),.35,.04),.03,IVORY)
		var vents=attached(frame,"flower68",Vector3(0,4.55,0),clean)
		for s in [-1,1]:
			box(vents,Vector3(s*.68,0,0),Vector3(1.22,.08,1.85),IVORY if clean else "7c8c82",Vector3(0,0,-s*(.18 if clean else .45)))
	var repaint=attached(frame,"flower80",Vector3(0,0,2.22))
	for s in [-1,1]:
		box(repaint,Vector3(3.62*s,1.52,0),Vector3(.18,3.16,.18),IVORY)
		box(repaint,Vector3(2.16*s,2.99,0),Vector3(3.04,.12,.16),IVORY)

	# Structural upgrades attached to frame: hanging baskets (flower27, flower76), watering system (flower70), thermometer (flower72), fairy lights (flower29)
	var bsk1=attached(frame,"flower27",Vector3(0,2.82,1.65))
	for s in [-1,1]:
		var b=node(bsk1,"Hang1",Vector3(s*1.72,0,0))
		k.sway.append([b,1.2+s,.07])
		bar(b,Vector3.ZERO,Vector3(0,-.52,0),.018,INK)
		k.pot(b,Vector3(0,-.75,0),.76,ROSE)
	var bsk2=attached(frame,"flower76",Vector3(0,2.82,-.45))
	for s in [-1,1]:
		var b=node(bsk2,"Hang2",Vector3(s*2.15,0,0))
		k.sway.append([b,2.4+s,.07])
		bar(b,Vector3.ZERO,Vector3(0,-.48,0),.018,INK)
		k.pot(b,Vector3(0,-.72,0),.76,LAVENDER)
	var pipes=attached(frame,"flower70",Vector3(0,2.85,0))
	bar(pipes,Vector3(-3.2,0,0),Vector3(3.2,0,0),.045,"c97d42")
	for i in 5:
		var x=(i-2)*1.3
		cyl(pipes,Vector3(x,-.12,0),.06,.16,BRASS)
		piece(pipes,"dot",Vector3(x,-.34,0),Vector3(.05,.12,.05),"9ef4ff")
	var therm=attached(frame,"flower72",Vector3(1.12,1.92,2.25))
	box(therm,Vector3.ZERO,Vector3(.26,.78,.06),IVORY)
	cyl(therm,Vector3(0,-.18,.04),.07,.10,RED)
	bar(therm,Vector3(0,-.16,.04),Vector3(0,.26,.04),.022,RED)
	var fairy=attached(frame,"flower29",Vector3(0,3.12,2.28))
	fairy_strand(fairy,Vector3(-3.4,0,0),Vector3(3.4,0,0),.42,11)

	# Potting tables (flower25 before/after), cracked pots (flower26 before/after), shelves (flower69), seed library (flower81), beeswax (flower74), candles (flower79)
	for upright in [false,true]:
		var tbls=site("flower25",-5.85,-1.55,upright)
		if upright:k.bench(tbls,Vector3.ZERO,.14,.92)
		else:
			var t=k.bench(tbls,Vector3(0,.42,0),.14,.92)
			t.rotation.x=1.42
		var cpots=site("flower26",-3.85,-1.48,upright)
		for i in 3:
			if upright:k.pot(cpots,Vector3((i-1)*.52,0,0),.82,k.COLS[i])
			else:cyl(cpots,Vector3((i-1)*.52,.14,0),.20,.30,"a65035",Vector3(1.3,i,.4),"pot")
	var shelves=site("flower69",3.25,-4.35)
	for s in [-1,1]:box(shelves,Vector3(s*.92,.98,0),Vector3(.10,1.96,.52),OAK)
	for r in 3:
		box(shelves,Vector3(0,.42+r*.58,0),Vector3(1.94,.08,.54),HONEY)
		for c in 3:k.pot(shelves,Vector3((c-1)*.56,.46+r*.58,0),.55,k.COLS[(r+c)%5])
	var slib=site("flower81",5.42,-2.95)
	box(slib,Vector3(0,.92,0),Vector3(1.36,1.82,.64),OAK)
	for r in 3:
		for c in 3:
			box(slib,Vector3((c-1)*.38,.42+r*.48,.34),Vector3(.30,.32,.06),IVORY)
			ball(slib,Vector3((c-1)*.38,.42+r*.48,.39),.06,k.COLS[(r+c)%5])
	var wax=site("flower74",-.15,2.85)
	k.bench(wax,Vector3.ZERO,0,.78)
	for i in 3:cyl(wax,Vector3((i-1)*.38,.86,0),.15,.22,BRASS)
	var hcandles=site("flower79",2.05,2.92)
	for i in 4:
		var pt=Vector3((i-1.5)*.34,0,(i%2-.5)*.22)
		cyl(hcandles,pt+Vector3(0,.22,0),.12,.42,BRASS)
		piece(hcandles,"shine",pt+Vector3(0,.48,0),Vector3(.05,.09,.05),"fff08a")

	# Botanical collections: lilies & orchids (flower28), potted orchids (flower66), rare lilies (flower78), cacti (flower71), seedlings (flower73), lemon tree (flower75), misted ferns (flower77), giant sunflower (flower82), festival garden (flower5), flower show (flower83)
	var lor=site("flower28",.32,-1.52)
	for i in 4:k.pot(lor,Vector3((i-1.5)*.54,0,0),.88,[LAVENDER,BLUSH,IVORY,ROSE][i])
	var orchids=site("flower66",-3.85,-4.25)
	for i in 3:
		var x=(i-1)*.58
		k.pot(orchids,Vector3(x,0,0),.86,LAVENDER)
		k.blossom(orchids,Vector3(x,.86,.10),.24,"d475f5",true)
	var rlilies=site("flower78",.82,-4.25)
	for i in 3:
		var x=(i-1)*.58
		k.pot(rlilies,Vector3(x,0,0),.86,"ff9654")
		k.blossom(rlilies,Vector3(x,.88,.10),.24,"ffb84d",true)
	var cacti=site("flower71",2.65,-2.35)
	box(cacti,Vector3(0,.22,0),Vector3(1.56,.42,.68),HONEY)
	for i in 3:
		var x=(i-1)*.46
		cyl(cacti,Vector3(x,.68,0),.15,.58,"4d9e48")
		ball(cacti,Vector3(x,.98,0),.15,"4d9e48")
		ball(cacti,Vector3(x,1.12,0),.07,ROSE)
	var sseed=site("flower73",-6.25,2.75)
	box(sseed,Vector3(0,.24,0),Vector3(1.62,.44,.76),OAK)
	for i in 6:ball(sseed,Vector3((i-2.5)*.24,.54,0),Vector3(.08,.18,.08),"68ba3d")
	var lemon=site("flower75",-.95,-4.25)
	cyl(lemon,Vector3(0,.32,0),.44,.62,"c85633",Vector3(PI,0,0),"pot")
	var ltree=node(lemon,"LemonTree",Vector3(0,.46,0))
	k.tree(ltree,0,0,.52,false,false)
	for i in 6:
		var a=i*TAU/6.
		ball(ltree,Vector3(cos(a)*.55,1.42+sin(i)*.18,sin(a)*.55),Vector3(.11,.15,.11),"ffe138")
	var mferns=site("flower77",-4.42,2.85)
	for i in 4:
		var pt=Vector3((i-1.5)*.58,0,(i%2-.5)*.26)
		for l in 6:
			var a=l*TAU/6.
			ball(mferns,pt+Vector3(cos(a)*.26,.28,sin(a)*.26),Vector3(.10,.05,.24),"3a9448",Vector3(-.3,-a,0))
		ball(mferns,pt+Vector3(0,.42,0),.04,"98f0ff")
	var gsun=site("flower82",6.35,-1.52)
	cyl(gsun,Vector3(0,1.25,0),.12,2.50,"4a8f34")
	for s in [-1,1]:ball(gsun,Vector3(s*.36,1.18,0),Vector3(.38,.16,.24),"5aa33c",Vector3(0,0,s*.42))
	k.blossom(gsun,Vector3(0,2.52,.08),.72,"ffd428",true)
	ball(gsun,Vector3(0,2.52,.38),.32,INK)
	var fest_bed=site("flower5",4.65,-1.95)
	k.bed(fest_bed,0,0,"fe6db9",6)
	var show=site("flower83",4.42,2.95)
	pennants(show,-2.2,2.2,2.55,0)
	cyl(show,Vector3(0,.48,0),.46,.96,IVORY)
	k.pot(show,Vector3(0,.96,0),1.05,BRASS)
