extends "res://workshop.gd"
## Woodland restoration scenes: Leaf Piles, Compost Bins and Mushroom Corner.
## Every job occupies an accessible site with dedicated geometry and before/after state.
var k
var world
const OAK="97522f"
const HONEY="df9145"
const IVORY="fff0c7"
const RED="cf4835"
const TEAL="237d78"
const INK="56342c"
const BRASS="fbb13e"
const MOSS="4b8b42"
const BARK="6b432c"
const AMBER="e87a24"
const CRIMSON="c93c28"
const PLUM="7c4d9e"

func install(owner):
	k=owner
	world=k.world
	batches=k.batches
	seedling.seed=hash(k.zone)
	match k.zone:
		"leafpiles":leaf_piles()
		"compostbins":compost_bins()
		"mushrooms":mushroom_corner()
	k.count+=count

func site(id,x,z,after=true):
	var at=Vector3(x,0,z)
	k.marks[id]=at
	return k.select(world,id,at,after)

func attached(parent,id,at,after=true):
	k.marks[id]=parent.to_global(at)
	return k.select(parent,id,at,after)

func leaf_drift(n,cx,cz,rx,rz,amount,h=.08):
	for i in amount:
		var a=i*2.39996
		var rad=sqrt((i+.5)/amount)
		var x=cx+cos(a)*rx*rad+rand(-.08,.08)
		var z=cz+sin(a)*rz*rad+rand(-.08,.08)
		var y=h*(1.-rad*.75)+rand(.01,.05)
		ball(n,Vector3(x,y,z),Vector3(rand(.12,.19),.035,rand(.07,.12)),pick([AMBER,CRIMSON,BRASS,"d96226"]),Vector3(rand(-.2,.2),a,rand(-.2,.2)))

func rake_prop(n,p,broken=false,yaw=0.):
	var r=node(n,"Rake",p,yaw)
	if broken:
		bar(r,Vector3(-.45,.07,.06),Vector3(.12,.11,-.04),.03,OAK)
		bar(r,Vector3(.22,.07,.12),Vector3(.68,.09,-.08),.028,OAK)
		box(r,Vector3(.71,.06,-.09),Vector3(.08,.06,.52),INK,Vector3(.25,.2,0))
	else:
		bar(r,Vector3(0,.12,0),Vector3(0,1.46,0),.03,HONEY)
		box(r,Vector3(0,.14,0),Vector3(.64,.06,.06),TEAL)
		for i in 7:
			bar(r,Vector3((i-3)*.095,.14,0),Vector3((i-3)*.095,.02,.08),.012,INK)

func fern(n,p,s=1.):
	for i in 7:
		var a=i*TAU/7.
		var v=Vector3(cos(a),0,sin(a))
		for j in 3:
			var frac=(j+1)/3.
			var at=p+v*(.18+.36*frac)*s+Vector3.UP*(.12+.22*sin(frac*2.2))*s
			ball(n,at,Vector3(.09,.04,.22)*(1.15-frac*.35)*s,pick(["3d8a3f","539e38","2e743c"]),Vector3(-.35*frac,-a,0))

func pot_stack(n,p,c="c85633",layers=3):
	for i in layers:
		var y=.14+i*.22
		cyl(n,p+Vector3(0,y,0),.23-i*.02,.24,c,Vector3(PI,0,0),"pot")
		cyl(n,p+Vector3(0,y+.11,0),.25-i*.02,.05,"ec8354")

func sack(n,p,c="d9b478"):
	ball(n,p+Vector3.UP*.36,Vector3(.35,.42,.31),c)
	cyl(n,p+Vector3.UP*.72,.16,.16,c,Vector3(PI,0,0),"pot")
	ring(n,p+Vector3.UP*.65,.14,INK)

func toadstool(n,p,s=1.,cap="dd3847",spots=true):
	var m=node(n,"Cap",p)
	m.scale=Vector3.ONE*s
	cyl(m,Vector3(0,.44,0),.32,.88,"ffe4b8",Vector3.ZERO,"pot")
	ball(m,Vector3(0,.88,0),Vector3(.82,.18,.82),IVORY)
	ball(m,Vector3(0,1.04,0),Vector3(.88,.48,.88),cap)
	if spots:
		for j in 7:
			var r=j*TAU/7.
			ball(m,Vector3(.68*sin(r),1.26,.68*cos(r)),Vector3(.11,.055,.11),IVORY,Vector3(.75,r,0))
		ball(m,Vector3(.12,1.49,.05),Vector3(.15,.05,.15),IVORY)

