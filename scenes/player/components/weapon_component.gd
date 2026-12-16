class_name WeaponComponent extends BaseComponent

@export var debug: bool = true

@export_category("Properties")
@export var dispersion : float = 0.05
@export var barrel_length : float = 0

var shoot_direction : Vector3
var animation_player: AnimationPlayer
var audio_player: AudioStreamPlayer3D
var barrel_ray: RayCast3D
var lefthandmarker: Marker3D
var righthandmarker: Marker3D

signal projectile_info
signal weapon_component_play_shoot_animation


func bind(owner: Node):
	super.bind(owner)


func update(_delta: float):
	pass
	#if not actor.is_multiplayer_authority():
	#	return
	#if Input.is_action_just_pressed("shoot"):
	#	shoot_weapon()
	#	var players = actor.get_tree().get_nodes_in_group("Players")
	#	for i in len(players):
	#		if debug:
	#			print("Player rot:",players[i].global_rotation_degrees)
	#			print("Camera rot:",players[i].camera_controller.global_rotation_degrees)
	#			print("Head rot:",players[i].camera_controller.get_node("Head").global_rotation_degrees)


func shoot_weapon():#Function to shoot the weapon
	#weapon_component_play_shoot_animation.emit()
	if actor.current_item is not Weapon:
		#print(actor.multiplayer.get_unique_id())
		#print(actor.current_item)
		return
	if !actor.current_item.shootable:
		return
	var dir = get_shoot_direction()
	projectile_info.emit(barrel_ray.global_position, dir, actor.current_item.projectile_speed, actor.current_item.name) #send signal back to playercontroller with information on the projectile
	if animation_player != null and audio_player != null:
		weapon_component_play_shoot_animation.emit()


func get_shoot_direction(): #Function to determine correct direction to fire projectile. TO DO change this function to just take the raycast from the gun but this requires the gun moving with camera.
	# This will eventually just follow the raycast node in each weapon for the shooting position and direction of the bullet making this entire function obsolete. 
	if barrel_ray:
		return barrel_ray.global_transform.basis
	if actor.player_node == null:
		return shoot_direction
	if actor.player_node.is_in_group("Players"): # Or maybe we can somehow sync a raycast from the viewport/camera to the raycast of the weapon. Then there would still be a need for the way players handle weapon aiming and the way enemies handle it
		var viewport_rect = actor.get_viewport().get_visible_rect().size
		var raycast_start = actor.camera.project_ray_origin(viewport_rect / 2)
		var raycast_end = raycast_start + actor.camera.project_ray_normal(viewport_rect / 2) * 200
		return (raycast_end - raycast_start).normalized()
	else:
		return shoot_direction


#@rpc("any_peer","call_local")
#func play_shoot_animation():
#	animation_player.play("shoot")
#	audio_player.play()


func add_dispersion():
	shoot_direction = (shoot_direction + Vector3(randf_range(-dispersion,dispersion), randf_range(-dispersion,dispersion), randf_range(-dispersion,dispersion))).normalized()


func _on_simple_enemy_shoot_weapon_main(target):
	shoot_direction = (target.global_position + Vector3(0,1,0) - actor.global_position).normalized() # Likely should be moved into the get_shoot_direction function
	add_dispersion()
	shoot_weapon()


func _on_player_shoot_weapon():
	shoot_weapon()


func _on_item_controller_play_shoot_animation():
	animation_player.play("shoot")
	audio_player.play()
