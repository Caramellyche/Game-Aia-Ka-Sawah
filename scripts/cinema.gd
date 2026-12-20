extends RefCounted

const BUS=preload("res://assets/effects/oto.png")
const UNI_WALK=preload("res://assets/actors/Uni/walk.png")
const SHADOW=preload("res://assets/props/shadow.png")
const ADIK=preload("res://assets/effects/galang.png")
const BAND=preload("res://assets/effects/simpul.png")
const HUG=preload("res://assets/effects/peluk.png")
const SALIM=preload("res://assets/effects/salim.png")
const MAK_WAVE=preload("res://assets/effects/lambai_mak.png")
const PRAYER_TIME=1.45
const STEP_ASIDE=0.65
const MAK_START=Vector2(432,408)
const ADIK_START=Vector2(459,412)
const SNAPSHOT=preload("res://assets/effects/kenangan.png")
const FAMILY=preload("res://assets/effects/keluarga.png")
const BUS_STOP=Vector2(317,414)
const AT_DOOR=1.54
const ON_BOARD=1.85
const LAST_SHOT=8.4
var ditch=PackedVector2Array([Vector2(545,550),Vector2(312,550),Vector2(312,502),
	Vector2(305,495),Vector2(284,495),Vector2(284,488)])

var departing=false
var salim=-1.0
var riding=0.0
var leaving=0.0
var waving=false
var answered=false
var gift=-1.0
var photo_start=0.0
var ending=0.0
var origin=Vector2.ZERO

func line_changed(g):
	gift=-1.0
	var q=g.story
	if q.talk.is_empty():return
	var line=q.talk[0]
	if is_same(line,q.scenes.tas[7]):gift=0.0
	if is_same(line,q.scenes.tas[8]):gift=2.0
	if departing:
		if is_same(line,q.scenes.restu.back()):salim=0.0
		if is_same(line,q.scenes.pagi[1]):waving=true
		if is_same(line,q.scenes.pagi[2]):answered=true

func begin_bus(g):
	departing=true
	g.nagari.visible=false
	g.extras.cat.visible=false
	g.mak.position=MAK_START
	g.mak.direction=g.Actor.Facing.LEFT
	g.mak.body.visible=false # The paired salim frames include Mak.
	g.player.position=ADIK_START
	riding=-1.65 if g.story.answer==2 else 0.0
	g.camera.zoom=Vector2(3,3)
	g.camera.position=Vector2(388,421)
	g.player.direction=g.Actor.Facing.LEFT
	g.player.step(0)
	g.audio.play("bus")

func saying_goodbye():
	return departing and salim<PRAYER_TIME+STEP_ASIDE

func hugging():
	return departing and not saying_goodbye() and riding<0.0

func bus_position():
	return BUS_STOP-Vector2(round(240*smoothstep(0,3.3,leaving)),0)

# Return only the time left for boarding, even if a frame spans two poses.
func family_time(g,dt):
	if salim<0:
		g.player.step(dt)
		return 0.0
	var praying=not g.story.talk.is_empty() and is_same(g.story.talk[0],g.story.scenes.restu.back())
	var end=PRAYER_TIME if praying else PRAYER_TIME+STEP_ASIDE
	var used=minf(dt,end-salim)
	salim+=used
	if salim<=PRAYER_TIME:
		g.player.step(dt)
		return 0.0
	# Adik steps in front of Mak to stand closest to the bus.
	var t=smoothstep(PRAYER_TIME,PRAYER_TIME+STEP_ASIDE,salim)
	var old=g.player.position
	g.player.position=ADIK_START.lerp(Vector2(424,408),t)+Vector2(0,13*sin(PI*t))
	g.player.step(used,g.player.position-old)
	old=g.mak.position
	g.mak.position=MAK_START.lerp(Vector2(456,408),t)
	g.mak.body.visible=true
	g.mak.step(used,g.mak.position-old)
	if not saying_goodbye():
		for actor in [g.player,g.mak]:
			actor.direction=g.Actor.Facing.LEFT
			actor.step(0)
	return dt-used

func begin_final(g):
	origin=g.camera.position
	g.player.body.visible=false
	ending=0.0