# ── LEAF PILES · 27 jobs ─────────────────────────────────────────────────────
func leaf_piles():
	for x in [-7.14,-4.18,3.54,6.99]:k.tree(world,x,-5.665,rand(.92,1.22))
	k.tree(world,-7.8,2.9,.86)
	# Cleanup jobs (raking and clearing visibly remove clutter and leaves!)
	var heap1=site("fert2",-1.42,1.26,false)
	leaf_drift(heap1,0,0,1.35,.85,34,.28)
	var rocks=site("fert6",-5.65,-1.72,false)
	for i in 5:k.rock(rocks,rand(-.68,.68),rand(-.48,.48),.09,rand(.32,.52))
	var broken_rakes=site("fert7",1.32,2.54,false)
	rake_prop(broken_rakes,Vector3(-.35,0,.15),true,.35)
	rake_prop(broken_rakes,Vector3(.42,0,-.18),true,-1.1)
	var puddles=site("fert8",-.32,1.45,false)
	for i in 3:
		var pt=Vector3((i-1)*.72,.025,(i%2-.5)*.45)
		cyl(puddles,pt,.52-i*.06,.024,"4d8fa3")
		ring(puddles,pt+Vector3.UP*.01,.54-i*.06,"806142")
	var big_heaps=site("fert10",4.38,-1.52,false)
	for j in 3:
		var cx=(j-1)*1.12
		var cz=(j%2-.5)*.48
		ball(big_heaps,Vector3(cx,.28,cz),Vector3(.78,.42,.66),pick([AMBER,CRIMSON,"cc5524"]))
		leaf_drift(big_heaps,cx,cz,.92,.72,18,.34)
	var mess_path=site("fert12",-3.42,1.25,false)
	leaf_drift(mess_path,0,0,1.15,.68,26,.14)
	for i in 6:bar(mess_path,Vector3(rand(-.9,.9),.05,rand(-.4,.4)),Vector3(rand(-.9,.9),.07,rand(-.4,.4)),.028,BARK)
	var far_corner=site("fert32",-6.32,-3.48,false)
	ball(far_corner,Vector3(0,.26,0),Vector3(.92,.44,.72),AMBER)
	leaf_drift(far_corner,0,0,1.15,.82,24,.32)

	# Wheelbarrow (emptying removes overflowing damp leaves; cleaning restores bright teal cart)
	for clean in [false,true]:
		var cart=site("fert41",-3.35,-2.52,clean)
		cart.rotation.y=-.24
		var body_col=TEAL if clean else "7c5a3e"
		var trim_col=HONEY if clean else BARK
		box(cart,Vector3(0,.60,0),Vector3(2.45,.20,1.22),trim_col)
		for s in [-1,1]:
			ring(cart,Vector3(.14,.56,.70*s),.56,INK,Vector3(PI/2,0,0))
			cyl(cart,Vector3(.14,.56,.70*s),.11,.22,BRASS if clean else INK,Vector3(PI/2,0,0))
			for j in 5:box(cart,Vector3(.14,.56,.70*s),Vector3(.96,.05,.06),trim_col,Vector3(0,0,j*.628))
			box(cart,Vector3(1.74,.60,.40*s),Vector3(1.72,.11,.10),trim_col,Vector3(0,0,-.38))
			for l in 3:
				box(cart,Vector3(0,.79+.20*l,.58*s),Vector3(2.42,.18,.08),body_col)
				box(cart,Vector3(1.20*s,.79+.20*l,0),Vector3(.08,.18,1.22),trim_col)
		var overflow=attached(cart,"fert9",Vector3(0,1.24,0),false)
		for j in 14:ball(overflow,Vector3(rand(-.95,.95),rand(.0,.28),rand(-.36,.36)),.25,pick(["8d5024","a96228","6d4927"]))
		if not clean:
			for j in 6:ball(cart,Vector3(rand(-.9,.9),.76,.65),.12,"684b31")

	# Leaf bins & leaf cage & turned leaf pile
	var bins=site("fert11",6.28,-2.18)
	for j in 3:
		var x=(j-1)*1.02
		cyl(bins,Vector3(x,.46,0),.40,.92,[TEAL,OAK,"4b8756"][j],Vector3(PI,0,0),"pot")
		ring(bins,Vector3(x,.91,0),.43,IVORY)
		for l in 5:ball(bins,Vector3(x+rand(-.2,.2),.95,rand(-.2,.2)),.11,pick([AMBER,BRASS,CRIMSON]))
	var cage=site("fert34",5.12,-4.15)
	for s in [-1,1]:
		for e in [-1,1]:box(cage,Vector3(s*.88,.66,e*.76),Vector3(.12,1.32,.12),OAK)
		for r in 4:
			box(cage,Vector3(0,.22+r*.30,s*.76),Vector3(1.82,.09,.07),HONEY)
			box(cage,Vector3(s*.88,.22+r*.30,0),Vector3(.07,.09,1.56),HONEY)
	for j in 12:ball(cage,Vector3(rand(-.68,.68),rand(.22,.82),rand(-.55,.55)),.22,pick([AMBER,BRASS,"b85525"]))
	var turned=site("fert35",3.28,-4.18)
	for j in 10:
		var a=j*.628
		ball(turned,Vector3(cos(a)*.48,.22+.16*(j%3),sin(a)*.38),.34,pick(["6e462b","865734","573723"]))
	bar(turned,Vector3(.38,.12,.14),Vector3(.78,1.36,.24),.034,OAK)
	for t in 3:bar(turned,Vector3(.32+(t-1)*.11,.08,.12),Vector3(.38+(t-1)*.08,.36,.14),.018,"94a4b0")

	# Worm bin, leaf mold sifter, leaf bags
	var worm=site("fert29",4.38,2.92)
	box(worm,Vector3(0,.44,0),Vector3(1.36,.84,.88),OAK)
	box(worm,Vector3(0,.90,0),Vector3(1.48,.12,.98),TEAL)
	box(worm,Vector3(0,.98,0),Vector3(.32,.07,.10),BRASS)
	for j in 3:box(worm,Vector3(0,.20+j*.24,.45),Vector3(1.26,.16,.04),HONEY)
	var sifter=site("fert30",5.96,2.84)
	for s in [-1,1]:
		for e in [-1,1]:box(sifter,Vector3(s*.52,.36,e*.40),Vector3(.08,.72,.08),OAK)
	box(sifter,Vector3(0,.74,0),Vector3(1.18,.14,.92),HONEY)
	for j in 5:bar(sifter,Vector3((j-2)*.20,.74,-.42),Vector3((j-2)*.20,.74,.42),.014,INK)
	ball(sifter,Vector3(0,.16,0),Vector3(.54,.24,.42),"593b27")
	var bags=site("fert31",2.68,2.92)
	for j in 3:
		sack(bags,Vector3((j-1)*.58,0,(j%2)*.26),["d2a460","c7904a","dfb978"][j])
		ball(bags,Vector3((j-1)*.58,.82,(j%2)*.26),.09,pick([AMBER,CRIMSON,BRASS]))

	# Mended rakes on rack
	var rack=site("fert36",6.56,-.32)
	for s in [-1,1]:box(rack,Vector3(s*.58,.72,0),Vector3(.10,1.44,.12),OAK)
	box(rack,Vector3(0,1.22,0),Vector3(1.36,.12,.12),HONEY)
	for j in 3:rake_prop(rack,Vector3((j-1)*.38,0,.14),false,0.)

	# Stepping stones (dirty before, clean swept after) & bark path
	for clean in [false,true]:
		var stones=site("fert37",-.46,2.62,clean)
		for i in 5:
			var pt=Vector3((i-2)*.58,.045,sin(i*1.1)*.18)
			cyl(stones,pt,.26,.08,"cbb79c" if clean else "7e6a54")
			if not clean:leaf_drift(stones,pt.x,pt.z,.28,.24,4,.09)
	var bark=site("fert39",1.38,1.02)
	for i in 9:
		var t=i/8.
		var x=lerpf(-1.6,1.6,t)
		var z=sin(t*PI)*.28
		box(bark,Vector3(x,.032,z),Vector3(.42,.045,.66),pick(["8d5630","7a4827","9c6239"]),Vector3(0,rand(-.2,.2),0))

	# Potting bench, pots, seedlings, planters
	var potting=site("fert45",1.76,-2.72)
	var tbl=k.bench(potting,Vector3.ZERO,-.14,1.34)
	box(potting,Vector3(0,1.62,-.52),Vector3(2.96,1.18,.12),OAK)
	box(potting,Vector3(0,1.98,-.34),Vector3(2.86,.10,.34),HONEY)
	for i in 3:k.pot(potting,Vector3((i-1)*.82,1.18,.08),.76,[AMBER,BRASS,CRIMSON][i])
	var seedlings=site("fert33",-5.58,2.54)
	box(seedlings,Vector3(0,.22,0),Vector3(1.48,.42,.72),HONEY)
	for i in 4:
		var x=(i-1.5)*.33
		cyl(seedlings,Vector3(x,.54,0),.12,.22,"c85633",Vector3(PI,0,0),"pot")
		for s in [-1,1]:ball(seedlings,Vector3(x+s*.06,.73,0),Vector3(.06,.14,.05),"6ab337",Vector3(0,0,-s*.52))
	var pots=site("fert44",-7.08,2.62)
	pot_stack(pots,Vector3(-.32,0,0),"c85633",3)
	pot_stack(pots,Vector3(.30,0,.12),"d46f43",2)
	pot_stack(pots,Vector3(.08,0,-.34),"b54d2d",2)
	var planters=site("fert40",-4.38,3.22)
	for i in 2:
		var x=(i*2-1)*.76
		box(planters,Vector3(x,.26,0),Vector3(1.18,.48,.66),OAK)
		box(planters,Vector3(x,.51,0),Vector3(1.06,.06,.54),"5c3923")
		k.flowers(planters,x,0,.95,[AMBER,BRASS][i],.52)

	# Borders: autumn flowers, bulbs, ferns, bug hotel, wind chimes
	var aut_fl=site("fert13",-2.32,3.46)
	k.bed(aut_fl,0,0,"f07a2c",5)
	var bulbs=site("fert38",-4.55,-4.42)
	box(bulbs,Vector3(0,.10,0),Vector3(2.6,.18,.88),"69412a")
	for i in 6:
		var x=(i-2.5)*.40
		ball(bulbs,Vector3(x,.22,0),.09,"e7cfa2")
		bar(bulbs,Vector3(x,.24,0),Vector3(x,.46,0),.022,"65b038")
		if i%2==0:
			box(bulbs,Vector3(x,.38,.26),Vector3(.04,.34,.02),IVORY)
			box(bulbs,Vector3(x,.52,.26),Vector3(.20,.12,.03),IVORY)
	var ferns=site("fert42",-.42,-4.72)
	for i in 4:fern(ferns,Vector3((i-1.5)*.92,0,(i%2-.5)*.45),rand(.85,1.15))
	var hotel=site("fert43",7.12,2.45)
	box(hotel,Vector3(0,.88,0),Vector3(1.14,1.62,.68),OAK)
	k.roof(hotel,1.64,1.38,.84,.54,TEAL)
	for r in 3:
		box(hotel,Vector3(0,.34+r*.46,.04),Vector3(1.04,.07,.62),HONEY)
		for c in 4:
			cyl(hotel,Vector3((c-1.5)*.22,.56+r*.46,.22),.08,.36,[BRASS,"c69650",IVORY,BARK][(r+c)%4],Vector3(PI/2,0,0))
	var chimes=site("fert46",6.82,-3.65)
	cyl(chimes,Vector3(0,1.25,0),.06,2.50,OAK)
	bar(chimes,Vector3(0,2.45,0),Vector3(.68,2.45,0),.05,OAK)
	var mobile=node(chimes,"Chimes",Vector3(.62,2.42,0))
	k.sway.append([mobile,2.1,.14])
	cyl(mobile,Vector3(0,-.14,0),.22,.05,OAK)
	for i in 5:
		var a=i*TAU/5.
		var h=.42+i*.09
		cyl(mobile,Vector3(cos(a)*.15,-.22-h*.5,sin(a)*.15),.024,h,BRASS)
	ball(mobile,Vector3(0,-.62,0),.07,CRIMSON)

