extends Node2D

# Six animation rows per villager, with the tools drawn into the work frames.
enum Row { RIGHT, DOWN, UP, BRIDGE, CANAL, CHEER }
const BRIDGE := [Vector2(583,76), Vector2(579,169), Vector2(537,148)]
const CANAL := [
	Vector2(760,148), Vector2(694,132), Vector2(720,181),
	Vector2(763,88), Vector2(690,82), Vector2(700,262),
]
const WORK_FPS := [4.1, 5.3, 3.6, 3.8, 5.5, 5.1]
const CARRIERS := [1,4,5]

var index:int
var body:=Sprite2D.new()
var mode:="hidden"
var timer:=0.0
var route:Array[Vector2]=[]

func _init(number:int):
	index=number
	name="Warga%d"%(number+1)
	var shadow=Sprite2D.new()
	shadow.texture=preload("res://assets/props/shadow.png")
	shadow.position.y=2
	add_child(shadow)
	body.texture=preload("res://assets/actors/warga.png")
	body.hframes=6
	body.vframes=CANAL.size()*6
	body.position.y=-16
	add_child(body)

func pose(row:int,frame:int,left:=false):
	body.frame_coords=Vector2i(frame,index*6+row)
	body.flip_h=left

func refresh(inside:bool,story):
	var morning=story.done("pagi")
	visible=not inside and story.done("jamil") and (morning or index<BRIDGE.size())
	if not story.done("jamil"):
		mode="hidden"
		route.clear()
	if not visible:return
	if not morning and not story.done("jembatan"):
		if mode=="bridge":return
		mode="bridge"
		position=BRIDGE[index]
		timer=0.0
		pose(Row.BRIDGE,0,index==1)
	elif not morning and mode=="bridge":
		# Wait for Mak, merge onto the road, then cross the only open span.
		mode="cross"
		timer=-0.65-index*0.62
		route=[Vector2(position.x,104),Vector2(CANAL[index].x,104),CANAL[index]]
	elif morning or mode=="hidden":
		if story.done("parit") and mode!="cheer":
			if mode!="canal":position=CANAL[index]
			mode="cheer"
			timer=-index*0.06
			pose(Row.CHEER,0)
		elif not story.done("parit") and mode!="canal":
			start_canal()

func start_canal():
	route.clear()
	mode="canal"
	position=CANAL[index]
	timer=0.0
	pose(Row.CANAL,0,index==2)

func cross_bridge(delta:float):
	if timer<0:return
	var before=position
	position=position.move_toward(route[0],delta*54)
	var row=Row.RIGHT
	if position.y!=before.y:row=Row.DOWN if position.y>before.y else Row.UP
	pose(row,int(timer*9)%6)
	if position==route[0]:
		route.pop_front()
		if route.is_empty():start_canal()

func tick(delta:float,player_pos:Vector2,audio,talking:bool):
	if not visible or (mode=="cross" and talking):return
	var gap=position-player_pos
	modulate.a=0.45 if absf(gap.x)<15 and gap.y>=0 and gap.y<27 else 1.0
	timer+=delta
	match mode:
		"cross":cross_bridge(delta)
		"cheer":
			# Two short waves, then keep the smiling pose.
			pose(Row.CHEER,int(timer*7)%6 if timer>0 and timer<12.0/7 else 0)
		"bridge","canal":
			var bridge=mode=="bridge"
			var carrying=not bridge and index in CARRIERS
			var left=index==1 if bridge else index==2
			if carrying:
				var phase=timer*(1.1+index*0.09)
				position.x=CANAL[index].x+12*sin(phase)
				left=cos(phase)<0
			var frame=int((timer+index*0.39)*WORK_FPS[index])%6
			if frame==3 and body.frame_coords.x!=3:
				var sound="ketuk" if bridge else "cangkul"
				if carrying or (bridge and index==1):sound="anyaman"
				audio.work(sound,position.distance_to(player_pos),talking)
			pose(Row.BRIDGE if bridge else Row.CANAL,frame,left)
