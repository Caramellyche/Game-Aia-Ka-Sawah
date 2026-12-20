extends Control

const PAPER=Color("fff1ca")
const AMBER=Color("ffcc66")
const INK=Color("281d2a")
const WOOD=Color("502b31")
const MINT=Color("a5efb5")
const MUTED=Color("e1b68c")
const PIXEL_FONT = preload("res://assets/fonts/PixelifySans.ttf")
const TITLE_ART = preload("res://assets/fonts/aia_ka_sawah.png")
const DIALOGUE_WIDTH := 650.0
const DIALOGUE_SIZE := 20
const SUBTITLE_SIZE := 18
var game
var font: Font = PIXEL_FONT
var textures={}
var fade_frame: ImageTexture
var fade_start := 0.0
var waking := false

func begin_fade(morning := false):
	if DisplayServer.get_name()=="headless":return
	# Keep the last rendered frame while the game changes areas normally.
	fade_frame=ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	fade_start=game.time
	waking=morning

func reveal_now():
	if fade_frame==null:return
	# A manual reveal must not be concealed behind the previous room.
	if waking:fade_start=minf(fade_start,game.time-0.301)
	else:fade_frame=null

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func panel(x,y,w,h):
	rect(x+3,y+6,w,h,Color("1b152084"))
	rect(x,y,w,h,INK)
	rect(x+3,y+3,w-6,h-6,Color("ae5837"))
	rect(x+5,y+5,w-10,h-10,Color("fdc66a"))
	rect(x+7,y+7,w-14,h-14,WOOD)
	rect(x+11,y+11,w-22,h-22,Color("35212a"))
	for a in [x+6,x+w-7]:
		for b in [y+6,y+h-7]:diamond(a,b,4,AMBER)

func diamond(x,y,s,c):
	draw_colored_polygon(PackedVector2Array([Vector2(x-s,y),Vector2(x,y-s),Vector2(x+s,y),Vector2(x,y+s)]),c)

func text(t,x,y,s=16,c=PAPER):
	draw_string(font,Vector2(x,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,s,c)

func mid(t,x,y,s=16,c=PAPER):
	text(t,x-round(font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,s).x/2),y,s,c)

func para(t,x,y,width,s=17,c=PAPER):
	draw_multiline_string(font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,width,s,-1,c)

func pic(path,x,y,size):
	if not textures.has(path):textures[path]=load("res://assets/"+path+".png")
	draw_texture_rect(textures[path],Rect2(x,y,size,size),false)

func stamp(x,y):
	for j in range(-3,4):
		diamond(x+j*17,y,6 if j%2==0 else 3,AMBER)
		if j%2==0:diamond(x+j*17,y,3,WOOD)

func screen(pos):
	return (pos-game.camera.position)*game.camera.zoom+Vector2(480,304)

func nav():
	var q=game.story
	var goal=game.current_target()
	var at=screen(game.spot(goal))
	for k in game.trails.stops:
		if q.done("pamit") and k in ["tas","surat","mangga"]:continue
		if k!=goal and (q.done(k) or k in ["temu","hilir","ranting","simpang","mak","jembatan","longsor"]):continue
		if q.carrying() and k!=goal:continue
		if k.begins_with("bambu") and q.done(k):continue
		var p=screen(game.spot(k))
		if k==goal:
			var a=p+Vector2(0,-54+round(sin(game.time*4)*4))
			diamond(a.x,a.y,15,INK);diamond(a.x,a.y,12,AMBER)
			mid("!",a.x,a.y+6,18,INK)
		elif p.distance_to(screen(game.player.position))<170:
			diamond(p.x,p.y-18,6,INK);diamond(p.x,p.y-18,4,PAPER)
	if not Rect2(24,110,912,448).has_point(at):
		var p=at.clamp(Vector2(27,108),Vector2(933,552))
		var arrow=(at-p).angle()
		var points=PackedVector2Array()
		for angle in [0.0,2.4,-2.4]:points.append(p+Vector2.RIGHT.rotated(arrow+angle)*11)
		draw_circle(p,16,INK)
		draw_colored_polygon(points,AMBER)
	for cell in game.hint_path:
		var p=screen(game.trails.center(cell))
		diamond(p.x,p.y,5,INK);diamond(p.x,p.y,3,MINT)
	if not game.inside and game.ai.state==game.ai.State.TO_GATE:
		var prev=screen(game.uni.position)
		for cell in game.ai.path:
			var p=screen(game.trails.center(cell))
			draw_line(prev,p,WOOD,6);draw_line(prev,p,AMBER,3);prev=p

