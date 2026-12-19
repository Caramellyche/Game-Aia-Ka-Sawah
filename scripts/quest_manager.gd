extends RefCounted

var _selesai := {}

func berkemas() -> bool:
	return tandai("tas")

func boleh_keluar() -> bool:
	return _selesai.has("tas")

func titian_terbuka() -> bool:
	return _selesai.has("titian")

func tandai(kunci: String) -> bool:
	if _selesai.has(kunci):
		return false
	_selesai[kunci] = true
	return true

func tujuan_aktif() -> String:
	if not boleh_keluar():
		return "Bantu Uni berkemas"
	if not _selesai.has("keluar"):
		return "Keluar rumah"
	return "Periksa bibit Mak"
