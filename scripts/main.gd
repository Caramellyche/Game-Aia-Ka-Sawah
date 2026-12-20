extends Node2D

@onready var adik: Sprite2D = $Dunia/Adik
@onready var tas: Sprite2D = $Dunia/Tas
@onready var latar: Sprite2D = $Dunia/Latar
@onready var kamera: Camera2D = $Kamera
@onready var pesan: Label = $Lapisan/Pesan

var di_rumah := true
var sudah_berkemas := false
const PINTU_DALAM := Vector2(168, 168)
const PINTU_LUAR := Vector2(424, 408)

func _ready() -> void:
	pindah(true)

func pindah(masuk: bool) -> void:
	di_rumah = masuk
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

func _process(delta: float) -> void:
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
		adik.position = tujuan.clamp(Vector2(16, 20), Vector2(944, 588))
		kamera.position = adik.position.clamp(Vector2(240, 152), Vector2(720, 456))
	gerakkan_kaki(arah, delta)

func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	if not event.pressed or event.echo or event.keycode != KEY_E:
		return
	if di_rumah and adik.position.distance_to(tas.position) <= 25.0:
		sudah_berkemas = true
		pesan.text = "Uni: Tas sudah siap. Ayo ke pintu di tengah bawah."
	elif di_rumah and adik.position.distance_to(PINTU_DALAM) <= 25.0:
		if sudah_berkemas:
			pindah(false)
		else:
			pesan.text = "Bantu Uni berkemas dulu di sebelah kanan."
	elif not di_rumah and adik.position.distance_to(PINTU_LUAR) <= 25.0:
		pindah(true)
	else:
		pesan.text = "Dekati tas atau pintu, lalu tekan E."

var waktu_pose := 0.0
var wajah := 0

func gerakkan_kaki(arah: Vector2, delta: float) -> void:
	var jalan := arah != Vector2.ZERO
	if jalan:
		var octants := [1, 4, 0, 7, 3, 6, 2, 5]
		wajah = octants[posmod(roundi(arah.angle() / (PI / 4.0)), 8)]
	var kolom := 6 if jalan else 4
	if adik.hframes != kolom:
		waktu_pose = 0.0
		adik.frame = 0
		if jalan:
			adik.texture = preload("res://assets/actors/adik/walk.png")
		else:
			adik.texture = preload("res://assets/actors/adik/idle.png")
		adik.hframes = kolom
	adik.vframes = 8
	waktu_pose += delta
	var fps := 9.0 if jalan else 3.0
	adik.frame_coords = Vector2i(int(waktu_pose * fps) % kolom, wajah)
