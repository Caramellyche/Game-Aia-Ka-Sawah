extends RefCounted

# Clockwise port bits: north 1, east 2, south 4, west 8.
const BOARDS=[
	[0,11,[5,3,10,6, 5,9,12,3, 12,5,6,5]],
	[4,7,[9,3,6,5, 6,10,9,5, 10,6,3,9]],
	[8,11,[12,5,3,6, 6,3,10,9, 5,6,9,5]],
	[0,3,[3,12,3,9, 10,10,10,10, 12,6,9,3]]
]
const TITLES=["Parit keluarga","Simpul titian","Jalur di tepi longsor","Aia ka sawah"]
const NOTES=[
	"Ikuti parit pada denah Mak. Cari sambungan dari hulu ke tempat bibit keluarga.",
	"Hubungkan tali dari tiang kiri ke tiang kanan untuk mengikat tiga batang bambu.",
	"Warga sudah menggali parit baru. Sambung jalurnya ke bak lewat sisi tebing yang aman.",
	"Alirkan air bersih melintasi semua petak, sampai ke persemaian terakhir."
]
const EXITS=["BIBIT","TIANG","BAK","BIBIT"]
var cursor=0
var stage=-1
var tiles=[]
var wet=[]

func begin(index):
	if index==stage:return
	stage=index
	cursor=BOARDS[index][0]
	tiles=BOARDS[index][2].duplicate()
	trace()

func turn():
	var v=tiles[cursor]
	tiles[cursor]=((v<<1)&15)|(v>>3)
	trace()

func trace():
	wet.clear()
	var pos=BOARDS[stage][0]
	var inlet=8
	while pos>=0 and pos<12 and not wet.has(pos) and (tiles[pos]&inlet)!=0:
		wet.append(pos)
		var outlet=tiles[pos]^inlet
		if (pos%4==3 and outlet==2) or (pos%4==0 and outlet==8):break
		pos+={1:-4,2:1,4:4,8:-1}[outlet]
		inlet={1:4,2:8,4:1,8:2}[outlet]

func connected():
	var end=BOARDS[stage][1]
	return not wet.is_empty() and wet.back()==end and (tiles[end]&2)!=0 and (stage!=3 or wet.size()==12)
