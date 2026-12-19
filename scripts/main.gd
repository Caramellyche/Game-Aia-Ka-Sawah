extends Node2D

const Actor=preload("res://scripts/actor.gd")
const Journal=preload("res://scripts/quest_manager.gd")
const Trails=preload("res://scripts/trails.gd")
const Companion=preload("res://scripts/companion_ai.gd")
const Villager=preload("res://scripts/villager.gd")
var story=Journal.new()
var channels=preload("res://scripts/channels.gd").new()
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
var uni_leaving=false
var mak_route:Array[Vector2]=[]
var villagers:Array[Villager]=[]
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
const PUZZLES={"bibit":0,"jembatan":1,"parit":2,"mengalir":3}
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
		tree.offset.y=-tree.texture.get_height()/2.0
		objects.append(tree)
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
	uni_leaving=false
	mak_route.clear()
	panel=""
	guide=false
	set_area(true)
	story.tell("awal")

func spot(key):
	if key=="jamil":return jamil.position
	if key=="mak":return mak.position
	return trails.center(Trails.ROOM[key] if Trails.ROOM.has(key) else Trails.OUT[key])

func set_area(is_room):
	inside=is_room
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
	if not uni_leaving:
		uni.position=Vector2(207,124) if inside else Vector2(456,408)
		uni.direction=0
	ai.reset(uni,trails)
	refresh()
	if story.done("temu") and not story.done("pintu") and not inside:ai.gate()
	move_camera()

func refresh():
	trails.update(inside,story)
	hint_path.clear()
	var dawn=story.done("pagi")
	uni.visible=not dawn or (uni_leaving and not inside)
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
	var family="kering"
	if story.done("kering"):family="teduh"
	if story.done("tamat"):family="pulih"
	extras.keluarga.texture=load("res://assets/props/"+family+".png")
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
	if story.done("kembali"):extras.cat.position=Vector2(180,235)
	elif not story.done("kucing"):extras.cat.position=spot("kucing")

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
	audio.select_music(story)
	if inside and not story.done("tas"):mak.visible=false
	if story.done("tamat"):panel="end"
	elif last_prompt=="jembatan":open_board(PUZZLES.jembatan)
	elif last_prompt=="simpang" and not story.done("simpang"):panel="reply"
	last_prompt=""

func message(text):
	tip=text
	tip_time=3.0

func quest_complete():
	quest_time=0.8
	audio.play("selesai")

func finishing_puzzle():
	return quest_time>0 and panel in ["channels","water"]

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
		open_board(PUZZLES[step])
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
		uni_leaving=true
		uni.visible=true
		uni.direction=Actor.Facing.LEFT
	if correct and step=="pamit":mak.visible=false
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

func open_board(index):
	channels.begin(index)
	quest_time=0.0
	tip_time=0
	panel="channels"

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

func water_key(k):
	tip_time=0
	match k:
		KEY_ESCAPE:panel=""
		KEY_LEFT,KEY_A:tray_index=posmod(tray_index-1,3)
		KEY_RIGHT,KEY_D:tray_index=(tray_index+1)%3
		KEY_UP,KEY_W,KEY_E:
			if scoops[0]+scoops[1]+scoops[2]>=6:return
			scoops[tray_index]+=1
			audio.play("gayung",randf_range(0.94,1.08))
			if scoops==NEED:quest_complete()
			return
		KEY_DOWN,KEY_S:
			if scoops[tray_index]>0:
				scoops[tray_index]-=1
				audio.play("ciduk",randf_range(0.94,1.08))
			return
		_:return
	audio.play("tap")

func _unhandled_key_input(event):
	if not event.pressed or event.echo:return
	var k=event.keycode
	if k==KEY_V:
		audio.toggle_mute()
		return
	if finishing_puzzle():return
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
	if panel=="title" or panel=="end":
		if k in [KEY_ENTER,KEY_SPACE,KEY_E]:
			if panel=="end":get_tree().reload_current_scene()
			else:start()
		return
	if not story.talk.is_empty():
		if k in [KEY_SPACE,KEY_ENTER,KEY_E]:
			sounds.blip.stop()
			letter_time=0.0
			if reveal<story.talk[0][1].length():
				reveal=story.talk[0][1].length()
				return
			story.talk.pop_front()
			reveal=0
			if story.talk.is_empty():close_text()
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

func move_mak(delta):
	var previous=mak.position
	if not mak_route.is_empty():
		mak.position=previous.move_toward(mak_route[0],delta*60)
		if mak.position==mak_route[0]:mak_route.pop_front()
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
	audio.mix_music(delta,story)
	if panel=="title":
		player.step(delta)
		uni.step(delta)
		return
	if panel not in ["pause","end","bag","journal"]:elapsed+=delta
	if not inside and panel!="pause":
		var flowing=story.done("mengalir")
		if flowing:water_time+=delta
		audio.water(delta,player.position,extras.bak.position,flowing or not story.done("pintu"),flowing,water_front())
	var finishing=finishing_puzzle()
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
	if uni_leaving and panel=="":
		uni.step(delta,Vector2.LEFT)
		uni.position.x-=delta*42
		if uni.position.x+uni.body.get_rect().end.x<=0:
			uni_leaving=false
			uni.visible=false
	if panel!="" or not story.talk.is_empty():
		player.step(delta)
		if not uni_leaving:uni.step(delta)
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
		if story.done("kucing") and not story.done("kembali"):
			var gap=extras.cat.position.distance_to(player.position)
			if gap>26:extras.cat.position=extras.cat.position.move_toward(player.position,delta*96)
		for fx in flowers:
			var near=player.position.distance_to(fx[1])<55
			var fly=fx[2] in ["bird","butterfly"]
			fx[0].position=fx[0].position.move_toward(fx[1]+(Vector2(25,-45) if near and fly else Vector2.ZERO),delta*40)
			fx[0].rotation=sin(time*6+fx[1].x)*(0.35 if near or fly else 0.08)
			if fx[2]=="leaf":fx[0].position=fx[1]+Vector2(7*sin(time),fmod(time*12+fx[1].y,50))
		if fmod(time,14.0)<delta:audio.play("burung")
		for obj in objects:
			var gap=obj.position-player.position
			obj.modulate.a=0.5 if gap.y>=0 and gap.y<obj.texture.get_height() and abs(gap.x)<obj.texture.get_width()*0.48 else 1.0
	update_trail(delta)

func water_front():
	return maxf(310,710-water_time*190)

func _draw():
	if inside:return
	if story.done("mengalir"):
		var end_x=water_front()
		draw_line(Vector2(710,550),Vector2(end_x,550),Color("3cc5c0"),6)
		for i in range(20):
			var x=708-fmod(i*20+time*38,400)
			if x>end_x:draw_line(Vector2(x,550),Vector2(x+5,550),Color("cdf9cf"),2)
		if end_x<=312:draw_line(Vector2(312,550),Vector2(312,480),Color("4ed6c5"),5)
