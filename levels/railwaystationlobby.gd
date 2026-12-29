extends Node3D


@export var train_speed: float = 5.0
@export var acceleration: float = 2.0
@export var deceleration: float = 3.0

var target_train_speed: float = 0.0
var current_train_speed: float = 0.0

@onready var spawn_container: Node3D = $Marker3D
@onready var spawn_marker: Node3D = $Marker3D

var player_group: Array


func _ready() -> void:
	get_tree().paused = false
	Global.level = self
	Global.spawn_location = spawn_marker.global_position
	Global.spawn_container = spawn_container
	ProjectileHandler.spawn_container = spawn_container
	move_player_to_spawn.rpc()
	

func get_player_nodes():
	player_group = get_tree().get_nodes_in_group("Players")

@rpc("any_peer","call_local")
func move_player_to_spawn():
	get_player_nodes()
	var peer_call = multiplayer.get_remote_sender_id()
	for i in player_group:
		if i.name.contains(str(peer_call)):
			i.global_position = spawn_marker.global_position
			print("moved " + str(peer_call) + " to " + str(i.global_position))
			print(str(spawn_marker.global_position))
	

#func spawn_target():
	#if is_multiplayer_authority() and get_tree().get_node_count_in_group("Targets") < 10:
		#var new_target = TARGET.instantiate()
		#new_target.position = Vector3(randf_range(-25.0, 25.0), 1.0, randf_range(-25.0, 25.0))
		#spawn_container.add_child(new_target, true)



func _on_area_3d_area_entered(area):
	if area.is_in_group("Players"):
		Global.game_controller.change_level_scene("uid://bt4yddrj6enen")
