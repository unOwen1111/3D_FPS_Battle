extends Area3D

var speed = 30.0
var direction = Vector3.ZERO
var owner_id = 0
var time = 0

func _ready():
	body_entered.connect(_on_body_entered)


func _physics_process(delta):
	if not multiplayer.is_server():
		return
	time += delta
	if time > 5:
		queue_free()
	global_position += direction * speed * delta


func _on_body_entered(body):
	if not multiplayer.is_server():
		return

	if body.name == str(owner_id):
		return

	print("弾が当たった:", body.name)
	queue_free()
