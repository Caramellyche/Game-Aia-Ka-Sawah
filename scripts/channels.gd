extends RefCounted

const UKURAN := Vector2i(4, 3)
const AREA_PAPAN := Rect2i(Vector2i.ZERO, UKURAN)
const MASUK := Vector2i(0, 1)
const KELUAR := Vector2i(3, 1)
const ATAS := 1
const KANAN := 2
const BAWAH := 4
const KIRI := 8
const LANGKAH := {ATAS: Vector2i.UP, KANAN: Vector2i.RIGHT, BAWAH: Vector2i.DOWN, KIRI: Vector2i.LEFT}
const LAWAN := {ATAS: BAWAH, KANAN: KIRI, BAWAH: ATAS, KIRI: KANAN}

var pilihan := MASUK
var jalur: Array[Vector2i] = []
var _keping: Array[int] = [9, 3, 6, 5, 6, 10, 9, 5, 10, 6, 3, 9]
var _tersambung := false

func _init() -> void:
	trace()

func geser(arah: Vector2i) -> void:
	pilihan = (pilihan + arah).clamp(Vector2i.ZERO, UKURAN - Vector2i.ONE)

func sambungan(sel: Vector2i) -> int:
	return _keping[sel.y * UKURAN.x + sel.x]

func turn() -> void:
	var nilai := sambungan(pilihan)
	_keping[pilihan.y * UKURAN.x + pilihan.x] = ((nilai << 1) & 15) | (nilai >> 3)
	trace()

func trace() -> void:
	jalur.clear()
	_tersambung = false
	var sel := MASUK
	var dari := KIRI
	while not jalur.has(sel) and (sambungan(sel) & dari) != 0:
		jalur.append(sel)
		var keluar := sambungan(sel) ^ dari
		var berikut: Vector2i = sel + LANGKAH[keluar]
		if not AREA_PAPAN.has_point(berikut):
			_tersambung = sel == KELUAR and keluar == KANAN
			return
		sel = berikut
		dari = LAWAN[keluar]

func connected() -> bool:
	return _tersambung
