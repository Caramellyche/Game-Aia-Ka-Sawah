extends RefCounted

# The bridge and the dry ditch keep their progress when the player walks away.
const LENGTHS = [2,3,1]
const TIES = [1,2,0]
var poles = [1,2,3]
var fitted := 0
var knots := 0
var choice := 0
var hint := ""

const WIDTH = 6
const HEIGHT = 4
const ROCKS = [0,5,6,9,14,19,21]
const POSTS = [7,3,16]
const TANK = 11
var path = [12]
var cursor := 12
var stroke := 0.0

func fit(key) -> String:
	hint=""
	var tying=fitted==3
	var count=3 if tying else poles.size()
	if key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		choice=posmod(choice+(1 if key in [KEY_RIGHT,KEY_D] else -1),count)
	elif key in [KEY_SPACE,KEY_E]:
		if tying:
			if choice!=TIES[knots]:
				hint="Ikuti arah tali pada contoh Mak."
			else:
				knots+=1
				return "done" if knots==3 else "anyaman"
		elif poles[choice]!=LENGTHS[fitted]:
			hint="Terlalu pendek." if poles[choice]<LENGTHS[fitted] else "Terlalu panjang."
		else:
			poles.remove_at(choice)
			fitted+=1
			choice=0
			return "ketuk"
	return "tap"

func cell(index:int) -> Vector2i:
	return Vector2i(index%WIDTH,floori(float(index)/WIDTH))

func posts_reached() -> int:
	for i in POSTS.size():
		if not path.has(POSTS[i]):return i
	return POSTS.size()

func dig(key) -> String:
	hint=""
	var point=cell(cursor)
	match key:
		KEY_W,KEY_UP:point.y-=1
		KEY_S,KEY_DOWN:point.y+=1
		KEY_A,KEY_LEFT:point.x-=1
		KEY_D,KEY_RIGHT:point.x+=1
		KEY_BACKSPACE:
			if path.size()>1:path.pop_back()
			cursor=path.back()
			stroke=0.0
			return "tap"
		KEY_E,KEY_SPACE:
			var reached=posts_reached()
			if cursor in ROCKS:hint="Tanah berbatu. Cari jalan lain."
			elif cursor in path:hint="Petak ini sudah digali."
			elif (point-cell(path.back())).length_squared()!=1:hint="Gali tepat di samping ujung parit."
			elif cursor in POSTS and POSTS[reached]!=cursor:hint="Ikuti nomor patok secara berurutan."
			elif cursor==TANK and reached<3:hint="Lewati ketiga patok dahulu."
			else:
				path.append(cursor)
				stroke=0.55
				return "done" if cursor==TANK else "cangkul"
			return "tap"
	if Rect2i(0,0,WIDTH,HEIGHT).has_point(point):
		cursor=point.x+point.y*WIDTH
	return "tap"
