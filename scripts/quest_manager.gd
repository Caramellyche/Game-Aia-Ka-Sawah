extends RefCounted

const CHAPTERS=["Besok Uni Berangkat","Dua Petak yang Kering","Air yang Tersisa","Di Persimpangan","Sehabis Uni Berangkat"]
# Flag, chapter, journal entry, hint, optional interaction point.
const TASKS=[
	["tas",0,"Bantu Uni berkemas","Dekati tas di atas peti sebelah kanan. Tekan E untuk melipat baju."],
	["keluar",0,"Turun ke sawah","Keluar lewat tangga di selatan. Bawa ember dari rumah."],
	["bibit",1,"Periksa bibit Mak","Belok kiri, lalu turun lewat celah pagar. Telusuri parit keluarga pada denah."],
	["hilir",1,"Lihat persemaian bersama","Di ujung pematang, belok ke timur. Periksa nama pada tiga nampan."],
	["jamil",1,"Temui Pak Jamil","Ke rumah beratap merah di barat laut. Tanya soal bibit bertanda namanya."],
	["tali",2,"Ambil tali dan alat kerja","Di samping jemuran dekat rumah Pak Jamil ada gulungan tali dan sekop."],
	["bambu",2,"Cari tiga bambu jatuh","Susuri rumpun di utara. Pakai batang yang sudah jatuh agar akarnya tetap menahan tanah."],
	["jembatan",2,"Perbaiki titian bambu","Di timur laut, ikat bambu dengan tali. Bawa sekop menyeberang."],
	["longsor",2,"Lihat saluran yang tertimbun","Seberangi titian dan periksa tepi saluran dari sisi yang aman."],
	["mak",2,"Antarkan sekop ke Mak","Temui Mak di sisi selatan longsoran. Cari tahu kapan air bisa mengalir."],
	["temu",3,"Cari jalan ke bak cadangan","Pulang lewat jembatan selatan. Temui Uni dekat papan di timur rumah."],
	["ranting",3,"Bersihkan tikungan","Angkat ranting di arah timur. Garis emas menunjukkan jalan yang dipilih Uni."],
	["pintu",3,"Ambil sisa air di bak","Susul Uni ke bak kecil di samping pintu air, di ujung jalan ke selatan."],
	["simpang",3,"Panggil Uni di persimpangan","Susuri pematang ke kiri, lewati nampan warga. Tekan E di persimpangan."],
	["siram",3,"Bawa ember ke bibit bersama","Kembali ke kanan bersama Uni. Bagi enam gayung sesuai jumlah baris yang kering.","hilir"],
	["kering",3,"Tengok bibit Mak","Di jalan pulang, mampir ke petak keluarga. Periksa apakah bibitnya masih bisa bertahan.","bibit"],
	["pulang",3,"Pulang bersama Uni","Masuk rumah gadang untuk beristirahat. Besok pagi bus Uni berangkat.","rumah"],
	["pamit",4,"Titip pesan sebelum berangkat","Kamu bisa menulis surat di meja kanan. Periksa tas saat siap berpamitan.","tas"],
	["pagi",4,"Antar Uni ke tangga","Keluar lewat pintu selatan. Uni akan berangkat merantau.","keluar"],
	["gotong",4,"Susul Mak dan warga di hulu","Lewat jembatan selatan atau titian bambu. Temui Mak di hulu.","mak"],
	["parit",4,"Sambung parit baru","Periksa jalur di tepi longsoran bersama warga. Sambungkan parit ke bak.","longsor"],
	["mengalir",4,"Buka aliran ke sawah","Turun ke pintu air di tenggara. Hubungkan semua bagian saluran.","pintu"],
	["hilir_pagi",4,"Cek nampan warga","Pastikan air sudah sampai di ketiga nampan bertanda nama.","hilir"],
	["tamat",4,"Kembali ke petak keluarga","Berjalan ke kiri dan periksa bibit yang kalian tinggalkan kemarin.","bibit"]
]
const BONUS={"kembali":"Antar Belang ke Pak Jamil","pagar":"Sangga pagar dengan kayu","mangga":"Petik mangga untuk bekal Uni","foto":"Lihat foto keluarga","surat":"Tulis surat untuk Uni"}
const ITEMS={
	"tas":["Tas kain","Tas selempang jahitan Mak. Muat dua belas macam barang."],
	"kayu":["Kayu","Kayu dari tikungan. Bisa menyangga pagar di timur rumah."],
	"bambu":["Bambu","Batang jatuh untuk memperbaiki titian di hulu."],
	"tali":["Tali titian","Tali kuat dari gudang Pak Jamil untuk menyambung titian."],
	"kosong":["Ember kosong","Pegangan kawatnya dibalut kain agar enak dibawa berdua."],
	"jernih":["Air cadangan","Enam gayung terakhir. Cukup untuk membasahi satu tempat pembibitan."],
	"mangga":["Mangga","Buah matang untuk menemani Uni di perjalanan."],
	"surat":["Surat","Dilimpitkan di antara lipatan baju Uni."],
	"foto":["Foto keluarga","Dua saudara berlomba menanam padi di pematang."],
	"sekop":["Sekop kecil","Titipan Pak Jamil untuk warga yang bekerja bersama Mak di hulu."]
}
var flags={}
var bag={"tas":1}
var reward=""
var talk=[]
var scenes={}

