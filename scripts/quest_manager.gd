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
	["jembatan",2,"Perbaiki titian bambu","Temui Mak di titian timur laut. Ikat bambu bersama Mak dan Uni."],
	["longsor",2,"Lihat saluran yang tertimbun","Ikuti Mak menyeberang. Periksa ujung saluran dari sisi yang aman."],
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
const VOICE_HINTS={
	"tas":["Ka tas Uni di ateh peti sabalah kanan. Takan E untuak malipaik baju.","Pergi ke tas Uni di atas peti sebelah kanan. Tekan E untuk melipat baju."],
	"keluar":["Kalua lewat tanggo di salatan. Jan lupo baok ember dari rumah.","Keluar lewat tangga di selatan. Jangan lupa membawa ember dari rumah."],
	"bibit":["Balok ka kiri, lalu turun lewat celah paga. Ikuik jalua banda sawah Mak manuruik denah.","Belok ke kiri, lalu turun lewat celah pagar. Ikuti jalur saluran sawah Mak sesuai denah."],
	"hilir":["Di ujuang pamatang, balok ka timua. Caliak namo di tigo nampan bibit.","Di ujung pematang, belok ke timur. Lihat nama pada tiga nampan bibit."],
	"jamil":["Ka rumah baatok sirah di barat lauik. Tanyo Pak Jamil soal bibit nan ado namonyo.","Pergi ke rumah beratap merah di barat laut. Tanyakan kepada Pak Jamil soal bibit yang ada namanya."],
	"tali":["Di sampiang jamuran dakek rumah Pak Jamil, ado guluangan tali jo sekop. Ambiak kaduonyo.","Di samping jemuran dekat rumah Pak Jamil ada gulungan tali dan sekop. Ambil keduanya."],
	"bambu":["Ikuik rumpun batuang di utara. Ambiak batang nan lah rabah sajo, supayo akanyo tetap manahan tanah.","Susuri rumpun bambu di utara. Ambil batang yang sudah roboh saja supaya akarnya tetap menahan tanah."],
	"jembatan":["Mak manunggu di titian sabalah timua lauik. Ayolah kito bantu Mak maikek batuang.","Mak menunggu di titian sebelah timur laut. Ayo kita bantu Mak mengikat bambu."],
	"longsor":["Ikuik Mak manyubarang. Caliak ujuang banda dari sabalah nan aman.","Ikuti Mak menyeberang. Lihat ujung saluran dari sisi yang aman."],
	"mak":["Tamui Mak di sabalah selatan longsoran. Tanyo bilo aia dapek malir baliak.","Temui Mak di sisi selatan longsoran. Tanyakan kapan air bisa mengalir kembali."],
	"temu":["Pulang lewat jambatan di salatan. Tamui Uni dakek papan di timua rumah.","Pulang lewat jembatan di selatan. Temui Uni dekat papan di timur rumah."],
	"ranting":["Angkek rantiang nan di arah timur. Ikuik garih ameh nan manunjuakkan jalan Uni.","Angkat ranting yang ada di arah timur. Ikuti garis emas yang menunjukkan jalan Uni."],
	"pintu":["Susua Uni ka bak aia ketek di sampiang pintu aia, di ujuang jalan arah selatan.","Susul Uni ke bak air kecil di samping pintu air, di ujung jalan arah selatan."],
	"simpang":["Ikuik pamatang ka kiri, lewati nampan urang kampuang. Takan E di simpang jalan.","Ikuti pematang ke kiri, lewati nampan warga kampung. Tekan E di persimpangan."],
	"siram":["Baliak ka kanan jo Uni. Bagi anam gayuang aia manuruik banyaknyo barih bibit nan kariang.","Kembali ke kanan bersama Uni. Bagi enam gayung air sesuai jumlah barisan bibit yang kering."],
	"kering":["Di jalan pulang, singgah ka petak Mak. Caliak apo bibitnyo masih dapek batahan.","Di jalan pulang, singgah ke petak Mak. Lihat apakah bibitnya masih bisa bertahan."],
	"pulang":["Pulang ka rumah gadang, istirahaik dulu. Bisuak pagi oto Uni barangkek.","Pulang ke rumah gadang, istirahat dulu. Besok pagi bus Uni berangkat."],
	"pamit":["Kok nio, tulih surek di meja sabalah kanan. Caliak tas Uni kok lah siap bapamitan.","Kalau mau, tulis surat di meja sebelah kanan. Periksa tas Uni kalau sudah siap berpamitan."],
	"pagi":["Kalua lewat pintu salatan, anta Uni ka tanggo. Uni ka barangkek marantau.","Keluar lewat pintu selatan, antar Uni ke tangga. Uni akan berangkat merantau."],
	"gotong":["Susua Mak ka ulu lewat jambatan salatan atau titian batuang.","Susul Mak ke hulu lewat jembatan selatan atau titian bambu."],
	"parit":["Caliak jalua di pinggia longsoran basamo urang kampuang. Sambuangkan banda baru ka bak.","Lihat jalur di tepi longsoran bersama warga kampung. Sambungkan saluran baru ke bak."],
	"mengalir":["Turun ka pintu aia di tanggara. Sambuangkan sadonyo bagian banda.","Turun ke pintu air di tenggara. Sambungkan semua bagian saluran."],
	"hilir_pagi":["Caliak apakah aia lah sampai ka katigo nampan nan ado namonyo.","Lihat apakah air sudah sampai ke ketiga nampan yang ada namanya."],
	"tamat":["Jalan ka kiri, baliak ka petak Mak. Caliak bibit nan ditinggaan patang.","Berjalan ke kiri, kembali ke petak Mak. Lihat bibit yang ditinggalkan kemarin."]
}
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
var answer=0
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
			# Bilingual lines use "Minang | Indonesian"; unpaired lines keep their original format.
			var spoken: PackedStringArray = parts[1].split(" | ", true, 1)
			var entry := [who[0], spoken[0], who[1] if who.size() > 1 else "normal"]
			if spoken.size() > 1:
				entry.append(spoken[1])
			scenes[section].append(entry)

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

