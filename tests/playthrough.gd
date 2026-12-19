extends SceneTree

const MAIN_TASKS = [
	"tas", "keluar", "bibit", "hilir", "jamil", "tali", "bambu", "jembatan",
	"longsor", "mak", "temu", "ranting", "pintu", "simpang", "siram", "kering",
	"pulang", "pamit", "pagi", "gotong", "parit", "mengalir", "hilir_pagi", "tamat"
]

var errors=0
var game
var q
var lines=0
var words=0
var photos=false
var next_task_index := 0

func _initialize():
	run.call_deferred()

func check(ok,reason):
	if not ok:
		errors+=1
		printerr("FAIL: ",reason)

func check_bilingual_scene(section: String) -> void:
	for line in q.scenes[section]:
		check(line.size() == 4 and not line[1].is_empty() and not line[3].is_empty(),
			"Minang and Indonesian dialogue in " + section)

func press(code):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	game._unhandled_key_input(event)

func advance():
	for i in 60:
		if q.talk.is_empty():
			check_journal_progress()
			return
		var t=q.talk[0]
		check(ResourceLoader.exists("res://assets/portraits/%s/%s.png"%[t[0],t[2]]),"portrait "+str(t))
		var hud = game.hud
		var size = hud.PIXEL_FONT.get_multiline_string_size(t[1], HORIZONTAL_ALIGNMENT_LEFT, hud.DIALOGUE_WIDTH, hud.DIALOGUE_SIZE)
		check(size.y<78,"dialogue height "+t[1])
		if t.size() > 3:
			var subtitle_size = hud.PIXEL_FONT.get_multiline_string_size(t[3], HORIZONTAL_ALIGNMENT_LEFT, hud.DIALOGUE_WIDTH, hud.SUBTITLE_SIZE)
			check(subtitle_size.y < 78, "subtitle height " + t[3])
		lines+=1
		words+=t[1].split(" ",false).size()
		var n=q.talk.size()
		press(KEY_SPACE)
		if q.talk.size()==n:press(KEY_SPACE)
	check(false,"dialogue did not close")

func check_journal_progress():
	var previous := next_task_index
	while next_task_index < MAIN_TASKS.size() and q.done(MAIN_TASKS[next_task_index]):
		next_task_index += 1
	if previous == next_task_index:
		return
	check(next_task_index == previous + 1, "one main objective at a time")
	if next_task_index == MAIN_TASKS.size():
		return
	check(q.task()[0] == MAIN_TASKS[next_task_index], "next journal objective " + MAIN_TASKS[next_task_index])
	press(KEY_Q)
	check(game.panel == "journal", "Q opens journal after " + MAIN_TASKS[previous])
	press(KEY_Q)
	check(game.panel.is_empty(), "Q closes the journal")

func visit(key, read_dialogue := true):
	var path=game.route_to(key)
	check(path.size()>0,"unreachable "+key+" after "+str(q.task()))
	if path.is_empty():return
	for cell in path:
		var target=game.trails.center(cell)
		for step in 20:
			var diff=target-game.player.position
			if diff.length()<0.05:break
			var dt=minf(0.05,diff.length()/55.0)
			game.walk(dt,diff,false)
			if not game.inside:game.move_uni(dt)
		check(game.player.position.distance_to(target)<0.1,"blocked: "+key+str(cell))
	game.move_camera()
	check(game.nearby()==key,"interaction "+key+" vs "+game.nearby())
	press(KEY_E)
	if read_dialogue:
		advance()

