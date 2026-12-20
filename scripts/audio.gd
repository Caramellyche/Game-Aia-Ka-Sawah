extends Node

const MUSIC = ["ranah", "jalan", "karing", "pamit", "malir", "kaba"]
const AMBIENCE = ["angin", "air"]
const BUSES = ["Musik", "Efek", "Karakter"]
const MAX_VOLUME = 150
const VOICES = {
	"Adik": preload("res://assets/audio/voices/Adik.wav"),
	"Uni": preload("res://assets/audio/voices/Uni.wav"),
	"Mak": preload("res://assets/audio/voices/Mak.wav"),
	"Jamil": preload("res://assets/audio/voices/Jamil.wav"),
}
const PITCH = {"Adik": 1.18, "Uni": 1.0, "Mak": 0.85, "Jamil": 0.72}
const LEVELS_DB = {
	"angin": -8, "air": -80, "burung": 0, "tap": -13,
	"langkah": -4, "kayu": -4, "tuang": -4, "blip": -7, "selesai": -8,
	"tetes": -3, "ciprat": -9, "goyang": -6, "ciduk": -8, "gayung": -8,
	"ketuk": -7, "cangkul": -6, "anyaman": -15,
	"teka_teki": -6, "penutup": -7,
	"jangkrik": -16, "bus": -9, "berangkat": -10,
	"isak": -6,
}

var sounds = {}
var settings_path := "user://audio.cfg"
var levels := ConfigFile.new()
# Simulated playthroughs advance many minutes within a single mixer tick.
var quiet := DisplayServer.get_name() == "headless"
var melody := ""
var drip_delay := 1.2
var slosh_delay := 0.0

func _ready():
	quiet = get_tree().get_meta(&"audio_muted", quiet)
	if levels.load(settings_path) != OK:levels.clear()
	for bus in BUSES:
		var value = levels.get_value("volume", bus, 100)
		set_volume(bus, value if value is int else 100)
	for id in MUSIC + LEVELS_DB.keys():
		var sound = AudioStreamPlayer.new()
		if id in MUSIC:
			sound.stream = load("res://assets/audio/music/" + id + ".ogg")
			sound.bus = "Musik"
		elif id == "isak":
			sound.stream = preload("res://assets/audio/voices/isak.ogg")
			sound.bus = "Karakter"
		else:
			var extension = ".ogg" if id in ["teka_teki", "penutup", "jangkrik", "bus", "berangkat"] else ".wav"
			sound.stream = load("res://assets/audio/" + id + extension)
			sound.bus = "Karakter" if id == "blip" else "Efek"
		sound.volume_db = LEVELS_DB.get(id, -80)
		add_child(sound)
		sounds[id] = sound
		if id in MUSIC or id in AMBIENCE:
			sound.finished.connect(_repeat.bind(id))
	# Let the previous syllable decay while the next one starts.
	sounds.blip.max_polyphony = 2
	for id in AMBIENCE:
		play(id)

func volume(bus: String) -> int:
	return levels.get_value("volume", bus, 100)

func set_volume(bus: String, percent: int):
	percent = clampi(percent, 0, MAX_VOLUME)
	levels.set_value("volume", bus, percent)
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_linear(index, maxf(0.001, percent / 100.0))
	AudioServer.set_bus_mute(index, percent == 0)

func adjust_volume(row: int, change: int):
	var bus: String = BUSES[row]
	set_volume(bus, volume(bus) + change)
	if levels.save(settings_path) != OK:
		push_warning("Pengaturan suara tidak dapat disimpan.")
	if bus == "Efek":play("tap")
	if bus == "Karakter":play("blip")

func advance_dialogue(story):
	# Both replies end with Uni holding the bucket. Trigger on line change only.
	if not story.talk.is_empty() and is_same(story.talk[0], story.scenes.angkat.back()):
		if volume("Karakter") > 0:play("isak")
	else:
		play("tap")

func play(id: String, pitch := 1.0):
	if quiet:return
	sounds[id].pitch_scale = pitch
	sounds[id].play()

func _repeat(id: String):
	if id == melody or id in AMBIENCE:
		play(id)

func toggle_mute():
	quiet = not quiet
	get_tree().set_meta(&"audio_muted", quiet)
	for id in sounds:
		var sound = sounds[id]
		if id == melody or id in AMBIENCE:
			sound.stream_paused = quiet
			if not quiet and not sound.playing:
				play(id)
		else:
			sound.stop()

