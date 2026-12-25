extends "res://workshop.gd"
## Waterside restoration scenes: Muddy Shore, Lily Pond and Boat Dock.
## Water covers x in [-6, 5.9], z in [-8.4, -0.44]. The pier/bridge sits on x = -2.
var k
var world
const OAK="97522f"
const HONEY="df9145"
const IVORY="fff0c7"
const RED="cf4835"
const TEAL="237d78"
const INK="56342c"
const BRASS="fbb13e"
const NAVY="245778"
const STONE="b4ab96"
const AQUA="4cc2d1"

func install(owner):
	k=owner
	world=k.world
	batches=k.batches
	seedling.seed=hash(k.zone)
	match k.zone:
		"muddyshore":muddy_shore()
		"lilypond":lily_pond()
		"boatdock":boat_dock()
	k.count+=count

func site(id,x,z,after=true):
	var at=Vector3(x,0,z)
	k.marks[id]=at
	return k.select(world,id,at,after)

func attached(parent,id,at,after=true):
	k.marks[id]=parent.to_global(at)
	return k.select(parent,id,at,after)

func hull(n,p,yaw,col,length_scale=1.):
	var b=node(n,"Boat",p,yaw)
	b.scale=Vector3(length_scale,1.,1.)
	for j in 13:
		var x=(j-6)*.24
		var w=.66-.02*(j-6)**2*.55
		box(b,Vector3(x,0,0),Vector3(.25,.18,w*2),"a45532")
		for s in [-1,1]:
			var h=.42+x*x*.05
			box(b,Vector3(x,h*.5-.05,w*s),Vector3(.26,h,.085),col,Vector3(.13*s,0,0))
			box(b,Vector3(x,h-.04,(w+.03)*s),Vector3(.27,.07,.11),IVORY)
	for s in [-1,1]:box(b,Vector3(s*.78,.28,0),Vector3(.26,.11,1.06),HONEY)
	return b

func pier_base(length,stone=false):
	for i in 19:
		if i%3!=0:continue
		var z=.271-length*(i+.5)/19.
		for s in [-1,1]:
			cyl(world,Vector3(-2.+s*.942,-.132,z),.148,.676,"857467" if stone else INK)

func pier_deck(id,length,col,paint_id="",lantern_id=""):
	var deck=site(id,-2.,-2.4)
	deck.position=Vector3.ZERO
	for i in 19:
		var z=.271-length*(i+.5)/19.
		box(deck,Vector3(-2.,.036,z),Vector3(1.966,.21,length/19.-.011),Color(col).lightened(rand(0,.15)))
		if i%3==0:
			for s in [-1,1]:
				cyl(deck,Vector3(-2.+s*.942,.359,z),.142,.347,col)
				cyl(deck,Vector3(-2.+s*.942,.522,z),.166,.074,IVORY)
	for s in [-1,1]:
		box(deck,Vector3(-2.+s*.938,.449,.271-length*.5),Vector3(.099,.121,length),col)
	if paint_id:
		# Painted rails/planks sit slightly proud of the permanent pilings so independent toggles always show cleanly.
		var trim=site(paint_id,-2.,-1.8)
		trim.position=Vector3.ZERO
		for i in 19:
			if i%3==0:
				var z=.271-length*(i+.5)/19.
				for s in [-1,1]:
					cyl(trim,Vector3(-2.+s*.942,.42,z),.156,.26,TEAL if col!=STONE else IVORY)
					ball(trim,Vector3(-2.+s*.942,.58,z),.09,BRASS)
		for s in [-1,1]:
			box(trim,Vector3(-2.+s*.938,.52,.271-length*.5),Vector3(.115,.08,length),IVORY if col!=STONE else TEAL)
	if lantern_id:
		var lnode=site(lantern_id,-2.,-2.2)
		lnode.position=Vector3.ZERO
		for i in [0,9,18]:
			var z=.271-length*(i+.5)/19.
			for s in [-1,1]:
				k.lantern(lnode,Vector3(-2.+s*.942,.564,z),false)
	return deck

func life_ring(n,p,rot=Vector3(PI/2,0,0)):
	var lr=node(n,"LifeRing",p)
	lr.rotation=rot
	ring(lr,Vector3.ZERO,.34,RED)
	for i in 4:
		var a=i*PI/2.
		box(lr,Vector3(cos(a)*.31,0,sin(a)*.31),Vector3(.11,.13,.15),IVORY,Vector3(0,-a,0))