func repair_with_mak(start_at_mak:bool):
	var waiting=game.mak.position
	visit("mak" if start_at_mak else "jembatan",false)
	check(game.panel=="" and q.talk.any(func(line):return line[0]=="Mak"),
		"the family talks before the bridge puzzle")
	check(not q.done("jembatan") and not game.extras.bridge.visible,"dialogue cannot repair the bridge")
	advance()
	board(1)
	check(game.mak.position==waiting and game.extras.bridge.visible,"Mak waits for the repair and dialogue")
	var crossed=false
	for i in 240:
		var before=game.mak.position
		game._process(1.0/30)
		var pos=game.mak.position
		if pos.distance_to(before)>4 or not game.trails.feet_fit(pos):
			check(false,"Mak walks on passable ground without jumping")
			break
		if not crossed and game.trails.cell(pos)==Vector2i(37,6) and game.mak.mode=="walk" and pos.x>before.x:
			crossed=true
			game.refresh()
			check(game.mak.position==pos,"refresh preserves Mak's crossing")
			var start=game.player.position
			game.player.position=pos
			check(game.nearby()!="mak","no talk prompt while Mak is walking")
			game.player.position=start
	check(crossed,"Mak walks east across the repaired span")
	check(game.mak.position.x>616 and game.mak.position.y>190 and game.mak.mode=="idle",
		"Mak waits upstream after crossing")
	check(not game.extras.return_bridge.visible and q.bag.has("sekop"),"southern bridge and shovel wait for Mak's quest")

func farewell(skip:bool):
	visit("keluar",false)
	check(q.done("pagi") and not q.talk.is_empty(),"morning farewell starts")
	var origin=game.player.position
	if skip:
		advance()
		check(game.uni.visible,"skipping dialogue keeps Uni on the road")
	else:
		for i in 120:game._process(1.0/30)
		check(game.uni.visible and game.uni.position.x<304 and game.uni.mode=="walk",
			"Uni passes the old cutoff while Adik reads")
		check(game.camera.position==origin,"farewell camera stays with Adik")
		advance()
		check(game.uni.visible,"closing dialogue mid-walk keeps Uni visible")
	var before=game.uni.position.x
	game._process(1.0/30)
	check(game.uni.position.x<before and game.uni.visible,"Uni keeps walking after dialogue")
	game.walk(0.05,Vector2.LEFT,false)
	game.move_camera()
	check(game.player.position.x<origin.x and game.camera.position==game.player.position.round(),
		"Adik can move immediately with the camera")
	if skip:
		visit("rumah")
		check(not game.uni.visible,"Uni stays outside")
		before=game.uni.position.x
		for i in 30:game._process(1.0/30)
		visit("keluar")
		check(game.uni.visible and game.uni.position.x<before,"Uni advances while Adik is indoors")
	for i in 400:
		if game.uni.position.x<=0:break
		game._process(1.0/30)
	check(game.uni.visible and game.uni.position.x<=0,"Uni is still visible as she crosses the edge")
	for i in 30:game._process(1.0/30)
	check(not game.uni.visible and game.uni.position.x<=-16,"Uni exits with the entire sprite")

func finish_puzzle():
	var mode=game.panel
	var step=q.task()[0]
	game._process(0.35)
	check(game.panel==mode and q.talk.is_empty(), "show solved puzzle before dialogue: "+step)
	game._process(0.46)
	check(game.panel=="" and q.done(step), "auto-complete without Enter: "+step)
	check(not q.talk.is_empty() and game.reveal==0,"first line intact after "+step)

func board(stage):
	check(game.panel=="channels","open board "+str(stage))
	if game.panel!="channels":return
	check(not game.channels.connected(),"start with disconnected board")
	press(KEY_ESCAPE)
	press(KEY_E)
	check(game.panel=="channels" and q.talk.is_empty(),"resume puzzle without replaying dialogue")
	var route=[
		[0,1,5,6,10,11],[4,0,1,5,9,10,6,7],
		[8,9,5,4,0,1,2,6,10,11],[0,4,8,9,5,1,2,6,10,11,7,3]
	][stage]
	var b=game.channels
	for i in route.size():
		if b.connected():break
		var tile=route[i]
		var prev=route[i-1] if i>0 else tile-1
		var nxt=route[i+1] if i<route.size()-1 else tile+1
		var ports={-4:1,1:2,4:4,-1:8}
		var needed=ports[prev-tile]|ports[nxt-tile]
		for j in 12:
			if b.cursor==tile:break
			press(KEY_RIGHT)
		for j in 4:
			if b.tiles[tile]==needed or b.connected():break
			press(KEY_E)
	check(b.connected(),"valid route for "+str(stage))
	finish_puzzle()
	if stage==1:
		check(q.talk.any(func(line):return line[0]=="Mak"),"Mak leads the family after repair")
	advance()
	check(game.panel=="","solved board "+str(stage))

