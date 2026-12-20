extends RefCounted

const FOOT_CORNERS=[Vector2(-3,-3),Vector2(3,-3),Vector2(-3,3),Vector2(3,3)]

const ROOM={"keluar":Vector2i(10,10),"foto":Vector2i(3,4),"tas":Vector2i(16,8),"surat":Vector2i(16,4)}
const OUT={
	"rumah":Vector2i(26,25),"bibit":Vector2i(19,30),"pintu":Vector2i(44,32),
	"jamil":Vector2i(9,15),"tali":Vector2i(6,16),"bambu1":Vector2i(6,6),
	"bambu2":Vector2i(17,5),"bambu3":Vector2i(31,6),"jembatan":Vector2i(35,6),
	"longsor":Vector2i(47,6),"simpang":Vector2i(24,32),"mak":Vector2i(43,13),
	"temu":Vector2i(38,25),"ranting":Vector2i(43,25),"hilir":Vector2i(33,32),
	"mangga":Vector2i(8,24),"pagar":Vector2i(30,25),"kucing":Vector2i(13,7),
	"teras":Vector2i(26,14),"bangku":Vector2i(12,14),"rangkiang":Vector2i(34,25)
}
const LABELS={
	"rumah":"Masuk rumah","keluar":"Keluar","tas":"Tas Uni","foto":"Foto keluarga","surat":"Tulis surat",
	"bibit":"Bibit Mak","pintu":"Bak di pintu air","jamil":"Pak Jamil","tali":"Tali titian",
	"bambu1":"Bambu jatuh","bambu2":"Bambu jatuh","bambu3":"Bambu jatuh","jembatan":"Titian bambu",
	"longsor":"Parit di hulu","simpang":"Panggil Uni","mak":"Bicara dengan Mak","temu":"Rencana Uni",
	"ranting":"Angkat ranting","hilir":"Bibit bersama","mangga":"Petik mangga","pagar":"Pagar miring",
	"kucing":"Si Belang","teras":"Tempayan","bangku":"Duduk","rangkiang":"Periksa rangkiang"
}
var grid := AStarGrid2D.new()
var layout = JSON.parse_string(FileAccess.get_file_as_string("res://data/world.json"))
var stops: Dictionary

func update(indoors:bool,story):
	grid.region=Rect2i(0,0,20,12) if indoors else Rect2i(0,0,60,38)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	grid.fill_solid_region(grid.region,false)
	stops=ROOM if indoors else OUT
	if indoors:
		grid.fill_solid_region(grid.region,true)
		grid.fill_solid_region(Rect2i(1,4,18,7),false)
		grid.fill_solid_region(Rect2i(1,6,4,4))
		grid.fill_solid_region(Rect2i(15,7,4,1))
		return
	for xy in layout.solid:
		grid.set_point_solid(Vector2i(int(xy[0]),int(xy[1])))
	grid.set_point_solid(OUT.rangkiang+Vector2i.UP)
	grid.set_point_solid(Vector2i(37,6),not story.done("jembatan"))
	grid.set_point_solid(Vector2i(44,19),not story.done("mak"))
	grid.set_point_solid(Vector2i(44,25),not story.done("ranting"))
	for y in range(26,32):grid.set_point_weight_scale(Vector2i(40,y),1.6)

func nearest(pos:Vector2,story,spot:Callable):
	var distance=25.0
	var result=""
	for key in stops:
		if story.done("pamit") and key in ["tas","surat","mangga"]:continue
		if key=="simpang" and story.task()[0]!="simpang":continue
		if key=="temu" and story.done("temu"):continue
		if story.done(key) and (key.begins_with("bambu") or key in ["kucing","ranting","tali","mangga"]):continue
		var d=pos.distance_to(spot.call(key))
		if d<distance:
			distance=d
			result=key
	return result

func valid(cell:Vector2i):
	return grid.region.has_point(cell) and not grid.is_point_solid(cell)

func feet_fit(point:Vector2)->bool:
	# Check the whole footprint so diagonal steps can't clip a blocked corner.
	for offset in FOOT_CORNERS:
		if not valid(cell(point+offset)):return false
	return true

func path(start:Vector2i,goal:Vector2i)->Array[Vector2i]:
	if valid(start) and valid(goal):return grid.get_id_path(start,goal)
	return []

static func center(cell:Vector2i)->Vector2:
	return Vector2(cell)*16+Vector2(8,8)

static func cell(point:Vector2)->Vector2i:
	return Vector2i((point/16).floor())