func reed_clump(n,cx,cz,count_stems,h_scale=1.,col="6fa02e"):
	for i in count_stems:
		var a=i*2.4
		var at=Vector3(cx+cos(a)*rand(.05,.48),-.22,cz+sin(a)*rand(.05,.38))
		var tip=at+Vector3(rand(-.12,.12),rand(.45,.95)*h_scale,rand(-.12,.12))
		bar(n,at,tip,.028,col)
		if i%2==0:ball(n,tip,Vector3(.048,.16,.048),"8f4824")

func fish_ring(parent,center,radius,body_col,accent_col,speed,phase):
	var pivot=node(parent,"Swimmer",center)
	ball(pivot,Vector3(radius,0,0),Vector3(.14,.12,.35),body_col)
	ball(pivot,Vector3(radius,.02,-.06),Vector3(.145,.11,.10),accent_col)
	ball(pivot,Vector3(radius,0,.36),Vector3(.17,.065,.09),body_col)
	k.flags.append([pivot,speed,phase])

func frog_prop(n,p,pad=true):
	if pad:cyl(n,p+Vector3(0,-.02,0),.44,.07,"4f8c46")
	ball(n,p+Vector3(0,.18,0),Vector3(.26,.22,.29),"73b539")
	for s in [-1,1]:
		ball(n,p+Vector3(s*.14,.33,.12),.10,"89cc49")
		ball(n,p+Vector3(s*.14,.37,.19),.055,INK)

func pennants(n,x1,x2,y,z):
	for s in [x1,x2]:cyl(n,Vector3(s,y*.5,z),.046,y,TEAL)
	var last=Vector3(x1,y,z)
	for i in 10:
		var u=(i+1)*.1
		var tip=Vector3(lerpf(x1,x2,u),y-.42*sin(PI*u),z)
		bar(n,last,tip,.016,INK)
		k.cloth_sail(n,[last,tip,(last+tip)*.5-Vector3.UP*.39],k.COLS[i%5])
		last=tip

