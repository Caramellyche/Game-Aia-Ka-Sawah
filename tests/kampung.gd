extends "res://tests/playthrough.gd"

func at(task,indoor=false):
	game.start()
	game.close_text()
	q=game.story
	for key in MAIN_TASKS:
		if key==task:break
		q.flags[key]=true
	game.set_area(indoor)

func run():
	game=load("res://scenes/Main.tscn").instantiate()
	game.audio.quiet=false
	root.add_child(game)
	game.set_process(false)
	check_bridge()
	check_dig()
	check_time()
	check_rangkiang()
	check_bus()
	check_final()
	for sound in game.sounds.values():sound.stop()
	await create_timer(0.3).timeout
	game.queue_free()
	await process_frame
	print("Kampung failures: ",errors)
	quit(1 if errors else 0)

func check_bridge():
	at("jembatan")
	q.bag={"bambu":3,"tali":1}
	game.interact("mak")
	game.close_text()
	check(game.panel=="titian","Mak starts bamboo fitting")
	if game.panel!="titian":return
	press(KEY_E)
	check(game.work.fitted==0 and not game.work.hint.is_empty(),"wrong length gives feedback")
	press(KEY_RIGHT)
	press(KEY_SPACE)
	press(KEY_ESCAPE)
	game.interact("jembatan")
	check(game.work.fitted==1 and q.bag.bambu==3,"fitted bamboo survives exit")
	for key in [KEY_D,KEY_E,KEY_E]:press(key)
	check(game.work.fitted==3 and not game.finishing_puzzle(),"knots required")
	press(KEY_E)
	check(game.work.knots==0,"wrong knot can be retried")
	for key in [KEY_D,KEY_E,KEY_D,KEY_E,KEY_D,KEY_E]:press(key)
	check(game.finishing_puzzle() and game.sounds.teka_teki.playing,"last knot chimes")
	press(KEY_ESCAPE)
	finish_puzzle()
	check(game.extras.bridge.visible and not q.bag.has("bambu"),"bridge consumes materials")

func check_dig():
	at("parit")
	game.interact("longsor")
	check(game.panel=="gali","dig after meeting the villagers")
	if game.panel!="gali":return
	for key in [KEY_W,KEY_E,KEY_D,KEY_E]:press(key)
	check(game.work.path==[12],"no rock or diagonal jumps")
	for key in [KEY_S,KEY_E,KEY_W,KEY_E,KEY_BACKSPACE]:press(key)
	check(game.work.path==[12,13],"undo just one section")
	press(KEY_ESCAPE)
	game.interact("longsor")
	check(game.work.path==[12,13],"digging resumes")
	for key in [KEY_W,KEY_E,KEY_D,KEY_E,KEY_W,KEY_E,KEY_D,KEY_E,KEY_D,KEY_E,KEY_S,KEY_E,KEY_D,KEY_E]:press(key)
	check(not game.finishing_puzzle() and game.work.path.back()==10,"cannot bypass final stake")
	for key in [KEY_A,KEY_S,KEY_E,KEY_D,KEY_E,KEY_W,KEY_E]:press(key)
	check(game.finishing_puzzle() and game.sounds.teka_teki.playing,"ditch connected once")
	finish_puzzle()
	check(not q.done("mengalir") and q.task()[0]=="mengalir","gate still controls flow")

func check_time():
	at("pulang")
	check(game.has_method("daylight"),"story lighting")
	if not game.has_method("daylight"):return
	check(game.daylight()=="sore","golden hour outside")
	game.interact("rumah")
	game.close_text()
	q.flags.surat=true
	q.flags.mangga=true
	game.interact("tas")
	game._process(1)
	check(game.daylight()=="malam" and game.sounds.jangkrik.playing,"night continues during gifts")
	for i in 4:
		game.reveal=999
		press(KEY_SPACE)
	game._process(0.6)
	check(game.waking_up() and game.daylight()=="subuh" and not game.sounds.jangkrik.playing,"dawn on Uni's line")
	game.close_text()
	check(game.daylight()=="subuh","dawn stays until departure")
	at("parit")
	check(game.daylight()=="pagi","sunlight at the work site")

