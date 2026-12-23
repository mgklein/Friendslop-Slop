extends Node


var username := ""

var game_controller: GameController
var level: Node3D
var spawn_container: Node3D
var spawn_location: Vector3 = Vector3(-130, 10.0, -65)


const BALL = preload("uid://dlsk78b4aki17")

func get_spawn_location():
	pass
#@rpc("any_peer", "call_local")
#func update_held_item(item: Holdable):
	#var peer_id = multiplayer.get_remote_sender_id()
	#var players: Array[Node] = get_tree().get_nodes_in_group("Players")
	#var player_to_update = players.find_custom(func(player): return player.name == str(peer_id))
	#if player_to_update != -1:
		#if players[player_to_update].item_controller:
			#for child in players[player_to_update].item_controller.get_children():
				#child.queue_free()
			#players[player_to_update].item_controller.item_type = item
			#players[player_to_update].item_controller.load_item()