# ── MUDDY SHORE · 27 jobs ────────────────────────────────────────────────────
func muddy_shore():
	k.tree(world,-7.29,-4.045,1.2)
	k.tree(world,7.25,-3.62,.96)
	pier_base(5.595,false)
	k.animal(world,Vector3(-4.416,-.538,-3.423),"duck",.785)
	k.animal(world,Vector3(4.385,-.538,-2.484),"duck",.597)

	# Cleanup jobs in shallows and bank
	var old_tyre=site("aqua2",-3.62,-1.42,false)
	ring(old_tyre,Vector3(0,-.04,0),.44,"3a3b42",Vector3(.42,.3,0))
	var bottles=site("aqua6",1.25,-.28,false)
	for i in 7:
		var pt=Vector3((i-3)*.34,.08,(i%2-.5)*.32)
		cyl(bottles,pt,.07,.24,pick(["5ab082","d66242","96b8c4"]),Vector3(1.2,i*.9,0))
	var sticks=site("aqua7",-4.38,-2.48,false)
	for i in 8:
		var pt=Vector3(rand(-.9,.9),-.16,rand(-.55,.55))
		bar(sticks,pt,pt+Vector3(rand(-.5,.5),.04,rand(-.3,.3)),.035,"6e4b30")
	var big_tyre=site("aqua8",.42,-2.25,false)
	ring(big_tyre,Vector3(0,.02,0),.66,"30323a",Vector3(.25,-.4,0))
	var reeds1=site("aqua9",2.68,-.88,false)
	reed_clump(reeds1,0,0,12,1.25,"7b8d32")
	var reeds2=site("aqua31",-5.25,-1.12,false)
	reed_clump(reeds2,0,0,14,1.3,"697c2f")
	for clean in [false,true]:
		var rocks=site("aqua10",-6.32,-.78,clean)
		for i in 4:
			var pt=Vector3((i-1.5)*.48,.08,(i%2-.5)*.28)
			box(rocks,pt,Vector3(.44,.34,.38),"b8afa0" if clean else "596b34",Vector3(.1,i*.7,.15))
	var shallows=site("aqua41",-4.15,-1.25,false)
	for i in 9:ball(shallows,Vector3(rand(-.85,.85),-.16,rand(-.45,.45)),Vector3(.26,.06,.18),"5a6b31")

	# Jetty (aqua30 gates walk onto pier), sawn planks (aqua29), painted jetty (aqua43), life ring (aqua40)
	pier_deck("aqua30",5.595,"b86c39","aqua43")
	var planks=site("aqua29",-5.35,2.52)
	for j in 5:
		box(planks,Vector3(0,.10+j*.11,0),Vector3(1.85,.09,.36),pick([HONEY,"cc8243","b86f38"]),Vector3(0,(j%2)*.06,0))
	var ring_post=site("aqua40",-3.12,.38)
	cyl(ring_post,Vector3(0,.78,0),.07,1.56,OAK)
	life_ring(ring_post,Vector3(0,1.08,.10))

	# Pebble shore (aqua11, aqua34)
	var shore1=site("aqua11",-.35,.22)
	for i in 16:ball(shore1,Vector3(rand(-1.25,1.25),.04,rand(-.36,.36)),Vector3(rand(.11,.19),.06,rand(.10,.17)),pick(["c8bca8","a89d8c","d8cdb8"]))
	var shore2=site("aqua34",2.85,.12)
	for i in 16:ball(shore2,Vector3(rand(-1.15,1.15),.04,rand(-.34,.34)),Vector3(rand(.12,.20),.06,rand(.10,.16)),pick(["d4c9b6","9ea8ad","c2b59f"]))

	# Fishing spot (aqua12), stool (aqua32 before/after), bait box (aqua35), sign (aqua44), nets (aqua38)
	var fspot=site("aqua12",4.42,.22)
	for s in [-1,1]:cyl(fspot,Vector3(s*.42,.56,0),.05,1.12,OAK)
	bar(fspot,Vector3(-.46,.92,0),Vector3(.46,.92,0),.04,HONEY)
	for j in 2:
		bar(fspot,Vector3((j*2-1)*.22,.12,.12),Vector3((j*2-1)*.28,1.88,-.68),.022,"b37a3a")
		bar(fspot,Vector3((j*2-1)*.28,1.88,-.68),Vector3((j*2-1)*.28,.42,-1.18),.008,IVORY)
	for fixed in [false,true]:
		var stool=site("aqua32",5.58,.32,fixed)
		if not fixed:stool.rotation.z=.72
		cyl(stool,Vector3(0,.48,0),.32,.09,HONEY)
		for i in 3:
			var a=i*TAU/3.
			bar(stool,Vector3(cos(a)*.20,.46,sin(a)*.20),Vector3(cos(a)*.28,0,sin(a)*.28),.035,OAK)
	var bait=site("aqua35",3.45,2.78)
	box(bait,Vector3(0,.28,0),Vector3(.92,.48,.58),RED)
	box(bait,Vector3(0,.54,0),Vector3(.96,.08,.62),IVORY)
	ring(bait,Vector3(0,.62,0),.18,BRASS,Vector3(0,0,0))
	var fsign=site("aqua44",6.48,.55)
	box(fsign,Vector3(0,.78,0),.12*Vector3(1,13,1),OAK)
	box(fsign,Vector3(0,1.32,0),Vector3(1.24,.66,.12),TEAL)
	ball(fsign,Vector3(0,1.32,.10),Vector3(.32,.14,.05),IVORY)
	ball(fsign,Vector3(.30,1.32,.10),Vector3(.12,.16,.05),IVORY)
	var nets=site("aqua38",6.72,-1.52)
	for s in [-1,1]:cyl(nets,Vector3(s*.88,.95,0),.06,1.90,OAK)
	bar(nets,Vector3(-.92,1.82,0),Vector3(.92,1.82,0),.05,OAK)
	for i in 7:
		var x=(i-3)*.26
		bar(nets,Vector3(x,1.80,0),Vector3(x,.52+.14*sin(i),.06),.016,"e3cfa6")
	for r in 4:
		bar(nets,Vector3(-.82,.72+r*.32,.04),Vector3(.82,.72+r*.32,.04),.014,"e3cfa6")

	# Raft (aqua33), canoe (aqua36 before/after), rowing boat (aqua45)
	var raft=site("aqua33",-4.55,-4.42)
	k.sway.append([raft,1.1,.035])
	for i in 6:cyl(raft,Vector3(0,-.14,(i-2.5)*.24),.11,2.05,OAK,Vector3(0,0,PI/2))
	for s in [-1,1]:box(raft,Vector3(s*.68,-.04,0),Vector3(.10,.08,1.45),HONEY)
	for fixed in [false,true]:
		var canoe=site("aqua36",-.18,-4.52,fixed)
		var b=hull(canoe,Vector3(0,-.12,0),.28 if fixed else .55,RED if fixed else "7d4a34",.92)
		if not fixed:b.rotation.z=.28
		else:
			k.sway.append([b,2.4,.035])
			bar(b,Vector3(-1.2,.44,.28),Vector3(1.3,.48,-.38),.045,HONEY)
	var rowboat=site("aqua45",2.55,-3.85)
	var rb=hull(rowboat,Vector3(0,-.10,0),-.32,TEAL,1.05)
	k.sway.append([rb,.35,.04])
	for s in [-1,1]:bar(rb,Vector3(-.3,.38,s*.58),Vector3(.95,.34,s*1.08),.04,HONEY)

	# Frog log (aqua39), frogs (aqua3), marsh flowers (aqua37), bird hide (aqua42), fishing contest (aqua46)
	var flog=site("aqua39",1.32,-1.35)
	cyl(flog,Vector3(0,-.08,0),.22,2.15,OAK,Vector3(0,.18,PI/2))
	for j in 3:ball(flog,Vector3((j-1)*.52,.08,0),.12,"59963c")
	var frogs=site("aqua3",3.15,-1.45)
	for x in [-1.75,.15,1.85]:frog_prop(frogs,Vector3(x,-.16,rand(-.22,.22)),true)
	var mflowers=site("aqua37",-6.48,2.65)
	k.bed(mflowers,0,0,"ffbe2e",5)
	var hide=site("aqua42",6.75,-5.32)
	hide.rotation.y=-.34
	box(hide,Vector3(0,1.08,0),Vector3(2.25,2.16,1.65),OAK)
	box(hide,Vector3(0,1.42,.85),Vector3(1.62,.36,.08),INK)
	k.roof(hide,2.14,2.56,1.92,.78,"4d7845")
	var contest=site("aqua46",-.12,2.92)
	pennants(contest,-2.6,2.6,2.52,0)
	k.bench(contest,Vector3(0,0,.35),0,.82)
	cyl(contest,Vector3(0,.98,.35),.18,.34,BRASS,Vector3(PI,0,0),"pot")
	ring(contest,Vector3(0,1.06,.35),.24,BRASS)

