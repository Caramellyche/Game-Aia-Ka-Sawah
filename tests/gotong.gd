extends "res://tests/playthrough.gd"

func tick(frames):
	for i in frames:game._process(1.0/30)

func visible_workers():
	return game.scene.get_children().filter(func(n):return n.name.begins_with("Warga") and n.visible)

func run():
	game=load("res://scenes/Main.tscn").instantiate()
	game.audio.quiet=false
	root.add_child(game)
	game.set_process(false)
	press(KEY_ENTER)
	q=game.story
	q.talk.clear()
	check(visible_workers().is_empty(),"no workers inside the house")
	for task in MAIN_TASKS:
		if task=="jembatan":break
		q.flags[task]=true
	next_task_index=MAIN_TASKS.find("jembatan")
	q.bag.bambu=3
	q.bag.tali=1
	q.bag.sekop=1
	game.set_area(false)
	var crew=visible_workers()
	check(crew.size()==3,"three villagers at the broken bridge")
	if crew.size()==3:
		bridge(crew)
	for task in MAIN_TASKS:
		if task=="gotong":break
		q.flags[task]=true
	next_task_index=MAIN_TASKS.find("gotong")
	game.set_area(false)
	crew=visible_workers()
	check(crew.size()==6,"six villagers upstream after Uni leaves")
	if crew.size()==6:
		upstream(crew)
	game.start()
	check(visible_workers().is_empty(),"restart clears villagers")
	for sound in game.sounds.values():sound.stop()
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	print("Gotong royong failures: ",errors)
	quit(1 if errors else 0)

func bridge(crew):
	game.player.position=game.spot("jembatan")
	game.uni.position=game.player.position-Vector2(32,0)
	tick(60)
	var start=game.player.position
	game.player.position=crew[2].position
	tick(1)
	check(crew[2].modulate.a<1,"a passing villager cannot hide Adik")
	game.player.position=start
	tick(1)
	for worker in crew:
		check(worker.position.x<592 and worker.position.distance_to(game.player.position)<90 and worker.modulate.a==1,
			"helpers work on the near bank")
	check(game.sounds.ketuk.playing,"audible bamboo work at bridge")
	check(game.nearby()=="jembatan","workers leave bridge interaction accessible")
	press(KEY_E)
	var before_talk=crew.map(func(w):return w.position)
	tick(90)
	check(before_talk==crew.map(func(w):return w.position),"no crossing while the bridge is broken")
	advance()
	assemble()
	var crossed=[]
	var mak_crossed=false
	for frame in 300:
		var before=crew.map(func(w):return w.position)
		game._process(1.0/30)
		if game.mak.position.x>608:mak_crossed=true
		var on_span=0
		for i in crew.size():
			var worker=crew[i]
			if before[i].distance_to(worker.position)>4 or not game.trails.feet_fit(worker.position):
				check(false,"worker jumped or left the path: "+str(worker.position))
				return
			if game.trails.cell(worker.position).x==37:
				on_span+=1
				if not crossed.has(i):
					check(mak_crossed and game.trails.cell(worker.position).y==6,"cross behind Mak on the repaired span")
					crossed.append(i)
					game.refresh()
		if on_span>1:
			check(false,"workers take turns crossing")
			return
	check(crossed.size()==3 and crew.all(func(w):return w.position.x>620),"all three helpers reach the far bank")
	check(not q.done("longsor") and not game.extras.return_bridge.visible,"crossing adds no quest progress")

func upstream(crew):
	tick(60)
	check(not game.sounds.cangkul.playing,"distant digging is inaudible at home")
	game.player.position=game.spot("mak")
	var frames=crew.map(func(w):return w.body.frame)
	tick(8)
	for i in crew.size():check(frames[i]!=crew[i].body.frame,"each worker animates")
	check(crew[0].body.frame_coords.x!=crew[3].body.frame_coords.x,"hoe strokes are staggered")
	var positions=crew.map(func(w):return w.position)
	press(KEY_ESCAPE)
	tick(20)
	check(positions==crew.map(func(w):return w.position),"pause holds the crew")
	press(KEY_ESCAPE)
	tick(65)
	check(game.sounds.cangkul.playing,"nearby digging is audible")
	press(KEY_V)
	tick(60)
	check(not game.sounds.cangkul.playing,"mute suppresses digging")
	press(KEY_V)
	game.set_area(true)
	check(visible_workers().is_empty(),"workers stay outside")
	game.set_area(false)
	check(visible_workers().size()==6,"crew restored when returning outside")
	game.player.position=game.spot("mak")
	press(KEY_E)
	advance()
	visit("longsor")
	excavate()
	tick(6)
	check(crew.all(func(w):return w.mode=="cheer"),"workers celebrate when water reaches the bend")
	tick(90)
	check(not game.sounds.cangkul.playing and q.task()[0]=="mengalir","work stops and the next objective is unchanged")
