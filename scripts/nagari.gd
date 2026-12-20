extends Node2D

const HEN=preload("res://assets/effects/ayam.png")
const CHILD=preload("res://assets/effects/main.png")
const CREW=preload("res://assets/actors/warga.png")
const MAP=preload("res://assets/map/world.png")
const YARDS=[Vector2(341,407),Vector2(181,249),Vector2(531,248)]
const HOMES=[Vector2(152,221),Vector2(424,221),Vector2(424,397)]
const BANKS=[Vector2(651,539),Vector2(507,545),Vector2(342,535)]
var hens=[]
var children=[]
var harvest=[]
var flies=[]
var banana_trees=[]
var ball=Node2D.new()
var clock=0.0
var lamps=false
var after_repair=false
var passage=0.0
var details=Node2D.new()

func sprite(sheet,cols,rows,pos):
	var body=Sprite2D.new()
	body.texture=sheet
	body.hframes=cols
	body.vframes=rows
	body.position=pos
	add_child(body)
	return body

func _ready():
	y_sort_enabled=true
	for home in YARDS:hens.append(sprite(HEN,3,1,home))
	for i in 2:
		var kid=sprite(CHILD,6,2,Vector2.ZERO)
		kid.scale=Vector2(0.72,0.72)
		children.append(kid)
		var adult=sprite(CREW,6,36,Vector2.ZERO)
		adult.draw.connect(draw_basket.bind(adult))
		harvest.append(adult)
	for home in BANKS:
		var fly=Node2D.new()
		fly.position=home
		fly.visible=false
		fly.draw.connect(draw_fly.bind(fly))
		add_child(fly)
		flies.append(fly)
	add_child(ball)
	ball.draw.connect(draw_ball)
	details.z_index=1
	details.draw.connect(draw_houses)
	add_child(details)
	visible=false

func draw_ball():
	ball.draw_circle(Vector2.ZERO,4,Color("502b31"))
	ball.draw_circle(Vector2.ZERO,3,Color("ffbb56"))
	ball.draw_rect(Rect2(-2,-2,2,2),Color("fff4b6"))

func draw_basket(adult):
	var x=-15 if adult.flip_h else 3
	var y=3+adult.frame_coords.x%2
	for j in 7:
		var stalk=Vector2(x+j*2-1,y-4-j%3*2)
		adult.draw_line(Vector2(x+6,y+2),stalk,Color("8aad38"),2)
		adult.draw_rect(Rect2(stalk,Vector2(2,3)),Color("ffe056"))
	adult.draw_rect(Rect2(x,y,13,8),Color("51273b"))
	adult.draw_rect(Rect2(x+1,y+1,11,6),Color("c67837"))
	for row in [1,4]:adult.draw_rect(Rect2(x+1,y+row,11,1),Color("ffc262"))

func draw_fly(fly):
	var span=3 if int(clock*16)%2 else 1
	for side in [-1,1]:
		fly.draw_line(Vector2.ZERO,Vector2(-4,span*side),Color("e6ffeb"),2)
		fly.draw_line(Vector2.ZERO,Vector2(3,span*side),Color("92def2"))
	fly.draw_rect(Rect2(-5,-1,8,2),Color("32556c"))
	fly.draw_rect(Rect2(2,-1,2,2),Color("ff753e"))

func tick(g,dt,light):
	clock+=dt
	lamps=light in ["sore","malam","subuh"]
	details.queue_redraw()
	for i in hens.size():
		var hen=hens[i]
		hen.visible=light!="malam"
		var away=hen.position-g.player.position
		var flee=away.length()<36
		var target=YARDS[i]+Vector2(18*sin(clock+i),3*cos(clock*2+i))
		if flee:target=hen.position+away.normalized()*24
		var next=hen.position.move_toward(target,dt*(61 if flee else 10))
		if g.trails.feet_fit(next):
			if abs(next.x-hen.position.x)>0.01:hen.flip_h=next.x<hen.position.x
			hen.position=next
		hen.frame=int(clock*12)%2 if flee else int(clock*3+i)%3
		hen.offset.y=-7
	# Children kick a ball back and forth along the lane below the green house.
	ball.visible=light=="pagi"
	var kick=fmod(clock*1.25,2.0)
	ball.position=Vector2(359+86*(1-abs(1-kick)),249-abs(sin(kick*PI))*14).round()
	for i in 2:
		var kid=children[i]
		kid.visible=ball.visible
		kid.position=Vector2(351+102*i+sin(clock*PI*1.25)*7,237)
		kid.frame_coords=Vector2i(int(clock*8)%6,i)
		kid.flip_h=i==1
	# The second carrier takes the path past the repaired fence.
	if g.story.done("pagar") and not after_repair:passage=0
	after_repair=g.story.done("pagar")
	passage+=dt
	for i in 2:
		var adult=harvest[i]
		adult.visible=light not in ["malam","subuh"] and (i==0 or after_repair)
		var phase=clock*0.36 if i==0 else passage*0.48
		adult.position=Vector2(268+69*sin(phase),232) if i==0 else Vector2(477+83*sin(phase),399)
		adult.flip_h=cos(phase)<0
		adult.frame_coords=Vector2i(int(clock*7)%6,6 if i==0 else 30)
		adult.queue_redraw()
		adult.modulate.a=0.36 if (adult.position+Vector2(0,16)).distance_to(g.player.position)<21 else 1.0
	for i in flies.size():
		var fly=flies[i]
		fly.visible=g.story.done("mengalir") and g.water_front()<=BANKS[i].x
		fly.position=(BANKS[i]+Vector2(22*sin(clock*1.8+i),6*cos(clock*3+i))).round()
		fly.queue_redraw()
	for item in banana_trees:
		item.rotation=0.026*sin(clock*2.3+item.position.x)

func draw_houses():
	if lamps:
		for i in HOMES.size():
			var house=HOMES[i]
			for side in [-1,1]:
				var pos=house+Vector2(side*(34 if i==2 else 30),-44 if i==2 else -37)
				for radius in [9,14,19]:
					details.draw_circle(pos,radius,Color("ffb24714"))
				for pane in [-5,1]:
					details.draw_rect(Rect2(pos+Vector2(pane,-4),Vector2(4,8)),Color("ffb13f"))
					details.draw_rect(Rect2(pos+Vector2(pane,-4),Vector2(3,5)),Color("ffef99"))
	# Move the hems in strips so the cloth stays pinned to the clothesline.
	for x in [71,87,110]:
		for row in 4:
			var src=Rect2(x,265+row*4,15,4)
			var dst=src
			dst.position.x+=round(sin(clock*3+x+row*0.3)*row*0.75)
			details.draw_texture_rect_region(MAP,dst,src)
