extends Control

const Channels = preload("res://scripts/channels.gd")
const UKURAN_PANEL := Vector2(440, 326)
const SISI_KEPING := 52.0
const DASAR := Color("#30241a")
const KEPING := Color("#513b29")
const BINGKAI := Color("#9b784e")
const PILIHAN := Color("#fce5a8")
const TALI := Color("#bd9871")
const TERHUBUNG := Color("#ffca68")

var _papan := Channels.new()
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
		KEY_W, KEY_UP:
			_papan.geser(Vector2i.UP)
		KEY_D, KEY_RIGHT:
			_papan.geser(Vector2i.RIGHT)
		KEY_S, KEY_DOWN:
			_papan.geser(Vector2i.DOWN)
		KEY_A, KEY_LEFT:
			_papan.geser(Vector2i.LEFT)
		KEY_E, KEY_SPACE:
			_papan.turn()
			_gagal_periksa = false
		KEY_ENTER, KEY_KP_ENTER:
			if _papan.connected():
				hide()
				return true
			_gagal_periksa = true
	queue_redraw()
	return false

func _draw() -> void:
	var panel := (size - UKURAN_PANEL) * 0.5
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.09, 0.07, 0.04, 0.65))
	draw_rect(Rect2(panel, UKURAN_PANEL), DASAR)
	draw_rect(Rect2(panel, UKURAN_PANEL), BINGKAI, false, 2.0)
	draw_string(font, panel + Vector2(0, 35), "Simpul Titian", HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 24, PILIHAN)
	draw_string(font, panel + Vector2(0, 57), "Sambungkan tali antara kedua tiang.", HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 15, PILIHAN)

	var ukuran_papan := Vector2(Channels.UKURAN) * SISI_KEPING
	var sudut := panel + Vector2((UKURAN_PANEL.x - ukuran_papan.x) * 0.5, 72.0)
	for y in range(Channels.UKURAN.y):
		for x in range(Channels.UKURAN.x):
			var sel := Vector2i(x, y)
			_gambar_keping(sel, sudut + (Vector2(sel) + Vector2(0.5, 0.5)) * SISI_KEPING)

	var masuk := sudut + Vector2(0, (Channels.MASUK.y + 0.5) * SISI_KEPING)
	var keluar := sudut + Vector2(ukuran_papan.x, (Channels.KELUAR.y + 0.5) * SISI_KEPING)
	draw_line(masuk - Vector2(24, 0), masuk, TERHUBUNG, 6.0)
	draw_line(keluar, keluar + Vector2(24, 0), TERHUBUNG if _papan.connected() else TALI, 6.0)
	draw_string(font, masuk + Vector2(-85, 5), "Masuk", HORIZONTAL_ALIGNMENT_CENTER, 56, 14, PILIHAN)
	draw_string(font, keluar + Vector2(29, 5), "Keluar", HORIZONTAL_ALIGNMENT_CENTER, 56, 14, PILIHAN)

	var status := "Bagian tali yang terhubung dari kiri menyala."
	if _papan.connected():
		status = "Tersambung! Tekan Enter untuk mengikat titian."
	elif _gagal_periksa:
		status = "Ujungnya belum tersambung. Coba putar keping lagi."
	draw_string(font, panel + Vector2(0, 256), status, HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 15, TERHUBUNG)
	draw_string(font, panel + Vector2(0, 285), "WASD / Panah: Pilih    E / Spasi: Putar", HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 14, PILIHAN)
	draw_string(font, panel + Vector2(0, 306), "Enter: Periksa    Esc: Kembali", HORIZONTAL_ALIGNMENT_CENTER, UKURAN_PANEL.x, 14, PILIHAN)

func _gambar_keping(sel: Vector2i, pusat: Vector2) -> void:
	var ukuran := Vector2.ONE * (SISI_KEPING - 2.0)
	var kotak := Rect2(pusat - ukuran * 0.5, ukuran)
	draw_rect(kotak, KEPING)
	draw_rect(kotak, PILIHAN if sel == _papan.pilihan else BINGKAI, false, 2.0)
	var warna := TERHUBUNG if sel in _papan.jalur else TALI
	var sambungan := _papan.sambungan(sel)
	for sisi in Channels.LANGKAH:
		if (sambungan & sisi) != 0:
			var ujung := pusat + Vector2(Channels.LANGKAH[sisi]) * SISI_KEPING * 0.5
			draw_line(pusat, ujung, warna, 6.0)
	draw_circle(pusat, 4.0, warna)
