extends Node2D

const Actor=preload("res://scripts/actor.gd")
const Journal=preload("res://scripts/quest_manager.gd")
const Trails=preload("res://scripts/trails.gd")
const Companion=preload("res://scripts/companion_ai.gd")
const Villager=preload("res://scripts/villager.gd")
var story=Journal.new()
var channels=preload("res://scripts/channels.gd").new()
var work=preload("res://scripts/work.gd").new()
var trails=Trails.new()
var ai=Companion.new()
var player=Actor.new()
var uni=Actor.new()
var mak=Actor.new()
var jamil=Actor.new()
@onready var scene=$Dunia
@onready var camera=$Kamera
@onready var hud=$Lapisan/HUD
var inside=false
var film=preload("res://scripts/cinema.gd").new()
var nursery=preload("res://scripts/persemaian.gd").new()
var sunset=0.0
var mak_route:Array[Vector2]=[]
var villagers:Array[Villager]=[]
var nagari=preload("res://scripts/nagari.gd").new()
var panel="title"
var time=0.0
var step_timer=0.0
var selection=0
var audio_row=0
var tip=""
var tip_time=0.0
var objects=[]
var extras={}
var audio=preload("res://scripts/audio.gd").new()
var sounds=audio.sounds
var guide=false
var quiet:
	get:return audio.quiet
var closing=false
var water_time=0.0
var objective_timer=0.0
var previous_task=""
var target_hint=""
var hint_path=[]
var patrol=true
var backdrop
var flowers=[]
var trays=[]
var reveal=0
var letter_time=0.0
var quest_time=0.0
var elapsed=0.0
var scoops=[0,0,0]
var tray_index=0
var last_prompt=""
const FAMILY=Vector2(276,484)
const NEED=[1,3,2]
const NAMES=["Nur","Jamil","Sari"]
const PUZZLES={"bibit":"channels","jembatan":"titian","parit":"gali","mengalir":"channels"}
const LETTER_INTERVAL=1.0/35.0
const PAUSES={",":0.07,".":0.12,"!":0.12,"?":0.12,"…":0.18}

func prop(path,point,layer=0):
	var sprite=Sprite2D.new()
	sprite.texture=load("res://assets/"+path+".png")
	sprite.position=point
	sprite.z_index=layer
	scene.add_child(sprite)
	return sprite

func _ready():
	get_tree().set_auto_accept_quit(false)
	backdrop=prop("map/world",Vector2.ZERO,-5)
	backdrop.centered=false
	for item in trails.layout.props:
		if item[0]=="bunga" and item[1]==552 and item[2]==493:continue
		var tree=prop("props/"+item[0],Vector2(item[1],item[2]))
		# Move the two bamboo clumps behind the granary, off the roadside.
		if item[0]=="bambu" and item[1] in [536,568] and item[2]==397:
			tree.position.y-=28
		tree.offset.y=-tree.texture.get_height()/2.0
		objects.append(tree)
		if item[0]=="pisang":nagari.banana_trees.append(tree)
	var granary=prop("props/rangkiang",spot("rangkiang")+Vector2(0,-11))
	granary.offset.y=-granary.texture.get_height()/2.0
	objects.append(granary)
	for pair in [[player,"Adik"],[uni,"Uni"],[mak,"Mak"],[jamil,"Jamil"]]:
		pair[0].setup(pair[1])
		scene.add_child(pair[0])
	for i in Villager.CANAL.size():
		var worker=Villager.new(i)
		villagers.append(worker)
		scene.add_child(worker)
	extras.gate=prop("props/gate",Vector2(712,535))
	extras.bak=prop("props/bak_isi",Vector2(744,516))
	extras.keluarga=prop("props/kering",FAMILY)
	extras.simpang=prop("props/simpang",Vector2(393,494))
	extras.ember=prop("items/jernih",Vector2.ZERO,2)
	for i in 3:
		trays.append(prop("props/kering",Vector2(496+40*i,489)))
	extras.bridge=prop("props/bridge",Vector2(600,100),-2)
	extras.return_bridge=prop("props/bridge",Vector2(716,312),-2)
	extras.return_bridge.rotation=PI/2
	extras.wood=prop("props/branch",Vector2(712,407))
	extras.fence=prop("props/fence",Vector2(479,437))
	extras.cat=prop("props/cat",spot("kucing"))
	scene.add_child(nagari)
	for k in ["bambu1","bambu2","bambu3","tali","mangga"]:
		var item="bambu" if k.begins_with("bambu") else k
		extras[k]=prop("items/"+item,spot(k))
	for k in ["tas","surat","foto"]:
		extras[k]=prop("items/"+k,spot(k)+Vector2(0,-15))
	for i in range(36):
		var type=["grass","butterfly","leaf","grass","bird"][i%5]
		var origin=Vector2(58+i*139%838,72+i*53%478)
		flowers.append([prop("effects/"+type,origin),origin,type])
	add_child(audio)
	set_area(false)
	player.position=Vector2(392,408)
	uni.position=Vector2(438,408)
	camera.position=Vector2(415,346)
	hud.game=self
	hud.queue_redraw()