# ── COMPOST BINS · 27 jobs ───────────────────────────────────────────────────
func compost_bins():
	for x in [-7.14,-4.22,3.72,6.99]:k.tree(world,x,-5.665,rand(.9,1.2))
	# Cleanup: scattered tools
	var scattered=site("fert14",-1.52,2.15,false)
	rake_prop(scattered,Vector3(-.62,0,.18),true,.5)
	bar(scattered,Vector3(.15,.06,-.24),Vector3(.92,.09,.12),.035,OAK)
	box(scattered,Vector3(.96,.08,.14),Vector3(.26,.04,.22),"8c9ca6",Vector3(0,.4,0))
	cyl(scattered,Vector3(-.10,.14,.42),.18,.32,"c85633",Vector3(1.4,.5,0),"pot")

	# Permanent compost bay posts so bins, lids, labels, hinges & compost can operate independently
	var bay_base=node(world,"Compost_Bays",Vector3(-3.86,0,-3.55))
	for j in 4:
		var x=(j-1.5)*1.96
		for s in [-1,1]:box(bay_base,Vector3(x,.72,.84*s),Vector3(.15,1.44,.15),BARK)
	var bins=attached(bay_base,"fert3",Vector3.ZERO)
	for j in 3:
		var x=(j-1)*1.96
		for s in [-1,1]:
			for r in 5:
				box(bins,Vector3(x,.16+r*.25,.82*s),Vector3(1.80,.21,.09),"ad6238")
				box(bins,Vector3(x+.90*s,.16+r*.25,0),Vector3(.09,.21,1.68),"bc7743")
	var lids=attached(bay_base,"fert18",Vector3(0,1.46,0))
	for j in 3:
		var x=(j-1)*1.96
		box(lids,Vector3(x,0,0),Vector3(1.88,.11,1.82),TEAL,Vector3(-.09 if j==1 else 0.,0,0))
		box(lids,Vector3(x,.08,.76),Vector3(.38,.06,.08),BRASS)
	var labels=attached(bay_base,"fert53",Vector3(0,1.18,.92))
	for j in 3:
		var x=(j-1)*1.96
		box(labels,Vector3(x,0,0),Vector3(.78,.28,.05),IVORY)
		box(labels,Vector3(x,0,.035),Vector3(.56,.10,.03),[MOSS,HONEY,TEAL][j])
	for fixed in [false,true]:
		var hinges=attached(bay_base,"fert54",Vector3(0,1.42,-.86),fixed)
		for j in 3:
			for s in [-1,1]:
				var x=(j-1)*1.96+s*.52
				box(hinges,Vector3(x,0,0),Vector3(.14,.28,.08),BRASS if fixed else INK,Vector3(0,0,0. if fixed else .48*s))
	# Turning compost: flat pale raw pile before, rich dark mounded humus after
	for turned in [false,true]:
		var mound=attached(bay_base,"fert4",Vector3(0,.98,0),turned)
		for j in 3:
			var x=(j-1)*1.96
			for i in 6:
				ball(mound,Vector3(x+rand(-.52,.52),(.16 if turned else -.22)+rand(0,.14),rand(-.52,.52)),.32,pick(["4f3222","5c3c28","3e271b"] if turned else ["8b7c46","a88d50","74693c"]))

	# Tool wall (permanent plank frame; dirt clears on fert57, tools hang on fert15, oiled shears on fert58)
	var wall=node(world,"Tool_Wall",Vector3(-6.75,0,-1.85),.35)
	for s in [-1,1]:box(wall,Vector3(s*1.12,1.12,0),Vector3(.14,2.24,.14),BARK)
	for r in 6:board(wall,Vector3(0,.36+r*.32,0),Vector3(2.28,.29,.08),OAK)
	var grime=attached(wall,"fert57",Vector3(0,1.15,.08),false)
	for i in 12:ball(grime,Vector3(rand(-.92,.92),rand(-.6,.6),0),Vector3(.18,.14,.04),"6b5237")
	var hung=attached(wall,"fert15",Vector3(0,1.15,.11))
	for j in 4:
		var x=(j-1.5)*.48
		cyl(hung,Vector3(x,.54,0),.03,.12,BRASS,Vector3(PI/2,0,0))
		bar(hung,Vector3(x,.54,.04),Vector3(x,-.48,.04),.028,HONEY)
		box(hung,Vector3(x,-.52,.04),Vector3(.26,.16,.05),[TEAL,RED,INK,BRASS][j])
	var shears=attached(wall,"fert58",Vector3(.82,1.25,.12))
	for s in [-1,1]:
		bar(shears,Vector3(0,-.35,0),Vector3(s*.16,.24,0),.022,"dce7f0")
		bar(shears,Vector3(0,-.35,0),Vector3(-s*.14,-.68,0),.028,RED)
	ball(shears,Vector3(0,-.35,.02),.04,BRASS)

	# Potting table & independent workbench crafts
	var table_pos=Vector3(2.05,0,-2.82)
	var ptable=site("fert16",table_pos.x,table_pos.z)
	k.bench(ptable,Vector3.ZERO,-.12,1.38)
	var broken_tbl=site("fert16",table_pos.x,table_pos.z,false)
	box(broken_tbl,Vector3(0,.68,0),Vector3(2.9,.16,1.35),OAK,Vector3(0,-.12,.22))
	for s in [-1,1]:box(broken_tbl,Vector3(s*1.12,.38,0),Vector3(.16,.84,.16),BARK,Vector3(0,0,.35*s))
	var pots_row=site("fert19",2.08,-2.12)
	for i in 3:k.pot(pots_row,Vector3((i-1)*.76,0,0),.82,k.COLS[i])
	var soil_mix=site("fert56",.42,-2.28)
	box(soil_mix,Vector3(0,.22,0),Vector3(1.22,.40,.82),HONEY)
	for j in 7:ball(soil_mix,Vector3(rand(-.4,.4),.42,rand(-.24,.24)),.18,pick(["4a2f1f","5e3e28","3b2417"]))
	var sieve=site("fert51",3.74,-2.15)
	cyl(sieve,Vector3(0,.34,0),.44,.16,HONEY)
	cyl(sieve,Vector3(0,.31,0),.38,.04,"73563b")
	for s in [-1,1]:box(sieve,Vector3(s*.46,.22,0),Vector3(.08,.44,.08),OAK)
	var herbs_pots=site("fert55",3.35,-3.62)
	for i in 4:
		var x=(i-1.5)*.46
		cyl(herbs_pots,Vector3(x,.18,0),.18,.34,"c85633",Vector3(PI,0,0),"pot")
		for l in 4:ball(herbs_pots,Vector3(x+cos(l*1.57)*.09,.44,sin(l*1.57)*.09),.11,pick(["3a8f49","58ad41","2d7a42"]))

	# Wheelbarrow filled with dark compost
	var barrow=site("fert17",.52,2.68)
	barrow.rotation.y=-.35
	box(barrow,Vector3(0,.54,0),Vector3(1.22,.42,.78),TEAL)
	ring(barrow,Vector3(-.68,.30,0),.28,INK,Vector3(PI/2,0,0))
	for s in [-1,1]:
		bar(barrow,Vector3(-.62,.34,.24*s),Vector3(.96,.72,.28*s),.04,OAK)
		box(barrow,Vector3(.38,.28,.24*s),Vector3(.08,.56,.08),BARK)
	for j in 8:ball(barrow,Vector3(rand(-.42,.42),.78,rand(-.22,.22)),.18,"4b2f20")

	# Worm tower, worm food, scrap sorting, cardboard shredder
	var tower=site("fert50",5.62,-3.85)
	for j in 4:
		cyl(tower,Vector3(0,.22+j*.34,0),.48,.30,[TEAL,HONEY,TEAL,HONEY][j])
		ring(tower,Vector3(0,.36+j*.34,0),.50,IVORY)
	cyl(tower,Vector3(0,1.58,0),.52,.10,RED)
	var feed=site("fert47",4.62,-3.12)
	cyl(feed,Vector3(0,.22,0),.32,.40,HONEY,Vector3(PI,0,0),"pot")
	for i in 6:ball(feed,Vector3(cos(i)*.16,.44,sin(i)*.16),.09,pick(["74b434",RED,BRASS,"ef8528"]))
	var scraps=site("fert48",1.72,-4.42)
	for j in 3:
		var x=(j-1)*.78
		box(scraps,Vector3(x,.26,0),Vector3(.66,.46,.56),[MOSS,HONEY,TEAL][j])
		for i in 4:ball(scraps,Vector3(x+(i%2-.5)*.22,.54,(i/2-.5)*.18),.11,[["6bb034","94c93d"],[RED,"f2992e"],["c8a472","e2c598"]][j][i%2])
	var card=site("fert49",-.92,-4.35)
	box(card,Vector3(0,.38,0),Vector3(.92,.72,.68),"c5945c")
	for i in 8:box(card,Vector3(rand(-.32,.32),.80,rand(-.2,.2)),Vector3(.26,.04,.07),"e3be88",Vector3(0,i*.8,.25))

	# Compost bags, shared compost, compost tea brewer
	var bagged=site("fert52",2.58,2.96)
	for i in 3:
		sack(bagged,Vector3((i-1)*.58,0,(i%2)*.22),"9e754b")
		box(bagged,Vector3((i-1)*.58,.38,.31+(i%2)*.22),Vector3(.28,.16,.04),MOSS)
	var share=site("fert64",4.75,3.15)
	box(share,Vector3(0,.34,0),Vector3(1.62,.64,.82),HONEY)
	for i in 3:
		sack(share,Vector3((i-1)*.48,.58,0),"c79e63")
		box(share,Vector3(0,.36,.44),Vector3(.82,.26,.05),IVORY)
	var tea=site("fert63",6.62,-1.68)
	cyl(tea,Vector3(0,.56,0),.48,1.08,OAK)
	for h in [.24,.88]:ring(tea,Vector3(0,h,0),.52,INK)
	cyl(tea,Vector3(0,1.12,0),.42,.05,"5d963a")
	for i in 5:ball(tea,Vector3(cos(i*1.25)*.18,1.16,sin(i*1.25)*.18),.06,"c5f285")
	bar(tea,Vector3(.42,.42,0),Vector3(.72,.38,0),.04,BRASS)

	# Seed tray rack, watered seedlings, stacked pots, herb garden, path flowers
	var rack=site("fert59",-5.92,2.78)
	for s in [-1,1]:
		for e in [-1,1]:box(rack,Vector3(s*.66,.78,e*.32),Vector3(.09,1.56,.09),OAK)
	for r in 3:
		box(rack,Vector3(0,.36+r*.48,0),Vector3(1.38,.08,.68),HONEY)
		for c in 4:ball(rack,Vector3((c-1.5)*.30,.48+r*.48,0),.09,"68b53a")
	var watered=site("fert60",-4.25,2.92)
	box(watered,Vector3(0,.18,0),Vector3(1.32,.34,.72),OAK)
	for i in 5:
		var x=(i-2)*.24
		ball(watered,Vector3(x,.42,0),Vector3(.08,.18,.08),"5ab63c")
		ball(watered,Vector3(x,.54,.04),.035,"8ce8ff")
	cyl(watered,Vector3(.86,.22,0),.18,.34,TEAL)
	bar(watered,Vector3(.76,.22,0),Vector3(.44,.42,0),.04,TEAL)
	var pstack=site("fert61",-7.35,2.72)
	pot_stack(pstack,Vector3(0,0,0),"c85633",4)
	pot_stack(pstack,Vector3(.48,0,.18),"de7d47",3)
	var herbs=site("fert62",5.72,1.62)
	k.bed(herbs,0,0,"65b548",5)
	var path_fl=site("fert20",-2.45,3.26)
	k.bed(path_fl,0,0,"d875cf",5)