func journal(q):
	panel(106,39,748,526)
	text("CATATAN ADIK",144,88,23,AMBER)
	text("Q   Tutup",715,86,15,MUTED)
	rect(144,106,670,2,WOOD)
	var chapter=q.task()[1]
	for i in range(5):
		var y=144+i*33
		var active=i==chapter
		diamond(151,y-6,6,MINT if i<chapter else (AMBER if active else WOOD))
		text("0%d   %s"%[i+1,q.CHAPTERS[i]],170,y,17,AMBER if active else PAPER)
	text("SAMBIL JALAN   %d/5"%q.bonus_count(),494,140,15,AMBER)
	var i=0
	for k in q.BONUS:
		text(("[x]   " if q.done(k) else "[  ]   ")+q.BONUS[k],494,174+i*27,15,MINT if q.done(k) else PAPER)
		i+=1
	rect(144,316,670,2,WOOD)
	text(q.task()[2],144,355,21,AMBER)
	para(q.task()[3],144,386,650)
	var note="M   Jejak ke tujuan     •     Berlian emas = tujuan utama"
	if q.done("kucing") and not q.done("kembali"):
		note="Belang ikut denganmu. Temui Pak Jamil di "+("hulu." if q.done("pagi") else "teras.")
	if q.task()[0]=="bambu":note="Bambu terkumpul: %d / 3"%q.bag.get("bambu",0)
	text(note,144,462,16,MINT)
	text("WASD   Jalan      Shift   Lari      E   Periksa      Tab   Tas      Esc   Jeda",144,523,15,MUTED)

func inventory(q):
	panel(146,99,668,404)
	text("TAS KAIN",180,150,22,AMBER)
	text("%d / 12"%q.bag.size(),696,149,17,MUTED)
	var keys=q.bag.keys()
	for i in range(12):
		var x=182+(i%4)*66
		var y=184+floori(i/4.0)*70
		rect(x,y,60,64,AMBER if game.selection==i else WOOD)
		rect(x+3,y+3,54,58,INK)
		if keys.size()>i:
			pic("items/"+keys[i],x+10,y+6,40)
			text("×%d"%q.bag[keys[i]],x+31,y+56,13)
	if keys.size()>game.selection:
		var k=keys[game.selection]
		pic("items/"+k,474,178,54)
		text(q.ITEMS[k][0],474,266,21,AMBER)
		para(q.ITEMS[k][1],474,303,284,16)
	else:text("Tempat kosong",474,266,18,MUTED)
	text("WASD / Panah   Pilih barang                     Tab   Tutup",182,460,16,MUTED)

func channels(board):
	panel(54,49,852,510)
	var stage=board.stage
	var info=board.BOARDS[stage]
	var flowing=MINT if stage==0 else Color("61dbeb")
	text(board.TITLES[stage],95,108,28,AMBER)
	if not game.finishing_puzzle():text("Esc   Simpan & kembali",665,104,16,MUTED)
	rect(95,131,770,2,WOOD)
	for i in range(12):
		var p=Vector2(193+(i%4)*80,219+floori(i/4.0)*80)
		var active=i==board.cursor
		rect(p.x-39,p.y-39,78,78,AMBER if active else WOOD)
		rect(p.x-35,p.y-35,70,70,Color("764634") if active else INK)
		var tone=flowing if i in board.wet else Color("a98164")
		for side in range(4):
			if board.tiles[i]&(1<<side):
				var end=p+Vector2.UP.rotated(PI*side/2)*40
				draw_line(p,end,Color("1e1926"),22)
				draw_line(p,end,tone,14)
				draw_line(p,end,tone.lightened(0.25),4)
		draw_circle(p,8,tone)
		if active:diamond(p.x-26,p.y-26,5,PAPER)
	var start=219+floori(info[0]/4.0)*80
	var ending=219+floori(info[1]/4.0)*80
	mid("HULU",113,start-14,14,flowing)
	draw_line(Vector2(92,start),Vector2(154,start),flowing,12)
	mid("BIBIT",519,ending-14,14,PAPER)
	draw_line(Vector2(472,ending),Vector2(541,ending),flowing if board.connected() else MUTED,12)
	text("Catatan Mak" if stage==1 else "Catatan Uni",584,197,20,AMBER)
	para(board.NOTES[stage],584,235,273,17)
	para("Putar keping dari kiri. Ikuti warna yang menyala. Tidak semua keping harus dipakai." if stage==0 else "Keempat lajur harus terisi. Mulai dan akhiri di baris atas.",584,340,270,16,MUTED)
	var status="Tersambung!" if board.connected() else "Terhubung: %d%s"%[board.wet.size()," / 12" if stage==1 else " keping"]
	mid(status,315,464,17,MINT)
	rect(95,484,770,2,WOOD)
	if game.finishing_puzzle():mid("Quest selesai!",480,523,22,AMBER)
	else:mid("WASD / Panah    Pilih keping          E / Spasi    Putar",480,523,17)

