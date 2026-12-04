extends CharacterBody3D
class_name AdventurePlayer

signal stats_changed(health: float, stamina: float)

@export var walk_speed := 5.2
@export var sprint_speed := 8.3
@export var jump_velocity := 5.8
@export var acceleration := 18.0
var health := 100.0
var stamina := 100.0
var camera_yaw := 0.0
var camera_pitch := -0.16
var touch_move := Vector2.ZERO
var touch_sprint := false
var touch_jump := false
var touch_interact := false
var touch_attack := false
var is_crouching := false
var is_swimming := false
var _attack_cooldown := 0.0
var _visual: Node3D
var _camera: Camera3D
var _pivot: Node3D

func _ready() -> void:
	_build_character()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_character() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var collider := CollisionShape3D.new()
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)
	_visual = Node3D.new()
	_visual.name = "CharacterVisual"
	add_child(_visual)
	_add_piece("Torso", Vector3(0, 1.02, 0), Vector3(0.65, 0.82, 0.38), Color("#d47748"))
	_add_piece("Head", Vector3(0, 1.72, 0), Vector3(0.42, 0.42, 0.42), Color("#e8bd92"))
	_add_piece("Legs", Vector3(0, 0.38, 0), Vector3(0.52, 0.72, 0.34), Color("#294654"))
	_add_piece("Pack", Vector3(0, 1.1, 0.25), Vector3(0.38, 0.55, 0.22), Color("#e6ad58"))
	_pivot = Node3D.new()
	_pivot.name = "CameraPivot"
	_pivot.position.y = 1.48
	add_child(_pivot)
	_camera = Camera3D.new()
	_camera.position = Vector3(0, 0.45, 5.4)
	_camera.current = true
	_camera.fov = 72.0
	_pivot.add_child(_camera)

func _add_piece(piece_name: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = piece_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	mesh_instance.material_override = material
	_visual.add_child(mesh_instance)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_yaw -= event.relative.x * 0.003
		camera_pitch = clampf(camera_pitch - event.relative.y * 0.0025, -0.62, 0.32)
	elif event is InputEventScreenDrag:
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
			camera_yaw -= event.relative.x * 0.004
			camera_pitch = clampf(camera_pitch - event.relative.y * 0.003, -0.62, 0.32)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0.0)
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if touch_move.length() > 0.12:
		input_vec = touch_move
	var forward := Vector3(sin(camera_yaw), 0.0, cos(camera_yaw))
	var right := Vector3(-forward.z, 0.0, forward.x)
	var direction := (right * input_vec.x + forward * input_vec.y).normalized()
	var sprinting := (Input.is_action_pressed("sprint") or touch_sprint) and stamina > 0.5 and input_vec.length() > 0.1
	is_crouching = Input.is_key_pressed(KEY_CTRL)
	var target_speed := 2.8 if is_crouching else (sprint_speed if sprinting else walk_speed)
	if is_on_floor():
		if Input.is_action_just_pressed("jump") or touch_jump:
			velocity.y = jump_velocity
	else:
		velocity.y -= 18.0 * delta
	if direction.length() > 0.01:
		velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 12.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
	if sprinting:
		stamina = maxf(0.0, stamina - 23.0 * delta)
	else:
		stamina = minf(100.0, stamina + 14.0 * delta)
	_visual.position.y = sin(Time.get_ticks_msec() * 0.012) * 0.035 if direction.length() > 0.1 and is_on_floor() else 0.0
	move_and_slide()
	stats_changed.emit(health, stamina)
	touch_jump = false
	touch_interact = false
	touch_attack = false

func use_defensive_pulse() -> bool:
	if _attack_cooldown > 0.0 or stamina < 12.0:
		return false
	_attack_cooldown = 1.0
	stamina -= 12.0
	return true

func restore_health(amount: float) -> void:
	health = minf(100.0, health + amount)
	stats_changed.emit(health, stamina)