func check_rangkiang():
	at("bibit")
	for x in range(424,625,4):
		check(game.trails.feet_fit(Vector2(x,408)),"lane stays open by rangkiang")
	game.player.position=Vector2(552,408)
	check(game.nearby()=="rangkiang","rangkiang beside the house")
	press(KEY_E)
	check(q.talk.any(func(l):return l.size()==4 and l[3].contains("padi")),"bilingual rice granary description")
	check(q.bonus_count()==0 and q.task()[0]=="bibit","inspection is optional")
	check(not game.trails.feet_fit(Vector2(552,392)),"cannot walk through the posts")

func next_line():
	game.reveal=999
	press(KEY_SPACE)

func check_bus():
	at("pagi",true)
	game.interact("keluar")
	game._process(4)
	check(game.sounds.has("bus") and game.sounds.bus.playing,"bus arrives with sound")
	check(game.mak.visible and game.mak.position.distance_to(game.player.position)<40,"Mak beside Adik at the steps")
	check(q.talk.any(func(l):return l[0]=="Mak" and l[1].contains("bumi dipijak") and l[3].contains("langit dijunjung")),"Mak shares a Minang proverb")
	check(q.talk.any(func(l):return l[0]=="Mak" and l[3].contains("Hati-hati di jalan")),"Mak wishes Uni a safe journey")
	check(not q.scenes.gotong[0][3].contains("Uni sudah berangkat?"),"Mak witnessed the departure")
	if not q.scenes.has("restu"):return
	for i in q.scenes.restu.size()-1:next_line()
	game._process(8)
	check(game.film.riding<=0 and not game.film.waving,"no boarding before Mak finishes her prayer")
	next_line()
	game._process(4)
	next_line()
	game._process(0.1)
	check(game.film.waving and not game.mak.body.visible and not game.player.body.visible,"Mak and Adik both use waving poses")
	for i in q.talk.size():next_line()
	check(game.panel=="berangkat","bus departs after last line")
	press(KEY_E)
	check(game.inside==false and q.talk.is_empty(),"input cannot enter house during departure")
	game._process(1.6)
	check(game.film.bus_position().x<240 and game.film.bus_position().y==414,"bus moves horizontally")
	game._process(1.1)
	check(game.player.body.visible and game.mak.body.visible,"both stay when the wave ends")
	game._process(1.0)
	check(game.panel=="" and not game.uni.visible and game.camera.zoom==Vector2(2,2),"return control after farewell")
	check(not game.mak_route.is_empty() and game.mak.position.distance_to(game.player.position)<40,"Mak starts walking from beside Adik")
	for i in 360:
		game._process(1.0/30)
		if not game.trails.feet_fit(game.mak.position):
			check(false,"Mak stays on the path")
			break
		if game.mak_route.is_empty():break
	check(game.mak.position==Vector2(696,216) and game.mak_route.is_empty(),"Mak reaches the work site")
	at("pagi",true)
	game.interact("keluar")
	for i in q.talk.size():next_line()
	for i in 320:
		if game.film.riding>=0 and not game.film.saying_goodbye():break
		game._process(1.0/144)
	check(not game.film.saying_goodbye(),"fast readers still see Uni kiss Mak's hand")
	for i in 90:game._process(1.0/144)
	check(game.player.body.visible and not game.sounds.berangkat.playing,"Adik waits for Uni to board even if dialogue is skipped")
	for i in 220:game._process(1.0/144)
	check(not game.player.body.visible and not game.sounds.berangkat.playing,"Adik waves after boarding and before departure")
	for i in 86:game._process(1.0/144)
	for i in 3:
		if game.sounds.berangkat.playing:break
		game._process(1.0/144)
	check(game.sounds.berangkat.playing,"departure starts even for fast readers")
	game.sounds.berangkat.stop()
	game._process(1.0/144)
	check(not game.sounds.berangkat.playing,"departure is not restarted at 144 fps")

func check_final():
	at("tamat")
	game.player.position=game.spot("bibit")
	game.move_camera()
	game.interact("bibit")
	game.close_text()
	check(game.panel=="sawah" and not game.sounds.penutup.playing,"epilogue before end card")
	if game.panel!="sawah":return
	var start=game.camera.position
	press(KEY_E)
	game._process(3.5)
	check(game.camera.position!=start and game.panel=="sawah","pan follows water; no accidental restart")
	game._process(6)
	check(game.panel=="end" and game.sounds.penutup.playing,"ending cue on card")
