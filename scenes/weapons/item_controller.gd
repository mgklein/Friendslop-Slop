@tool
class_name ItemController
extends Node3D
#Handles all weapon interaction for the individual player or parent


@onready var item_mesh: PackedScene

@export var camera : Camera3D
@export var projectileraycast: RayCast3D

@export var player_node : CharacterBody3D

@export var dispersion : float = 0.05
@export var barrel_length : float = 0
var shoot_direction : Vector3
var animation_player: AnimationPlayer
var audio_player: AudioStreamPlayer3D
var barrel_ray: RayCast3D

var current_item: Holdable
var item1: Holdable
var item2: Holdable



var item_dict : Dictionary[int, Holdable] = {1:preload("uid://dbdq1fum4tksn"), 2:null, 3:preload("res://assets/weapons/gunemplacement/gunemplacement_mg_test.tres")}

signal projectile_info

# Called when the node enters the scene tree for the first time.
func _ready():
	if player_node == null:
		return
	if player_node.is_in_group("Players"):
		print("parent is player")
		camera = %Camera3D
	item1 = preload("uid://dbdq1fum4tksn") #AK resource
	item2 = null
	if not is_multiplayer_authority():
		return
	await get_tree().process_frame
	if Global.game_controller.current_hud and Global.game_controller.current_hud is PlayerHUD:
		Global.game_controller.current_hud.item_1_texture.texture = item1.icon


@rpc("any_peer","call_local")
func load_item(item_key: int): #function to initialize the weapon. Call this when switching or starting
	current_item = item_dict[item_key]
	if not current_item:
		return
	item_mesh = current_item.mesh
	var item_model = item_mesh.instantiate()
	add_child(item_model,true)
	item_model.position = current_item.position
	item_model.rotation_degrees = current_item.rotation
	var num_childs = item_model.get_child_count()
	if item_model.get_child(num_childs-3) is RayCast3D:
		barrel_ray = item_model.get_child(num_childs-3) # Selects the last node as the animationplayer. Ensure the animation player is placed as the last node in the weapon model scene. Also ensure that the animation is named "shoot"
	if item_model.get_child(num_childs-2) is AnimationPlayer:
		animation_player = item_model.get_child(num_childs-2) # Selects the last node as the animationplayer. Ensure the animation player is placed as the last node in the weapon model scene. Also ensure that the animation is named "shoot"
	if item_model.get_child(num_childs-1) is AudioStreamPlayer3D:
		audio_player = item_model.get_child(num_childs-1) # Selects the last node as the audioplayer


@rpc("any_peer","call_local")
func unload_item():
	for child in get_children():
		child.queue_free()
	current_item = null
	animation_player = null
	audio_player = null


@rpc("any_peer","call_local")
func play_shoot_animation():
	animation_player.play("shoot")
	audio_player.play()


#@rpc("any_peer", "call_local")
func shoot_weapon():#Function to shoot the weapon
	if current_item is not Weapon:
		return
	if !current_item.shootable:
		return
	var dir = get_shoot_direction()
	projectile_info.emit(barrel_ray.global_position, dir, current_item.projectile_speed,current_item.name) #send signal back to playercontroller with information on the projectile
	if animation_player != null and audio_player != null:
		play_shoot_animation.rpc()


func get_shoot_direction(): #Function to determine correct direction to fire projectile. TO DO change this function to just take the raycast from the gun but this requires the gun moving with camera.
	# This will eventually just follow the raycast node in each weapon for the shooting position and direction of the bullet making this entire function obsolete. 
	if barrel_ray:
		return barrel_ray.global_transform.basis
	if player_node == null:
		return shoot_direction
	if player_node.is_in_group("Players"): # Or maybe we can somehow sync a raycast from the viewport/camera to the raycast of the weapon. Then there would still be a need for the way players handle weapon aiming and the way enemies handle it
		var viewport_rect = get_viewport().get_visible_rect().size
		var raycast_start = camera.project_ray_origin(viewport_rect / 2)
		var raycast_end = raycast_start + camera.project_ray_normal(viewport_rect / 2) * 200
		return (raycast_end - raycast_start).normalized()
	else:
		return shoot_direction

func _on_player_controller_shoot_weapon(): #From playercontroller script upon shoot button
	shoot_weapon()

func add_dispersion():
	shoot_direction = (shoot_direction + Vector3(randf_range(-dispersion,dispersion), randf_range(-dispersion,dispersion), randf_range(-dispersion,dispersion))).normalized()


func _on_simple_enemy_shoot_weapon_main(target):
	shoot_direction = (target.global_position + Vector3(0,1,0) - global_position).normalized() # Likely should be moved into the get_shoot_direction function
	add_dispersion()
	shoot_weapon()
