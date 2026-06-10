extends Node3D

const PORT = 7777
const SERVER_IP = "xxx.x.x.x"

var player_scn = preload("res://player.tscn")
var bullet_scn = preload("res://bullet.tscn")

# ホスト: UDPサーバーを起動して自分もスポーン
func start_host() -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer

	multiplayer.peer_connected.connect(on_new_player) # 誰かが接続したら、この関数を呼んでね
	multiplayer.peer_disconnected.connect(on_exit_player) # 誰かが切断したら、この関数を呼んでね
	
	spawn_player(multiplayer.get_unique_id())



# クライアント: 指定IPに接続
func start_client() -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(SERVER_IP, PORT)
	multiplayer.multiplayer_peer = peer
	
	# Step 2
	await multiplayer.connected_to_server #接続完了まで待つ
	request_spawn.rpc_id(1) # 部屋をつくった人に、playerのスポーンをお願い

func on_new_player(id):
	## Step 1
	print("誰かがきやがった！ ID:", id)
	

func on_exit_player(id):
	## Step 1
	print("誰かが帰りやがった！ ID:", id)

## Step 2
# Remote Procedure Call: オンライン接続している相手の関数を実行する
# 変更：実際にPlayerを出す普通の関数
func spawn_player(id):
	print("playerが表れた！ ID:", id)
	
	var player = player_scn.instantiate()
	
	# 重要：Playerノード名をIDにする
	player.name = str(id)
	
	# MultiplayerSpawnerありなら、
	# サーバー側で add_child するとクライアント側にも出る
	$Players.add_child(player)


# 変更：クライアントがサーバーにお願いするRPC
@rpc("any_peer")
func request_spawn():
	# サーバーだけがスポーンする
	if not multiplayer.is_server():
		return
	
	# RPCを送ってきたクライアントのIDを取得
	var id = multiplayer.get_remote_sender_id()
	
	# そのIDのPlayerを出す
	spawn_player(id)


@rpc("any_peer")
func request_shoot(origin: Vector3, direction: Vector3):
	if not multiplayer.is_server():
		return

	# 変更：
	# RPCを送ってきたクライアントのID
	var shooter_id = multiplayer.get_remote_sender_id()

	spawn_bullet(shooter_id, origin, direction)


# 変更：
# 実際に弾を出す普通の関数
func spawn_bullet(shooter_id: int, origin: Vector3, direction: Vector3):
	var bullet = bullet_scn.instantiate()

	bullet.name = "Bullet_%s_%s" % [
		shooter_id,
		Time.get_ticks_msec()
	]

	var dir = direction.normalized()

	# 変更：
	# 自分の体の中から出ないように少し前に出す
	bullet.global_position = origin + dir * 1.5

	bullet.direction = dir
	bullet.owner_id = shooter_id

	$Bullets.add_child(bullet)

	print("弾を出した owner:", shooter_id)