# ── MUSHROOM CORNER · 27 jobs ────────────────────────────────────────────────
func mushroom_corner():
	for x in [-7.14,-4.45,3.88,6.99]:k.tree(world,x,-5.665,rand(.92,1.24))
	# Cleanup: rotting logs, tangled roots, overhanging branches, cluttered stream bed
	var rot_logs=site("fert21",-1.68,1.58,false)
	for i in 3:
		cyl(rot_logs,Vector3((i-1)*.52,.18,(i%2-.5)*.28),.18,1.25,"5e4532",Vector3(0,i*.6,PI/2))
	var steps=site("fert21",-2.82,-1.84)
	for j in 3:box(steps,Vector3(0,j*.14,-j*.36),Vector3(1.98-j*.18,.28,.48),"b99b84")

	var roots=site("fert22",-4.72,.35,false)
	for i in 7:
		var a=i*.9
		bar(roots,Vector3(cos(a)*.2,.08,sin(a)*.2),Vector3(cos(a)*1.1,.28,sin(a)*.8),.065,"5b3b28")
	var branches=site("fert23",1.25,-1.52,false)
	for i in 5:
		bar(branches,Vector3((i-2)*.38,1.45,-.45),Vector3((i-2)*.42,.62,.45),.05,BARK)
		ball(branches,Vector3((i-2)*.42,.58,.45),.28,"386e4c")
	var stream_junk=site("fert72",5.85,-1.45,false)
	for i in 8:k.rock(stream_junk,rand(-.85,.85),rand(-.45,.45),.06,rand(.18,.34))
	for i in 5:bar(stream_junk,Vector3(rand(-.8,.8),.12,rand(-.3,.3)),Vector3(rand(-.8,.8),.18,rand(-.3,.3)),.03,BARK)
	var stream_clean=site("fert72",5.85,-1.45)
	box(stream_clean,Vector3(0,.03,0),Vector3(2.2,.04,.92),"4cb8cc")
	for i in 6:k.rock(stream_clean,-1.0+i*.4,.52,.04,.16)

	# Giant toadstool house (fert28) with fairy door (fert80) attached to permanent base stump
	var home_at=Vector3(-2.84,0,-4.12)
	cyl(world,home_at+Vector3(0,.46,0),1.15,.92,"f2d3a2",Vector3.ZERO,"pot")
	var giant=site("fert28",home_at.x,home_at.z)
	toadstool(giant,Vector3.ZERO,2.35,"dd3847",true)
	var door=site("fert80",-2.84,-2.72)
	box(door,Vector3(0,.98,0),Vector3(1.22,1.46,.26),TEAL)
	cyl(door,Vector3(0,1.72,0),.61,.26,TEAL,Vector3(PI/2,0,0))
	ring(door,Vector3(0,1.64,.14),.28,BRASS,Vector3(PI/2,0,0))
	piece(door,"shine",Vector3(0,1.64,.16),Vector3(.22,.22,.06),"ffea8f")
	ball(door,Vector3(.44,1.0,.18),.09,BRASS)

	# First mushrooms, toadstool ring, watered mushroom logs, worm castings
	var first_mush=site("fert24",1.82,-2.68)
	for i in 5:toadstool(first_mush,Vector3((i-2)*.64,0,(i%2-.5)*.46),rand(.48,.88),pick(["dd3847","e88535",PLUM,"f2b632"]),true)
	var ring_mush=site("fert74",-5.88,-2.75)
	for i in 8:
		var a=i*TAU/8.
		toadstool(ring_mush,Vector3(cos(a)*1.12,0,sin(a)*.88),rand(.36,.58),pick(["e64b5b","f79d36","b869d6"]),true)
	var mlogs=site("fert67",3.68,-2.82)
	for j in 2:
		var p=Vector3(0,.22,j*.54-.27)
		cyl(mlogs,p,.22,1.56,BARK,Vector3(0,.18*j,PI/2))
		for c in 4:toadstool(mlogs,p+Vector3((c-1.5)*.34,.20,0),.24,"f4a536",false)
	var castings=site("fert65",.52,-2.65)
	for i in 9:ball(castings,Vector3(rand(-.55,.55),.09,rand(-.38,.38)),Vector3(.22,.10,.18),"492d1f")

	# Log bench (fert25) with fixable bench legs (fert70 before/after)
	var bench_pos=Vector3(-5.55,0,2.78)
	var lbench=site("fert25",bench_pos.x,bench_pos.z)
	cyl(lbench,Vector3(0,.56,0),.24,2.15,OAK,Vector3(0,0,PI/2))
	box(lbench,Vector3(0,.74,0),Vector3(2.05,.09,.44),HONEY)
	for fixed in [false,true]:
		var legs=site("fert70",bench_pos.x,bench_pos.z,fixed)
		for s in [-1,1]:
			cyl(legs,Vector3(s*.76,.26,0),.14,.52,BARK,Vector3(0,0,0. if fixed else .38*s))

	# Ferns, moss, shade flowers, bluebells, tiny tree, hedgehog house, willow arch, bird boxes
	var ferns_p=site("fert26",.42,-3.95)
	for i in 5:fern(ferns_p,Vector3((i-2)*.68,0,(i%2-.5)*.42),rand(.85,1.15))
	var moss_p=site("fert66",2.12,-3.92)
	for i in 8:ball(moss_p,Vector3(rand(-.9,.9),.09,rand(-.45,.45)),Vector3(.38,.12,.32),pick(["4d9c43","6cb848","3b823c"]))
	var shade_fl=site("fert68",-3.55,3.25)
	for i in 5:k.flowers(shade_fl,(i-2)*.56,0,1.05,pick(["9c7be6","d885e6","76b8e8"]))
	var bluebells=site("fert78",-6.68,2.92)
	for i in 6:
		var x=(i-2.5)*.38
		var z=(i%2-.5)*.32
		bar(bluebells,Vector3(x,0,z),Vector3(x+.08,.48,z),.02,MOSS)
		for b in 3:ball(bluebells,Vector3(x+.10+b*.04,.46-b*.08,z),.065,"5a88f2")
	var tiny_tree=site("fert73",2.42,-4.72)
	k.tree(tiny_tree,0,0,.62,false,true)
	var hedge_house=site("fert77",4.52,2.82)
	ball(hedge_house,Vector3(0,.34,0),Vector3(.66,.46,.58),BARK)
	ball(hedge_house,Vector3(0,.22,.48),Vector3(.22,.22,.14),INK)
	for i in 8:ball(hedge_house,Vector3(cos(i*.8)*.48,.52,sin(i*.8)*.42),.16,pick(["488c3e","6cb248","886135"]))
	var willow=site("fert79",4.65,-3.95)
	for i in 12:
		var r=i*PI/11.
		var p0=Vector3(cos(r)*1.28,.15+sin(r)*1.65,0)
		var p1=Vector3(cos(r+.28)*1.28,.15+sin(r+.28)*1.65,0)
		bar(willow,p0,p1,.08,OAK)
		if i%2==0:ball(willow,p0+Vector3(0,-.15,.12),Vector3(.18,.42,.18),"5ba64b")
	var birds=site("fert71",-1.22,-4.62)
	for s in [-1,1]:
		var x=s*1.25
		cyl(birds,Vector3(x,1.1,0),.05,2.2,OAK)
		box(birds,Vector3(x,2.08,0),Vector3(.50,.54,.48),[TEAL,BRASS][int(s>0)])
		k.roof(birds,2.34,.66,.58,.28,RED)
		ball(birds,Vector3(x,2.08,.25),.09,INK)

	# Stepping stones (fert27 dirty/clean), mossy stepping stones (fert75), log path (fert69)
	for clean in [false,true]:
		var sstones=site("fert27",-1.68,.55,clean)
		for i in 4:
			cyl(sstones,Vector3((i-1.5)*.54,.04,0),.24,.08,"cbb79c" if clean else "5b6340")
			if not clean:ball(sstones,Vector3((i-1.5)*.54,.09,0),.14,"546e34")
	var mstones=site("fert75",-3.72,1.62)
	for i in 5:
		var pt=Vector3((i-2)*.48,.045,sin(i)*.16)
		cyl(mstones,pt,.23,.08,"b9a992")
		ring(mstones,pt+Vector3.UP*.02,.24,MOSS)
	var lpath=site("fert69",1.38,2.78)
	for i in 6:
		var pt=Vector3((i-2.5)*.46,.05,(i%2-.5)*.14)
		cyl(lpath,pt,.21,.09,OAK)
		cyl(lpath,pt+Vector3.UP*.05,.16,.02,HONEY)

	# Fairy lights (fert5), tree lanterns (fert76), midnight picnic (fert81), bioluminescent glow path (fert82)
	var flites=site("fert5",0,-2.05)
	for x in [-4.26,-1.38,4.15]:k.lantern(flites,Vector3(x,0,.38))
	var tlan=site("fert76",6.62,-3.75)
	for j in 2:
		var p=Vector3((j*2-1)*.85,2.25,0)
		bar(tlan,p,p+Vector3(0,.85,0),.025,INK)
		k.lantern(tlan,p,false)
	var picnic=site("fert81",-1.42,3.45)
	k.picnic(picnic,Vector3.ZERO)
	for s in [-1,1]:
		piece(picnic,"shine",Vector3(s*.68,.24,.35),Vector3(.11,.15,.11),"ffef8a")
		cyl(picnic,Vector3(s*.68,.36,.35),.09,.04,BRASS)
	var glow=site("fert82",2.58,1.52)
	for i in 6:
		var pt=Vector3((i-2.5)*.62,.08,sin(i*.9)*.22)
		cyl(glow,pt,.07,.16,IVORY)
		piece(glow,"shine",pt+Vector3.UP*.14,Vector3(.16,.09,.16),["6bf7e8","98ff98","ffe97f"][i%3])
	var glight=OmniLight3D.new()
	glight.position=Vector3(0,.42,0)
	glight.light_color=Color("72ffe8")
	glight.omni_range=4.2
	glight.light_energy=0.
	glow.add_child(glight)
	k.lamps.append(glight)