func _notification(what):
	if what!=NOTIFICATION_WM_CLOSE_REQUEST or closing or not is_inside_tree():return
	closing=true
	audio.quiet=true
	set_process(false)
	set_process_unhandled_key_input(false)
	for sound in sounds.values():sound.stop()
	# Let the mixer release the streams before teardown.
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()

func start():
	story=Journal.new()
	nursery=preload("res://scripts/persemaian.gd").new()
	scoops=[0,0,0]
	tray_index=0
	water_time=0.0
	work=preload("res://scripts/work.gd").new()
	film=preload("res://scripts/cinema.gd").new()
	camera.zoom=Vector2(2,2)
	player.body.visible=true
	mak.body.visible=true
	sunset=0.0
	for id in ["jangkrik","bus","berangkat","penutup"]:sounds[id].stop()
	mak_route.clear()
	panel=""
	guide=false
	set_area(true)
	story.tell("awal")

func spot(key):
	if key=="jamil":return jamil.position
	if key=="mak":
		if story.done("pagi") and not mak_route.is_empty():return trails.center(Trails.OUT.mak)
		return mak.position
	return trails.center(Trails.ROOM[key] if Trails.ROOM.has(key) else Trails.OUT[key])

func set_area(is_room):
	inside=is_room
	if inside and story.done("pagi"):mak_route.clear()
	audio.stop_work()
	hint_path.clear()
	tip_time=0
	player.clip=0
	player.held.texture=null
	backdrop.texture=load("res://assets/map/room.png" if inside else "res://assets/map/world.png")
	for obj in objects:obj.visible=not inside
	for fx in flowers:fx[0].visible=not inside
	jamil.visible=not inside
	jamil.position=Vector2(152,231)
	player.position=Vector2(160,136) if inside else Vector2(424,408)
	player.direction=0
	uni.position=Vector2(207,124) if inside else Vector2(456,408)
	uni.direction=0
	ai.reset(uni,trails)
	refresh()
	if story.done("temu") and not story.done("pintu") and not inside:ai.gate()
	move_camera()

func refresh():
	trails.update(inside,story)
	nagari.visible=not inside and panel!="title" and not film.departing
	hint_path.clear()
	var dawn=story.done("pagi")
	uni.visible=not dawn
	for tray in trays:tray.visible=not inside
	mak.visible=not inside or (inside and (not story.done("tas") or (story.done("pulang") and not story.done("pamit"))))
	if mak_route.is_empty():
		mak.direction=Actor.Facing.DOWN
		if inside:mak.position=Vector2(113,110)
		elif story.done("hilir_pagi"):mak.position=Vector2(328,469)
		elif not story.done("jembatan"):
			mak.position=Vector2(584,120)
			mak.direction=Actor.Facing.LEFT
		else:mak.position=trails.center(Trails.OUT.mak)
	if dawn:jamil.position=Vector2(719,218)
	for worker in villagers:worker.refresh(inside,story)
	audio.select_music(story)
	if inside:sounds.air.volume_db=-80
	sounds.angin.volume_db=audio.LEVELS_DB.angin-(26 if inside else 0)
	player.cargo=null
	if not inside:
		if story.bag.has("bambu"):player.cargo=preload("res://assets/items/bambu.png")
	for key in extras:
		var is_room=key in ["tas","surat","foto"]
		extras[key].visible=inside==is_room
	if inside:
		extras.tas.visible=not story.done("pamit")
		extras.surat.visible=not story.done("pamit") and not story.done("surat")
		return
	extras.ember.visible=story.carrying() and story.done("simpang")
	extras.simpang.visible=not story.done("siram")
	extras.bak.texture=load("res://assets/props/bak_%s.png"%("kosong" if story.done("pintu") and not story.done("mengalir") else "isi"))
	update_seedlings()
	for tray in trays:
		tray.texture=load("res://assets/props/"+("basah" if story.done("siram") else "kering")+".png")
	for key in ["bambu1","bambu2","bambu3","mangga","tali","kucing"]:
		if extras.has(key):extras[key].visible=not story.done(key)
	extras.wood.visible=not story.done("ranting")
	extras.mangga.visible=not story.done("mangga") and not story.done("pamit")
	extras.bridge.visible=story.done("jembatan")
	extras.return_bridge.visible=story.done("mak")
	extras.fence.rotation=0 if story.done("pagar") else 0.23
	extras.gate.position.y=525 if story.done("mengalir") else 535
	extras.cat.visible=true
	if story.done("kembali") and not dawn:extras.cat.position=Vector2(180,235)
	elif not story.done("kucing"):extras.cat.position=spot("kucing")
	if cat_companion() and extras.cat.position.distance_to(player.position)>135:
		extras.cat.position=player.position+Vector2(24,0)

