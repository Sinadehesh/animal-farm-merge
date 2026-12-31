extends SceneTree
## Pictures of the shop, video and reminder screens, for checking by eye (needs a display):
## godot --path . --script res://shop_shots.gd -- <folder>
var game
func _initialize(): run.call_deferred()
func shot(name):
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/" + name + ".png")
func run():
	game = load("res://main.tscn").instantiate()
	game.test_mode = true
	root.add_child(game)
	current_scene = game
	for i in 20: await process_frame
	var s = game.s
	s.queue = []
	game.overlay = ""
	s.level = 6
	s.points = 70
	s.jar = 140
	s.offers = {}
	game.sales.tick()
	game.sales.short = 6
	game.open("market", 3)
	await shot("gems")
	game.open("gifts", 2)
	await shot("season")
	game.open("gifts", 0)
	await shot("gifts")
	game.sales._purchased("golden_pass", "t", "o")
	game.open("gifts", 2)
	await shot("season-golden")
	game.open("settings")
	await shot("settings")
	game.upkeep.ask_why = "energy"
	game.open("remind")
	await shot("remind")
	game.open("")
	game.split = true
	s.energy = 0
	var b = game.m.grid()
	game.chosen = b.find_custom(func(x): return x != null and game.m.producer(x))
	game.sales.offer_double("job", {"money": 10})
	game.draw_all()
	await shot("board-energy")
	game.upkeep.show_wall()
	await shot("update")
	quit()