func water():
	panel(80,47,800,510)
	var solved=game.finishing_puzzle()
	text("Satu ember terakhir",121,103,28,AMBER)
	if not solved:text("Esc   Kembali",720,101,16,MUTED)
	var rest=6-game.scoops[0]-game.scoops[1]-game.scoops[2]
	pic("items/"+("kosong" if rest==0 else "jernih"),119,124,44)
	text("Sisa di ember: %d gayung"%rest,177,153,18)
	for i in 6:
		rect(520+i*48,135,42,17,INK)
		if i<rest:rect(523+i*48,138,36,11,Color("64ded8"))
	for i in 3:
		var x=124+i*242
		rect(x,188,226,214,AMBER if game.tray_index==i else WOOD)
		rect(x+4,192,218,206,INK)
		mid(game.NAMES[i],x+113,225,21,PAPER)
		for row in 3:game.nursery.draw_row(self,game,i,row,x+20,244+row*29)
		var count=game.scoops[i]
		var excess=count>game.NEED[i]
		var label="%d gayung"%count
		if excess:label+=" • Berlebih"
		mid(label,x+113,376,17,Color("ff9874") if excess else (AMBER if game.tray_index==i else PAPER))
	var hint="Tuang satu gayung untuk setiap baris yang kering."
	if rest==0 or game.scoops[game.tray_index]>game.NEED[game.tray_index]:
		hint="Pilih nampan berlebih. Tekan S untuk mengambil kembali satu gayung."
	if solved:hint="Pembagian air sudah tepat!"
	mid(hint,480,448,17,MINT)
	rect(123,472,713,2,WOOD)
	if solved:mid("Quest selesai!",480,516,22,AMBER)
	else:mid("A / D   Pilih nampan       W / S   Tambah atau kurangi",480,516,17)

func dialogue(line: Array) -> void:
	var body := str(line[1])
	var subtitle := str(line[3]) if line.size() > 3 else ""
	var body_height := ceili(PIXEL_FONT.get_multiline_string_size(body, HORIZONTAL_ALIGNMENT_LEFT, DIALOGUE_WIDTH, DIALOGUE_SIZE).y)
	var subtitle_height := 0
	if not subtitle.is_empty():
		subtitle_height = ceili(PIXEL_FONT.get_multiline_string_size(subtitle, HORIZONTAL_ALIGNMENT_LEFT, DIALOGUE_WIDTH, SUBTITLE_SIZE).y)
	var gap := 24 if subtitle_height > 0 else 0
	var height := maxi(180, 108 + body_height + gap + subtitle_height)
	var top := 24 if screen(game.player.position).y > 394 and game.film.gift<0 else 588 - height
	panel(44, top, 872, height)

	var portrait_top := top + floori((height - 126) * 0.5)
	rect(69, portrait_top, 126, 126, Color("ca803c"))
	rect(72, portrait_top + 3, 120, 120, Color("f4d290"))
	pic("portraits/" + line[0] + "/" + line[2], 84, portrait_top + 15, 96)

	var speaker := "Pak Jamil" if line[0] == "Jamil" else str(line[0])
	draw_string(PIXEL_FONT, Vector2(218, top + 44), speaker, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, AMBER)
	if game.quest_time>0:text("Quest selesai!",728,top+44,17,MINT)
	var body_top := top + 60
	var body_baseline := body_top + PIXEL_FONT.get_ascent(DIALOGUE_SIZE)
	draw_multiline_string(PIXEL_FONT, Vector2(218, body_baseline), body.left(int(game.reveal)),
		HORIZONTAL_ALIGNMENT_LEFT, DIALOGUE_WIDTH, DIALOGUE_SIZE, -1, PAPER)

	if not subtitle.is_empty():
		var divider := body_top + body_height + 10
		for x in [222, 235, 248]:
			diamond(x, divider, 3, AMBER)
		rect(260, divider, 608, 1, Color("985833"))
		var subtitle_baseline := body_top + body_height + gap + PIXEL_FONT.get_ascent(SUBTITLE_SIZE)
		draw_multiline_string(PIXEL_FONT, Vector2(218, subtitle_baseline), subtitle,
			HORIZONTAL_ALIGNMENT_LEFT, DIALOGUE_WIDTH, SUBTITLE_SIZE, -1, MUTED)

	var q = game.story
	var footer := top + height - 25
	if q.reward != "" and q.talk.size() == 1:
		pic("items/" + q.reward, 219, footer - 22, 28)
		text("+ " + q.ITEMS[q.reward][0], 255, footer, 15, MINT)
	text("Spasi    Lanjut" if game.reveal >= body.length() else "Spasi    Tampilkan", 728, footer, 15, MUTED)

