extends RefCounted

const CREW=preload("res://assets/actors/warga.png")
const UNI=preload("res://assets/actors/Uni/idle.png")
const REED=Color("c69743")
const SHADE=Color("755037")

static func draw_board(h,g):
	var bridge=g.panel=="titian"
	h.panel(54,40,852,528)
	h.text("Titian bambu" if bridge else "Gotong royong di hulu",96,99,28,h.AMBER)
	if not g.finishing_puzzle():h.text("Esc   Kembali",736,96,16,h.MUTED)
	h.rect(96,120,768,2,h.WOOD)
	h.rect(96,493,768,2,h.WOOD)
	var w=g.work
	if bridge:draw_bridge(h,w,g.time)
	else:draw_ditch(h,w,g.time)
	if g.finishing_puzzle():
		h.mid("Titian sudah kokoh!" if bridge else "Parit tersambung ke bak!",480,535,21,h.MINT)
	elif bridge:h.mid("A / D    Pilih        E / Spasi    "+("Ikat tali" if w.fitted==3 else "Pasang bambu"),480,535,17)
	else:h.mid("WASD / Panah   Pilih       E / Spasi   Gali       Backspace   Urungkan",480,535,17)

static func bamboo(h,x,y,length,unit):
	var width=unit*length
	h.rect(x-2,y-2,width+4,26,h.INK)
	h.rect(x,y,width,22,SHADE)
	h.rect(x,y,width,17,REED)
	h.rect(x,y+3,width,5,Color("ffe292"))
	for i in length+1:
		var joint=x+unit*i-2
		h.rect(joint-2,y-2,7,25,SHADE)
		h.rect(joint,y-2,4,21,Color("ffcc66"))
		h.rect(joint,y+1,4,4,h.PAPER)

static func tie(h,x,y,kind):
	for i in 2:
		var slope=[[-1,-1],[1,-1],[1,1]][kind][i]
		var shift=0 if kind==1 else i*12-6
		var a=Vector2(x+shift-10*slope,y-14)
		var b=Vector2(x+shift+10*slope,y+14)
		h.draw_line(a,b,h.INK,9)
		h.draw_line(a,b,Color("e77442"),6)
		h.draw_line(a,b,h.PAPER,2)

static func draw_bridge(h,w,t):
	var tying=w.fitted==3
	h.rect(102,147,410,269,h.INK)
	h.rect(109,154,396,255,Color("27535a"))
	for i in 28:
		h.rect(116+i*47%350,159+int(t*22+i*43)%242,8+i%4*6,3,Color("407780"))
	for i in 3:
		var y=205+i*66
		var size=w.LENGTHS[i]
		var x=440-size*86
		h.rect(x-12,y-15,size*86+24,53,Color("503333"))
		for k in size:
			h.rect(x+k*86+3,y,78,22,h.INK)
			h.rect(x+k*86+6,y+4,72,14,SHADE)
		if i<w.fitted:bamboo(h,x,y,size,86)
		if i<w.knots:tie(h,401,y+10,w.TIES[i])
		if i==(w.knots if tying else w.fitted):
			h.draw_rect(Rect2(x-12,y-15,size*86+24,53),h.AMBER,false,3)
			h.diamond(x-25,y+11,7,h.AMBER)
	h.draw_texture_rect_region(UNI,Rect2(425,237,96,120),Rect2(32*int(t*3)%128,120,32,40))
	h.text("Contoh Mak" if tying else "Susun tiga batang",551,176,21,h.AMBER)
	h.para("Samakan arah lilitan tali dengan contoh dari atas ke bawah." if tying else "Uni memegang ujung kanan. Cocokkan jumlah ruas bambu dengan kotak pada tiap dudukan.",551,210,302,17)
	if tying:
		for i in 3:
			h.rect(551+i*99,288,88,54,h.MINT if i<w.knots else (h.AMBER if i==w.knots else h.WOOD))
			h.rect(554+i*99,291,82,48,SHADE)
			tie(h,595+i*99,315,w.TIES[i])
	var options=3 if tying else w.poles.size()
	for i in options:
		var x=551+i*99
		h.rect(x,362,88,57,h.AMBER if w.choice==i else h.WOOD)
		h.rect(x+4,366,80,49,h.INK)
		if tying:tie(h,x+44,391,i)
		else:bamboo(h,x+44-11*w.poles[i],380,w.poles[i],22)
	var progress="Ikatan: %d / 3"%w.knots if tying else "Bambu: %d / 3"%w.fitted
	h.mid(w.hint if w.hint else progress,480,463,18,h.AMBER if w.hint else h.MINT)

static func center(w,index):
	return Vector2(137,186)+Vector2(w.cell(index))*69

static func draw_ditch(h,w,t):
	for i in w.WIDTH*w.HEIGHT:
		var p=center(w,i)
		h.rect(p.x-34,p.y-34,68,68,h.INK)
		h.rect(p.x-31,p.y-31,62,62,Color("ad6944") if i==w.cursor else Color("83513b"))
		for j in 6:
			h.rect(p.x-27+(i*11+j*23)%51,p.y-24+(i*9+j*17)%49,5,3,Color("683f36"))
		if i in w.ROCKS:
			for offset in [Vector2(-9,4),Vector2(10,-5)]:
				var a=p+offset
				h.rect(a.x-13,a.y-9,26,24,h.INK)
				h.rect(a.x-11,a.y-12,22,21,Color("786573"))
				h.rect(a.x-7,a.y-12,14,7,Color("b19991"))
	for i in range(1,w.path.size()):
		var a=center(w,w.path[i-1])
		var b=center(w,w.path[i])
		h.draw_line(a,b,Color("c58750"),30)
		h.draw_line(a,b,h.INK,21)
		h.draw_line(a,b,Color("52332b"),10)
	for i in w.POSTS.size():
		var p=center(w,w.POSTS[i])
		h.rect(p.x-3,p.y-20,6,41,h.INK)
		h.rect(p.x-1,p.y-20,3,39,h.PAPER)
		h.rect(p.x-14,p.y-23,28,26,h.MINT if i<w.posts_reached() else h.AMBER)
		h.mid(str(i+1),p.x,p.y-3,18,h.INK)
	for i in [12,w.TANK]:
		var p=center(w,i)
		h.rect(p.x-27,p.y-14,54,28,h.INK)
		h.mid("HULU" if i==12 else "BAK",p.x,p.y+6,15,h.MINT)
	h.draw_rect(Rect2(center(w,w.cursor)-Vector2(31,31),Vector2(62,62)),h.AMBER,false,4)
	h.diamond(center(w,w.path.back()).x,center(w,w.path.back()).y+21,6,h.MINT)
	h.text("Patok   %d / 3"%w.posts_reached(),555,177,21,h.AMBER)
	h.para("Mulai dari HULU. Gali satu petak ke atas, bawah, kiri atau kanan. Lewati patok 1, 2, 3 lalu capai BAK.",555,213,300,17)
	h.para("Berlian hijau menandai ujung parit. Hindari batu.",555,324,295,16,h.MUTED)
	for i in 3:
		var frame=int((0.55-w.stroke)*10) if w.stroke>0 else 0
		if w.path.back()==w.TANK:frame=int(t*8)%6
		var row=6*i+(5 if w.path.back()==w.TANK else 4)
		h.draw_texture_rect_region(CREW,Rect2(526+i*96,366,128,96),Rect2(frame*64,row*48,64,48))
	h.mid(w.hint,480,472,17,h.AMBER)