func cat_companion():
	return story.done("pagi") and story.done("kembali")

func update_seedlings():
	var family="kering"
	if story.done("teduh") or story.done("pulang"):family="teduh"
	if story.done("pulih"):family="pulih"
	extras.keluarga.texture=load("res://assets/props/"+family+".png")

func route_to(key):
	if not trails.stops.has(key):return []
	return trails.path(trails.cell(player.position),trails.cell(spot(key)))

func nearby():
	var key=trails.nearest(player.position,story,spot)
	if key=="mak" and not mak_route.is_empty():return ""
	return key

func close_text():
	story.talk.clear()
	reveal=0
	letter_time=0.0
	quest_time=0.0
	sounds.blip.stop()
	sounds.isak.stop()
	if film.departing:
		panel="berangkat"
		last_prompt=""
		return
	audio.select_music(story)
	if inside and not story.done("tas"):mak.visible=false
	if story.done("tamat"):
		if panel not in ["sawah","end"]:
			panel="sawah"
			film.begin_final(self)
	elif last_prompt=="jembatan":open_board("jembatan")
	elif last_prompt=="simpang" and not story.done("simpang"):panel="reply"
	last_prompt=""

func message(text):
	tip=text
	tip_time=3.0

func quest_complete():
	quest_time=0.8
	audio.play("selesai")
	if finishing_puzzle():audio.play("teka_teki")

func finishing_puzzle():
	return quest_time>0 and panel in ["channels","water","titian","gali"]

func interact(key,solved=false):
	if key=="":
		message("Dekati benda atau orang. Tekan M untuk jejak tujuan.")
		return
	var step=story.task()[0]
	if key=="mak" and step=="jembatan":key="jembatan"
	var correct=story.objective()==key
	if story.carrying() and not correct:
		message("Bawa ember ke tanda emas di pematang.")
		return
	if correct and not solved and PUZZLES.has(step):
		if step=="jembatan" and not story.done("siap_titian"):
			story.flags.siap_titian=true
			last_prompt=step
			story.tell("siap_titian")
			return
		open_board(step)
		return
	if correct and step=="pintu":
		if not ai.arrived:
			message("Tunggu Uni sampai di bak cadangan.")
			return
	if correct and step=="simpang":
		last_prompt=key
		story.reward=""
		story.tell("simpang")
		player.direction=3
		uni.direction=1
		return
	if correct and step=="siram" and not solved:
		panel="water"
		quest_time=0.0
		tip_time=0
		return
	var old_area=inside
	var bonus_before=story.bonus_count()
	story.act(key)
	if correct and step=="jembatan":
		# Keep to the titian and the bend in the dirt path above the bamboo.
		mak_route=[Vector2(584,104),Vector2(712,104),Vector2(712,216),trails.center(Trails.OUT.mak)]
	if correct and step in ["jembatan","parit"]:audio.stop_work()
	if key=="keluar" and story.done("keluar"):set_area(false)
	elif key=="rumah":set_area(true)
	else:refresh()
	if old_area!=inside:hud.begin_fade()
	if correct and step in ["ranting","temu"]:
		ai.gate()
	if correct and step=="pintu":
		ai.reset(uni,trails)
		uni.cargo=preload("res://assets/items/jernih.png")
		player.position=spot("pintu")
		move_uni(0)
	if correct and step=="siram":
		ai.reset(uni,trails)
		audio.play("tuang")
	if correct and step=="mengalir":
		water_time=0
		audio.play("tuang")
	if correct and step=="pagi":
		film.begin_bus(self)
	if correct and step=="pamit":
		mak.visible=false
		if waking_up():hud.begin_fade(true)
	if old_area==inside:
		var anim="pickup" if story.reward!="" else "interact"
		if key in ["pagar","jembatan"] and story.done(key):anim="repair"
		if key=="bangku":anim="sit"
		if key=="longsor":anim="surprise"
		if correct and step=="mengalir":anim="lever"
		player.action(anim,"" if step=="pintu" else story.reward)
	if story.reward!="":message("+ "+story.ITEMS[story.reward][0])
	if not solved:
		if story.done(step) or story.bonus_count()>bonus_before:quest_complete()
		else:audio.play("tap")