func pause_menu():
	var audio=game.audio
	panel(199,66,562,476)
	mid("Istirahat sebentar",480,122,27,AMBER)
	mid("WASD  Jalan     Shift  Lari     E  Periksa",480,161)
	mid("M  Jejak     Q  Catatan     Tab  Tas",480,190)
	rect(246,215,468,2,Color("985833"))
	mid("V  Suara: "+("mati" if game.quiet else "aktif"),480,249,18,MUTED if game.quiet else MINT)
	for i in audio.BUSES.size():
		var y=292+i*45
		var bus=audio.BUSES[i]
		var level=audio.volume(bus)
		var selected=game.audio_row==i
		var color=AMBER if selected else PAPER
		if selected:
			rect(232,y-26,496,37,WOOD)
			diamond(252,y-8,6,AMBER)
		text(bus,274,y,18,color)
		for j in range(0,audio.MAX_VOLUME,10):
			rect(389+j*1.5,y-19,12,20,color if j<level else Color("70444a"))
		mid("%d%%"%level,667,y,18,color)
	mid("W / S  Pilih suara      A / D  Atur volume",480,442,17,MUTED)
	mid("Esc   Lanjutkan",480,500,19,MINT)

func _draw():
	if game==null:return
	if fade_frame==null:
		draw_hud()
		return
	var age:float=game.time-fade_start
	var out_time:=0.3 if waking else 0.2
	var in_start:=0.5 if waking else 0.2
	var duration:=1.2 if waking else 0.2
	if (waking and not game.waking_up()) or age>=in_start+duration:
		fade_frame=null
		draw_hud()
	elif age<out_time:
		draw_texture(fade_frame,Vector2.ZERO)
		rect(0,0,960,608,Color(0,0,0,smoothstep(0.0,out_time,age)))
	else:
		if not waking:draw_hud()
		else:atmosphere()
		rect(0,0,960,608,Color(0,0,0,1.0-smoothstep(in_start,in_start+duration,age)))
		if waking:dialogue(game.story.talk[0])

func atmosphere():
	var phase=game.daylight()
	var t=game.time
	if phase=="sore":
		rect(0,0,960,608,Color(0.94,0.32,0.10,0.21*game.sunset))
		for i in 9:
			var x=fmod(127*i+t*5,954)
			rect(x,280+sin(i+t*0.8)*100+i*15,3,3,Color(1,0.89,0.5,game.sunset*0.8))
	elif phase=="malam":
		rect(0,0,960,608,Color("1c194a87"))
		if game.inside:
			for x in [218,422,614]:rect(x,136,114,50,Color("192342a8"))
			for x in [377,579]:
				for i in 9:
					draw_circle(Vector2(x,207),110-i*10+sin(t*4)*2,Color("ffa02a0b"))
				rect(x-2,124,4,62,INK)
				rect(x-13,181,26,32,INK)
				rect(x-10,185,20,24,Color("ff8335"))
				rect(x-7,187,14,20,AMBER)
				rect(x-3,188,6,16,PAPER)
		else:
			for i in 23:
				var at=screen(Vector2(60+i*179%865+sin(t+i)*9,68+i*71%488+cos(t+i*5)*5))
				draw_circle(at,3,Color(1,0.94,0.46,0.5+0.45*sin(i+t*2)))
	elif phase=="subuh":
		rect(0,0,960,608,Color("445fa742"))
		if game.inside:
			for x in [218,422,614]:
				rect(x,136,114,50,Color("a9e1ff55"))
				draw_colored_polygon(PackedVector2Array([Vector2(x,185),Vector2(x+114,185),Vector2(x+159,353),Vector2(x+18,353)]),Color("bfeaff19"))
		else:
			for i in 4:rect(0,52+i*123+round(6*sin(i+t*0.3)),960,42,Color("fff4e509"))

