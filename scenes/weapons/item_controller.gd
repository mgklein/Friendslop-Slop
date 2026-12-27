#@tool
class_name ItemController
extends Node3D
#Handles all weapon interaction for the individual player or parent


@export_category("Components")
@export var components: Array[BaseComponent]
@export_category("References")
@export var camera : Camera3D
@export var projectileraycast: RayCast3D
@export var player_node : CharacterBody3D


var item_mesh: PackedScene

var current_item: Holdable
var item1: Holdable
var item2: Holdable

var item_dict : Dictionary[int, Holdable] = {1:preload("uid://dbdq1fum4tksn"), 2:preload("uid://bspi8crd7jig"), 3:preload("res://assets/weapons/gunemplacement/gunemplacement_mg_test.tres")}

signal item_controller_play_animation_controller
signal hand_markers

# Called when the node enters the scene tree for the first time.
func _ready():
	for i in components.size():
		components[i] = components[i].duplicate(true)
	_bind_components()
	get_component(WeaponComponent).weapon_component_play_shoot_animation.connect(_on_weapon_component_shoot_animation)
	item_controller_play_animation_controller.connect(get_component(WeaponComponent)._on_item_controller_play_shoot_animation)
	if player_node == null:
		return
	if player_node.is_in_group("Players"):
		print("parent is player")
		camera = %Camera3D
	item1 = preload("uid://dbdq1fum4tksn") #AK resource
	item2 = preload("uid://bspi8crd7jig") # Wrench
	if not is_multiplayer_authority():
		return
	await get_tree().process_frame
	if Global.game_controller.current_hud and Global.game_controller.current_hud is PlayerHUD:
		Global.game_controller.current_hud.item_1_texture.texture = item1.icon
		Global.game_controller.current_hud.item_2_texture.texture = item2.icon


func _process(delta: float) -> void:
	_update_components(delta)
	#print(current_item)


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
	var weapon_comp = get_component(WeaponComponent)
	for i in item_model.get_children():
		if i is RayCast3D:
			weapon_comp.barrel_ray = i # Selects the last node as the animationplayer. Ensure the animation player is placed as the last node in the weapon model scene. Also ensure that the animation is named "shoot"
		if i is AnimationPlayer:
			weapon_comp.animation_player = i # Selects the last node as the animationplayer. Ensure the animation player is placed as the last node in the weapon model scene. Also ensure that the animation is named "shoot"
		if i is AudioStreamPlayer3D:
			weapon_comp.audio_player = i # Selects the last node as the audioplayer
		if i is Marker3D and i.name == "righthandmarker":
			weapon_comp.righthandmarker = i
		if i is Marker3D and i.name == "lefthandmarker":
			weapon_comp.lefthandmarker = i
	hand_markers.emit(weapon_comp.righthandmarker,weapon_comp.lefthandmarker)

@rpc("any_peer","call_local")
func unload_item():
	for child in get_children():
		child.queue_free()
	var weapon_comp = get_component(WeaponComponent)
	current_item = null
	weapon_comp.animation_player = null
	weapon_comp.audio_player = null


#func _on_player_controller_shoot_weapon(): #From playercontroller script upon shoot button
#	shoot_weapon()


func _on_weapon_component_shoot_animation():
	play_shoot_animation.rpc()


@rpc("any_peer", "call_local")
func play_shoot_animation():
	item_controller_play_animation_controller.emit()