func open_board(step):
	panel=PUZZLES[step]
	if panel=="channels":channels.begin(0 if step=="bibit" else 1)
	work.hint=""
	quest_time=0.0
	tip_time=0

func press_board(k):
	match k:
		KEY_ESCAPE:
			panel=""
			return
		KEY_W,KEY_UP:channels.cursor=posmod(channels.cursor-4,12)
		KEY_S,KEY_DOWN:channels.cursor=(channels.cursor+4)%12
		KEY_A,KEY_LEFT:channels.cursor=posmod(channels.cursor-1,12)
		KEY_D,KEY_RIGHT:channels.cursor=(channels.cursor+1)%12
		KEY_E,KEY_SPACE:
			channels.turn()
			tip_time=0
			if channels.connected():quest_complete()
			else:audio.play("tap")

func dry_row(tray,row):
	return row<NEED[tray] and row>=scoops[tray]

func water_key(k):
	tip_time=0
	match k:
		KEY_ESCAPE:panel=""
		KEY_LEFT,KEY_A:tray_index=posmod(tray_index-1,3)
		KEY_RIGHT,KEY_D:tray_index=(tray_index+1)%3
		KEY_UP,KEY_W,KEY_E:
			if scoops[0]+scoops[1]+scoops[2]>=6:return
			scoops[tray_index]+=1
			nursery.scoop(self,true)
			if scoops==NEED:quest_complete()
			return
		KEY_DOWN,KEY_S:
			if scoops[tray_index]>0:
				scoops[tray_index]-=1
				nursery.scoop(self,false)
			return
		_:return
	audio.play("tap")

func waking_up() -> bool:
	# The optional mango and letter lines can precede Uni's morning greeting.
	return not story.talk.is_empty() and is_same(story.talk[0],story.scenes.pamit[0])

func daylight() -> String:
	if story.done("gotong"):return "pagi"
	if story.done("pamit"):
		if not story.talk.is_empty() and (story.talk[0] in story.scenes.bekal or story.talk[0] in story.scenes.selip):
			return "malam"
		return "subuh"
	if story.done("pulang"):return "malam"
	if story.done("mak"):return "sore"
	return "pagi"

func bonus_ready():
	return story.bonus_count()==story.BONUS.size()

func _unhandled_key_input(event):
	if not event.pressed or event.echo:return
	var k=event.keycode
	if k==KEY_V:
		audio.toggle_mute()
		return
	if panel in ["berangkat","sawah"]:return
	if panel=="daun":
		if k in [KEY_E,KEY_SPACE,KEY_ENTER]:nursery.act(self)
		return
	if finishing_puzzle():return
	if panel in ["titian","gali"]:
		if k==KEY_ESCAPE:
			panel=""
			return
		var cue=work.fit(k) if panel=="titian" else work.dig(k)
		if cue=="done":quest_complete()
		elif cue=="tap":audio.play(cue)
		else:audio.work(cue,0,false)
		return
	if panel=="reply":
		if k in [KEY_1,KEY_2]:
			panel=""
			story.reply(1 if k==KEY_1 else 2)
			quest_complete()
			uni.cargo=null
			extras.ember.visible=true
			tip_time=0
			uni.position=player.position-Vector2(26,0)
			move_uni(0)
		return
	if panel=="water":
		water_key(k)
		return
	if panel=="channels":
		press_board(k)
		return
	if panel in ["title","end","potret"]:
		if k in [KEY_ENTER,KEY_SPACE,KEY_E]:
			if panel=="title":start()
			elif panel=="end" and bonus_ready():
				panel="potret"
				film.photo_start=time
			else:get_tree().reload_current_scene()
		return
	if not story.talk.is_empty():
		if k in [KEY_SPACE,KEY_ENTER,KEY_E]:
			sounds.blip.stop()
			letter_time=0.0
			if reveal<story.talk[0][1].length():
				reveal=story.talk[0][1].length()
				hud.reveal_now()
				return
			var spoken=story.talk.pop_front()
			reveal=0
			if is_same(spoken,story.scenes.kering[3]) or is_same(spoken,story.scenes.tamat[1]):
				nursery.begin(self,is_same(spoken,story.scenes.tamat[1]))
				return
			film.line_changed(self)
			if story.talk.is_empty():close_text()
			elif waking_up():hud.begin_fade(true)
			audio.advance_dialogue(story)
		return
	if panel=="pause":
		match k:
			KEY_ESCAPE:panel=""
			KEY_W,KEY_UP:audio_row=posmod(audio_row-1,audio.BUSES.size())
			KEY_S,KEY_DOWN:audio_row=(audio_row+1)%audio.BUSES.size()
			KEY_A,KEY_LEFT:audio.adjust_volume(audio_row,-10)
			KEY_D,KEY_RIGHT:audio.adjust_volume(audio_row,10)
		return
	if k==KEY_ESCAPE:
		audio_row=0
		panel="pause" if panel=="" else ""
	elif k==KEY_Q:panel="" if panel=="journal" else "journal"
	elif k==KEY_TAB:
		selection=0
		panel="" if panel=="bag" else "bag"
	elif panel=="bag":
		var shifts={KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-4,KEY_DOWN:4,KEY_A:-1,KEY_D:1,KEY_W:-4,KEY_S:4}
		selection=posmod(selection+shifts.get(k,0),12)
	elif panel=="":
		if k==KEY_E:interact(nearby())
		elif k==KEY_M:guide=not guide

