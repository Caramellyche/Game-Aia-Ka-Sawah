extends SceneTree

var failures := 0

func _initialize():
	run.call_deferred()

func check(condition:bool, message:String):
	if not condition:
		failures+=1
		push_error("FAIL: "+message)

func run():
	var game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.gerakkan_kaki(Vector2(-1,-1),1.0/60.0)
	var adik=game.adik
	check(adik.vframes==8,"Adik idle/walk sprite sheet exposes eight directions")
	check(adik.frame_coords.y==6,"W+A faces up-left")
	game.queue_free()
	await process_frame
	print("Diagonal movement failures: ",failures)
	quit(1 if failures else 0)
