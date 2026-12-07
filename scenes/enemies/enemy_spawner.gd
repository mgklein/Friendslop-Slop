extends Node3D

@export_category("Enemy Settings")
@export var number_enemies_spawn: int
@export var spread_of_enemies: float = 10
@export var enemy_scene: PackedScene

@export_category("Timer Settings")
@export var auto_start_timer: bool
@export var time_between_enemies: float

@export_category("Mesh")
@export var debug_mesh: MeshInstance3D

var enemy_array: Dictionary
var enemy_counter: int
var last_position: Vector3
var peers_to_sync: Array[int] = [1]
var num_spawned: int = 0

signal enemy_node_sync_on

func _enter_tree():
	var spawn_timer = Timer.new()
	add_child(spawn_timer)
	spawn_timer.timeout.connect(_on_timer_timeout)
	spawn_timer.wait_time = time_between_enemies
	spawn_timer.autostart = auto_start_timer
	spawn_timer.start()
	if multiplayer.get_unique_id() != 1:
		catch_up_client.rpc_id(1)

func _ready():
	last_position = global_position
	debug_mesh.visible = false

@rpc("any_peer", "call_local","reliable") # This should likely only be called by the server. The clients should be able to tell the server they want to shoot and then the server shoots.
func server_spawn_call(pos, dir):
	if !is_multiplayer_authority(): #ensures that only the authority spawns the bullet which is then replicated across all peers with the mulitplayerspawner node
		return
	var next_pos = next_spawn_position()
	var next_name = get_new_enemy_name()
	self.spawn_enemy.rpc(next_pos, dir , next_name)

func get_new_enemy_name():
	var last_enemy_int = enemy_counter
	var next_enemy_name = str(self.name) + str(last_enemy_int)
	last_enemy_int += 1
	return next_enemy_name

@rpc("authority","call_local","reliable")
func spawn_enemy(pos, dir,node_name):
	var new_enemy = enemy_scene.instantiate()
	new_enemy.name = node_name
	self.add_child(new_enemy, true)
	new_enemy.global_position = pos
	new_enemy.global_rotation = dir
	for i in peers_to_sync:
		new_enemy.multiplayer_sync_node.set_visibility_for(i, true)
	num_spawned += 1
	print("spawned enemy " + str(new_enemy.name) + "at " + str(new_enemy.global_position))

@rpc("any_peer","call_remote")
func turn_on_enemy_sync(peer_id_to_sync):
	if !is_multiplayer_authority():
		return
	for i in get_children():
		if i.is_in_group("Enemies"):
			i.multiplayer_sync_node.set_visibility_for(peer_id_to_sync, true)
	peers_to_sync.append(peer_id_to_sync)

func next_spawn_position():
	return last_position + Vector3.ZERO

func get_child_enemy_info(): # Get current enemy children positions, rotations, and targets
	enemy_array.clear()
	for i in get_children():
		if i.is_in_group("Enemies"):
			enemy_array.get_or_add(i.name,[i.global_position,i.global_rotation])

@rpc("any_peer","call_remote")
func catch_up_client():
	if !is_multiplayer_authority():
		return
	get_child_enemy_info()
	var client = multiplayer.get_remote_sender_id()
	catch_up_self.rpc_id(client,enemy_array)

@rpc("authority","call_local")
func catch_up_self(server_array : Dictionary):
	for i in server_array:
		self.spawn_enemy(server_array[i][0],server_array[i][1],i)
	turn_on_enemy_sync.rpc(multiplayer.get_unique_id())


func _on_timer_timeout():
	if !is_multiplayer_authority() or num_spawned >= number_enemies_spawn:
		return
	server_spawn_call.rpc(global_position,Vector3.ZERO)
