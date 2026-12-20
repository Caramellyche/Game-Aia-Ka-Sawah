extends "res://tests/playthrough.gd"

const TRACKS = ["ranah", "jalan", "karing", "pamit", "malir", "kaba"]
var settings="user://test-audio-%d.cfg"%OS.get_process_id()

func run():
	game=load("res://scenes/Main.tscn").instantiate()
	# Exercise real players even with the headless dummy audio driver.
	game.audio.quiet=false
	game.audio.settings_path=settings
	root.add_child(game)
	game.set_process(false)
	for id in TRACKS + ["blip", "tetes", "ciprat", "goyang", "ciduk", "gayung", "teka_teki", "penutup"]:
		check(game.sounds.has(id) and game.sounds[id].stream != null, "loaded audio: "+id)
	if not errors:
		check_music()
		check_dialogue()
		check_sob()
		check_water()
		check_volume()
		if game.sounds.has("selesai"):
			check_quest_audio()
		else:check(false,"quest chime loaded")
		check_ending_audio()
		check_restart()
	for sound in game.sounds.values():sound.stop()
	# Allow the mixer to retire the rapid sequence of plays and stops.
	await create_timer(0.6).timeout
	game.queue_free()
	await process_frame
	if FileAccess.file_exists(settings):DirAccess.remove_absolute(settings)
	print("Audio failures: ",errors)
	quit(1 if errors else 0)

func check_music():
	for id in TRACKS:
		check(game.sounds[id].stream.get_length()>20.0, "full track: "+id)
		check(game.sounds[id].stream is AudioStreamOggVorbis, "Vorbis playback: "+id)
	var limited=false
	for i in AudioServer.get_bus_effect_count(0):
		var fx=AudioServer.get_bus_effect(0,i)
		if fx is AudioEffectHardLimiter and AudioServer.is_bus_effect_enabled(0,i):
			limited=fx.ceiling_db<=-1
	check(limited,"master has peak protection")
	game._process(2.0)
	var opening=game.sounds.ranah
	check(opening.playing and absf(opening.volume_db+4)<1, "title mix around -4 dB")
	var full=opening.volume_db
	press(KEY_ENTER)
	q=game.story
	game._process(1.0)
	check(opening.volume_db<full-4, "music ducks under speech")
	check(absf(opening.volume_db+10)<1, "music remains audible under speech")
	game.close_text()
	game._process(1.0)
	check(opening.volume_db>full-1, "music recovers after speech")
	q.flags.keluar=true
	game.set_area(false)
	game._process(0.25)
	check(opening.playing and opening.volume_db<full and game.sounds.karing.playing, "crossfade into dry fields")
	game._process(2.0)
	check(not opening.playing, "old music stops")
	press(KEY_V)
	q.flags.jamil=true
	game.refresh()
	game._process(2.0)
	press(KEY_V)
	game._process(1.5)
	check(game.sounds.jalan.playing and not game.sounds.karing.playing, "resume current scene only")
	for pair in [["pulang","pamit"], ["pagi","jalan"], ["mengalir","malir"], ["tamat","kaba"]]:
		if pair[0]=="pagi":
			for task in MAIN_TASKS:
				if task=="pagi":break
				q.flags[task]=true
			game.set_area(true)
			game.interact("keluar")
			game._process(2)
			check(not game.sounds.pamit.playing and not game.sounds.jalan.playing, "pause for Uni's departure")
			for line in q.scenes.restu+q.scenes.pagi:
				if game.reveal<line[1].length():press(KEY_SPACE)
				press(KEY_SPACE)
				if not q.talk.is_empty():
					check(not game.sounds.jalan.playing,"keep the goodbye quiet")
			check(q.talk.is_empty() and not game.sounds.jalan.playing,"music waits for the bus")
			game._process(2.1)
			check(not game.sounds.jalan.playing,"music stays quiet through the salim")
			game._process(6.5)
			check(game.sounds.jalan.playing, "music returns after farewell")
		else:q.flags[pair[0]]=true
		game.refresh()
		game._process(3.0)
		for id in TRACKS:
			check(game.sounds[id].playing == (id==pair[1]), pair[0]+" music: "+id)
	q.tell("tamat")
	game._process(1)
	var dialogue_level=game.sounds.kaba.volume_db
	q.talk.clear()
	q.tell("kabar")
	game._process(1)
	check(game.sounds.kaba.volume_db<dialogue_level-6, "leave room for water in final message")
	q.flags.clear()
	game.close_text()
	game.refresh()

