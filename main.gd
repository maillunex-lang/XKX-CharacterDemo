extends Node3D
var hero: Node3D
var pivot: Node3D
var player: AnimationPlayer
var camera: Camera3D
var label: Label
var distance := 2.0
var zoom := 1.0
var touches := {}
var names := {"idle":"Ожидание","walk":"Ходьба","run":"Бег","attack00":"Атака 1","attack01":"Атака 2","attack02":"Атака 3","jineng01":"Умение","die":"Смерть"}
func _ready():
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#283445")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.9
	add_child(env)
	var light := DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-45,-35,0)
	pivot = Node3D.new()
	add_child(pivot)
	hero = preload("res://assets/emei_001.glb").instantiate()
	pivot.add_child(hero)
	player = hero.find_child("AnimationPlayer",true,false) as AnimationPlayer
	var bounds := AABB()
	var first := true
	for n in hero.find_children("*","MeshInstance3D",true,false):
		var b: AABB = n.global_transform * n.get_aabb()
		bounds = b if first else bounds.merge(b)
		first = false
	var h := maxf(bounds.size.y,0.1)
	hero.position -= bounds.get_center()
	camera = Camera3D.new()
	add_child(camera)
	camera.fov = 40
	distance = h / (2.0 * tan(deg_to_rad(20.0)) * 0.70)
	update_camera()
	camera.current = true
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := VBoxContainer.new()
	ui.add_child(panel)
	panel.position = Vector2(16,16)
	label = Label.new()
	label.add_theme_font_size_override("font_size",24)
	panel.add_child(label)
	for clip in names:
		var b := Button.new()
		b.text = names[clip]
		b.custom_minimum_size = Vector2(150,48)
		b.add_theme_font_size_override("font_size",20)
		panel.add_child(b)
		b.pressed.connect(play_clip.bind(clip))
	var zoom_bar := HBoxContainer.new()
	panel.add_child(zoom_bar)
	for factor in [0.8,1.25]:
		var b := Button.new()
		b.text = "+" if factor > 1 else "−"
		b.custom_minimum_size = Vector2(70,48)
		zoom_bar.add_child(b)
		b.pressed.connect(change_zoom.bind(factor))
	if player:
		print("CLIPS: ",player.get_animation_list())
		play_clip("idle")
func play_clip(clip: String):
	if not player or not player.has_animation(clip): return
	player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	player.play(clip)
	label.text = names[clip]
func update_camera():
	camera.position = Vector3(0,0,distance/zoom)
	camera.look_at(Vector3.ZERO)
func change_zoom(factor: float):
	zoom = clampf(zoom*factor,0.6,2.0)
	update_camera()
func _unhandled_input(event):
	if event is InputEventScreenTouch:
		if event.pressed: touches[event.index] = event.position
		else: touches.erase(event.index)
	elif event is InputEventScreenDrag:
		if touches.size() == 2 and touches.has(event.index):
			var other: int = touches.keys()[0] if touches.keys()[0] != event.index else touches.keys()[1]
			var old: float = touches[event.index].distance_to(touches[other])
			var now: float = event.position.distance_to(touches[other])
			if old > 1: change_zoom(now/old)
		else: pivot.rotate_y(event.relative.x*0.01)
		touches[event.index] = event.position
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		pivot.rotate_y(event.relative.x*0.01)
