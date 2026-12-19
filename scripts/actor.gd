extends Node2D

const FRAMES = {"idle":4,"walk":6,"run":6,"carry":4,"interact":4,"pickup":4,"repair":5,"lever":6,"sit":2,"surprise":3}
# First four rows are shared with NPCs and interaction animations.
enum Facing { DOWN, RIGHT, UP, LEFT, DOWN_RIGHT, UP_RIGHT, UP_LEFT, DOWN_LEFT }
const OCTANTS = [
	Facing.RIGHT, Facing.DOWN_RIGHT, Facing.DOWN, Facing.DOWN_LEFT,
	Facing.LEFT, Facing.UP_LEFT, Facing.UP, Facing.UP_RIGHT
]
const CARRY_X = [0,10,7,-10,7,9,-9,-7]
const ACTION_X = [2,9,1,-9]
var direction := 0
var mode := ""
var timer := 0.0
var body := Sprite2D.new()
var held := Sprite2D.new()
var cargo:Texture2D
var hero: String
var clip := 0.0
var sheets := {}

func setup(who:String):
	hero=who
	name=hero
	var shade=Sprite2D.new()
	shade.texture=preload("res://assets/props/shadow.png")
	shade.position.y=2
	add_child(shade)
	body.position.y={"Uni":-14,"Jamil":-14,"Adik":-12,"Mak":-13}[hero]
	add_child(body)
	add_child(held)
	animate("idle",0)

func animate(next:String,dt:float):
	if mode!=next:
		mode=next
		timer=0
		if not sheets.has(mode):
			sheets[mode]=load("res://assets/actors/%s/%s.png"%[hero,mode])
		body.texture=sheets[mode]
		body.hframes=FRAMES[mode]
		body.vframes=8 if hero=="Adik" and mode in ["idle","walk","run","carry"] else 4
	timer+=dt
	var fps=3 if mode=="idle" else (13 if mode=="run" else 9)
	var row=direction
	if row>=body.vframes:
		# Use the side pose for a four-way action, without changing idle facing.
		row=Facing.RIGHT if direction in [Facing.DOWN_RIGHT,Facing.UP_RIGHT] else Facing.LEFT
	var frame=int(timer*fps)%FRAMES[mode]
	body.frame_coords=Vector2i(frame,row)
	if not held.texture:return
	held.flip_h=mode=="carry" and row in [Facing.LEFT,Facing.DOWN_LEFT,Facing.UP_LEFT]
	if mode=="carry":
		held.position=Vector2(CARRY_X[row],-5-frame%2)
	else:
		held.position=Vector2(ACTION_X[row],-8+frame%2)
	var order=1 if row in [Facing.UP,Facing.UP_LEFT,Facing.UP_RIGHT] else 2
	if held.get_index()!=order:move_child(held,order)

func action(what:String,item:String=""):
	clip=FRAMES[what]/9.0
	held.texture=null if item=="" else load("res://assets/items/%s.png"%item)
	animate(what,0)

func step(delta:float,velocity:Vector2=Vector2.ZERO,sprint:bool=false):
	if clip>0:
		clip-=delta
		animate(mode,delta)
		if clip<=0:held.texture=cargo
		return
	held.texture=cargo
	if velocity.length_squared()<0.0001:
		if cargo and hero=="Adik":
			timer=0
			animate("carry",0)
		else:animate("idle",delta)
	else:
		if hero=="Adik":
			direction=OCTANTS[posmod(roundi(velocity.angle()/(PI/4.0)),8)]
		elif abs(velocity.x)>abs(velocity.y):
			direction=Facing.RIGHT if velocity.x>0 else Facing.LEFT
		else:direction=Facing.DOWN if velocity.y>0 else Facing.UP
		animate("carry" if cargo and hero=="Adik" else ("run" if sprint else "walk"),delta)
