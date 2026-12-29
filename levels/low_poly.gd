extends Node3D


@export var train_speed: float = 15.0
@export var acceleration: float = 2.0
@export var deceleration: float = 3.0

var target_train_speed: float = 0.0
var current_train_speed: float = 0.0

@onready var spawn_container: Node3D = %SpawnContainer
#@onready var timer_target: Timer = %TimerTarget
@onready var track: Path3D = %Track
@onready var engine_progress: PathFollow3D = %EngineProgress
@onready var gun_car_progress: PathFollow3D = %GunCarProgress

var player_group: Array
@export var spawn_marker: Node3D
@export var mission_marker: Marker3D
@export var mission_object: PackedScene

func _ready() -> void:
	Global.level = self
	Global.spawn_container = spawn_container
	ProjectileHandler.spawn_container = spawn_container
	move_player_to_spawn.rpc()
	TrainController.reset_train()
	spawn_mission_object()


func _physics_process(delta: float) -> void:
	move_train(delta)

func get_player_nodes():
	player_group = get_tree().get_nodes_in_group("Players")

@rpc("any_peer","call_local")
func move_player_to_spawn():
	get_player_nodes()
	var peer_call = multiplayer.get_remote_sender_id()
	for i in player_group:
		if i.name.contains(str(peer_call)):
			i.global_position = spawn_marker.global_position
			print("moved")

#func spawn_target():
	#if is_multiplayer_authority() and get_tree().get_node_count_in_group("Targets") < 10:
		#var new_target = TARGET.instantiate()
		#new_target.position = Vector3(randf_range(-25.0, 25.0), 1.0, randf_range(-25.0, 25.0))
		#spawn_container.add_child(new_target, true)


func move_train(delta: float):
	target_train_speed = train_speed * TrainController.moving * TrainController.direction
	# Smoothly adjust current_speed toward target_speed
	if current_train_speed < target_train_speed:
		current_train_speed = move_toward(current_train_speed, target_train_speed, acceleration * delta)
	else:
		current_train_speed = move_toward(current_train_speed, target_train_speed, deceleration * delta)
	# Move along the path
	if track.curve:
		var total_length = track.curve.get_baked_length()
		engine_progress.progress = clamp(engine_progress.progress + current_train_speed * delta, 20.0, total_length)
		gun_car_progress.progress = engine_progress.progress - 14.0


func _on_endoftrack_body_entered(body):
	if body.is_in_group("Train"):
		Global.update_scores()
		Global.game_controller.change_level_scene("uid://c7s6osegd8hbj")
	pass # Replace with function body.

func spawn_mission_object():
	if !mission_marker or !mission_object or !Global.current_mission:
		return
	var spawned_mission = mission_object.instantiate()
	add_child(spawned_mission)
	spawned_mission.global_position = mission_marker.global_position