# ── LILY POND · 27 jobs ──────────────────────────────────────────────────────
func lily_pond():
	for s in [-1,1]:k.tree(world,7.23*s,-3.415,.98,false,true)
	pier_base(8.934,true)
	k.animal(world,Vector3(-4.416,-.538,-3.423),"duck",.785)
	k.animal(world,Vector3(4.385,-.538,-2.484),"duck",.597)

	# Cleanup: floating junk, dead lily pads, algae, crooked stones, murky water clear (aqua17)
	var junk=site("aqua13",1.25,-2.85,false)
	for i in 5:box(junk,Vector3(rand(-.85,.85),-.16,rand(-.55,.55)),Vector3(.42,.08,.22),"7a5738",Vector3(.08,i*.9,.12))
	cyl(junk,Vector3(.22,-.12,.15),.18,.32,"5a646e",Vector3(1.1,.4,0))
	var dead_pads=site("aqua14",-3.95,-2.35,false)
	for i in 7:cyl(dead_pads,Vector3(rand(-1.0,1.0),-.18,rand(-.7,.7)),rand(.20,.34),.035,"786238")
	var algae=site("aqua54",2.85,-5.25,false)
	for i in 12:ball(algae,Vector3(rand(-1.1,1.1),-.18,rand(-.75,.75)),Vector3(.32,.04,.24),"5f7d32")
	var clear_fx=site("aqua17",.25,-2.25)
	for i in 7:
		var a=i*.9
		ring(clear_fx,Vector3(cos(a)*1.3,-.18,sin(a)*.8),.32,"9ff5ff")
	for neat in [false,true]:
		var stones=site("aqua16",-4.35,-.28,neat)
		for i in 6:
			box(stones,Vector3((i-2.5)*.46,.08,0),Vector3(.42,.22,.34),STONE if neat else "7c7161",Vector3(0 if neat else .22,0 if neat else i*.5,0 if neat else .34))

	# Stone bridge (aqua15 gates crossing), clean rails (aqua49), fixed steps (aqua50), bridge lanterns (aqua19), painted lantern hoods (aqua56)
	pier_deck("aqua15",8.934,STONE,"aqua49","aqua19")
	for fixed in [false,true]:
		var steps=site("aqua50",-2.,.58,fixed)
		for j in 3:
			box(steps,Vector3(0,.05+j*.05,-j*.28),Vector3(1.88,.12,.30),STONE if fixed else "837767",Vector3(0,0,0. if fixed else .14*(j-1)))
	var lpaint=site("aqua56",-2.,-1.8)
	lpaint.position=Vector3.ZERO
	for i in [0,9,18]:
		var z=.271-8.934*(i+.5)/19.
		for s in [-1,1]:
			cyl(lpaint,Vector3(-2.+s*.942,1.02,z),.25,.24,RED,Vector3.ZERO,"cone")
			ball(lpaint,Vector3(-2.+s*.942,1.16,z),.065,BRASS)

	# Stone edge repair (aqua57), stepping stone path (aqua62), willow swing (aqua60), bench (aqua61)
	var edge=site("aqua57",2.15,-.32)
	for i in 10:box(edge,Vector3((i-4.5)*.56,.08,0),Vector3(.52,.24,.38),STONE)
	var spath=site("aqua62",-4.25,2.92)
	for i in 6:cyl(spath,Vector3((i-2.5)*.54,.04,sin(i*.9)*.18),.24,.07,"cfc2ad")
	var swing=site("aqua60",-6.55,-2.35)
	var rope=node(swing,"WillowSwing",Vector3(0,2.75,0))
	k.sway.append([rope,.4,.11])
	for s in [-1,1]:bar(rope,Vector3(s*.40,0,0),Vector3(s*.40,-2.05,0),.028,HONEY)
	box(rope,Vector3(0,-2.05,0),Vector3(.98,.12,.46),TEAL)
	var seat=site("aqua61",3.65,2.85)
	k.bench(seat,Vector3.ZERO,-.12,.92)
	box(seat,Vector3(0,1.02,-.42),Vector3(2.04,.44,.12),TEAL)

	# Pond life: goldfish (aqua4), koi (aqua20), koi food (aqua51), fish shelter (aqua55), duck house (aqua52)
	var gold=site("aqua4",.15,-3.65)
	for j in 4:fish_ring(gold,Vector3(0,-.20,0),.55+j*.28,"ffbe2e","fff0a6",1.1-.12*j,j*1.5)
	var koi=site("aqua20",2.55,-4.15)
	for j in 5:fish_ring(koi,Vector3(0,-.20,0),.72+j*.38,["ff6b26","fff2de","f24635","ff9d26","ffffff"][j],RED,.85-.09*j,j*1.2)
	var kfeed=site("aqua51",-.42,.25)
	cyl(kfeed,Vector3(0,.18,0),.28,.32,OAK,Vector3(PI,0,0),"pot")
	for i in 7:ball(kfeed,Vector3(cos(i)*.14,.36,sin(i)*.14),.055,BRASS)
	var shelter=site("aqua55",4.25,-6.25)
	for s in [-1,1]:
		for e in [-1,1]:cyl(shelter,Vector3(s*.72,.28,e*.52),.08,1.15,OAK)
	k.roof(shelter,.88,1.88,1.42,.56,TEAL)
	var dhouse=site("aqua52",-4.45,-5.85)
	k.sway.append([dhouse,.8,.03])
	box(dhouse,Vector3(0,-.08,0),Vector3(1.52,.18,1.32),HONEY)
	box(dhouse,Vector3(0,.46,0),Vector3(1.16,.92,.98),IVORY)
	k.roof(dhouse,.92,1.42,1.22,.56,RED)
	box(dhouse,Vector3(0,.28,.51),Vector3(.42,.52,.06),INK)

	# Flora & water features: pink lotus (aqua18), lily pads (aqua48), prize water lily (aqua58), irises (aqua53), punt (aqua47), fountain (aqua59)
	var lotus=site("aqua18",1.85,-3.85)
	for i in 8:k.blossom(lotus,Vector3(rand(-1.8,1.8),-.10,rand(-1.8,1.8)),.32,"ff8db2")
	var pads=site("aqua48",3.35,-2.55)
	for i in 9:cyl(pads,Vector3(rand(-1.4,1.4),-.18,rand(-.9,.9)),rand(.22,.38),.035,"459c52")
	var wlily=site("aqua58",1.15,-5.35)
	cyl(wlily,Vector3(0,-.17,0),.58,.05,"3e914d")
	for i in 8:
		var a=i*TAU/8.
		ball(wlily,Vector3(cos(a)*.28,-.06,sin(a)*.28),Vector3(.18,.18,.12),"ff78a8",Vector3(0,-a,-.55))
	ball(wlily,Vector3(0,.02,0),.15,BRASS)
	var irises=site("aqua53",-6.38,-.95)
	for i in 6:
		var p=Vector3((i%3-1)*.46,0,(i/3-.5)*.46)
		bar(irises,p,p+Vector3(0,.68,0),.026,"4b8e3e")
		k.blossom(irises,p+Vector3(0,.68,0),.22,"6d5ce6",true)
	var punt=site("aqua47",-4.35,-4.05)
	var pb=hull(punt,Vector3(0,-.12,0),.24,OAK,.88)
	k.sway.append([pb,1.6,.03])
	bar(pb,Vector3(-.8,.42,.25),Vector3(1.1,.46,-.25),.04,HONEY)
	var pfountain=site("aqua59",1.35,-2.25)
	cyl(pfountain,Vector3(0,-.04,0),.68,.26,STONE)
	cyl(pfountain,Vector3(0,.28,0),.22,.46,IVORY)
	ball(pfountain,Vector3(0,.56,0),.16,BRASS)
	for j in 6:
		var axis=Vector3(cos(j*TAU/6.),0,sin(j*TAU/6.))*.55
		for l in 4:
			var drop=node(pfountain,"Jet")
			piece(drop,"dot",Vector3.ZERO,Vector3(.038,.09,.038),"b8f7ff")
			k.splashes.append([drop,axis,l/4.+j*.18,.58])

	# Candle boats (aqua63) & lantern evening (aqua64)
	var candles=site("aqua63",2.45,-4.15)
	for i in 6:
		var pivot=node(candles,"CandleBoat",Vector3(0,-.14,0))
		var r=.95+i*.32
		box(pivot,Vector3(r,0,0),Vector3(.26,.08,.18),IVORY)
		piece(pivot,"shine",Vector3(r,.12,0),Vector3(.06,.11,.06),"ffe878")
		k.flags.append([pivot,.28-.02*i,i*1.05])
	var clight=OmniLight3D.new()
	clight.position=Vector3(0,.45,0)
	clight.light_color=Color("ffbe5c")
	clight.omni_range=4.8
	clight.light_energy=0.
	candles.add_child(clight)
	k.lamps.append(clight)
	var evening=site("aqua64",.65,2.95)
	for x in [-2.6,0.,2.6]:k.lantern(evening,Vector3(x,0,0))

