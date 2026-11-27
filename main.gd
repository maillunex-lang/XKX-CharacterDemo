extends Node3D
var hero: Node3D
var player: AnimationPlayer
var clips: PackedStringArray
var idx := 0
var label: Label
var camera: Camera3D
func _ready():
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#283445")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	add_child(env)
	var light := DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees = Vector3(-45, -35, 0)
	hero = preload("res://assets/emei_001.glb").instantiate()
	add_child(hero)
	player = hero.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var bounds := AABB()
	for n in hero.find_children("*", "MeshInstance3D", true, false):
		bounds = bounds.merge(n.global_transform * n.get_aabb())
	var h := maxf(bounds.size.y, 0.1)
	hero.position -= bounds.get_center()
	camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0, h * 0.12, h * 2.2)
	camera.look_at(Vector3.ZERO)
	camera.current = true
	var ui := CanvasLayer.new()
	add_child(ui)
	var bar := HBoxContainer.new()
	ui.add_child(bar)
	bar.position = Vector2(20, 20)
	var prev := Button.new()
	prev.text = "Previous"
	bar.add_child(prev)
	prev.pressed.connect(func(): change(-1))
	label = Label.new()
	bar.add_child(label)
	var next := Button.new()
	next.text = "Next animation"
	bar.add_child(next)
	next.pressed.connect(func(): change(1))
	if player:
		clips = player.get_animation_list()
		print("CLIPS: ", clips)
		change(0)
	else:
		label.text = "No animations found"
func change(delta: int):
	if clips.is_empty(): return
	idx = posmod(idx + delta, clips.size())
	var clip := clips[idx]
	player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	player.play(clip)
	label.text = clip
func _unhandled_input(event):
	if event is InputEventScreenDrag:
		hero.rotate_y(event.relative.x * 0.01)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		hero.rotate_y(event.relative.x * 0.01)
