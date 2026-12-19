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
		var size=game.hud.font.get_multiline_string_size(t[1],HORIZONTAL_ALIGNMENT_LEFT,650,19)
		check(size.y<78,"dialogue height "+t[1])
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

func board(stage):
	check(game.panel=="channels","open board "+str(stage))
	if game.panel!="channels":return
	press(KEY_ENTER)
	check(game.panel=="channels","cannot submit disconnected board")
	press(KEY_ESCAPE)
	press(KEY_E)
	var route=[
		[0,1,5,6,10,11],[4,0,1,5,9,10,6,7],
		[8,9,5,4,0,1,2,6,10,11],[0,4,8,9,5,1,2,6,10,11,7,3]
	][stage]
	var b=game.channels
	for i in route.size():
		var tile=route[i]
		var prev=route[i-1] if i>0 else tile-1
		var nxt=route[i+1] if i<route.size()-1 else tile+1
		var ports={-4:1,1:2,4:4,-1:8}
		var needed=ports[prev-tile]|ports[nxt-tile]
		for j in 12:
			if b.cursor==tile:break
			press(KEY_RIGHT)
		for j in 4:
			if b.tiles[tile]==needed:break
			press(KEY_E)
	press(KEY_ENTER)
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
		var n=q.talk.size()
		press(KEY_SPACE)
		check(q.talk.size()==n,"first press reveals without skipping")
		check(game.sounds.has("kayu") and game.sounds.has("pamit"),"wood steps and farewell audio")
		check(q.CHAPTERS[0]=="Besok Uni Berangkat","new story")
		check(q.CHAPTERS.size() == 5 and q.TASKS.size() == MAIN_TASKS.size(), "5 chapters and 24 objectives")
		check(q.task()[0] == MAIN_TASKS[0], "first journal objective")
		if errors:break
		advance()
		visit("keluar")
		check(game.inside,"pack before leaving")
		if bonus:visit("foto")
		visit("tas")
		check(not game.mak.visible,"Mak leaves for work after briefing")
		visit("keluar")
		game.uni.position=game.player.position+Vector2(64,0)
		game.move_uni(0.05)
		check(game.uni.mode=="walk","Uni walks nearby")
		check(game.route_to("mak").is_empty(),"broken crossing")
		visit("pintu")
		check(not q.bag.has("jernih"),"no early water")
		visit("bibit")
		board(0)
		visit("hilir")
		visit("jamil")
		visit("tali")
		if bonus:
			visit("kucing")
			visit("mangga")
		visit("bambu2")
		visit("bambu1")
		visit("jembatan")
		check(game.route_to("mak").is_empty(),"missing third bamboo")
		visit("bambu3")
		visit("jembatan")
		board(1)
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
		var expected_reply := "Di nampan itu ada tiga nama" if choice == 1 else "Sebenarnya tadi aku senang"
		check(not q.talk.is_empty() and q.talk[0][1].begins_with(expected_reply), "dialogue matches choice %d" % choice)
		advance()
		check(q.done("simpang") and game.extras.ember.visible,"joint carry")
		visit("hilir")
		check(game.panel=="water","water distribution")
		press(KEY_ENTER)
		check(not q.done("siram"),"no dry trays")
		press(KEY_ESCAPE)
		press(KEY_E)
		for tray in 3:
			press(KEY_UP)
			press(KEY_UP)
			press(KEY_RIGHT)
		press(KEY_ENTER)
		check(game.panel == "water" and not q.done("siram") and q.bag.has("jernih"), "six scoops split 2/2/2 are rejected")
		press(KEY_DOWN)
		press(KEY_RIGHT)
		press(KEY_UP)
		press(KEY_ENTER)
		advance()
		check(q.done("siram") and not q.bag.has("jernih"),"used water")
		visit("pintu")
		check(not q.bag.has("jernih"),"reserve cannot refill")
		visit("bibit")
		visit("rumah")
		check(game.mak.visible,"family reunion")
		if bonus:visit("surat")
		visit("tas")
		check(not q.done("tamat"),"farewell before playable morning")
		visit("keluar")
		check(not game.uni.visible and q.done("pagi"),"Uni has departed")
		visit("rumah")
		game.player.position=game.spot("tas")
		check(game.nearby()!="tas","no phantom interaction")
		check(not game.extras.tas.visible,"Uni took her bag")
		visit("keluar")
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
			ending += line[1] + "\n"
		check(ending.contains("Nanti kalau Uni menelepon") == (not bonus), "phone epilogue only without a letter")
		check(ending.contains("Dek, suratmu ketemu") == bonus, "reply from rantau only with a letter")
		advance()
		check(game.panel=="end" and q.done("tamat") and q.done("surat")==bonus,"ending")
		check(next_task_index == MAIN_TASKS.size(), "completes all 24 main objectives in order")
		check(q.bonus_count()==(5 if bonus else 0),"side quests")
		print("Letter: ", bonus, " / choice: ", choice, " / dialogue: ", lines, " lines, ", words, " words")
		game.queue_free()
		await process_frame
	print("Failures: ",errors)
	quit(1 if errors else 0)
