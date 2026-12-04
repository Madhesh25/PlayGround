extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const UIScript = preload("res://scripts/game_ui.gd")

var player: AdventurePlayer
var ui: AdventureUI
var sun: DirectionalLight3D
var world_env: WorldEnvironment
var rain_particles: GPUParticles3D
var elapsed := 0.0
var day_phase := 0.32
var rain := false
var started := false
var paused := false
var fragments := 0
var mission_step := 0
var fragments_nodes: Array[Node3D] = []
var npcs: Array[Dictionary] = []
var car: Node3D
var driving := false
var car_speed := 0.0
var map_open := false
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 93214
	_setup_input()
	_build_environment()
	_build_world()
	_build_player()
	_build_mission()
	_build_vehicle()
	_build_ui()
	load_game(false)
	set_process(true)

func _setup_input() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_forward", KEY_UP)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_back", KEY_DOWN)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("interact", KEY_E)
	_add_key_action("attack", KEY_F)
	_add_key_action("map", KEY_M)
	_add_key_action("menu", KEY_ESCAPE)
	_add_key_action("weather", KEY_R)

func _add_key_action(action: String, key: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#3d7184")
	sky_material.sky_horizon_color = Color("#e9b879")
	sky_material.ground_bottom_color = Color("#1c2927")
	sky_material.ground_horizon_color = Color("#75856f")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#a9b5a5")
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color("#9aa899")
	environment.fog_density = 0.0015
	world_env.environment = environment
	add_child(world_env)
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "Rain"
	rain_particles.amount = 420
	rain_particles.lifetime = 1.8
	rain_particles.emitting = false
	rain_particles.visibility_aabb = AABB(Vector3(-25, -5, -25), Vector3(50, 40, 50))
	var rain_process := ParticleProcessMaterial.new()
	rain_process.direction = Vector3(0.08, -1.0, 0.02)
	rain_process.initial_velocity_min = 19.0
	rain_process.initial_velocity_max = 24.0
	rain_process.gravity = Vector3(0, -5, 0)
	rain_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_process.emission_box_extents = Vector3(22, 12, 22)
	rain_particles.process_material = rain_process
	var rain_streak := BoxMesh.new()
	rain_streak.size = Vector3(0.025, 0.42, 0.025)
	rain_streak.material = _mat("#a9c8d0", 0.25)
	rain_particles.draw_pass_1 = rain_streak
	add_child(rain_particles)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_color = Color("#ffe2b1")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	add_child(sun)

func _build_world() -> void:
	var ground_mat := _mat("#657d5d", 1.0)
	_add_box("ValleyFloor", Vector3(0, -0.65, 0), Vector3(300, 1.3, 300), ground_mat, true)
	_add_box("MainRoad", Vector3(0, 0.015, 0), Vector3(300, 0.04, 12), _mat("#343c3d", 0.95), false)
	_add_box("CrossRoad", Vector3(0, 0.02, 0), Vector3(12, 0.04, 300), _mat("#343c3d", 0.95), false)
	_add_box("VillageRoad", Vector3(-82, 0.025, 0), Vector3(8, 0.045, 120), _mat("#665d4d", 1), false)
	for x in range(-140, 141, 12):
		_add_box("RoadDash", Vector3(x, 0.05, 0), Vector3(5, 0.02, 0.18), _mat("#dfc99b", 0.8), false)
	for z in range(-140, 141, 20):
		_add_box("RoadDash", Vector3(0, 0.055, z), Vector3(0.18, 0.02, 7), _mat("#dfc99b", 0.8), false)
	_build_city()
	_build_forest()
	_build_mountains()
	_build_park()
	_build_signs()

func _build_city() -> void:
	var palette := ["#bd9b78", "#8eaa9b", "#c6b8a1", "#8b9691", "#b67e64", "#aab7a9"]
	var locations := [Vector2(-48, -34), Vector2(-32, -34), Vector2(32, -34), Vector2(48, -34), Vector2(-48, 34), Vector2(-32, 34), Vector2(32, 34), Vector2(48, 34), Vector2(-48, -52), Vector2(48, -52), Vector2(-48, 52), Vector2(48, 52), Vector2(-28, -58), Vector2(28, -58), Vector2(-28, 58), Vector2(28, 58)]
	for i in locations.size():
		var loc: Vector2 = locations[i]
		var height := _rng.randf_range(9.0, 20.0) if i < 12 else _rng.randf_range(6.0, 9.0)
		var width := 10.5 if i < 12 else 13.0
		var color: String = palette[i % palette.size()]
		_building(Vector3(loc.x, height * 0.5, loc.y), Vector3(width, height, 12.0), color, i)
	for i in 6:
		var z := -55.0 + i * 22.0
		_building(Vector3(-86, 2.4, z), Vector3(10, 4.8, 11), "#b6916c", i + 30)
		_building(Vector3(-99, 2.8, z + 6), Vector3(8, 5.6, 9), "#a77f5f", i + 40)
	
func _building(pos: Vector3, size: Vector3, color: String, seed: int) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.name = "Building_%02d" % seed
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.material_override = _mat(color, 0.92)
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collision.shape = box
	body.add_child(collision)
	add_child(body)
	_add_box("Roof", pos + Vector3(0, size.y * 0.5 + 0.16, 0), Vector3(size.x + 0.5, 0.32, size.z + 0.5), _mat("#554f48" if seed % 2 == 0 else "#625548", 1), false)
	var window_mat := _mat("#e8c27d" if seed % 3 == 0 else "#47636a", 0.45, true)
	var faces := int(size.y / 3.2)
	for floor_index in faces:
		for side in [-1, 1]:
			var wx := pos.x + side * size.x * 0.5 + side * 0.012
			var wz := pos.z + ((-1 if seed % 2 == 0 else 1) * (size.z * 0.5 + 0.025))
			_add_box("Window", Vector3(wx, 1.9 + floor_index * 3.15, wz), Vector3(0.035, 1.1, 1.35), window_mat, false)
	var awning_color := _mat(["#d08953", "#628c7b", "#b45f4d"][seed % 3], 0.8)
	_add_box("ShopAwning", Vector3(pos.x, 3.25, pos.z - size.z * 0.5 - 0.35), Vector3(size.x * 0.72, 0.22, 1.0), awning_color, false)

func _build_forest() -> void:
	var tree_mesh := CylinderMesh.new()
	tree_mesh.top_radius = 0.08
	tree_mesh.bottom_radius = 0.22
	tree_mesh.height = 2.0
	var canopy := SphereMesh.new()
	canopy.radius = 1.25
	canopy.height = 2.5
	var trunk_mm := MultiMesh.new()
	trunk_mm.transform_format = MultiMesh.TRANSFORM_3D
	trunk_mm.mesh = tree_mesh
	var canopy_mm := MultiMesh.new()
	canopy_mm.transform_format = MultiMesh.TRANSFORM_3D
	canopy_mm.mesh = canopy
	var positions: Array[Vector3] = []
	for i in 240:
		var x := _rng.randf_range(-142, 142)
		var z := _rng.randf_range(-142, 142)
		if absf(x) < 70 and absf(z) < 72:
			continue
		if Vector2(x + 82, z).length() < 12:
			continue
		positions.append(Vector3(x, 0, z))
	trunk_mm.instance_count = positions.size()
	canopy_mm.instance_count = positions.size()
	for i in positions.size():
		var p := positions[i]
		var scale := _rng.randf_range(0.75, 1.45)
		trunk_mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(scale, scale, scale)), p + Vector3(0, scale, 0)))
		canopy_mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(scale, scale, scale)), p + Vector3(0, scale * 2.1, 0)))
	var trunks := MultiMeshInstance3D.new()
	trunks.multimesh = trunk_mm
	trunks.material_override = _mat("#735b43", 1)
	add_child(trunks)
	var crowns := MultiMeshInstance3D.new()
	crowns.multimesh = canopy_mm
	crowns.material_override = _mat("#496b4f", 1)
	add_child(crowns)
	for i in 28:
		var x := _rng.randf_range(-130, 130)
		var z := _rng.randf_range(-130, 130)
		_add_box("ParkPath", Vector3(x, 0.025, z), Vector3(0.8, 0.025, 1.8), _mat("#b8a786", 1), false)