func say(text, subtitle := ""):
	var line := ["Adik", text, "normal"]
	if not subtitle.is_empty():line.append(subtitle)
	talk.append(line)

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
			if not done("tas"):say("Uni masih manunggu di dakek tas. Bantu Uni baberes dulu.", "Uni masih menunggu di dekat tas. Bantu Uni berkemas dulu.")
		"rumah":
			if carrying():say("Embernyo barek. Salasaikan dulu urusan di pamatang.", "Embernya berat. Selesaikan dulu urusan di pematang.")
		"kucing":
			flags.kucing=true
			tell("kucing")
		"rangkiang":tell("rangkiang")
		"pagar":
			if done("pagar"):say("Paga lah kokoh baliak. Pas bana kayu tadi.", "Pagar sudah kokoh kembali. Kayu tadi pas sekali.")
			elif bag.has("kayu"):
				flags.pagar=true
				bag.erase("kayu")
				tell("pagar")
			else:say("Kok ado sabatang kayu nan kokoh, dapek dipakai untuak manyangga paga ko.", "Kalau ada sebatang kayu yang kokoh, bisa dipakai untuk menyangga pagar ini.")
		"mangga","surat","foto":
			if key!="foto" and done("pamit"):
				say("Uni lah barangkek. Beko awak kirim kaba dari siko.", "Uni sudah berangkat. Nanti aku kirim kabar dari sini.")
			elif not done(key):
				give(key)
				flags[key]=true
				tell(key if not done("pagi") else "foto_pagi")
			elif key=="foto":
				say("Duo basadaro sadang balomba mananam padi di pamatang.", "Dua bersaudara sedang berlomba menanam padi di pematang.")
			elif key=="mangga":
				say("Mangga nan lah masak. Elok untuak baka Uni di jalan.", "Mangga yang sudah matang. Cocok untuk bekal Uni di jalan.")
			elif key=="surat":
				say("Surek lah disilipkan di salo-salo lipaikan baju Uni.", "Surat sudah diselipkan di sela-sela lipatan baju Uni.")
			else:say(ITEMS[key][1])
		"jamil":
			if done("mengalir"):talk.append(["Jamil","Dari siko pun lah tadanga bunyi aia, Nak. Cubo caliak, lah sampai ka petak Mak atau alun?","senang","Dari sini pun sudah terdengar suara air, Nak. Coba lihat, sudah sampai ke petak Mak atau belum?"])
			elif done("pagi"):talk.append(["Jamil","Bapak kokohkan pinggia banda ko dulu, yo. Bia indak runtuh lai kok ujan turun.","normal","Bapak perkokoh tepi saluran ini dulu, ya. Supaya tidak runtuh lagi kalau hujan turun."])
			elif done("siram"):tell("terima")
			elif done("hilir"):say("Pak Jamil masih manunggu kaba dari ulu.", "Pak Jamil masih menunggu kabar dari hulu.")
			else:tell("awal_jamil")
		"teras":say("Di tempayan ado tulisan, “Sia sajo nan lewat, buliah minum.” Aia minumnyo tingga sacangkia.", "Di tempayan ada tulisan, “Siapa saja yang lewat, boleh minum.” Air minumnya tinggal secangkir.")
		"bangku":say("Di bawah bangku ado bakeh cakaran. Pasti bakeh cakaran si Belang.", "Di bawah bangku ada bekas cakaran. Pasti bekas cakaran si Belang.")
		"pintu":
			if done("mengalir"):say("Baknyo lah panuah baliak. Aia taruih malir ka sawah.", "Baknya sudah penuh kembali. Air terus mengalir ke sawah.")
			elif done("pintu"):say("Bak cadangan lah kosong. Aia baru dapek masuak kok banda di ulu lah tasambuang.", "Bak cadangan sudah kosong. Air baru bisa masuk kalau saluran di hulu sudah tersambung.")
			else:say("Bak ketek ko masih tatuik. Indak ado aia nan masuak dari banda utamo.", "Bak kecil ini masih tertutup. Tidak ada air yang masuk dari saluran utama.")
		"jembatan":
			if done("jembatan"):say("Titian ko lah elok. Lah dapek dilewati baliak.", "Titian ini sudah baik kembali. Sudah bisa dilewati lagi.")
			else:
				var count: int = int(bag.get("bambu", 0))
				say("Paralu tali Pak Jamil jo tigo batang batuang nan lah rabah. Batuang lah takumpua: %d dari 3."%count,
					"Perlu tali Pak Jamil dan tiga batang bambu yang sudah roboh. Bambu terkumpul: %d dari 3."%count)
		"bibit":say("Daun bibit Mak lah mangguluang. Tanah di bawahnyo ampia kariang.", "Daun bibit Mak sudah menggulung. Tanah di bawahnya hampir kering.")
		"hilir":say("Nur, Jamil jo Sari. Ciek tampek pasemaian untuak tigo kaluarga.", "Nur, Jamil, dan Sari. Satu tempat persemaian untuk tiga keluarga.")
		"tas":say("Tas Uni lah siap. Baju paliang ateh masih rapi.", "Tas Uni sudah siap. Baju paling atas masih rapi.")
		_:
			if key=="mak" and not done("jembatan"):tell("tunggu_titian")
			var hint: Array = VOICE_HINTS.get(task()[0], [])
			if hint.size() == 2:say(hint[0], hint[1])
			else:say(task()[3])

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
			tell("pamit")
			if answer==1:tell("bangga")
			return
		"pagi":tell("restu")
		"tamat":
			tell("tamat")
			tell("balasan" if done("surat") else "kabar")
			return
	if scenes.has(step):tell(step)

func reply(choice):
	reward=""
	answer=choice
	flags.simpang=true
	tell("jawab%d"%choice)
	tell("angkat")
