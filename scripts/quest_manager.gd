extends RefCounted

var _selesai := {}

func berkemas() -> bool:
	return tandai("tas")

func boleh_keluar() -> bool:
	return _selesai.has("tas")

func titian_terbuka() -> bool:
	return _selesai.has("titian")

func air_diambil() -> bool:
	return _selesai.has("ambil_air")

func nampan_basah() -> bool:
	return _selesai.has("siram")

func membawa_air() -> bool:
	return air_diambil() and not nampan_basah()

func petak_mak_teduh() -> bool:
	return _selesai.has("teduh_mak")

func ambil_air() -> bool:
	return titian_terbuka() and tandai("ambil_air")

func siram_nampan() -> bool:
	return membawa_air() and tandai("siram")

func teduhkan_petak_mak() -> bool:
	return nampan_basah() and tandai("teduh_mak")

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
	if titian_terbuka():
		if not air_diambil():
			return "Ambil sisa air di bak"
		if membawa_air():
			return "Siram nampan warga"
		if petak_mak_teduh():
			return "Petak Mak sudah teduh"
	return "Periksa bibit Mak"
