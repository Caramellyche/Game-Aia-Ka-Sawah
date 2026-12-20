extends RefCounted

const LEAF=preload("res://assets/effects/panaduah.png")
const FIELD=preload("res://assets/map/world.png")
const WATER=Color("64ded8")

# A rapid series of pours can be in flight on different rows at once.
var poured_at={}
var lifting=false
var taken=false
var moving=false
var age=0.0

func scoop(g,adding):
	var i=g.tray_index
	var row=g.scoops[i]-1 if adding else g.scoops[i]
	var key=Vector2i(i,row)
	if adding:
		poured_at[key]=g.time
		g.audio.play("gayung",randf_range(0.94,1.08))
		g.audio.play("ciprat",1.18)
	else:
		poured_at.erase(key)
		g.audio.play("ciduk",randf_range(0.94,1.08))

func draw_row(h,g,i,row,x,y):
	var dry=g.dry_row(i,row)
	var age_s=g.time-poured_at.get(Vector2i(i,row),-10.0)
	var growth=1.0 if row>=g.NEED[i] else (0.0 if dry else smoothstep(0.05,0.45,age_s))
	h.rect(x,y,186,24,Color("985833").lerp(Color("266458"),growth))
	for seed in 5:
		var u=x+seed*22+4
		var height=14+roundi(growth*10)
		h.draw_texture_rect(preload("res://assets/items/bibit.png"),Rect2(u,y+24-height,24,height),false)
	h.text("Kering" if dry else "Lembap",x+116,y+17,14,h.PAPER if dry else h.MINT)
	if row==2 and g.scoops[i]>3:
		age_s=g.time-poured_at.get(Vector2i(i,g.scoops[i]-1),-10.0)
	if age_s>=0.55:return
	var t=age_s/0.55
	var spout=Vector2(x+14+round(t*80),y+12)
	for j in 6:
		var drop=fmod(t*2+j/6.0,1.0)
		var a=spout+Vector2(-11*drop,-17+17*drop)
		h.rect(a.x,a.y,4,6,WATER if j%2 else Color("cbffff"))
	for side in [-1,1]:
		h.rect(spout.x-11+side*t*14,spout.y-sin(PI*t)*9,4,4,h.PAPER)
	# Coconut shell and handle, tipped over the active row.
	h.draw_set_transform(spout+Vector2(8,-20),-0.23)
	h.rect(-12,-4,27,11,h.INK)
	h.rect(-9,7,21,4,h.INK)
	h.rect(9,-4,29,6,h.INK)
	h.rect(9,-2,27,2,h.AMBER)
	h.rect(-10,-2,22,7,Color("bb6338"))
	h.rect(-7,5,16,4,Color("87402e"))
	h.rect(-12,-3,19,3,WATER)
	h.draw_set_transform(Vector2.ZERO,0)

func begin(g,morning):
	g.panel="daun"
	lifting=morning
	taken=false
	moving=false
	age=0.0

func act(g):
	if moving or age<0.22:return
	age=0.0
	moving=true
	g.audio.play("anyaman",1.1 if lifting else 0.94)
	g.player.action("pickup" if lifting or not taken else "repair")

func tick(g,delta):
	age+=delta
	g.player.step(delta)
	g.uni.step(delta)
	if not moving:return
	if not lifting and not taken:
		if age>=0.5:
			taken=true
			moving=false
		return
	if age<(1.65 if lifting else 0.95):return
	g.story.flags["pulih" if lifting else "teduh"]=true
	g.update_seedlings()
	g.panel=""
	g.audio.advance_dialogue(g.story)

