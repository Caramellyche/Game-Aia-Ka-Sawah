extends Node2D

const QuestManager = preload("res://scripts/quest_manager.gd")
const CompanionAI = preload("res://scripts/companion_ai.gd")
const ChannelBoard = preload("res://scripts/channel_board.gd")

@onready var adik: Sprite2D = $Dunia/Adik
@onready var uni: CompanionAI = $Dunia/Uni
@onready var tas: Sprite2D = $Dunia/Tas
@onready var latar: Sprite2D = $Dunia/Latar
@onready var titian: Sprite2D = $Dunia/Titian
@onready var tanda_titian: Label = $Dunia/TandaTitian
@onready var kamera: Camera2D = $Kamera
@onready var pesan: Label = $Lapisan/Pesan
@onready var label_tujuan: Label = $Lapisan/Tujuan
@onready var papan_titian: ChannelBoard = $Lapisan/PapanTitian

var di_rumah := true
var misi := QuestManager.new()
const PINTU_DALAM := Vector2(168, 168)
const PINTU_LUAR := Vector2(424, 408)
const TEPI_TITIAN := Vector2(568, 104)
const SUNGAI_UTARA := Rect2(584, 20, 32, 284)
const JALUR_TITIAN := Rect2(584, 96, 32, 16)

func _ready() -> void:
	pindah(true)
	perbarui_tujuan()

func perbarui_tujuan() -> void:
	label_tujuan.text = misi.tujuan_aktif()
	print(label_tujuan.text)

func pindah(masuk: bool) -> void:
	di_rumah = masuk
	uni.tampilkan(not masuk)
	perbarui_titian()
	tas.visible = masuk
	tas.position = Vector2(264, 136)
	if masuk:
		latar.texture = preload("res://assets/map/room.png")
		adik.position = Vector2(160, 136)
		kamera.position = Vector2(160, 96)
		pesan.text = "E: tas di kanan. Pintu keluar di tengah bawah."
	else:
		latar.texture = preload("res://assets/map/world.png")
		adik.position = PINTU_LUAR
		kamera.position = adik.position
		pesan.text = "Di luar. Tekan E di titik ini untuk masuk lagi."

func perbarui_titian() -> void:
	var terbuka := misi.titian_terbuka()
	titian.visible = not di_rumah and terbuka
	tanda_titian.visible = not di_rumah and not terbuka

func ikat_titian() -> void:
	misi.tandai("titian")
	perbarui_titian()
	uni.seberangi_titian()
	pesan.text = "Titian siap. Adik dan Uni bisa menyeberang."

func _process(delta: float) -> void:
	if papan_titian.visible:
		return
	var arah := Vector2.ZERO
	arah.x = int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	arah.y = int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	var cepat := 91.0 if Input.is_key_pressed(KEY_SHIFT) else 55.0
	var tujuan := adik.position + arah.normalized() * cepat * delta
	if di_rumah and Rect2(16, 94, 64, 66).has_point(tujuan):
		tujuan = adik.position
	if di_rumah:
		adik.position = tujuan.clamp(Vector2(20, 74), Vector2(300, 168))
	else:
		tujuan = tujuan.clamp(Vector2(16, 20), Vector2(944, 588))
		var lewat_titian := misi.titian_terbuka() and JALUR_TITIAN.has_point(tujuan)
		if not SUNGAI_UTARA.has_point(tujuan) or lewat_titian:
			adik.position = tujuan
		kamera.position = adik.position.clamp(Vector2(240, 152), Vector2(720, 456))
	gerakkan_kaki(arah, delta)

func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	if not event.pressed or event.echo:
		return
	if papan_titian.visible:
		if papan_titian.tekan(event.keycode):
			ikat_titian()
		return
	if event.keycode != KEY_E:
		return
	if di_rumah and adik.position.distance_to(tas.position) <= 25.0:
		if misi.berkemas():
			perbarui_tujuan()
		pesan.text = "Uni: Tas sudah siap. Ayo ke pintu di tengah bawah."
	elif di_rumah and adik.position.distance_to(PINTU_DALAM) <= 25.0:
		if misi.boleh_keluar():
			pindah(false)
			if misi.tandai("keluar"):
				perbarui_tujuan()
		else:
			pesan.text = "Bantu Uni berkemas dulu di sebelah kanan."
	elif not di_rumah and adik.position.distance_to(PINTU_LUAR) <= 25.0:
		pindah(true)
	elif not di_rumah and adik.position.distance_to(TEPI_TITIAN) <= 25.0:
		if misi.titian_terbuka():
			pesan.text = "Titian sudah siap dilewati."
		else:
			papan_titian.buka()
	else:
		pesan.text = "Dekati tas atau pintu, lalu tekan E."

var waktu_pose := 0.0
var wajah := 0

func gerakkan_kaki(arah: Vector2, delta: float) -> void:
	var jalan := arah != Vector2.ZERO
	if arah.x != 0:
		wajah = 1 if arah.x > 0 else 3
	elif arah.y != 0:
		wajah = 0 if arah.y > 0 else 2
	var kolom := 6 if jalan else 4
	if adik.hframes != kolom:
		waktu_pose = 0.0
		adik.frame = 0
		if jalan:
			adik.texture = preload("res://assets/actors/adik/walk.png")
		else:
			adik.texture = preload("res://assets/actors/adik/idle.png")
		adik.hframes = kolom
	waktu_pose += delta
	var fps := 9.0 if jalan else 3.0
	adik.frame_coords = Vector2i(int(waktu_pose * fps) % kolom, wajah)