func check_dialogue():
	var blip=game.sounds.blip
	check(absf(blip.volume_db+7)<1,"dialogue level around -7 dB")
	var last_pitch=2.0
	var voices=[]
	for who in ["Adik","Uni","Mak","Jamil"]:
		q.talk=[[who,"Aa, …ba", "normal", "Terjemahan panjang"]]
		game.reveal=0
		for i in 5:
			blip.stop()
			game._process(0.029)
			check(blip.playing==(i<2), "only letters make a sound: %s %d"%[who,i])
			if i==0:
				check(blip.pitch_scale<last_pitch, "distinct voice: "+who)
				check(blip.stream not in voices,"unique voice sample: "+who)
				voices.append(blip.stream)
				var duration=blip.stream.get_length()/blip.pitch_scale
				check(duration>=0.04 and duration<=0.06,"audible blip duration: "+who)
				last_pitch=blip.pitch_scale
		press(KEY_SPACE)
		game._process(0.1)
		check(not blip.playing,"skip is quiet")
		press(KEY_SPACE)
	q.talk=[["Uni","A,ia…","senang"],["Uni","Aia","sedih"]]
	game._process(0.03)
	var cheerful=blip.pitch_scale
	game._process(0.06)
	check(int(game.reveal)==2,"comma pauses before the next letter")
	press(KEY_SPACE)
	press(KEY_SPACE)
	game._process(0.03)
	check(blip.playing and blip.pitch_scale<cheerful-0.08, "sad voice lower than happy voice")
	press(KEY_SPACE)
	check(not blip.playing, "skip cuts the current syllable")
	press(KEY_SPACE)
	q.say("A…i")
	game._process(0.03)
	blip.stop()
	game._process(0.16)
	check(game.reveal==2 and not blip.playing,"ellipsis holds a silent pause")
	game._process(0.085)
	check(game.reveal==3 and blip.playing,"speech resumes after ellipsis")
	game.close_text()
	q.say("Aia")
	press(KEY_V)
	game._process(0.03)
	check(not blip.playing and game.sounds.ranah.stream_paused,"V mutes dialogue and music")
	press(KEY_V)
	game._process(0.03)
	check(blip.playing,"next letter after unmute")
	game.close_text()

func check_sob():
	var s=game.sounds
	check(s.has("isak"),"Uni has a sob cue")
	if not s.has("isak"):return
	check(s.isak.stream is AudioStreamOggVorbis and not s.isak.stream.loop,"one-shot Vorbis sob")
	check(s.isak.stream.get_length()>1 and s.isak.stream.get_length()<3,"short breath and sob")
	for choice in [1,2]:
		q.reply(choice)
		while q.talk.size()>1:
			check(not s.isak.playing,"no sob before Uni's last reply")
			press(KEY_SPACE)
			press(KEY_SPACE)
		check(q.talk[0][1].begins_with("Barek, Diak") and s.isak.playing,"sob on Uni's answer %d"%choice)
		var before=s.ranah.volume_db
		game._process(0.24)
		check(not s.blip.playing,"typing stops during sob")
		check(s.ranah.volume_db<-15,"music ducks on sob %d: %.2f to %.2f dB"%[choice,before,s.ranah.volume_db])
		if choice==1:
			var playback=s.isak.get_stream_playback()
			press(KEY_SPACE)
			check(s.isak.playing and s.isak.get_stream_playback()==playback,"revealing the line never restarts the sob")
		else:
			press(KEY_V)
			check(not s.isak.playing,"mute cuts the sob")
			press(KEY_V)
			game._process(0.12)
			check(not s.isak.playing,"unmute cannot replay a sob")
			press(KEY_SPACE)
		press(KEY_SPACE)
		game._process(1.5)
		check(q.talk.is_empty() and not s.isak.playing and s.ranah.volume_db>-5,"manual advance restores mix")
	q.flags.erase("simpang")

