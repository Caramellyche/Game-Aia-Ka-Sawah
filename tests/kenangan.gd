extends "res://tests/kampung.gd"

func run():
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	check_rows()
	check_leaf()
	check_answers()
	check_village()
	check_portrait()
	game.queue_free()
	await process_frame
	print("Kenangan failures: ",errors)
	quit(1 if errors else 0)

func check_rows():
	at("siram")
	game.interact("hilir")
	press(KEY_W)
	check(not game.dry_row(0,0) and game.dry_row(1,0),"only Nur receives the first scoop")
	press(KEY_W)
	press(KEY_S)
	check(not game.dry_row(0,0),"taking back excess keeps the wet row")
	press(KEY_S)
	check(game.dry_row(0,0),"taking back water restores dry soil")
	press(KEY_D)
	press(KEY_W)
	press(KEY_W)
	press(KEY_ESCAPE)
	game.interact("hilir")
	check(not game.dry_row(1,1) and game.dry_row(1,2),"two of Jamil's rows stay moist on return")

func check_leaf():
	for task in ["kering","tamat"]:
		at(task)
		game.interact("bibit")
		var morning=task=="tamat"
		check(game.extras.keluarga.texture.resource_path.ends_with("teduh.png" if morning else "kering.png"),"no early reveal "+task)
		for i in (2 if morning else 4):
			game.reveal=999
			press(KEY_SPACE)
		check(game.panel=="daun","pause for the leaf "+task)
		if game.panel!="daun":continue
		var remaining=q.talk.size()
		game._process(3)
		check(game.panel=="daun" and game.reveal==0,"wait for input")
		press(KEY_E)
		press(KEY_SPACE)
		game._process(2)
		if not morning:
			check(game.panel=="daun","taking the leaf is separate from placing it")
			press(KEY_SPACE)
			game._process(2)
		check(game.panel=="" and remaining==q.talk.size(),"resume at next line")
		check(game.extras.keluarga.texture.resource_path.ends_with("pulih.png" if morning else "teduh.png"),"field reflects action")
		game.refresh()
		check(q.done("pulih" if morning else "teduh"),"field persists")

func check_answers():
	for choice in [1,2]:
		at("pamit",true)
		q.reply(choice)
		q.talk.clear()
		q.complete("pamit")
		check(q.talk.any(func(l):return l[3].contains("bangga"))==(choice==1),"pride for the three families only")
		game.close_text()
		game.interact("keluar")
		for line in q.scenes.restu:next_line()
		game._process(0.7)
		check(game.film.saying_goodbye() and not game.film.hugging(),"salim precedes both farewells")
		game._process(1.95)
		check(game.film.hugging()==(choice==2),"hug after personal answer")

func check_village():
	at("gotong")
	q.flags.kembali=true
	q.flags.kucing=true
	game.refresh()
	game._process(0.05)
	check(game.extras.cat.position.distance_to(game.player.position)<55,"Belang joins after the farewell")
	var cat=game.extras.cat.position
	game.player.position.x+=80
	game._process(0.3)
	check(game.extras.cat.position!=cat,"Belang follows Adik")
	at("ranting")
	game._process(0.1)
	check(not game.nagari.harvest[1].visible and game.nagari.lamps,"no passage by broken fence at sunset")
	q.bag.kayu=1
	game.interact("pagar")
	game._process(0.1)
	var carrier=game.nagari.harvest[1]
	var first=carrier.position
	game._process(0.4)
	check(carrier.visible and first!=carrier.position,"harvest carried past repaired fence")
	at("mengalir")
	game._process(0.1)
	check(game.nagari.ball.visible and not game.nagari.lamps,"children play in daylight")
	var hen=game.nagari.hens[0].position
	game.player.position=hen+Vector2(5,0)
	game._process(0.1)
	check(game.nagari.hens[0].position.x<hen.x,"chicken flees")
	check(not game.nagari.flies[0].visible,"no dragonflies before irrigation")
	q.flags.mengalir=true
	game.refresh()
	game._process(0.5)
	check(game.nagari.flies[0].visible and not game.nagari.flies[2].visible,"dragonflies follow the water")
	game._process(2)
	check(game.nagari.flies[2].visible,"dragonflies reach the lower field")
	game.set_area(true)
	check(not game.nagari.visible,"village hidden indoors")

func check_portrait():
	at("tamat")
	game.panel="end"
	var missions=["surat","foto","mangga","kembali","pagar"]
	for key in missions:q.flags[key]=true
	for missing in missions:
		q.flags.erase(missing)
		check(not game.bonus_ready(),"4/5 no illustration without "+missing)
		q.flags[missing]=true
	press(KEY_ENTER)
	check(game.panel=="potret","5/5 opens family portrait")
	var elapsed=game.elapsed
	game._process(1)
	check(game.elapsed==elapsed,"bonus freezes game time")