func _init():
	var section=""
	for raw in FileAccess.get_file_as_string("res://data/cerita.txt").split("\n"):
		var line=raw.strip_edges()
		if line.is_empty():continue
		if line.begins_with("["):
			section=line.trim_prefix("[").trim_suffix("]")
			scenes[section]=[]
		else:
			var parts=line.split(": ",true,1)
			var who=parts[0].split("/")
			scenes[section].append([who[0],parts[1],who[1] if who.size()>1 else "normal"])

func tell(section):
	talk.append_array(scenes[section])

func done(key):
	return flags.has(key)

func give(item):
	bag[item]=bag.get(item,0)+1
	reward=item

func bonus_count():
	var count=0
	for key in BONUS:
		if done(key):count+=1
	return count

func task():
	for row in TASKS:
		if not done(row[0]):return row
	return TASKS.back()

func objective():
	var row=task()
	if row[0]=="bambu":
		for k in ["bambu1","bambu2","bambu3"]:
			if not done(k):return k
	return row[4] if row.size()>4 else row[0]

func carrying():
	return done("pintu") and not done("siram")

func say(text):
	talk.append(["Adik",text,"normal"])

func act(key):
	talk.clear()
	reward=""
	if done("tamat"):return
	var next=task()[0]
	if key.begins_with("bambu"):
		if done(key):return
		flags[key]=true
		give("bambu")
		if bag.bambu==3:flags.bambu=true
		tell("batang%d"%bag.bambu)
		return
	if key=="jamil" and done("kucing") and not done("kembali"):
		flags.kembali=true
		tell("kembali")
		if next!="jamil":return
	if key==objective():
		complete(next)
		return
	match key:
		"keluar":
			if not done("tas"):say("Uni masih menunggu di dekat tasnya.")
		"rumah":
			if carrying():say("Embernya berat. Kita selesaikan dulu di pematang.")
		"kucing":
			flags.kucing=true
			tell("kucing")
		"pagar":
			if done("pagar"):say("Kokoh. Kayu bekas itu pas sekali.")
			elif bag.has("kayu"):
				flags.pagar=true
				bag.erase("kayu")
				tell("pagar")
			else:say("Satu batang kayu yang kuat bisa menyangga pagar ini.")
		"mangga","surat","foto":
			if key!="foto" and done("pamit"):
				say("Uni sudah berangkat. Nanti aku kirimi kabar dari sini.")
			elif not done(key):
				give(key)
				flags[key]=true
				tell(key if not done("pagi") else "foto_pagi")
			else:say(ITEMS[key][1])
		"jamil":
			if done("mengalir"):talk.append(["Jamil","Dari sini pun kedengaran airnya. Coba tengok sampai ke petak Mak, Nak.","senang"])
			elif done("pagi"):talk.append(["Jamil","Bapak kuatkan tepi parit ini dulu, ya. Biar tak runtuh lagi kalau hujan.","normal"])
			elif done("siram"):tell("terima")
			elif done("hilir"):say("Pak Jamil menunggu kabar dari hulu.")
			else:tell("awal_jamil")
		"teras":say("Di tempayan tertulis: Siapa pun yang lewat, silakan minum. Air minum di sini tinggal secangkir.")
		"bangku":say("Di bawah bangku ada bekas cakaran. Pasti si Belang.")
		"pintu":
			if done("mengalir"):say("Bak sudah penuh lagi. Airnya terus mengalir ke sawah.")
			elif done("pintu"):say("Bak cadangan kosong. Air baru masuk lagi kalau parit di hulu tersambung.")
			else:say("Bak kecil di sini masih tertutup. Dari saluran utama tak ada air yang masuk.")
		"jembatan":
			if done("jembatan"):say("Titian ini bisa dilewati lagi.")
			else:say("Butuh tali Pak Jamil dan tiga batang bambu jatuh. Sudah ada %d dari 3."%bag.get("bambu",0))
		"bibit":say("Daun bibit Mak menggulung. Tanah di bawahnya nyaris kering.")
		"hilir":say("Tiga papan nama: Nur, Jamil, Sari. Satu tempat pembibitan untuk tiga keluarga.")
		"tas":say("Tas Uni sudah siap. Baju paling atas masih rapi.")
		_:say(task()[3])

func complete(step):
	flags[step]=true
	match step:
		"tas":give("kosong")
		"tali":
			give("tali")
			give("sekop")
		"jembatan":
			bag.erase("bambu")
			bag.erase("tali")
		"mak":bag.erase("sekop")
		"ranting":give("kayu")
		"pintu":
			bag.erase("kosong")
			give("jernih")
		"siram":
			bag.erase("jernih")
			give("kosong")
		"pamit":
			if done("mangga"):tell("bekal")
			if done("surat"):tell("selip")
		"tamat":
			tell("tamat")
			tell("balasan" if done("surat") else "kabar")
			return
	if scenes.has(step):tell(step)

func reply(choice):
	reward=""
	flags.simpang=true
	tell("jawab%d"%choice)
	tell("angkat")
