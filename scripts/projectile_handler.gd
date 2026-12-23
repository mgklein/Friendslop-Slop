extends Node

#This will handle all projectiles in the scene.

@onready var root_node = get_tree()

var game_controller: GameController
var level: Node3D
var spawn_container: Node3D
var proj_speed: float = 80.0
var projectile_array: Dictionary
var projectile_counter: int

var projectile_resource_paths: Array

var projectile_dictionary : Dictionary = {}

const BALL = preload("uid://dlsk78b4aki17") #Eventually, make a dictionary pointing to specific projectiles with specific IDs. Currently there is only one projectile.

var bullet = preload("uid://ciwb2wf4qn2yy")

func _ready():
	load_projectile_resources()
	if is_multiplayer_authority():
		return


func _physics_process(delta):
	if spawn_container == null:
		return
	if spawn_container.get_child_count() == 0:
		return
	else:
		move_projectiles(delta)

func load_projectile_resources(): # This loads all resources in the assets/weapons folder which are the projectile resources
	var weapon_folder_path : String = "res://assets/weapons/"
	var weapons_folder = ResourceLoader.list_directory(weapon_folder_path)
	for i in weapons_folder:
		var subfiles = ResourceLoader.list_directory(weapon_folder_path + i)
		for x in subfiles:
			if x.ends_with("tres"):
				projectile_resource_paths.append(weapon_folder_path + i + x)
	for i in projectile_resource_paths:
		var proj_resource = ResourceLoader.load(i)
		projectile_dictionary.get_or_add(proj_resource.name,proj_resource.projectile_scene)


@rpc("any_peer","call_remote")
func catch_up_client():
	print("catching up client " + str(multiplayer.get_unique_id()))
	if !is_multiplayer_authority():
		return
	var client = multiplayer.get_remote_sender_id()
	ProjectileHandler.catch_up_self.rpc_id(client,projectile_array)

@rpc("authority","call_local")
func catch_up_self(server_array : Dictionary):
	for i in server_array:
		var i_dict = server_array.get(i)
		self.spawn_projectile(i_dict[0],i_dict[1],0,i_dict[2],i)


@rpc("any_peer", "call_local","reliable") # This should likely only be called by the server. The clients should be able to tell the server they want to shoot and then the server shoots.
func shoot_ball(pos, dir, force,proj_name):
	if !is_multiplayer_authority(): #ensures that only the authority spawns the bullet which is then replicated across all peers with the mulitplayerspawner node
		return
	spawn_projectile.rpc(pos, dir, force,proj_name,get_new_proj_name(proj_name,multiplayer.get_remote_sender_id()))
	


func get_new_proj_name(name,client):
	var last_proj_int = projectile_counter
	var next_projectile_name = str(name) + str(client) + str(last_proj_int)
	last_proj_int += 1
	return next_projectile_name

@rpc("authority","call_local","reliable")
func spawn_projectile(pos, dir, force,proj_name,node_name):
	var new_bullet = projectile_dictionary.get(proj_name).instantiate()
	new_bullet.name = node_name
	#new_bullet.source = multiplayer.get_remote_sender_id()
	spawn_container.add_child(new_bullet, true)
	new_bullet.global_position = pos
	new_bullet.transform.basis = dir
	new_bullet.get_child(2).body_entered.connect(on_projectile_collide.bind(new_bullet))
	new_bullet.get_child(1).timeout.connect(on_projectile_timeout.bind(new_bullet))
	if !projectile_array.has(new_bullet.name):
		projectile_array.get_or_add(new_bullet.name,[new_bullet.global_position,new_bullet.global_transform.basis, proj_name])



func move_projectiles(delta):
	var space_state = Global.level.get_world_3d().direct_space_state
	for i in spawn_container.get_children():
		var bullet_pos = i.global_position
		var next_pos = bullet_pos + i.transform.basis * Vector3(0,0, proj_speed * delta)
		var query = PhysicsRayQueryParameters3D.create(bullet_pos, next_pos)
		var result = space_state.intersect_ray(query)
		if result.size() > 0:
			print(result.get("collider"))
			print(result)
		#print(result)
		i.position += i.transform.basis * Vector3(0,0, proj_speed * delta)
		if projectile_array.get(i.name):
			projectile_array.set(i.name,[i.global_position,i.global_transform.basis, projectile_array.get(i.name)[2]])
	# This will be used to move all projectiles in the scene. They likely will not be physics objects anymore. I don't think there's any need. This will replace the functions in shoot ball function
	# This function will also be called in a for loop under the process function

@rpc("authority","call_local")
func on_projectile_collide(body,bullet): # Handles projectile collisions with bodies
	if body == null:
		return
	elif body.is_in_group("Enemies") and is_multiplayer_authority():
		body.take_damage.rpc(1,multiplayer.get_unique_id()) # Sends take damage call to all peers to sync
		projectile_array.erase(bullet.name)
		bullet.queue_free()
	elif body.is_in_group("Train"):
		projectile_array.erase(bullet.name)
		bullet.queue_free()
	elif body.is_in_group("Players") and is_multiplayer_authority():
		body.take_damage.rpc(10,multiplayer.get_unique_id()) # Sends take damage call to all peers to sync
		projectile_array.erase(bullet.name)
		bullet.queue_free()
	else:
		projectile_array.erase(bullet.name)
		bullet.queue_free()

func on_projectile_timeout(bullet):
	projectile_array.erase(bullet.name)
	bullet.queue_free()
	