func move_camera():
	camera.position=Vector2(160,96) if inside else player.position.clamp(Vector2(240,152),Vector2(720,456)).round()

func send_mak_upstream():
	mak_route.clear()
	for cell in trails.path(trails.cell(mak.position),Trails.OUT.mak):
		mak_route.append(trails.center(cell))

func move_mak(delta):
	var previous=mak.position
	var distance=delta*(96 if story.done("pagi") else 60)
	while distance>0 and not mak_route.is_empty():
		var step=mak.position.move_toward(mak_route[0],distance)
		distance-=step.distance_to(mak.position)
		mak.position=step
		if mak.position==mak_route[0]:mak_route.pop_front()
		else:break
	mak.step(delta,mak.position-previous)

func move_uni(delta):
	if story.done("pagi"):return
	if story.carrying():
		var previous=uni.position
		uni.position=player.position+Vector2(-26,0)
		uni.step(delta,uni.position-previous)
		extras.ember.position=(player.position+uni.position)/2+Vector2(0,-7+round(sin(player.timer*10)))
		return
	ai.tick(delta,player)

func walk(delta,vector,sprint):
	var start_at=player.position
	if story.carrying():
		vector.y=0
		sprint=false
	var shift=vector.normalized()*minf(4.0,delta*(91.0 if sprint else 55.0))
	for part in [Vector2(shift.x,0),Vector2(0,shift.y)]:
		if part==Vector2.ZERO:continue
		var next=player.position+part
		if trails.feet_fit(next):
			player.position=next
	if story.carrying():
		player.position=Vector2(clampf(player.position.x,384,712),520)
	player.step(delta,player.position-start_at,sprint)
	if player.position!=start_at:
		step_timer-=delta
		if step_timer<=0:
			step_timer=0.21 if sprint else 0.34
			var cell=trails.cell(player.position)
			var splash=not inside and cell.x==40 and cell.y in range(26,32)
			audio.step(inside,splash,story.carrying())
			var dust=prop("effects/"+("splash" if splash else "dust"),player.position)
			var tween=create_tween()
			tween.tween_property(dust,"modulate:a",0.0,0.3)
			tween.tween_callback(dust.queue_free)

func current_target():
	var key=story.objective()
	if not trails.stops.has(key):return "keluar" if inside else "rumah"
	if key.begins_with("bambu"):
		var nearest_dist=INF
		for b in ["bambu1","bambu2","bambu3"]:
			var dist=player.position.distance_to(spot(b))
			if dist<nearest_dist and not story.done(b):
				nearest_dist=dist
				key=b
	return key

func update_trail(delta):
	var key=current_target()
	if previous_task!=key:
		objective_timer=0
		previous_task=key
	else:objective_timer+=delta
	if guide or objective_timer>35:
		if target_hint!=key or hint_path.is_empty() or hint_path[0]!=trails.cell(player.position) or hint_path.back()!=trails.cell(spot(key)):
			target_hint=key
			hint_path=route_to(key)
	else:hint_path=[]
	if not story.done("temu") or story.done("pintu"):return
	if ai.arrived and not story.done("ranting") and objective_timer>12 and objective_timer-delta<=12:
		message("Uni menunggu di bak. Singkirkan kayu di tikungan.")

