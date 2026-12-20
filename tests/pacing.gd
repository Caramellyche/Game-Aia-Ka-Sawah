extends "res://tests/playthrough.gd"

# Runs the game clock in fixed steps, not wall time. No optional quests.
var wpm=200
var dialogue_seconds=0.0
var puzzle_seconds=0.0
var film_seconds=0.0

func tick(seconds):
	while seconds>0.00001:
		var dt=minf(seconds,1.0/30)
		game._process(dt)
		seconds-=dt

func hold(code,down):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func advance():
	while not q.talk.is_empty():
		if game.panel=="daun":
			tick(1.0)
			press(KEY_E)
			tick(1.7)
			puzzle_seconds+=2.7
			continue
		var line=q.talk[0][1]
		var count=line.split(" ",false).size()
		var duration=maxf(line.length()/35.0,count*60.0/wpm)+0.4
		words+=count
		lines+=1
		tick(duration)
		dialogue_seconds+=duration
		if game.reveal<line.length():
			check(false,"line never revealed")
			return
		press(KEY_SPACE)
	for i in 100:
		if game.panel not in ["sawah","berangkat"]:return
		tick(0.1)
		film_seconds+=0.1
	check(false,"cinematic did not return control or show the ending")

func press(code):
	if game.panel in ["channels","water","reply","titian","gali"]:
		puzzle_seconds+=0.22
		tick(0.22)
	super.press(code)

func finish_puzzle():
	puzzle_seconds+=0.81
	tick(0.81)
	check(game.panel=="" and not q.talk.is_empty(), "puzzle closes automatically")

func walk_to(key):
	for i in 160:
		var path=game.route_to(key)
		if path.is_empty():return false
		if path.size()==1:return game.nearby()==key
		var diff=game.trails.center(path[1])-game.player.position
		var horizontal=absf(diff.x)>absf(diff.y)
		var code=(KEY_D if diff.x>0 else KEY_A) if horizontal else (KEY_S if diff.y>0 else KEY_W)
		hold(code,true)
		tick(absf(diff.x if horizontal else diff.y)/55.0)
		hold(code,false)
	return false

func run():
	for rate in [200,250]:
		wpm=rate
		words=0
		lines=0
		dialogue_seconds=0
		puzzle_seconds=0
		film_seconds=0
		game=load("res://scenes/Main.tscn").instantiate()
		root.add_child(game)
		game.set_process(false)
		press(KEY_ENTER)
		q=game.story
		advance()
		for stop in 40:
			if game.panel=="end":break
			var key=game.current_target()
			if not walk_to(key):
				check(false,"unreachable "+key+" at "+str(game.player.position))
				break
			if key=="pintu" and not q.done("pintu"):
				for i in 200:
					if game.ai.arrived:break
					tick(0.05)
			press(KEY_E)
			advance()
			if game.panel in ["channels","water","reply","titian","gali"]:
				tick(5.0)
				puzzle_seconds+=5.0
				match game.panel:
					"channels":board(game.channels.stage)
					"titian":assemble()
					"gali":excavate()
					"reply":press(KEY_1)
					"water":
						for tray in 3:
							if tray>0:press(KEY_D)
							for i in [1,3,2][tray]:press(KEY_W)
						finish_puzzle()
				advance()
			if errors:break
		check(game.panel=="end" and q.bonus_count()==0,"main story only")
		var travel=game.elapsed-dialogue_seconds-puzzle_seconds-film_seconds
		print("%d wpm / %d lines / %d words / read %.1fs / boards+choices %.1fs / travel %.1fs / film %.1fs / simulated %02d:%02d"%[rate,lines,words,dialogue_seconds,puzzle_seconds,travel,film_seconds,int(game.elapsed/60),int(game.elapsed)%60])
		game.queue_free()
		await process_frame
		if errors:break
	print("Failures: ",errors)
	quit(1 if errors else 0)