func check_volume():
	var s=game.sounds
	var music=AudioServer.get_bus_index("Musik")
	var effects=AudioServer.get_bus_index("Efek")
	var voice=AudioServer.get_bus_index("Karakter")
	check(s.ranah.bus=="Musik" and s.air.bus=="Efek" and s.cangkul.bus=="Efek","music and effects routing")
	check(s.blip.bus=="Karakter" and s.isak.bus=="Karakter","speech and sob share one control")
	press(KEY_ESCAPE)
	press(KEY_LEFT)
	check(is_equal_approx(AudioServer.get_bus_volume_linear(music),0.9),"lower music in pause menu")
	check(is_equal_approx(AudioServer.get_bus_volume_linear(effects),1.0),"music leaves effects unchanged")
	press(KEY_DOWN)
	press(KEY_RIGHT)
	check(is_equal_approx(AudioServer.get_bus_volume_linear(effects),1.1),"raise effects above default")
	press(KEY_S)
	for i in 11:press(KEY_A)
	check(AudioServer.is_bus_mute(voice) and not AudioServer.is_bus_mute(music),"zero mutes only voice")
	press(KEY_D)
	check(not AudioServer.is_bus_mute(voice),"raising voice restores sound")
	press(KEY_ESCAPE)
	check(game.panel=="","leave audio settings")
	var master_effects=AudioServer.get_bus_effect_count(0)
	for index in [music,effects,voice]:
		AudioServer.set_bus_volume_linear(index,1.0)
	var fresh=load("res://scenes/Main.tscn").instantiate()
	fresh.audio.settings_path=settings
	root.add_child(fresh)
	check(is_equal_approx(AudioServer.get_bus_volume_linear(music),0.9),"music preference restored from disk")
	check(is_equal_approx(AudioServer.get_bus_volume_linear(effects),1.1),"effect preference restored separately")
	check(is_equal_approx(AudioServer.get_bus_volume_linear(voice),0.1),"voice preference restored separately")
	check(AudioServer.get_bus_effect_count(0)==master_effects,"no duplicate limiter on reload")
	fresh.free()

func check_water():
	var s=game.sounds
	check(s.angin.volume_db>=-8 and s.burung.volume_db>=0,"outdoor ambience boosted")
	check(s.langkah.volume_db>=-4 and s.kayu.volume_db>=-4,"audible footsteps")
	check(s.tap.volume_db>=-13 and s.selesai.volume_db>=-8,"audible interaction sounds")
	game.audio.work("cangkul",0,false)
	check(s.cangkul.volume_db>=-6,"nearby work boosted")
	game.player.position=game.spot("bibit")
	game._process(5)
	check(s.air.volume_db<-55 and not s.tetes.playing, "dry fields are quiet")
	game.player.position=game.spot("pintu")
	game._process(6)
	check(s.tetes.playing, "full tank drips")
	s.tetes.stop()
	q.flags.pintu=true
	game._process(6)
	check(not s.tetes.playing, "empty tank stays quiet")
	game.walk(0.05,Vector2.LEFT,false)
	check(s.goyang.playing, "bucket moves with footsteps")
	q.flags.siram=true
	s.goyang.stop()
	s.langkah.stop()
	game.player.position=game.spot("longsor")
	game._process(2)
	game.step_timer=0
	game.walk(0.04,Vector2.LEFT,false)
	check(s.langkah.playing and not s.ciprat.playing, "dry path alongside the landslide")
	check(not s.goyang.playing, "empty bucket does not slosh")
	game.player.position=Vector2(648,456)
	game.step_timer=0
	game.walk(0.04,Vector2.DOWN,false)
	check(s.ciprat.playing, "wet steps match splashes")
	s.ciprat.stop()
	game.panel="water"
	press(KEY_S)
	check(not s.ciduk.playing, "no scoop from empty tray")
	press(KEY_W)
	check(s.gayung.playing and s.ciprat.playing, "scoop and splash together")
	press(KEY_S)
	check(s.ciduk.playing, "water back into bucket")
	for i in 6:press(KEY_W)
	s.gayung.stop()
	press(KEY_W)
	check(not s.gayung.playing, "no seventh pour")
	press(KEY_ESCAPE)
	q.flags.mengalir=true
	game.water_time=0
	game.player.position=game.spot("bibit")
	game._process(0.1)
	check(s.air.volume_db<-55, "flow hasn't reached the field")
	game._process(3)
	check(s.air.playing and s.air.volume_db>-15, "running water reaches the field")
	game.audio.water(0,Vector2(312,500),Vector2.ZERO,false,true,310)
	check(absf(s.air.volume_db-10)<0.5,"nearby water boosted by 10 dB")
	game.player.position=game.spot("pintu")
	game._process(6)
	check(s.tetes.playing, "restored tank drips again")
	game.set_area(true)
	game._process(1)
	check(s.air.volume_db<-55, "indoor attenuation")

