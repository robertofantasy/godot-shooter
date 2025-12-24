extends Sprite2D

# ================== SETTINGS ==================
@export var acceleration := 300.0
@export var max_speed := 600.0
@export var brake_strength := 400.0

@export var turn_speed := 7.0
@export var stop_distance := 14.0

# ================== STATE ==================
var current_speed := 0.0
var target_position := Vector2.ZERO
var has_target := false

var holding := false
var hold_position := Vector2.ZERO


# ================== INPUT ==================
func _input(event):

	# ---- MOUSE ----
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		holding = event.pressed
		if event.pressed:
			hold_position = event.position

	elif event is InputEventMouseMotion and holding:
		hold_position = event.position

	# ---- TOUCH ----
	elif event is InputEventScreenTouch:
		holding = event.pressed
		if event.pressed:
			hold_position = event.position

	elif event is InputEventScreenDrag:
		holding = true
		hold_position = event.position


# ================== PROCESS ==================
func _process(delta):

	# --- UPDATE TARGET WHILE HOLDING ---
	if holding:
		target_position = hold_position
		has_target = true
	else:
		has_target = false

	# --- MOVE & ROTATE ---
	if has_target:
		var dir := target_position - global_position
		var dist := dir.length()

		var desired_rotation := dir.angle() + PI / 2
		rotation = lerp_angle(rotation, desired_rotation, turn_speed * delta)

		# Stop when close enough
		if dist <= stop_distance:
			current_speed = 0.0
		else:
			current_speed += acceleration * delta
			current_speed = min(current_speed, max_speed)
	else:
		current_speed -= brake_strength * delta
		current_speed = max(current_speed, 0.0)

	# --- APPLY MOVEMENT ---
	var forward := Vector2(0, -1).rotated(rotation)
	position += forward * current_speed * delta

	# --- KEEP TANK INSIDE SCREEN ---
	_clamp_to_camera_view()


# ================== CAMERA CLAMP ==================
func _clamp_to_camera_view():
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return

	# Visible world size
	var screen_size := get_viewport_rect().size * cam.zoom
	var cam_center := cam.global_position
	var half_screen := screen_size * 0.5

	# Sprite size
	var half_sprite := texture.get_size() * scale * 0.5

	var min_x := cam_center.x - half_screen.x + half_sprite.x
	var max_x := cam_center.x + half_screen.x - half_sprite.x
	var min_y := cam_center.y - half_screen.y + half_sprite.y
	var max_y := cam_center.y + half_screen.y - half_sprite.y

	position.x = clamp(position.x, min_x, max_x)
	position.y = clamp(position.y, min_y, max_y)
