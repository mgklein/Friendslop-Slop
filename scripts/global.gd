extends Node


var username := ""

var game_controller: GameController
var level: Node3D
var spawn_container: Node3D
var spawn_location: Vector3 = Vector3(-1300, -100.0, -650)
var player_scores: Dictionary
var current_mission: String
var mission_status: bool


const BALL = preload("uid://dlsk78b4aki17")

func update_scores():
	print("try to update scores")
	var players = level.get_tree().get_nodes_in_group("Players")
	for i in players:
		player_scores.get_or_add(i.name, 0)
		player_scores.set(i.name,player_scores.get(i.name) + 1)
	print("player scores are " + str(player_scores))

func update_mission(mission_name):
	current_mission = mission_name
	update_mission_status(false)

func update_mission_status(status:bool):
	mission_status = status
	if status:
		print("Mission complete!")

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