func check_quest_audio():
	game.start()
	game.close_text()
	var chime=game.sounds.selesai
	var accent=game.sounds.teka_teki
	check_cue(accent,1.0)
	game.interact("keluar")
	check(not chime.playing, "no chime when the bag is not packed")
	game.close_text()
	game.interact("tas")
	check(chime.playing, "regular objective has completion feedback")
	check(not accent.playing,"packing the bag keeps the ordinary quest sound")
	game.close_text()
	game.interact("keluar")
	game.close_text()
	chime.stop()
	game.interact("bibit")
	var board_state=game.channels
	board_state.tiles=[10,12,10,6,5,3,12,3,12,5,3,5]
	board_state.cursor=11
	board_state.trace()
	check(not board_state.connected() and not chime.playing, "incomplete puzzle is quiet")
	check(not accent.playing,"unfinished board has no puzzle accent")
	press(KEY_SPACE)
	check(board_state.connected() and chime.playing,"puzzle chime on last turn")
	check(accent.playing,"talempong on last tile")
	accent.stop()
	press(KEY_E)
	press(KEY_ESCAPE)
	check(board_state.connected() and game.panel=="channels","solved board is locked")
	chime.stop()
	game._process(0.81)
	check(game.story.done("bibit") and not chime.playing, "single chime for puzzle completion")
	check(not accent.playing,"board auto-close cannot replay the effect")
	game.close_text()
	game.panel="water"
	game.scoops=[1,3,0]
	game.tray_index=2
	press(KEY_W)
	check(not accent.playing,"five scoops are not enough")
	press(KEY_W)
	check(accent.playing,"talempong on correct allocation")
	press(KEY_V)
	check(not accent.playing,"mute stops the puzzle accent")
	press(KEY_V)

func check_cue(cue,seconds):
	check(cue.bus=="Efek" and cue.stream is AudioStreamOggVorbis and not cue.stream.loop,"one-shot OGG: "+cue.stream.resource_path)
	check(absf(cue.stream.get_length()-seconds)<0.15,"duration: "+cue.stream.resource_path)

func check_ending_audio():
	var s=game.sounds
	check_cue(s.penutup,4.0)
	for letter in [false,true]:
		game.start()
		game.close_text()
		q=game.story
		for task in MAIN_TASKS:
			if task=="tamat":break
			q.flags[task]=true
		if letter:q.flags.surat=true
		game.set_area(false)
		game.interact("bibit")
		for i in 30:
			if q.talk.is_empty():break
			check(not s.penutup.playing,"no ending effect during dialogue")
			if game.panel=="daun":
				game._process(0.3)
				press(KEY_E)
				game._process(1.7)
				continue
			press(KEY_SPACE)
		check(game.panel=="sawah" and not s.penutup.playing,"no chime over the final shot")
		game._process(5.0)
		game._process(0.3)
		check(s.air.playing and s.air.volume_db>0 and s.kaba.volume_db<-15,"water stands out as the camera follows it")
		game._process(3.2)
		check(game.panel=="end" and s.penutup.playing and s.kaba.playing,"ending cue over intact music, letter="+str(letter))
		press(KEY_V)
		press(KEY_V)
		game._process(0.1)
		game.close_text()
		check(not s.penutup.playing,"ending never repeats on mute toggle or redraw")

func check_restart():
	press(KEY_V)
	var fresh=load("res://scenes/Main.tscn").instantiate()
	fresh.audio.quiet=false
	fresh.audio.settings_path=settings
	root.add_child(fresh)
	check(fresh.quiet and not fresh.sounds.ranah.playing, "mute survives a new game")
	fresh.free()
	press(KEY_V)
