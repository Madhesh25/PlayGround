extends CanvasLayer
class_name AdventureUI

signal start_game(continue_game: bool)
signal action_pressed(action: String)
signal settings_changed(quality: String, volume: float)
signal pause_changed(paused: bool)

var health_bar: ProgressBar
var stamina_bar: ProgressBar
var mission_label: Label
var toast_label: Label
var overlay: ColorRect
var panel: PanelContainer
var mobile := false
var _joystick_id := -1
var _joystick_origin := Vector2.ZERO
var _player: AdventurePlayer
var _quality := "Medium"
var _volume := 0.75

func _ready() -> void:
	mobile = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	_build_hud()
	_show_title()

func bind_player(player: AdventurePlayer) -> void:
	_player = player
	player.stats_changed.connect(_on_stats_changed)

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	health_bar = _bar(root, Vector2(32, 30), Vector2(220, 18), Color("#d76558"))
	stamina_bar = _bar(root, Vector2(32, 54), Vector2(180, 10), Color("#e9bd64"))
	var title := _label(root, "WAYFINDER VALLEY", Vector2(32, 78), 15, Color("#dce7dc"))
	title.add_theme_font_size_override("font_size", 13)
	mission_label = _label(root, "OBJECTIVE  ·  Find Mara at the overlook", Vector2(32, 106), 20, Color("#fff0d4"))
	mission_label.add_theme_font_size_override("font_size", 18)
	var help := _label(root, "WASD move   ·   Shift sprint   ·   Space jump   ·   E interact   ·   F pulse   ·   M map   ·   Esc pause", Vector2(32, -40), 15, Color(0.82, 0.88, 0.82, 0.85))
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	toast_label = _label(root, "", Vector2(0, 0), 22, Color("#fff0d4"))
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	toast_label.position.y = 90
	var map := PanelContainer.new()
	map.position = Vector2(-160, 24)
	map.anchor_left = 1.0
	map.anchor_right = 1.0
	map.custom_minimum_size = Vector2(136, 112)
	root.add_child(map)
	var map_text := Label.new()
	map_text.text = "N   NORTH\n\n  ▪  ▪\n▪  ●  ▪\n  ▪  ▪\n\n  VALLEY"
	map_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	map_text.add_theme_color_override("font_color", Color("#cbd9c4"))
	map_text.add_theme_font_size_override("font_size", 13)
	map.add_child(map_text)
	if mobile:
		_add_mobile_controls(root)
	var map_btn := _button(root, "MAP", Vector2(-100, 148), Vector2(74, 34))
	map_btn.anchor_left = 1.0
	map_btn.anchor_right = 1.0
	map_btn.pressed.connect(func(): action_pressed.emit("map"))
	var menu_btn := _button(root, "Ⅱ", Vector2(-100, 190), Vector2(74, 34))
	menu_btn.anchor_left = 1.0
	menu_btn.anchor_right = 1.0
	menu_btn.pressed.connect(func(): action_pressed.emit("pause"))
	var weather_btn := _button(root, "SKY", Vector2(-100, 232), Vector2(74, 34))
	weather_btn.anchor_left = 1.0
	weather_btn.anchor_right = 1.0
	weather_btn.pressed.connect(func(): action_pressed.emit("weather"))

func _add_mobile_controls(root: Control) -> void:
	var joy := Button.new()
	joy.text = "MOVE"
	joy.position = Vector2(34, -176)
	joy.anchor_top = 1.0
	joy.anchor_bottom = 1.0
	joy.custom_minimum_size = Vector2(128, 128)
	joy.modulate = Color(1, 1, 1, 0.56)
	root.add_child(joy)
	joy.gui_input.connect(_on_joystick_input)
	var jump_btn := _button(root, "JUMP", Vector2(-168, -160), Vector2(80, 60))
	jump_btn.anchor_left = 1.0
	jump_btn.anchor_right = 1.0
	jump_btn.anchor_top = 1.0
	jump_btn.anchor_bottom = 1.0
	jump_btn.button_down.connect(func(): _set_touch("jump", true))
	jump_btn.button_up.connect(func(): _set_touch("jump", false))
	var sprint_btn := _button(root, "RUN", Vector2(-260, -92), Vector2(74, 54))
	sprint_btn.anchor_left = 1.0
	sprint_btn.anchor_right = 1.0
	sprint_btn.anchor_top = 1.0
	sprint_btn.anchor_bottom = 1.0
	sprint_btn.button_down.connect(func(): _set_touch("sprint", true))
	sprint_btn.button_up.connect(func(): _set_touch("sprint", false))
	var action_btn := _button(root, "USE", Vector2(-92, -90), Vector2(72, 54))
	action_btn.anchor_left = 1.0
	action_btn.anchor_right = 1.0
	action_btn.anchor_top = 1.0
	action_btn.anchor_bottom = 1.0
	action_btn.pressed.connect(func(): action_pressed.emit("interact"))
	var pulse_btn := _button(root, "PULSE", Vector2(-176, -90), Vector2(72, 54))
	pulse_btn.anchor_left = 1.0
	pulse_btn.anchor_right = 1.0
	pulse_btn.anchor_top = 1.0
	pulse_btn.anchor_bottom = 1.0
	pulse_btn.pressed.connect(func(): action_pressed.emit("attack"))