func tick(g,dt):
	if gift>=0:gift+=dt
	if departing:
		if saying_goodbye():
			dt=family_time(g,dt)
			if saying_goodbye():return g.panel=="berangkat"
		g.player.step(dt)
		g.mak.step(dt)
		var before=riding
		riding+=dt
		var show_wave=waving and riding>=ON_BOARD
		# Fast readers still see both waves before the bus pulls away.
		var stopped=leaving==0.0
		if g.panel=="berangkat":
			leaving+=maxf(0,riding-maxf(before,ON_BOARD+0.9))
		g.mak.body.visible=not show_wave or leaving>=2.55
		g.player.body.visible=not hugging() and g.mak.body.visible
		if g.panel!="berangkat":return false
		if stopped and leaving>0:
			g.sounds.bus.stop()
			g.audio.play("berangkat")
		if leaving>=3.6:
			departing=false
			g.extras.cat.visible=true
			g.nagari.tick(g,0.0,g.daylight())
			g.nagari.visible=true
			g.player.body.visible=true
			g.mak.body.visible=true
			g.send_mak_upstream()
			g.camera.zoom=Vector2(2,2)
			g.move_camera()
			g.panel=""
			g.audio.select_music(g.story)
		return true
	if g.panel!="sawah":return false
	ending+=dt
	# Stay inside the painted map at the southern edge while tracing the bend.
	var wide=smoothstep(1.45,3.5,ending)
	var along=smoothstep(3.5,5.35,ending)
	var up=smoothstep(5.35,7.1,ending)
	var zoom=2.0+wide*2.0+up
	var pos=origin.lerp(Vector2(442,528),wide)
	pos=pos.lerp(Vector2(312,528),along).lerp(Vector2(289,483),up)
	g.camera.zoom=Vector2.ONE*zoom
	g.camera.position=pos.round()
	if ending>=LAST_SHOT:
		g.panel="end"
		g.audio.play("penutup")
	return true

func draw(h,g):
	if gift>=0:close_up(h,gift,164)
	var q=g.story
	if q.done("foto") and not q.talk.is_empty():
		var line=q.talk[0]
		if line in q.scenes.foto or line in q.scenes.foto_pagi or is_same(line,q.scenes.pamit[5]) or is_same(line,q.scenes.pamit[6]):
			var y=310 if h.screen(g.player.position).y>394 else 44
			h.rect(308,y+5,348,266,h.INK)
			h.rect(306,y,348,266,h.PAPER)
			h.draw_texture_rect(SNAPSHOT,Rect2(320,y+10,320,240),false)
	if departing:
		var scale=3.0
		var pos=h.screen(bus_position())
		var frame=int(riding*7)%4
		if not saying_goodbye() and not g.mak.body.visible:
			pose(h,g,frame)
			var at=h.screen(g.mak.position)-Vector2(60,99)
			h.draw_texture_rect_region(MAK_WAVE,Rect2(at,Vector2(120,120)),Rect2(40*(int(riding*5)%4),0,40,40))
		# Frames 0–3 wave, 4 seated, 5 open door with an empty window.
		var reply=frame if answered and riding>=ON_BOARD+0.25 else 4
		if riding<ON_BOARD:reply=5
		h.draw_texture_rect_region(BUS,Rect2((pos-Vector2(60,55)*scale).round(),Vector2(120,58)*scale),Rect2(reply*120,0,120,58))
		if saying_goodbye():
			draw_family(h,g)
		elif hugging():
			var feet=h.screen(g.player.position)
			h.draw_texture_rect(HUG,Rect2(feet-Vector2(87,108+round(sin(riding*4))),Vector2(144,120)),false)
		elif riding<ON_BOARD:boarding(h,g)
		elif q.done("mangga"):
			var fruit=(pos+Vector2(5,-31)*scale).round()
			h.draw_texture_rect(preload("res://assets/items/mangga.png"),Rect2(fruit,Vector2.ONE*round(10*scale)),false)
		h.rect(0,0,960,32,h.INK)
		if g.panel=="berangkat":h.rect(0,576,960,32,h.INK)
	elif g.panel=="sawah":
		pose(h,g,4)
		if ending<2.0:close_up(h,2.0,187,1.0-smoothstep(1.4,2.0,ending))
		h.rect(0,0,960,48,Color.BLACK)
		h.rect(0,560,960,48,Color.BLACK)
		h.rect(0,0,960,608,Color(0,0,0,smoothstep(7.4,LAST_SHOT,ending)))