func draw_hud():
	var q=game.story
	var mode=game.panel
	if mode=="title":
		rect(0,0,960,608,Color("131b293a"))
		panel(200,45,560,205)
		stamp(480,79)
		# AIA KA SAWAH: custom pixel lettering, doubled without fractional scaling.
		draw_texture_rect(TITLE_ART,Rect2(216,88,528,84),false)
		draw_string(PIXEL_FONT, Vector2(200, 197), "Satu Ember Terakhir", HORIZONTAL_ALIGNMENT_CENTER, 560, 24, PAPER)
		panel(307,465,346,68)
		mid("ENTER     Mulai perjalanan",480,508,19,AMBER)
		mid("WASD  Jalan    •    E  Interaksi    •    M  Jejak",480,568,16,INK)
		mid("WASD  Jalan    •    E  Interaksi    •    M  Jejak",480,566,16)
		return
	atmosphere()
	if mode=="daun":
		game.nursery.draw_leaf(self,game)
		return
	if mode=="potret":
		game.film.portrait(self,game)
		return
	game.film.draw(self,game)
	if mode in ["berangkat","sawah"]:return
	if mode=="end":rect(0,0,960,608,Color.BLACK)
	if not game.inside and game.player.position.distance_to(game.spot("hilir"))<120 and mode=="":
		for i in 3:
			var p=screen(game.trays[i].position)
			rect(p.x-29,p.y-49,58,21,INK)
			mid(game.NAMES[i],p.x,p.y-34,13,PAPER)
	if mode=="" and q.talk.is_empty():
		nav()
		var task=q.task()
		panel(16,16,362,73)
		text("BAB %d    /    %s"%[task[1]+1,q.CHAPTERS[task[1]]],37,44,14,AMBER)
		text(task[2],37,70,17)
		panel(609,16,335,48)
		text("Q  Catatan    Tab  Tas    Esc  Suara",630,47,16)
		var k=game.nearby()
		var help="M  Jejak tujuan   •   Shift  Lari"
		if q.carrying():help="A   Bawa ke kiri" if not q.done("simpang") else "D   Kembali ke kanan"
		if k!="" and (not q.carrying() or k==game.current_target()):
			help="E    "+game.trails.LABELS[k]
			if k=="pagar" and q.done("pagar"):help="E    Pagar yang sudah diperbaiki"
			if k=="hilir" and q.task()[0]=="siram":help="E    Bagi air ke tiga nampan"
		elif game.objective_timer>35:help="Ikuti titik hijau ke tujuan."
		if game.tip_time>0 and (k=="" or (k=="pintu" and not game.ai.arrived)):help=game.tip
		var width=font.get_string_size(help,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+54
		panel(480-width/2,538,width,51)
		mid(help,480,571,16,MINT if game.tip_time>0 and k=="" else PAPER)
		return
	if not q.talk.is_empty():
		dialogue(q.talk[0])
		return
	rect(0,0,960,608,Color("1613209e"))
	match mode:
		"titian","gali":preload("res://scripts/work_view.gd").draw_board(self,game)
		"channels":channels(game.channels)
		"bag":inventory(q)
		"journal":journal(q)
		"water":water()
		"reply":
			draw_set_transform(Vector2(0,-272))
			panel(90,314,780,248)
			pic("portraits/Adik/sedih",124,385,96)
			text("Apa yang ingin kau katakan pada Uni?",249,376,21,AMBER)
			text("[1]   Ceritakan tiga keluarga yang menunggu bibit.",249,434,18)
			text("[2]   Akui kalau kau ingin Uni batal berangkat.",249,482,18)
			text("Tekan 1 atau 2",249,528,15,MUTED)
		"pause":pause_menu()
		"end":
			panel(113,114,734,380)
			stamp(480,160)
			mid("Surat dari rantau" if q.done("surat") else "Air sudah sampai",480,236,38,AMBER)
			if q.done("surat"):
				mid("Tiga hari kemudian, balasan pertama dari rantau tiba.",480,298,18)
				mid("“Dek, airnya sudah sampai mana hari ini?”",480,334,20)
			else:mid("Sore itu, Uni mendengar suara air lewat telepon.",480,310,19)
			mid("TAMAT    /    5 BAB    /    %d DARI 5 MISI SAMPINGAN    /    %02d:%02d"%[q.bonus_count(),int(game.elapsed/60),int(game.elapsed)%60],480,400,16,MINT)
			if game.bonus_ready():mid("Enter    Buka foto keluarga",480,453,19,AMBER)
			else:mid("Enter    Kembali ke judul",480,453,16,MUTED)