func _build_mountains() -> void:
	for i in 18:
		var angle := TAU * float(i) / 18.0
		var radius := _rng.randf_range(163, 187)
		var height := _rng.randf_range(24, 47)
		var mountain := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 1.0
		mesh.height = 2.0
		mountain.mesh = mesh
		mountain.scale = Vector3(_rng.randf_range(17, 30), height, _rng.randf_range(17, 30))
		mountain.position = Vector3(cos(angle) * radius, height * 0.7 - 3.0, sin(angle) * radius)
		mountain.material_override = _mat(["#67796e", "#7b816d", "#596c67"][i % 3], 1)
		add_child(mountain)

func _build_park() -> void:
	_add_box("ParkGreen", Vector3(24, 0.02, 0), Vector3(30, 0.06, 30), _mat("#70865c", 1), false)
	for i in 8:
		var angle := TAU * i / 8.0
		var p := Vector3(24 + cos(angle) * 11, 0, sin(angle) * 11)
		_add_lamppost(p)
	_add_box("ParkFountainBase", Vector3(24, 0.35, 0), Vector3(2.8, 0.7, 2.8), _mat("#a5a18e", 0.5), false)
	_add_box("FountainWater", Vector3(24, 0.73, 0), Vector3(2.2, 0.08, 2.2), _mat("#5a9aa0", 0.2), false)