func select_music(story):
	var next := "jalan"
	if story.done("tamat"):next = "kaba"
	elif story.done("mengalir"):next = "malir"
	elif story.done("pagi"):
		# Leave the farewell unscored until the bus is gone.
		if not story.talk.is_empty() and (story.talk[0] in story.scenes.restu or story.talk[0] in story.scenes.pagi):
			next = ""
	elif story.done("pulang"):next = "pamit"
	elif not story.done("keluar"):next = "ranah"
	elif not story.done("jamil") or story.done("pintu"):next = "karing"
	if next == melody:return
	if quiet and melody != "":sounds[melody].stop()
	melody = next
	if melody != "" and not sounds[melody].playing:
		sounds[melody].volume_db = -80
		play(melody)

func night(active:bool):
	if active and not quiet:
		if not sounds.jangkrik.playing:play("jangkrik")
	elif sounds.jangkrik.playing:sounds.jangkrik.stop()

func mix_music(delta: float, story, by_water:=false):
	if quiet:return
	var target := db_to_linear(-18.0 if by_water else -4.0)
	if not story.talk.is_empty():
		target = db_to_linear(-10.0)
		if sounds.isak.playing:
			target = db_to_linear(-18.0)
		elif story.done("tamat") and story.talk[0] == story.scenes.kabar[0]:
			target = db_to_linear(-24.0)
	for id in MUSIC:
		var sound = sounds[id]
		if not sound.playing:continue
		var goal := target if id == melody else 0.0
		var speed := 0.46
		if goal < sound.volume_linear:
			if sounds.isak.playing:speed = 2.3
			elif id == melody:speed = 1.25
		var level := move_toward(sound.volume_linear, goal, delta * speed)
		if level <= 0.0001 and id != melody:
			sound.stop()
		else:
			sound.volume_linear = level

func voice_pitch(line: Array, index: int) -> float:
	var pitch: float = PITCH.get(line[0], 1.0)
	var progress := float(index) / maxi(1, line[1].length() - 1)
	match line[2]:
		"senang":pitch *= 1.09 + 0.05 * progress
		"sedih":pitch *= 0.95 - 0.09 * progress
		"kaget":pitch *= 1.20 if index < 3 else 1.04
		"cemas":pitch *= 1.0 + 0.045 * sin(index * 1.35)
		"serius":return pitch * 0.94
		"bingung":pitch *= 1.0 + 0.1 * progress
		"berpikir":pitch *= 0.96
	return pitch * randf_range(0.975, 1.025)

func speak(line: Array, start: int, end: int):
	if quiet or sounds.isak.playing:return
	# Coalesce simultaneous letters on slow frames to avoid a burst of sound.
	for i in range(start, end):
		var letter: String = line[1][i]
		if letter.to_lower() != letter.to_upper():
			var voice = VOICES.get(line[0], VOICES.Uni)
			if sounds.blip.stream != voice:
				sounds.blip.stream = voice
			play("blip", voice_pitch(line, i))
			return

func step(inside: bool, wet: bool, carrying: bool):
	if wet:
		play("ciprat", randf_range(0.9, 1.12))
	else:
		play("kayu" if inside else "langkah")
	if carrying and slosh_delay <= 0:
		play("goyang", randf_range(0.91, 1.05))
		slosh_delay = randf_range(0.62, 1.04)

func stop_work():
	for id in ["anyaman","cangkul","ketuk"]:sounds[id].stop()

func work(id:String, distance:float, talking:bool):
	if quiet or distance>=180:return
	sounds[id].volume_db=LEVELS_DB[id]-distance*0.12-(7 if talking else 0)
	play(id,randf_range(0.91,1.09))

func water(delta: float, position: Vector2, tank: Vector2, full: bool, flowing: bool, front: float):
	slosh_delay -= delta
	var distance := position.distance_to(tank)
	if full and distance < 105:
		drip_delay -= delta
		if drip_delay <= 0:
			sounds.tetes.volume_db = LEVELS_DB.tetes - distance * 0.15
			play("tetes", randf_range(0.84, 1.18))
			drip_delay = randf_range(2.2, 5.0)
	if not flowing:
		sounds.air.volume_db = -80
		return
	# Follow the two segments of the channel as water reaches the seedlings.
	var near := Vector2(clampf(position.x, front, 710), 550)
	distance = position.distance_to(near)
	if front <= 312:
		near = Vector2(312, clampf(position.y, 480, 550))
		distance = minf(distance, position.distance_to(near))
	sounds.air.volume_db = clampf(12 - distance * 0.21, -80, 10)