# ── BOAT DOCK · 27 jobs ──────────────────────────────────────────────────────
func boat_dock():
	k.tree(world,-7.29,-4.045,1.2)
	pier_base(5.595,false)
	k.animal(world,Vector3(-4.416,-.538,-3.423),"duck",.785)
	k.animal(world,Vector3(4.385,-.538,-2.484),"duck",.597)

	# Cleanup: tangled nets (aqua21), nets in water (aqua24), fallen sign (aqua22 before/after), sunken rowboat (aqua25 before/after)
	var tnets=site("aqua21",-4.15,2.42,false)
	for i in 12:
		var a=i*.52
		bar(tnets,Vector3(cos(a)*.85,.08,sin(a)*.48),Vector3(cos(a+1.4)*.85,.14,sin(a+1.4)*.48),.02,"b59f76")
	var wnets=site("aqua24",-.35,-1.65,false)
	for i in 10:
		bar(wnets,Vector3(rand(-.8,.8),-.16,rand(-.5,.5)),Vector3(rand(-.8,.8),-.12,rand(-.5,.5)),.022,"8e8c68")
	for upright in [false,true]:
		var sign=site("aqua22",-4.75,.52,upright)
		if not upright:sign.rotation.z=1.28
		box(sign,Vector3(0,.78,0),Vector3(.12,1.56,.12),OAK)
		box(sign,Vector3(0,1.34,0),Vector3(1.36,.68,.12),NAVY if upright else "6e5846")
		box(sign,Vector3(0,1.34,.08),Vector3(1.12,.14,.04),IVORY)
		box(sign,Vector3(0,1.18,.08),Vector3(.76,.10,.04),BRASS)
	for raised in [false,true]:
		var sunk=site("aqua25",-4.62,-4.72,raised)
		var b=hull(sunk,Vector3(0,-.12 if raised else -.28,0),.35,"c7583a" if raised else "6b5544",.92)
		if not raised:b.rotation=Vector3(.38,.35,.46)
		else:k.sway.append([b,1.2,.03])

	# Main dock (aqua23 gates crossing), varnished deck (aqua75), dock lanterns (aqua28), life ring (aqua27), harbor lamp (aqua81)
	pier_deck("aqua23",5.595,"b86c39","aqua75","aqua28")
	var dr=site("aqua27",-3.12,.38)
	cyl(dr,Vector3(0,.78,0),.07,1.56,OAK)
	life_ring(dr,Vector3(0,1.08,.10))
	var hlamp=site("aqua81",5.85,.15)
	cyl(hlamp,Vector3(0,1.25,0),.34,2.50,IVORY,Vector3.ZERO,"pot")
	cyl(hlamp,Vector3(0,1.25,0),.30,.46,RED)
	k.lantern(hlamp,Vector3(0,2.52,0),false)

	# Boathouse shell on permanent stilts so paint (aqua26), door (aqua70), roof (aqua76) work in any order
	var bh_pos=Vector3(4.488,0,-7.304)
	for j in 8:cyl(world,Vector3(2.673+j%4*1.247,-.399,-6.46-j/4*1.765),.126,1.144,INK)
	var bhouse=k.house(world,bh_pos.x,bh_pos.z,-.173,.792,"9c856d","87614e","coop")
	var bh_paint=attached(bhouse,"aqua26",Vector3(0,0,1.92))
	for j in 14:
		var x=(j-6.5)*.34
		board(bh_paint,Vector3(x,1.35,0),Vector3(.32,2.45,.06),"3d94b1" if j%2 else "32839e")
	for fixed in [false,true]:
		var bh_door=attached(bhouse,"aqua70",Vector3(0,1.02,2.14),fixed)
		box(bh_door,Vector3.ZERO,Vector3(1.38,2.04,.14),RED if fixed else OAK,Vector3(0,0,0. if fixed else .18))
		ball(bh_door,Vector3(.46,.05,.12),.09,BRASS)
		var bh_roof=attached(bhouse,"aqua76",Vector3.ZERO,fixed)
		if fixed:k.roof(bh_roof,2.68,5.84,4.04,1.96,RED)
		else:
			for s in [-1,1]:box(bh_roof,Vector3(s*1.2,3.45,1.2),Vector3(1.4,.14,.85),"6b5040",Vector3(0,0,-s*.45))

	# Shore nautical props: coiled ropes (aqua69), boat rack (aqua71), anchors (aqua72), sanded oars (aqua66), flags (aqua77), regatta (aqua82)
	var ropes=site("aqua69",-.65,.32)
	for i in 3:
		for r in 3:ring(ropes,Vector3((i-1)*.52,.06+r*.07,0),.22,"e2bc78")
	var brack=site("aqua71",5.95,2.72)
	for s in [-1,1]:
		box(brack,Vector3(s*1.05,.72,0),Vector3(.12,1.44,.14),OAK)
		bar(brack,Vector3(s*1.05,.48,0),Vector3(s*1.05,.48,.68),.06,HONEY)
		bar(brack,Vector3(s*1.05,1.05,0),Vector3(s*1.05,1.05,.68),.06,HONEY)
	hull(brack,Vector3(0,.98,.38),0.,TEAL,.72)
	var anchors=site("aqua72",3.65,.18)
	for i in 2:
		var ax=(i*2-1)*.45
		bar(anchors,Vector3(ax,.12,0),Vector3(ax,1.05,0),.05,INK)
		bar(anchors,Vector3(ax-.28,.86,0),Vector3(ax+.28,.86,0),.04,INK)
		ring(anchors,Vector3(ax,1.12,0),.12,INK,Vector3(PI/2,0,0))
		bar(anchors,Vector3(ax-.32,.26,0),Vector3(ax,.12,0),.05,INK)
		bar(anchors,Vector3(ax+.32,.26,0),Vector3(ax,.12,0),.05,INK)
	var oars=site("aqua66",1.45,.28)
	for i in 3:
		var ox=(i-1)*.38
		bar(oars,Vector3(ox,.08,0),Vector3(ox,1.55,-.18),.035,HONEY)
		box(oars,Vector3(ox,1.58,-.20),Vector3(.18,.48,.04),IVORY)
	var dflags=site("aqua77",-.25,2.85)
	pennants(dflags,-3.2,3.2,2.65,0)
	var regatta=site("aqua82",3.15,2.95)
	for s in [-1,1]:
		cyl(regatta,Vector3(s*1.35,1.25,0),.07,2.50,IVORY)
		k.cloth_sail(regatta,[Vector3(s*1.35,2.45,0),Vector3(s*1.35,1.88,0),Vector3(s*.65,2.16,0)],RED if s<0 else TEAL)
	box(regatta,Vector3(0,.42,0),Vector3(1.25,.82,.65),NAVY)
	cyl(regatta,Vector3(0,.98,0),.22,.36,BRASS,Vector3(PI,0,0),"pot")

	# Vessels on the water: rowboat (aqua5) with caulk (aqua65) & paint (aqua67), canoe (aqua74), sailboat (aqua78, aqua79, aqua73, aqua68, aqua80)
	var rboat_anchor=node(world,"Rowboat_Anchor",Vector3(-.22,-.10,-3.55),-.22)
	k.sway.append([rboat_anchor,.7,.035])
	var rboat=attached(rboat_anchor,"aqua5",Vector3.ZERO)
	hull(rboat,Vector3.ZERO,0.,OAK,.96)
	var caulk=attached(rboat_anchor,"aqua65",Vector3(0,.12,0))
	for s in [-1,1]:box(caulk,Vector3(0,0,s*.68),Vector3(2.55,.07,.06),IVORY)
	var rpaint=attached(rboat_anchor,"aqua67",Vector3(0,.28,0))
	for s in [-1,1]:box(rpaint,Vector3(0,0,s*.71),Vector3(2.45,.12,.06),TEAL)

	var canoe=site("aqua74",-5.25,-2.45)
	var cb=hull(canoe,Vector3(0,-.11,0),.42,RED,.86)
	k.sway.append([cb,2.1,.035])

	var sail_anchor=node(world,"Sailboat_Anchor",Vector3(2.25,-.10,-3.55),-.34)
	k.sway.append([sail_anchor,.31,.043])
	var shull=attached(sail_anchor,"aqua78",Vector3.ZERO)
	hull(shull,Vector3.ZERO,0.,NAVY,1.08)
	var mast=attached(sail_anchor,"aqua79",Vector3(-.32,1.82,0))
	cyl(mast,Vector3.ZERO,.055,3.62,INK)
	box(mast,Vector3(.80,-1.06,0),Vector3(1.94,.085,.085),OAK)
	var sails=attached(sail_anchor,"aqua73",Vector3.ZERO)
	k.cloth_sail(sails,[Vector3(-.28,.81,0),Vector3(1.42,.81,0),Vector3(-.28,3.34,0)],IVORY)
	k.cloth_sail(sails,[Vector3(-.39,.74,0),Vector3(-1.67,.74,0),Vector3(-.39,3.06,0)],"ed553b")
	var rig=attached(sail_anchor,"aqua68",Vector3.ZERO)
	bar(rig,Vector3(-.32,3.45,0),Vector3(-1.65,.62,0),.016,IVORY)
	bar(rig,Vector3(-.32,3.45,0),Vector3(1.45,.62,0),.016,IVORY)
	for s in [-1,1]:bar(rig,Vector3(-.32,2.85,0),Vector3(-.32,.52,s*.68),.016,IVORY)
	var launch=attached(sail_anchor,"aqua80",Vector3.ZERO)
	k.cloth_sail(launch,[Vector3(-.32,3.69,0),Vector3(-.32,3.36,0),Vector3(.42,3.55,0)],RED)
	ring(launch,Vector3(0,-.08,0),1.72,"96edff")