func _add_lamppost(pos: Vector3) -> void:
	_add_box("LampPost", pos + Vector3(0, 2, 0), Vector3(0.14, 4, 0.14), _mat("#343e3b", 0.5), false)
	_add_box("Lamp", pos + Vector3(0, 4.05, 0), Vector3(0.7, 0.26, 0.7), _mat("#f1cb83", 0.25, true), false)

func _build_signs() -> void:
	_add_box("TownSign", Vector3(-6, 1.45, -14), Vector3(0.14, 2.9, 0.14), _mat("#735c43", 1), false)
	_add_box("SignBoard", Vector3(-6, 2.5, -14), Vector3(3.2, 1.05, 0.18), _mat("#31544b", 0.9), false)

func _build_player() -> void:
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(0, 0.05, 12)
	add_child(player)
	player.set_physics_process(false)

func _build_mission() -> void:
	_add_npc("Mara", Vector3(0, 0, -17), true, "The old ridge beacon is dark. Bring me three signal stones from the woods, and I can wake it again.")
	_add_npc("Tomas", Vector3(27, 0, 4), false, "The park fountain has been dry for years. Some days I still hear it running.")
	_add_npc("Traveler", Vector3(-12, 0, -2), false, "The mountain path loops around to a quiet lake. Keep the road on your left.")
	for i in 3:
		var p := [Vector3(-66, 0, -82), Vector3(82, 0, -28), Vector3(72, 0, 92)][i]
		var orb := MeshInstance3D.new()
		orb.name = "SignalStone_%d" % i
		var sphere := SphereMesh.new()
		sphere.radius = 0.45
		sphere.height = 0.9
		orb.mesh = sphere
		orb.position = p + Vector3(0, 0.9, 0)
		orb.material_override = _mat("#80d9cb", 0.2, true)
		add_child(orb)
		var area := Area3D.new()
		area.position = p + Vector3(0, 0.9, 0)
		var collision := CollisionShape3D.new()
		var sphere_shape := SphereShape3D.new()
		sphere_shape.radius = 1.45
		collision.shape = sphere_shape
		area.add_child(collision)
		orb.add_child(area)
		fragments_nodes.append(orb)
	
func _add_npc(npc_name: String, pos: Vector3, quest_giver: bool, dialogue: String) -> void:
	var root := Node3D.new()
	root.name = npc_name
	root.position = pos
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.55
	body.mesh = capsule
	body.position.y = 0.79
	body.material_override = _mat("#d28e61" if quest_giver else "#75988e", 0.85)
	root.add_child(body)
	var head := MeshInstance3D.new()
	var headmesh := SphereMesh.new()
	headmesh.radius = 0.28
	headmesh.height = 0.56
	head.mesh = headmesh
	head.position.y = 1.72
	head.material_override = _mat("#e7c39d", 0.8)
	root.add_child(head)
	var marker := MeshInstance3D.new()
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.15
	marker_mesh.height = 0.3
	marker.mesh = marker_mesh
	marker.position.y = 2.25
	marker.material_override = _mat("#f2ca75", 0.2, true)
	if quest_giver:
		root.add_child(marker)
	add_child(root)
	npcs.append({"node": root, "home": pos, "phase": _rng.randf() * 8.0, "quest": quest_giver, "dialogue": dialogue})

func _build_vehicle() -> void:
	car = Node3D.new()
	car.name = "ValleyRunner"
	car.position = Vector3(11, 0.1, 10)
	_add_vehicle_part(car, Vector3(0, 0.6, 0), Vector3(2.0, 0.8, 4.0), "#bd744c")
	_add_vehicle_part(car, Vector3(0, 1.15, -0.15), Vector3(1.55, 0.55, 1.85), "#93b7b1")
	for x in [-0.88, 0.88]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.38
			mesh.bottom_radius = 0.38
			mesh.height = 0.22
			wheel.mesh = mesh
			wheel.rotation.z = PI / 2
			wheel.position = Vector3(x, 0.37, z)
			wheel.material_override = _mat("#252b2a", 0.95)
			car.add_child(wheel)
	add_child(car)