func draw_family(h,g):
	var at=h.screen(MAK_START-Vector2(40,33))
	h.draw_texture_rect(SHADOW,Rect2(at+Vector2(0,87),Vector2(96,36)),false)
	if salim<=PRAYER_TIME:
		var bow=clampf(minf(salim,PRAYER_TIME-salim)/0.48,0,1)
		h.draw_texture_rect_region(SALIM,Rect2(at,Vector2(168,120)),Rect2(round(bow*4)*56,0,56,40))
	else:
		h.draw_texture_rect_region(SALIM,Rect2(at,Vector2(90,120)),Rect2(0,0,30,40))

func portrait(h,g):
	h.rect(0,0,960,608,Color("211727"))
	h.rect(48,18,864,554,h.INK)
	h.rect(52,22,856,546,h.PAPER)
	h.draw_texture_rect(FAMILY,Rect2(64,34,832,520),false)
	h.mid("Enter    Kembali ke judul",480,595,16,h.MUTED)
	h.rect(0,0,960,608,Color(0,0,0,1.0-smoothstep(0.0,0.6,g.time-photo_start)))

func boarding(h,g):
	# Draw in front of the parked coach until Uni climbs the steps.
	var walk=clampf((riding-0.30)/(AT_DOOR-0.30),0.0,1.0)
	var climb=smoothstep(AT_DOOR,ON_BOARD,riding)
	var door=BUS_STOP+Vector2(-27,6)
	var feet=Vector2(409,399).lerp(door,walk)
	feet.y=lerpf(399,door.y,smoothstep(0.28,0.63,riding))-14*climb
	var at=h.screen(feet.round())
	var scale=g.camera.zoom.x-climb
	var row=g.Actor.Facing.UP if riding>=AT_DOOR else g.Actor.Facing.LEFT
	var frame=int(riding*11)%6
	if climb==0:h.draw_texture_rect(SHADOW,Rect2(at-Vector2(48,13),Vector2(96,36)),false)
	var dest=Rect2((at-Vector2(16,36)*scale).round(),(Vector2(32,40)*scale).round())
	h.draw_texture_rect_region(UNI_WALK,dest,Rect2(frame*32,row*40,32,40))

func pose(h,g,frame):
	var scale=g.camera.zoom.x
	var pos=h.screen(g.player.position)
	h.draw_texture_rect_region(ADIK,Rect2((pos-Vector2(20,32)*scale).round(),Vector2.ONE*40*scale),Rect2(40*frame,0,40,40))

func draw_water(g):
	# The close shot follows the stream around Adik's feet into the seed tray.
	for edge in [[13,"77503b"],[11,"ac8046"],[9,"205662"],[7,"228a92"],[4,"4dc1b8"]]:
		g.draw_polyline(ditch,Color(edge[1]),edge[0])
	for i in range(1,ditch.size()):
		var a=ditch[i-1]
		var b=ditch[i]
		var dir=(b-a).normalized()
		var length=a.distance_to(b)
		for j in ceili(length/4.0):
			var dist=fmod(j*7+g.time*(9+j%4*3),length)
			var point=(a+dir*dist+dir.orthogonal()*(j%7-3)).round()
			var shine=Color("e6ffdc") if j%4==0 else Color("75e3ce")
			g.draw_line(point,point+dir*minf(1+j%5,length-dist),shine,1)

func close_up(h,t,y,opacity=1.0):
	var frame=mini(4,int(t*3.0))
	h.rect(0,0,960,608,Color(0.07,0.03,0.10,0.56*opacity))
	h.rect(251,y-101,458,202,Color(h.INK,opacity))
	h.rect(253,y-99,454,198,Color(h.AMBER,opacity))
	h.rect(256,y-96,448,192,Color(h.WOOD,opacity))
	h.draw_texture_rect_region(BAND,Rect2(256,y-96,448,192),Rect2(frame*112,0,112,48),Color(1,1,1,opacity))
	if frame==4:
		var size=round(4+2*sin(t*5))
		h.diamond(455,y-14,size,Color(h.PAPER,opacity))
