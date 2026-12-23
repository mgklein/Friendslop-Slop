extends Node

const PLAYER = preload("uid://d1w5ccem33kle")
const TUBE_CONTEXT = preload("uid://gewldn85guko")

var enet_peer := ENetMultiplayerPeer.new()
var tube_client := TubeClient.new()
var tube_enabled = true

var PORT = 9999
var IP_ADDRESS = "127.0.0.1"


func _ready() -> void:
	if tube_enabled:
		tube_client.context = TUBE_CONTEXT
		get_tree().root.add_child.call_deferred(tube_client)


func tube_create():
	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(remove_player)
	tube_client.create_session()
	add_player(1)


func tube_join(session_id: String):
	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(remove_player)
	multiplayer.connected_to_server.connect(on_connected_to_server)
	tube_client.join_session(session_id)


func start_server():
	enet_peer.create_server(PORT)
	multiplayer.multiplayer_peer = enet_peer
	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(remove_player)


func join_server():
	enet_peer.create_client(IP_ADDRESS, PORT)
	multiplayer.peer_connected.connect(add_player)
	multiplayer.peer_disconnected.connect(remove_player)
	multiplayer.connected_to_server.connect(on_connected_to_server)
	multiplayer.multiplayer_peer = enet_peer


func on_connected_to_server():
	add_player(multiplayer.get_unique_id())


func add_player(peer_id: int):
	if peer_id == 1 and multiplayer.multiplayer_peer is ENetMultiplayerPeer: # skip if peer ID is for server
		return
	
	var new_player = PLAYER.instantiate()
	new_player.name = str(peer_id)
	
	#new_player.position = Global.spawn_location + Vector3(randf_range(-5.0, 5.0), 0.0, randf_range(-5.0, 5.0))
	new_player.position = Global.spawn_location
	get_tree().current_scene.add_child(new_player, true)



func remove_player(peer_id):
	if peer_id == 1:
		leave_server()
	
	var players: Array[Node] = get_tree().get_nodes_in_group("Players")
	var player_to_remove = players.find_custom(func(item): return item.name == str(peer_id))
	if player_to_remove != -1:
		players[player_to_remove].queue_free()


func leave_server():
	print("session:", tube_client.session_id)
	print("peer:", multiplayer.multiplayer_peer)
	print("connected:", multiplayer.has_multiplayer_peer())
	if tube_enabled:
		tube_client.leave_session()
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	clean_up_signals()
	get_tree().reload_current_scene()


func clean_up_signals():
	multiplayer.peer_connected.disconnect(add_player)
	multiplayer.peer_disconnected.disconnect(remove_player)
	if multiplayer.connected_to_server.is_connected(on_connected_to_server):
		multiplayer.connected_to_server.disconnect(on_connected_to_server)


func _exit_tree() -> void:
	if tube_enabled:
		tube_client.leave_session()