func _add_vehicle_part(parent: Node3D, pos: Vector3, size: Vector3, color: String) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = _mat(color, 0.35)
	parent.add_child(mesh)

func _build_ui() -> void:
	ui = UIScript.new()
	add_child(ui)
	ui.bind_player(player)
	ui.start_game.connect(_on_start_game)
	ui.action_pressed.connect(_on_ui_action)
	ui.settings_changed.connect(_on_settings_changed)
	ui.pause_changed.connect(_on_pause_changed)

func _on_start_game(continue_game: bool) -> void:
	if continue_game:
		load_game(true)
	started = true
	paused = false
	player.set_physics_process(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if not ui.mobile else Input.MOUSE_MODE_VISIBLE
	ui.toast("Welcome to Wayfinder Valley. Mara is waiting by the overlook.")

func _process(delta: float) -> void:
	if not started or paused:
		return
	elapsed += delta
	day_phase = fposmod(day_phase + delta / 360.0, 1.0)
	_update_daylight()
	_update_npcs(delta)
	for i in fragments_nodes.size():
		var node := fragments_nodes[i]
		if is_instance_valid(node):
			node.rotation.y += delta * 0.8
			node.position.y = 0.9 + sin(elapsed * 2.0 + i) * 0.18
	if Input.is_action_just_pressed("interact") or (player.touch_interact):
		_interact()
	if Input.is_action_just_pressed("attack"):
		if player.use_defensive_pulse():
			ui.toast("Defensive pulse ready. You are safe out here.")
	if Input.is_action_just_pressed("map"):
		map_open = not map_open
		ui.toast("MAP  ·  Town center 0,0  ·  Mara at the overlook, north")
	if Input.is_action_just_pressed("weather"):
		_toggle_weather()
	rain_particles.global_position = player.global_position + Vector3(0, 14, 0)
	if Input.is_action_just_pressed("menu"):
		_toggle_pause()
	if driving:
		_update_car(delta)
	if player.global_position.y < -10:
		player.global_position = Vector3(0, 1, 12)
	
func _toggle_weather() -> void:
	rain = not rain
	rain_particles.emitting = rain
	world_env.environment.fog_density = 0.006 if rain else 0.0015
	world_env.environment.fog_light_color = Color("#788991") if rain else Color("#9aa899")
	ui.toast("Rain moving through the valley." if rain else "The clouds have cleared.")

func _update_daylight() -> void:
	var daylight := maxf(0.08, sin(day_phase * TAU - PI * 0.35) * 0.5 + 0.5)
	sun.rotation_degrees.x = -12.0 - daylight * 56.0
	sun.light_energy = 0.08 + daylight * 1.2
	sun.light_color = Color("#91a7cb").lerp(Color("#ffe0b0"), daylight)
	world_env.environment.ambient_light_energy = 0.18 + daylight * 0.58
	world_env.environment.ambient_light_color = Color("#526a8d").lerp(Color("#b7b6a0"), daylight)

func _update_npcs(delta: float) -> void:
	for item in npcs:
		var npc: Node3D = item["node"]
		if item["quest"]:
			continue
		var phase: float = item["phase"] + elapsed * 0.25
		var home: Vector3 = item["home"]
		var target := home + Vector3(cos(phase) * 2.8, 0, sin(phase * 0.7) * 2.2)
		npc.position = npc.position.lerp(target, delta * 0.6)
		if Vector2(target.x - npc.position.x, target.z - npc.position.z).length() > 0.05:
			npc.rotation.y = atan2(-(target.x - npc.position.x), -(target.z - npc.position.z))

func _interact() -> void:
	if not started:
		return
	if driving:
		driving = false
		player.visible = true
		player.global_position = car.global_position + car.global_basis.x * 2.1 + Vector3(0, 0.2, 0)
		player.set_physics_process(true)
		ui.toast("You stepped out of the Valley Runner.")
		return
	if player.global_position.distance_to(car.global_position) < 3.8:
		driving = true
		player.set_physics_process(false)
		player.visible = false
		ui.toast("Driving · WASD steer · E to exit")
		return
	for item in npcs:
		var npc: Node3D = item["node"]
		if player.global_position.distance_to(npc.global_position) < 3.6:
			if item["quest"]:
				if mission_step == 0:
					mission_step = 1
					ui.set_mission("Find 3 signal stones in the valley woods")
					ui.toast(String(item["dialogue"]))
				elif fragments >= 3 and mission_step == 1:
					mission_step = 2
					player.restore_health(30)
					ui.set_mission("Beacon restored · explore the valley")
					ui.toast("Mara: The ridge is shining again. Take this field kit — you have earned it.")
					save_game()
				else:
					ui.toast("Mara: The signal stones are scattered beyond the town. Look for their glow.")
			else:
				ui.toast(String(item["dialogue"]))
			return
	if mission_step > 0:
		for i in fragments_nodes.size():
			var orb := fragments_nodes[i]
			if is_instance_valid(orb) and player.global_position.distance_to(orb.global_position) < 2.6:
				orb.queue_free()
				fragments += 1
				ui.toast("Signal stone found · %d / 3" % fragments)
				if fragments == 3:
					ui.set_mission("Return to Mara at the overlook")
				else:
					ui.set_mission("Find signal stones · %d / 3" % fragments)
				save_game()
				return
	ui.toast("Nothing to interact with nearby. Try Mara, the Valley Runner, or a glowing signal stone.")

func _update_car(delta: float) -> void:
	var throttle := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	var steer := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	car_speed = move_toward(car_speed, throttle * 17.0, 12.0 * delta)
	car.rotation.y -= steer * delta * clampf(absf(car_speed) / 9.0, 0.1, 1.0) * signf(car_speed)
	car.position += -car.global_basis.z * car_speed * delta
	car.position.y = 0.1

func _on_ui_action(action: String) -> void:
	if action == "pause":
		_toggle_pause()
	elif action == "interact":
		_interact()
	elif action == "attack":
		if player.use_defensive_pulse():
			ui.toast("Defensive pulse ready.")
	elif action == "map":
		map_open = not map_open
		ui.toast("MAP  ·  North is up · Mara at the overlook")
	elif action == "weather":
		_toggle_weather()

func _toggle_pause() -> void:
	paused = not paused
	player.set_physics_process(started and not paused and not driving)
	ui.show_pause(paused)
	if not paused and not ui.mobile:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_pause_changed(is_paused: bool) -> void:
	paused = is_paused
	player.set_physics_process(started and not paused and not driving)

func _on_settings_changed(quality: String, volume: float) -> void:
	var shadow_enabled := quality != "Low"
	sun.shadow_enabled = shadow_enabled
	sun.directional_shadow_max_distance = 40.0 if quality == "Low" else (65.0 if quality == "Medium" else 90.0)
	world_env.environment.tonemap_exposure = 1.0 if quality == "High" else 0.9
	AudioServer.set_bus_volume_db(0, linear_to_db(volume))

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("save", "player_position", player.global_position)
	config.set_value("save", "mission_step", mission_step)
	config.set_value("save", "fragments", fragments)
	config.set_value("save", "day_phase", day_phase)
	config.save("user://wayfinder_save.cfg")

func load_game(apply_position: bool) -> void:
	var config := ConfigFile.new()
	if config.load("user://wayfinder_save.cfg") != OK:
		return
	mission_step = int(config.get_value("save", "mission_step", 0))
	fragments = int(config.get_value("save", "fragments", 0))
	day_phase = float(config.get_value("save", "day_phase", day_phase))
	if apply_position:
		player.global_position = config.get_value("save", "player_position", Vector3(0, 1, 12))
	if mission_step == 0:
		ui.set_mission("Find Mara at the overlook")
	elif fragments >= 3:
		ui.set_mission("Return to Mara at the overlook")
	elif mission_step == 2:
		ui.set_mission("Beacon restored · explore the valley")
	else:
		ui.set_mission("Find signal stones · %d / 3" % fragments)
	for i in mini(fragments, fragments_nodes.size()):
		fragments_nodes[i].queue_free()

func _add_box(node_name: String, pos: Vector3, size: Vector3, material: Material, collision: bool) -> Node3D:
	var root: Node3D
	if collision:
		root = StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		collider.shape = box
		root.add_child(collider)
	else:
		root = Node3D.new()
	root.name = node_name
	root.position = pos
	var mesh := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh.mesh = box_mesh
	mesh.material_override = material
	root.add_child(mesh)
	add_child(root)
	return root

func _mat(color: String, roughness: float, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color)
	material.roughness = roughness
	if emissive:
		material.emission_enabled = true
		material.emission = Color(color)
		material.emission_energy_multiplier = 1.4
	return material
