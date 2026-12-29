class_name PlayerController
extends CharacterBody3D


@export var debug: bool = false
@export_category("Components")
@export var components: Array[BaseComponent]
@export_category("References")
@export var state_chart: StateChart
@export var standing_collision: CollisionShape3D
@export var crouching_collision: CollisionShape3D
@export var crouch_check: ShapeCast3D
@export var interaction_raycast: RayCast3D
@export var standing_raycast: RayCast3D
@export var item_controller: ItemController
@export var player_animation_tree: AnimationTree
@export var player_model: Node3D
@export var right_hand_IK: TwoBoneIK3D
@export var left_hand_IK: TwoBoneIK3D
@export var right_hand_transform: CopyTransformModifier3D
@export var left_hand_transform: CopyTransformModifier3D
@export_category("Movement Settings")
@export_group("Easing")
@export var acceleration: float = 0.2
@export var deceleration: float = 0.5
@export_group("Speed")
@export var default_speed: float = 7.0
@export var sprint_speed: float = 3.0
@export var crouch_speed: float = -5.0
@export_category("Jump Settings")
@export var jump_velocity: float = 7.0


var _input_dir: Vector2 = Vector2.ZERO
var _movement_velocity: Vector3 = Vector3.ZERO
var sprint_modifier: float = 0.0
var crouch_modifier: float = 0.0
var speed: float = 0.0
var state_downed : bool = false

@onready var camera: Camera3D = %Camera3D
@onready var camera_controller: Node3D = %CameraController
@onready var nameplate: Label3D = $Nameplate
@onready var hit_marker: Label = %HitMarker

@onready var sound_hit: AudioStreamPlayer = %SoundHit
@onready var sound_ping: AudioStreamPlayer = %SoundPing

signal shoot_weapon

var immobile := false
var looked_at_collision: Node = null # to store collider currently being looked at

func _enter_tree() -> void:
	set_multiplayer_authority(int(name))


func _ready() -> void:
	add_to_group("Players")
	nameplate.text = name
	hit_marker.hide()
	
	for i in components.size():
		components[i] = components[i].duplicate(true)
	_bind_components()
	#await get_tree().process_frame
	get_component(HealthComponent).died.connect(_on_health_component_died)
	get_component(HealthComponent).health_changed.connect(_update_health_hud)
	shoot_weapon.connect(item_controller.get_component(WeaponComponent)._on_player_shoot_weapon)
	item_controller.get_component(WeaponComponent).projectile_info.connect(_on_weapon_projectile_info)
	item_controller.hand_markers.connect(_update_hand_markers)
	if not is_multiplayer_authority():
		set_process(false)
		set_physics_process(false)
		#process_mode = Node.PROCESS_MODE_DISABLED
		return
	# Now guaranteed to be multiplayer authority
	if multiplayer.get_unique_id() != 1:
		ProjectileHandler.catch_up_client.rpc_id(1)
	
	Global.game_controller.player_controller = self
	if Global.username: nameplate.text = Global.username
	camera.current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	DisplayServer.clipboard_set(Network.tube_client.session_id)
	platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_ADD_VELOCITY


func _process(delta: float) -> void:
	if immobile:
		return
	#print(str(multiplayer.get_unique_id()) + " is in position " + str(global_position))
	_update_components(delta)
	
	var new_collision: Node = null
	var new_collision_parent: Node = null
	var interactor: Node = null
	if interaction_raycast.is_colliding():
		var collider = interaction_raycast.get_collider()
		if collider is CollisionObject3D:
			var shape_index = interaction_raycast.get_collider_shape()
			var shape_owner_id = collider.shape_find_owner(shape_index)
			new_collision = collider.shape_owner_get_owner(shape_owner_id)
			new_collision_parent = new_collision.get_parent()
		else:
			interactor = interaction_raycast.get_collider()

	if new_collision != looked_at_collision:
		if looked_at_collision and looked_at_collision is Interactable:
			looked_at_collision.hide_highlight()
			if Global.game_controller.current_hud.interactable_label:
				Global.game_controller.current_hud.interactable_label.hide()
		
		#if new_collision is Interactable:
		looked_at_collision = new_collision
		
		if looked_at_collision and looked_at_collision is Interactable:
			looked_at_collision.show_highlight()
			if Global.game_controller.current_hud.interactable_label:
				Global.game_controller.current_hud.interactable_label.text = "Press E: " + looked_at_collision.name
				Global.game_controller.current_hud.interactable_label.show()
	
	if Input.is_action_just_pressed("shoot"):
		shoot_weapon.emit()
		var players = get_tree().get_nodes_in_group("Players")
		for i in len(players):
			if debug:
				print("Player rot:",players[i].global_rotation_degrees)
				print("Camera rot:",players[i].camera_controller.global_rotation_degrees)
				print("Head rot:",players[i].camera_controller.get_node("Head").global_rotation_degrees)
	
	if Input.is_action_just_pressed("interact") and looked_at_collision and looked_at_collision is Interactable:
		var collider_parent = looked_at_collision.get_parent()
		#var parent_have_health = collider_parent.has_method("take_damage")
		if item_controller.current_item and item_controller.current_item.name == "Wrench":
			looked_at_collision.interact()
		if collider_parent.is_in_group("Players"):
			collider_parent.revived.rpc()
	
	if Input.is_action_just_pressed("interact") and looked_at_collision and new_collision_parent.is_in_group("Players"):
		new_collision_parent.revived.rpc()
		#var parent_have_health = collider_parent.has_method("take_damage")
	if Input.is_action_just_pressed("interact") and interactor:
		print(interactor.name)
		if interactor.name.contains("Selector"):
			Global.update_mission(interactor.name)
	elif Input.is_action_just_pressed("interact") and looked_at_collision:
		var parent = looked_at_collision.get_parent().get_parent()
		if parent.name.contains("MissionCube"):
			parent.interact()
			print(looked_at_collision.get_parent().get_parent().name)