func hand(h,x,y,side):
	# Adik holds the stem on the left, Uni steadies the tip on the right.
	h.draw_set_transform(Vector2(x,y),0,Vector2(side,1))
	h.rect(4,-12,56,32,h.INK)
	h.rect(9,-8,51,24,Color("ba3849" if side==1 else "3066a1"))
	h.rect(9,-8,51,5,Color("ee674d" if side==1 else "58b3cb"))
	h.rect(10,10,50,6,Color("882841" if side==1 else "203a6a"))
	h.rect(7,-10,6,26,h.AMBER)
	h.rect(-21,-10,30,27,h.INK)
	h.rect(-14,-18,15,14,h.INK)
	h.rect(-10,-14,8,10,Color("ffc480"))
	h.rect(-17,-6,23,19,Color("ee945a"))
	h.rect(-17,-6,23,6,Color("ffcf90"))
	for row in [2,8]:h.rect(-17,row,10,3,Color("a65143"))
	h.draw_set_transform(Vector2.ZERO,0)

func draw_leaf(h,g):
	h.rect(0,0,960,608,Color("160f23a6"))
	h.panel(104,70,752,468)
	h.mid("Pagi di petak Mak" if lifting else "Peneduh untuk bibit Mak",480,127,26,h.AMBER)
	h.draw_texture_rect_region(FIELD,Rect2(144,153,672,264),Rect2(345,445,112,44),Color("668884") if lifting else Color("c8885e"))
	h.rect(220,305,520,84,h.INK)
	h.rect(224,309,512,75,Color("844034"))
	h.rect(224,309,512,62,Color("42645a") if lifting else Color("905032"))
	for i in 38:
		var color=Color("629a82") if lifting else Color("b36d3d")
		h.rect(250+i*83%444,314+i*29%51,5+i%6*2,3,color)
	h.rect(224,371,512,4,Color("f9ac57"))
	for x in [236,712]:
		h.rect(x,236,12,144,h.INK)
		h.rect(x+3,239,6,134,h.AMBER)
		h.rect(x,257,12,7,Color("bb6831"))
	var rise=smoothstep(0.35,1.32,age) if lifting and moving else 0.0
	for i in 10:
		var x=269+i*46
		var edge=i==0 or i==9
		var height=28+i%3*4+round((42+i%3*5)*rise) if not edge else 18
		h.rect(x-12,344,24,6,Color("294939" if lifting else "633332"))
		for j in [-1,0,1]:
			var tip=Vector2(x+j*16,338-height+abs(j)*(27 if edge else 8))
			var mid=Vector2(x+j*9,338-height*0.78)
			h.draw_line(Vector2(x,347),mid,Color("36582d"),8)
			h.draw_line(mid,tip,Color("36582d"),8)
			var tone=Color("d2b746").lerp(Color("a3e849"),0.0 if edge else rise)
			h.draw_line(Vector2(x,344),mid,tone,5)
			h.draw_line(mid,tip,tone,4)
	var p=Vector2(210,223)
	if lifting:
		if moving:p.y-=65*smoothstep(0.0,0.72,age)
	elif taken:
		p.y-=62*(1.0-smoothstep(0,0.56,age) if moving else 1.0)
	var size=Vector2(540,170)
	if not lifting and not taken:
		var progress=smoothstep(0,0.5,age) if moving else 0.0
		size=Vector2(270,85).lerp(size,progress)
		p=Vector2(153,160).lerp(Vector2(210,161),progress)
	var opacity=1.0-smoothstep(0.4,0.78,age) if lifting and moving else 1.0
	h.draw_texture_rect(LEAF,Rect2(p.round(),size.round()),false,Color(1,1,1,opacity))
	if not lifting and taken:
		hand(h,236,p.y+99,-1)
		hand(h,720,p.y+76,1)
	elif lifting and moving and age<0.78:
		hand(h,236-110*smoothstep(0.45,0.78,age),p.y+99,-1)
	var prompt="Ambil daun pisang"
	if taken:prompt="Bentangkan daun bersama Uni"
	if lifting:prompt="Angkat daun pisang"
	if moving:
		prompt="Bibit di tengah mulai tegak…" if lifting else ("Bibit sudah teduh." if taken else "Adik mengambil daun…")
	else:prompt="E / Spasi     "+prompt
	h.mid(prompt,480,483,20,h.MINT)
