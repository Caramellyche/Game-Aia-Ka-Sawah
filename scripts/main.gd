extends Node2D

const QuestManager = preload("res://scripts/quest_manager.gd")
const CompanionAI = preload("res://scripts/companion_ai.gd")
const ChannelBoard = preload("res://scripts/channel_board.gd")
const WaterPanel = preload("res://scripts/water_panel.gd")

@onready var adik: Sprite2D = $Dunia/Adik
@onready var uni: CompanionAI = $Dunia/Uni
@onready var tas: Sprite2D = $Dunia/Tas
@onready var latar: Sprite2D = $Dunia/Latar
@onready var titian: Sprite2D = $Dunia/Titian
@onready var tanda_titian: Label = $Dunia/TandaTitian
@onready var area_air: Node2D = $Dunia/AreaAir
@onready var bak: Sprite2D = $Dunia/AreaAir/Bak
@onready var nampan_warga: Node2D = $Dunia/AreaAir/NampanWarga
@onready var petak_mak: Sprite2D = $Dunia/AreaAir/PetakMak
@onready var kamera: Camera2D = $Kamera
@onready var pesan: Label = $Lapisan/Pesan
@onready var label_tujuan: Label = $Lapisan/Tujuan
@onready var ember: Sprite2D = $Lapisan/Ember
@onready var papan_titian: ChannelBoard = $Lapisan/PapanTitian
@onready var panel_air: WaterPanel = $Lapisan/PanelAir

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
	perbarui_area_air()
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
	perbarui_progres_air()
	pesan.text = "Titian siap. Adik dan Uni bisa menyeberang."

func perbarui_progres_air() -> void:
	perbarui_area_air()
	perbarui_tujuan()

func perbarui_area_air() -> void:
	area_air.visible = not di_rumah and misi.titian_terbuka()
	ember.visible = area_air.visible
	if not area_air.visible:
		return
	bak.texture = preload("res://assets/props/bak_kosong.png") if misi.air_diambil() else preload("res://assets/props/bak_isi.png")
	ember.texture = preload("res://assets/items/jernih.png") if misi.membawa_air() else preload("res://assets/items/kosong.png")
	var gambar_nampan := preload("res://assets/props/basah.png") if misi.nampan_basah() else preload("res://assets/props/kering.png")
	for nampan: Sprite2D in nampan_warga.get_children():
		nampan.texture = gambar_nampan
	petak_mak.texture = preload("res://assets/props/teduh.png") if misi.petak_mak_teduh() else preload("res://assets/props/kering.png")

func interaksi_air() -> void:
	if adik.global_position.distance_to(bak.global_position) <= 28.0:
		if misi.ambil_air():
			perbarui_progres_air()
			pesan.text = "Ember berisi enam gayung. Bawa ke nampan warga."
		else:
			pesan.text = "Bak sudah kosong. Semua sisa air sudah diambil."
	elif adik.global_position.distance_to(nampan_warga.global_position) <= 60.0:
		if misi.membawa_air():
			panel_air.buka()
		elif misi.nampan_basah():
			pesan.text = "Ketiga nampan sudah disiram."
		else:
			pesan.text = "Nampan masih kering. Ambil air di bak dulu."
	elif adik.global_position.distance_to(petak_mak.global_position) <= 25.0:
		if misi.teduhkan_petak_mak():
			perbarui_progres_air()
		if misi.petak_mak_teduh():
			pesan.text = "Daun pisang meneduhkan petak Mak sampai air mengalir lagi."
		else:
			pesan.text = "Petak Mak masih kering. Selesaikan penyiraman nampan warga dulu."
	else:
		pesan.text = "Dekati bak air, nampan warga, atau petak Mak."

func _process(delta: float) -> void:
	if papan_titian.visible or panel_air.visible:
		return
	var arah := Vector2.ZERO
	arah.x = int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A))
	arah.y = int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	var sprint := Input.is_key_pressed(KEY_SHIFT) and not misi.membawa_air()
	var cepat := 91.0 if sprint else 55.0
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
	if panel_air.visible:
		if panel_air.tekan(event.keycode) and misi.siram_nampan():
			perbarui_progres_air()
			pesan.text = "Nampan warga sudah basah. Tengok petak Mak yang masih kering."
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
		if misi.membawa_air():
			pesan.text = "Siram nampan warga dulu sebelum masuk rumah."
		else:
			pindah(true)
	elif not di_rumah and adik.position.distance_to(TEPI_TITIAN) <= 25.0:
		if misi.titian_terbuka():
			pesan.text = "Titian sudah siap dilewati."
		else:
			papan_titian.buka()
	elif area_air.visible:
		interaksi_air()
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