func run():
	for profile in [[false, 1], [false, 2], [true, 1], [true, 2]]:
		var bonus: bool = profile[0]
		var choice: int = profile[1]
		next_task_index = 0
		lines=0
		words=0
		game=load("res://scenes/Main.tscn").instantiate()
		root.add_child(game)
		game.set_process(false)
		press(KEY_ENTER)
		q=game.story
		check(ResourceLoader.exists("res://assets/fonts/PixelifySans.ttf"), "Pixelify Sans font is available")
		check(game.hud.font == game.hud.PIXEL_FONT, "menus and control hints use the pixel font")
		for section in q.scenes:
			check_bilingual_scene(section)
		check_bilingual_scene("awal")
		check_bilingual_scene("tas")
		check_bilingual_scene("keluar")
		var opening = q.talk[0]
		check(opening.size() == 4 and opening[1] == "Diak, lah tigo kali baju tu dilipaik. Alun salasai juo?"
			and opening[3] == "Dik, baju itu sudah tiga kali dilipat. Belum selesai juga?",
			"Minang is the dialogue; Indonesian is its subtitle")
		var n=q.talk.size()
		press(KEY_SPACE)
		check(q.talk.size()==n,"first press reveals without skipping")
		check(game.sounds.has("kayu") and game.sounds.has("pamit"),"wood steps and farewell audio")
		check(q.CHAPTERS[0]=="Besok Uni Berangkat","new story")
		check(q.CHAPTERS.size() == 5 and q.TASKS.size() == MAIN_TASKS.size(), "5 chapters and 24 objectives")
		check(q.task()[0] == MAIN_TASKS[0], "first journal objective")
		if errors:break
		advance()
		q.act("teras")
		check(q.talk.size() == 1 and q.talk[0].size() == 4
			and q.talk[0][1].begins_with("Di tempayan ado tulisan")
			and q.talk[0][3].begins_with("Di tempayan ada tulisan"),
			"exploration dialogue uses Minang with an Indonesian subtitle")
		q.talk.clear()
		q.act("parit")
		check(q.talk.size() == 1 and q.talk[0].size() == 4
			and q.talk[0][1].begins_with("Ka tas Uni di ateh peti")
			and q.talk[0][3].begins_with("Pergi ke tas Uni"),
			"spoken objective hints use Minang with an Indonesian subtitle")
		q.talk.clear()
		visit("keluar")
		check(game.inside,"pack before leaving")
		if bonus:visit("foto")
		visit("tas")
		check(not game.mak.visible,"Mak leaves for work after briefing")
		visit("keluar")
		game.uni.position=game.player.position+Vector2(64,0)
		game.move_uni(0.05)
		check(game.uni.mode=="walk","Uni walks nearby")
		check(game.route_to("longsor").is_empty(),"broken crossing blocks access to the landslide")
		check(game.mak.visible and game.mak.position.x<592 and not game.route_to("mak").is_empty()
			and game.mak.position.distance_to(game.spot("jembatan"))<40,"Mak waits on the family's bank")
		visit("pintu")
		check(not q.bag.has("jernih"),"no early water")
		visit("bibit")
		board(0)
		if errors:break
		visit("hilir")
		visit("jamil")
		visit("tali")
		if bonus:
			visit("kucing")
			visit("mangga")
			q.act("mangga")
			check(q.talk.size() == 1 and q.talk[0].size() == 4
				and q.talk[0][1].begins_with("Mangga nan lah masak")
				and q.talk[0][3].begins_with("Mangga yang sudah matang"),
				"repeated mango interaction remains bilingual")
			q.talk.clear()
		visit("bambu2")
		visit("bambu1")
		visit("jembatan")
		check(game.route_to("longsor").is_empty() and not q.done("jembatan"),"missing third bamboo")
		visit("mak",false)
		check(q.talk.any(func(line):return line[0]=="Mak") and game.panel=="","Mak explains the wait without starting repairs")
		advance()
		visit("bambu3")
		repair_with_mak(choice==1)
		visit("longsor")
		visit("mak")
		visit("temu")
		check(not game.ai.path.has(Vector2i(44,25)) and not game.ai.path.is_empty(),"blocked detour")
		visit("ranting")
		check(game.ai.path.has(Vector2i(44,25)),"Uni replans")
		for i in 1000:
			game.move_uni(0.04)
			if game.ai.arrived:break
		check(game.ai.arrived,"Uni reaches reserve")
		if bonus:visit("pagar")
		visit("pintu")
		check(q.bag.has("jernih"),"only one bucket")
		visit("simpang")
		check(game.panel=="reply","Adik must speak")
		check(not game.extras.ember.visible and game.uni.held.texture!=null,"Uni still has bucket before their agreement")
		press(KEY_1 if choice == 1 else KEY_2)
		var expected_reply := "Ni, tigo namo ado di nampan tu" if choice == 1 else "Ni… sabananyo tadi adiak sanang"
		check(not q.talk.is_empty() and q.talk[0][1].begins_with(expected_reply), "dialogue matches choice %d" % choice)
		advance()
		check(q.done("simpang") and game.extras.ember.visible,"joint carry")
		visit("hilir")
		check(game.panel=="water","water distribution")
		game._process(1.0)
		check(not q.done("siram"),"no dry trays")
		press(KEY_ESCAPE)
		press(KEY_E)
		for tray in 3:
			press(KEY_UP)
			press(KEY_UP)
			press(KEY_RIGHT)
		game._process(1.0)
		check(game.panel == "water" and not q.done("siram") and q.bag.has("jernih"), "six scoops split 2/2/2 are rejected")
		press(KEY_DOWN)
		press(KEY_RIGHT)
		press(KEY_UP)
		press(KEY_DOWN)
		press(KEY_ESCAPE)
		check(game.scoops==[1,3,2] and game.panel=="water","ignore changes during success message")
		finish_puzzle()
		advance()
		check(q.done("siram") and not q.bag.has("jernih"),"used water")
		visit("pintu")
		check(not q.bag.has("jernih"),"reserve cannot refill")
		visit("bibit")
		visit("rumah")
		check(game.mak.visible,"family reunion")
		if bonus:
			visit("surat")
			q.act("surat")
			check(q.talk.size() == 1 and q.talk[0].size() == 4
				and q.talk[0][1].begins_with("Surek lah disilipkan")
				and q.talk[0][3].begins_with("Surat sudah diselipkan"),
				"repeated letter interaction remains bilingual")
			q.talk.clear()
		visit("tas")
		check(not q.done("tamat"),"farewell before playable morning")
		farewell(choice==1)
		visit("rumah")
		game.player.position=game.spot("tas")
		check(game.nearby()!="tas","no phantom interaction")
		check(not game.extras.tas.visible,"Uni took her bag")
		visit("keluar")
		check(not game.uni.visible,"Uni stays gone after returning outside")
		if bonus:
			visit("jamil")
			check(q.done("kembali"),"return Belang upstream")
		visit("mak")
		visit("longsor")
		board(2)
		visit("pintu")
		board(3)
		press(KEY_E)
		check(not q.talk.is_empty() and not q.talk[0][1].contains("kosong"),"restored reservoir")
		advance()
		visit("hilir")
		check(game.spot("mak")==game.mak.position,"Mak's marker follows her to the rice field")
		var start=game.player.position
		game.player.position=game.trails.center(game.trails.OUT.mak)
		check(game.nearby()!="mak","no phantom prompt upstream")
		game.player.position=game.mak.position
		check(game.nearby()=="mak","talk to Mak beside seedlings")
		game.player.position=start
		visit("bibit", false)
		var ending := ""
		for line in q.talk:
			ending += (line[3] if line.size() > 3 else line[1]) + "\n"
		check(ending.contains("Nanti saat Uni menelepon") == (not bonus), "phone epilogue only without a letter")
		check(ending.contains("Dik, suratmu Uni temukan") == bonus, "reply from rantau only with a letter")
		advance()
		check(game.panel=="end" and q.done("tamat") and q.done("surat")==bonus,"ending")
		check(next_task_index == MAIN_TASKS.size(), "completes all 24 main objectives in order")
		check(q.bonus_count()==(5 if bonus else 0),"side quests")
		print("Letter: ", bonus, " / choice: ", choice, " / dialogue: ", lines, " lines, ", words, " words")
		game.queue_free()
		await process_frame
	print("Failures: ",errors)
	quit(1 if errors else 0)
