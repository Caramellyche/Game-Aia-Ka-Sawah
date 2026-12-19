extends Sprite2D

const POSISI_AWAL := Vector2(456, 408)
const TUJUAN := Vector2(552, 408)
const KECEPATAN := 55.0
const RUTE_TITIAN: Array[Vector2] = [Vector2(280, 408), Vector2(280, 104), Vector2(632, 104)]

var _rute: Array[Vector2] = []
var _menyeberangi_titian := false

func _ready() -> void:
	set_process(false)

func tampilkan(muncul: bool) -> void:
	visible = muncul
	if muncul and not _menyeberangi_titian:
		position = POSISI_AWAL
		_rute = [TUJUAN]
	set_process(muncul and not _rute.is_empty())

func seberangi_titian() -> void:
	_menyeberangi_titian = true
	_rute = RUTE_TITIAN.duplicate()
	set_process(visible)

func _process(delta: float) -> void:
	var sasaran := _rute[0]
	position = position.move_toward(sasaran, KECEPATAN * delta)
	if position == sasaran:
		_rute.pop_front()
		if _rute.is_empty():
			set_process(false)
