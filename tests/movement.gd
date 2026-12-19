extends "res://tests/playthrough.gd"

const ORIGIN=Vector2(168,136)
const DIRECTIONS=[
	[[KEY_S],Vector2.DOWN], [[KEY_D],Vector2.RIGHT],
	[[KEY_W],Vector2.UP], [[KEY_A],Vector2.LEFT],
	[[KEY_S,KEY_D],Vector2(1,1)], [[KEY_W,KEY_D],Vector2(1,-1)],
	[[KEY_W,KEY_A],Vector2(-1,-1)], [[KEY_S,KEY_A],Vector2(-1,1)]
]

func hold(keys,down):
	for code in keys:
		var event=InputEventKey.new()
		event.keycode=code
		event.pressed=down
		Input.parse_input_event(event)
	Input.flush_buffered_events()

func check_inputs():
	var hero=game.player
	for sprint in [false,true]:
		hold([KEY_SHIFT],sprint)
		for row in DIRECTIONS.size():
			var keys=DIRECTIONS[row][0]
			var heading=DIRECTIONS[row][1]
			hero.position=ORIGIN
			hold(keys,true)
			for frame in 6:
				game._process(1.0/60)
			hold(keys,false)
			var expected=heading.normalized()*(9.1 if sprint else 5.5)
			check((hero.position-ORIGIN).distance_to(expected)<0.002,"consistent speed "+str(heading))
			check(hero.mode==("run" if sprint else "walk"),"movement animation")
			check(hero.body.frame_coords.y==row,"facing while moving "+str(heading))
			game._process(1.0/60)
			check(hero.mode=="idle" and hero.body.frame_coords.y==row,"idle keeps facing "+str(heading))
	hold([KEY_SHIFT],false)
	hero.position=ORIGIN
	hold([KEY_W,KEY_A],true)
	game._process(0.02)
	hold([KEY_A],false)
	game._process(0.02)
	check(hero.body.frame_coords.y==2,"releasing A returns to up")
	hold([KEY_W],false)

func check_carry_and_actions():
	var hero=game.player
	game.story.bag.bambu=1
	game.set_area(false)
	for row in range(4,8):
		var heading=DIRECTIONS[row][1]
		var keys=DIRECTIONS[row][0]
		hero.position=Vector2(312,392)
		hold(keys,true)
		game._process(0.04)
		hold(keys,false)
		check((hero.position-Vector2(312,392)).distance_to(heading.normalized()*2.2)<0.002,
			"ordinary cargo supports diagonal input")
		check(hero.mode=="carry" and hero.body.frame_coords.y==row,"carry diagonal "+str(heading))
		check(hero.held.position.x*heading.x>0,"item on facing side")
		check(hero.held.flip_h==(heading.x<0),"bamboo mirrors with the hands")
		check(hero.held.position.y>=-6,"bamboo stays below the eyes")
		check((hero.held.get_index()<hero.body.get_index())==(heading.y<0),"item depth")
		game._process(0.02)
		check(hero.body.frame_coords==Vector2i(0,row),"idle while carrying")
		hero.action("pickup","bambu")
		check(hero.body.frame_coords.y==(1 if heading.x>0 else 3),"action uses matching profile")
		hero.step(1.0)
		hero.step(0.02)
		check(hero.body.frame_coords.y==row,"diagonal restored after action")
	game.story.bag.erase("bambu")
	game.set_area(true)
	game.uni.step(0.02,Vector2(1,1))
	check(game.uni.body.vframes==4 and game.uni.body.frame_coords.y<4,"NPC sheet stays four-way")

func check_walls():
	var hero=game.player
	for side in [-1,1]:
		hero.position=Vector2(168,67.5)
		game.walk(0.04,Vector2(side,-1),false)
		check(hero.position.y==67.5 and (hero.position.x-168)*side>0,"slide along wall")
		check(hero.body.frame_coords.y==(1 if side>0 else 3),"face actual movement")
	# The two opposite corners of the furniture in the room.
	hero.position=Vector2(236,132)
	game.walk(0.04,Vector2(1,-1),false)
	check(hero.position.x<237 or hero.position.y>=131,"feet clear upper-right obstacle")
	hero.position=Vector2(84,92)
	game.walk(0.04,Vector2(-1,1),false)
	check(hero.position.x>=83 or hero.position.y<93,"feet clear lower-left obstacle")
	game.set_area(false)
	game.story.flags.pintu=true
	hero.position=Vector2(520,520)
	game.walk(0.04,Vector2(-1,-1),true)
	check(hero.position.y==520 and hero.mode=="walk" and hero.body.frame_coords.y==3,
		"shared bucket stays horizontal")

func run():
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.start()
	game.close_text()
	check_inputs()
	check_carry_and_actions()
	check_walls()
	game.queue_free()
	await process_frame
	print("Movement failures: ",errors)
	quit(1 if errors else 0)
