extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const MOUSE_SENSITIVITY := 0.002

@onready var head = $Head
@onready var camera = $Head/Camera3D 
var pitch := 0.0


var player_id = 0
  
func _enter_tree():
	player_id = int(str(name))
	set_multiplayer_authority(player_id)

func _ready() -> void:
	print(player_id)
	# 自分のプレイヤーだけカメラを有効にする
	if is_multiplayer_authority():
		camera.current = true
	else:
		camera.current = false
		set_physics_process(false)


func _unhandled_input(event: InputEvent) -> void:
	#####################################################
	if not is_multiplayer_authority():
		return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			shoot()
	#####################################################
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		pitch -= event.relative.y * MOUSE_SENSITIVITY
		pitch = clamp(pitch, deg_to_rad(-60), deg_to_rad(60))
		head.rotation.x = pitch


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()

func shoot():
	var origin = camera.global_position
	var direction = -camera.global_transform.basis.z

	if multiplayer.is_server():
		get_parent().get_parent().spawn_bullet(multiplayer.get_unique_id(), origin, direction)
	else:
		# サーバーに「この位置・方向に弾を出して」とお願い
		get_parent().get_parent().request_shoot.rpc_id(1, origin, direction)
	