func _physics_process(delta: float) -> void:
	#rotate_y(delta)
	#print(rotation.y)
	# Add the gravity.
	if immobile:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta

	var speed_modifier = sprint_modifier + crouch_modifier
	speed = default_speed + speed_modifier

	_input_dir = Input.get_vector("left", "right", "forward", "backward")
	var current_velocity = Vector2(_movement_velocity.x, _movement_velocity.z)
	var direction = (transform.basis * Vector3(_input_dir.x, 0, _input_dir.y)).normalized()
	
	if immobile:
		direction = Vector3.ZERO
	
	if direction:
		current_velocity = lerp(current_velocity, Vector2(direction.x, direction.z) * speed, acceleration)
	else:
		current_velocity = current_velocity.move_toward(Vector2.ZERO, deceleration)
	
	_movement_velocity = Vector3(current_velocity.x, velocity.y, current_velocity.y)
	velocity = _movement_velocity
	
	# Handle jump.
	#if Input.is_action_just_pressed("jump") and is_on_floor():
		#velocity.y = JUMP_VELOCITY

	move_and_slide()


func _update_components(delta):
	for comp: BaseComponent in components:
		comp.update(delta)


func _bind_components():
	for comp: BaseComponent in components:
		comp.bind(self)


func get_component(request: Object):
	for comp: BaseComponent in components:
		if is_instance_of(comp,request):
			return comp
	return null


func update_rotation(rotation_input) -> void:
	rotate_y(rotation_input)
	#global_transform.basis = Basis.from_euler(rotation_input)


func sprint() -> void:
	sprint_modifier = sprint_speed


func walk() -> void:
	sprint_modifier = 0.0


func stand() -> void:
	crouch_modifier = 0.0
	standing_collision.disabled = false
	crouching_collision.disabled = true


func crouch() -> void:
	crouch_modifier = crouch_speed
	standing_collision.disabled = true
	crouching_collision.disabled = false


func jump() -> void:
	velocity.y += jump_velocity


#func shoot():
#	shoot_weapon.emit() #upon shoot button press, send signal to weapon child node

@rpc("any_peer","call_local") # Can receive damage call from only server projectile handler
func take_damage(damage, source):
	get_component(HealthComponent).take_damage(damage)

@rpc("any_peer", "call_local")
func register_hit(is_dead = false):#commenting this function out. Currently just returning
	return
	if is_dead:
		sound_ping.play()
	else:
		sound_hit.play()
	
	hit_marker.show()
	await get_tree().create_timer(0.2).timeout
	hit_marker.hide()


@rpc("any_peer", "call_local", "reliable")
func sync_train_direction():
	TrainController.update_train_direction.emit()


@rpc("any_peer", "call_local", "reliable")
func sync_train_moving():
	TrainController.update_train_moving.emit()

@rpc("any_peer", "call_local", "reliable")
func revived():
	if immobile:
		get_component(HealthComponent).heal(10)
		immobile = false
		if is_multiplayer_authority():
			Global.game_controller.current_hud.revive_text_visible()


func _on_weapon_projectile_info(projectile_position,projectile_rotation,projectile_speed,weapon_name): #From weapon child node, this is sent to the projectilehandler singleton
	ProjectileHandler.shoot_ball.rpc_id(1,projectile_position,projectile_rotation, projectile_speed,weapon_name)


func _on_health_component_died():
	immobile = true
	if is_multiplayer_authority():
		Global.game_controller.current_hud.revive_text_visible()


func _update_hand_markers(right,left):
	if left:
		var left_path = left.get_path()
		left_hand_IK.set_target_node(0,left_path)
		left_hand_transform.set_reference_node(0,left_path)
	if right:
		var right_path = right.get_path()
		right_hand_IK.set_target_node(0,right_path)
		right_hand_transform.set_reference_node(0,right_path)


func _update_health_hud(current_health,max_health):
	if is_multiplayer_authority():
		Global.game_controller.current_hud.update_health(current_health)
