extends RefCounted

enum State { WAIT,FOLLOW,TO_GATE }
var state=State.WAIT
var path:Array[Vector2i]=[]
var goal:=Vector2i(-1,-1)
var actor
var trails
var destination:=Vector2i(44,32)
var arrived:=false
var cooldown:=0.0
var study_time:=0.0
var pace:=0.0

func reset(npc,world):
	actor=npc
	trails=world
	state=State.WAIT
	goal=Vector2i(-1,-1)
	path.clear()
	arrived=false
	study_time=0
	pace=0
	cooldown=0

func plan(target:Vector2i):
	goal=target
	var start=trails.cell(actor.position)
	path=trails.path(start,target)
	if path.size()>1:
		var offset=actor.position-trails.center(start)
		var way=Vector2(path[1]-start)
		if offset.length()<0.5 or absf(offset.cross(way))<0.5:path.remove_at(0)
	if state==State.FOLLOW:path.resize(maxi(0,path.size()-2))

func gate():
	state=State.TO_GATE
	arrived=false
	# Give Adik time to see the first route before Uni commits to the detour.
	study_time=3.5 if not trails.valid(Vector2i(44,25)) else 0.0
	plan(destination)

func tick(delta,player):
	if study_time>0:
		study_time-=delta
		actor.step(delta)
		return
	if state!=State.TO_GATE:
		cooldown-=delta
		if cooldown<=0 and trails.cell(player.position)!=goal:
			cooldown=0.1
			state=State.FOLLOW
			plan(trails.cell(player.position))
	if path.is_empty():
		if state==State.TO_GATE:
			arrived=actor.position.distance_to(trails.center(destination))<1
		else:state=State.WAIT
		pace=0
		actor.step(delta)
		return
	var previous=actor.position
	var sprint=state==State.FOLLOW and (player.mode=="run" or path.size()>4)
	var speed=55.0
	if sprint:speed=105.0 if path.size()>4 else 91.0
	if path.size()==1 and player.mode=="idle":
		speed=minf(speed,22.0+previous.distance_to(trails.center(path[0]))*3)
	pace=move_toward(pace,speed,delta*440)
	var left=pace*delta
	while left>0 and not path.is_empty():
		var target=trails.center(path[0])
		var distance=actor.position.distance_to(target)
		actor.position=actor.position.move_toward(target,left)
		left-=distance
		if actor.position.is_equal_approx(target):path.remove_at(0)
	actor.step(delta,actor.position-previous,pace>75)