func reveal_line(delta):
	var line=story.talk[0]
	var text: String=line[1]
	if reveal>=text.length():return
	var before=reveal
	letter_time+=delta
	while letter_time>=LETTER_INTERVAL and reveal<text.length():
		letter_time-=LETTER_INTERVAL+PAUSES.get(text[reveal],0.0)
		reveal+=1
	if reveal>before:audio.speak(line,before,reveal)

func _process(delta):
	time+=delta
	hud.queue_redraw()
	queue_redraw()
	audio.mix_music(delta,story,panel=="sawah")
	if panel=="title":
		player.step(delta)
		uni.step(delta)
		return
	var light=daylight()
	audio.night(light=="malam")
	sunset=move_toward(sunset,1.0 if light=="sore" else 0.0,delta/3.0)
	if panel not in ["pause","end","potret","bag","journal"]:elapsed+=delta
	if panel=="potret":return
	if panel=="daun":
		nursery.tick(self,delta)
		return
	if not inside and panel!="pause":
		var flowing=story.done("mengalir")
		if flowing:water_time+=delta
		var listener=camera.position if panel=="sawah" else player.position
		audio.water(delta,listener,extras.bak.position,flowing or not story.done("pintu"),flowing,water_front())
	if not inside and panel=="" and not film.departing:
		nagari.tick(self,delta,light)
	if film.tick(self,delta):return
	var finishing=finishing_puzzle()
	if panel=="gali":work.stroke=maxf(0,work.stroke-delta)
	quest_time=maxf(0.0,quest_time-delta)
	if finishing:
		if quest_time==0:
			panel=""
			interact(story.objective(),true)
		return
	if not story.talk.is_empty():reveal_line(delta)
	tip_time-=delta
	if not inside and panel=="":
		for worker in villagers:worker.tick(delta,player.position,audio,not story.talk.is_empty())
	if panel!="" or not story.talk.is_empty():
		if not film.departing:player.step(delta)
		uni.step(delta)
		return
	var vector=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	walk(delta,vector,Input.is_key_pressed(KEY_SHIFT))
	move_camera()
	if not inside:
		move_uni(delta)
		move_mak(delta)
		var dest=Vector2(184 if patrol else 136,232)
		var last=jamil.position
		if not story.done("pagi") and jamil.position.distance_to(player.position)>48:
			jamil.position=last.move_toward(dest,delta*9)
		if jamil.position==dest:patrol=not patrol
		jamil.step(delta,jamil.position-last)
		if cat_companion() or (story.done("kucing") and not story.done("kembali")):
			var gap=extras.cat.position.distance_to(player.position)
			if gap>26:
				extras.cat.flip_h=extras.cat.position.x>player.position.x
				extras.cat.position=extras.cat.position.move_toward(player.position,delta*96)
		for fx in flowers:
			var near=player.position.distance_to(fx[1])<55
			var fly=fx[2] in ["bird","butterfly"]
			fx[0].position=fx[0].position.move_toward(fx[1]+(Vector2(25,-45) if near and fly else Vector2.ZERO),delta*40)
			fx[0].rotation=sin(time*6+fx[1].x)*(0.35 if near or fly else 0.08)
			if fx[2]=="leaf":fx[0].position=fx[1]+Vector2(7*sin(time),fmod(time*12+fx[1].y,50))
		if light!="malam" and fmod(time,14.0)<delta:audio.play("burung")
		for obj in objects:
			var gap=obj.position-player.position
			obj.modulate.a=0.5 if gap.y>=0 and gap.y<obj.texture.get_height() and abs(gap.x)<obj.texture.get_width()*0.48 else 1.0
	update_trail(delta)

func water_front():
	return maxf(310,710-water_time*190)

func _draw():
	if inside:return
	if panel=="sawah":
		film.draw_water(self)
		return
	if story.done("mengalir"):
		var end_x=water_front()
		draw_line(Vector2(710,550),Vector2(end_x,550),Color("3cc5c0"),6)
		for i in range(20):
			var x=708-fmod(i*20+time*38,400)
			if x>end_x:draw_line(Vector2(x,550),Vector2(x+5,550),Color("cdf9cf"),2)
		if end_x<=312:draw_line(Vector2(312,550),Vector2(312,480),Color("4ed6c5"),5)
