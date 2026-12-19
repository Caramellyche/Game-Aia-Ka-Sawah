extends Control

const KEBUTUHAN: Array[int] = [1, 3, 2]
const NAMA_NAMPAN := ["Nur", "Jamil", "Sari"]
const KAPASITAS := 6
const UKURAN_PANEL := Vector2(510, 320)
const UKURAN_NAMPAN := Vector2(140, 125)
const DASAR := Color("#30241a")
const TANAH := Color("#513b29")
const BINGKAI := Color("#9b784e")
const TULISAN := Color("#fce5a8")
const AIR := Color("#89dce2")

var _gayung: Array[int] = [0, 0, 0]
var _pilihan := 0
var _gagal_periksa := false

func buka() -> void:
	_gagal_periksa = false
	show()
	queue_redraw()

func tekan(tombol: Key) -> bool:
	match tombol:
		KEY_ESCAPE:
			hide()
			return false
		KEY_A, KEY_LEFT:
			_pilihan = maxi(_pilihan - 1, 0)
		KEY_D, KEY_RIGHT:
			_pilihan = mini(_pilihan + 1, NAMA_NAMPAN.size() - 1)
		KEY_W, KEY_UP:
			if _sisa_air() > 0:
				_gayung[_pilihan] += 1
				_gagal_periksa = false
		KEY_S, KEY_DOWN:
			if _gayung[_pilihan] > 0:
				_gayung[_pilihan] -= 1
				_gagal_periksa = false
		KEY_ENTER, KEY_KP_ENTER:
			if _gayung == KEBUTUHAN:
				hide()
				return true
			_gagal_periksa = true
	queue_redraw()
	return false

func _sisa_air() -> int:
	var sisa := KAPASITAS
	for jumlah in _gayung:
		sisa -= jumlah
	return sisa

func _draw() -> void:
	var panel := (size - UKURAN_PANEL) * 0.5
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.07, 0.04, 0.65))
	draw_rect(Rect2(panel, UKURAN_PANEL), DASAR)
	draw_rect(Rect2(panel, UKURAN_PANEL), BINGKAI, false, 2.0)
	draw_string(font, panel + Vector2(0, 36), "Satu Ember Terakhir", HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 24, TULISAN)
	draw_string(font, panel + Vector2(0, 62), "Sisa ember: %d gayung" % _sisa_air(), HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 16, AIR)

	for indeks in range(NAMA_NAMPAN.size()):
		_gambar_nampan(font, panel + Vector2(33 + indeks * 152, 88), indeks)

	var petunjuk := "Satu gayung untuk tiap baris yang kering."
	if _gagal_periksa:
		petunjuk = "Pembagiannya belum pas. Cocokkan tiap nampan."
	draw_string(font, panel + Vector2(0, 242), petunjuk, HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 16, AIR)
	draw_string(font, panel + Vector2(0, 274), "A/D: Pilih nampan    W/S: Atur gayung", HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 14, TULISAN)
	draw_string(font, panel + Vector2(0, 296), "Enter: Siram    Esc: Kembali", HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 14, TULISAN)

func _gambar_nampan(font: Font, sudut: Vector2, indeks: int) -> void:
	var kotak := Rect2(sudut, UKURAN_NAMPAN)
	draw_rect(kotak, TANAH)
	draw_rect(kotak, TULISAN if indeks == _pilihan else BINGKAI, false, 2.0)
	var baris_kering := KEBUTUHAN[indeks]
	draw_string(font, sudut + Vector2(0, 29), NAMA_NAMPAN[indeks], HORIZONTAL_ALIGNMENT_CENTER, UKURAN_NAMPAN.x, 18, TULISAN)
	draw_string(font, sudut + Vector2(0, 52), "%d baris kering" % baris_kering, HORIZONTAL_ALIGNMENT_CENTER, UKURAN_NAMPAN.x, 13, TULISAN)
	for baris in range(baris_kering):
		var x := (UKURAN_NAMPAN.x - (baris_kering * 28 - 4)) * 0.5 + baris * 28
		var warna := AIR if baris < _gayung[indeks] else BINGKAI
		draw_rect(Rect2(sudut + Vector2(x, 65), Vector2(24, 11)), warna)
	draw_string(font, sudut + Vector2(0, 105), "%d gayung" % _gayung[indeks], HORIZONTAL_ALIGNMENT_CENTER, UKURAN_NAMPAN.x, 16, AIR)