func _on_joystick_input(event: InputEvent) -> void:
	if _player == null:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_joystick_id = event.index
			_joystick_origin = event.position
			_player.touch_move = Vector2.ZERO
		elif event.index == _joystick_id:
			_joystick_id = -1
			_player.touch_move = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == _joystick_id:
		var delta := (event.position - _joystick_origin) / 58.0
		_player.touch_move = Vector2(clampf(delta.x, -1.0, 1.0), clampf(delta.y, -1.0, 1.0))

func _set_touch(key: String, pressed: bool) -> void:
	if _player == null:
		return
	if key == "jump":
		_player.touch_jump = pressed
	elif key == "sprint":
		_player.touch_sprint = pressed

func _on_stats_changed(health: float, stamina: float) -> void:
	health_bar.value = health
	stamina_bar.value = stamina

func set_mission(text: String) -> void:
	mission_label.text = "OBJECTIVE  ·  " + text

func toast(text: String) -> void:
	toast_label.text = text
	toast_label.visible = true
	await get_tree().create_timer(2.6).timeout
	if is_instance_valid(toast_label):
		toast_label.visible = false

func _show_title() -> void:
	overlay = ColorRect.new()
	overlay.color = Color(0.025, 0.055, 0.07, 0.86)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-245, -210)
	panel.custom_minimum_size = Vector2(490, 420)
	overlay.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var eyebrow := _label(box, "AN OPEN-WORLD ADVENTURE", Vector2.ZERO, 12, Color("#e4b969"))
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var heading := _label(box, "WAYFINDER\nVALLEY", Vector2.ZERO, 42, Color("#f1e7d2"))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 38)
	var copy := _label(box, "A quiet frontier. A signal in the hills.\nFind your way, lend a hand, and bring the valley back to life.", Vector2.ZERO, 15, Color("#c6d0c4"))
	copy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var new_button := _button(box, "NEW JOURNEY", Vector2.ZERO, Vector2(0, 46))
	new_button.pressed.connect(func(): _begin(false))
	var continue_button := _button(box, "CONTINUE", Vector2.ZERO, Vector2(0, 42))
	continue_button.pressed.connect(func(): _begin(true))
	var settings_button := _button(box, "SETTINGS  ·  " + _quality, Vector2.ZERO, Vector2(0, 34))
	settings_button.pressed.connect(func(): _cycle_quality(settings_button))
	var footer := _label(box, "WASD + mouse  /  Touch controls on mobile", Vector2.ZERO, 12, Color("#9aa99e"))
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _begin(continue_game: bool) -> void:
	overlay.queue_free()
	start_game.emit(continue_game)

func show_pause(paused: bool) -> void:
	if paused:
		_show_title()
		pause_changed.emit(true)
	else:
		if is_instance_valid(overlay):
			overlay.queue_free()
		pause_changed.emit(false)

func _cycle_quality(button: Button) -> void:
	_quality = "Low" if _quality == "High" else ("Medium" if _quality == "Low" else "High")
	button.text = "SETTINGS  ·  " + _quality
	settings_changed.emit(_quality, _volume)

func _bar(parent: Control, pos: Vector2, size: Vector2, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.position = pos
	bar.custom_minimum_size = size
	bar.size = size
	bar.max_value = 100
	bar.value = 100
	bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.corner_radius_top_left = 5
	fill.corner_radius_bottom_left = 5
	bar.add_theme_stylebox_override("fill", fill)
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.08, 0.11, 0.12, 0.88)
	background.corner_radius_top_left = 5
	background.corner_radius_bottom_left = 5
	bar.add_theme_stylebox_override("background", background)
	parent.add_child(bar)
	return bar

func _label(parent: Control, text: String, pos: Vector2, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _button(parent: Control, text: String, pos: Vector2, size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.position = pos
	button.custom_minimum_size = size
	button.size = size
	button.add_theme_color_override("font_color", Color("#f4ead6"))
	button.add_theme_color_override("font_hover_color", Color("#f3c878"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#31504a")
	style.border_color = Color("#718a70")
	style.set_border_width_all(1)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	button.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = Color("#45665b")
	button.add_theme_stylebox_override("hover", hover)
	parent.add_child(button)
	return button
