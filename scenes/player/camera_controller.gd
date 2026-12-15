class_name CameraController
extends Node3D


const DEFAULT_HEIGHT: float = 1.5

@export var debug : bool = false
@export_category("References")
@export var player_controller : PlayerController
@export_category("Components")
@export var components: Array[BaseComponent]
#@export var head: MeshInstance3D
@export_category("Camera Settings")
@export_group("Camera Tilt")
@export_range(-90, -60) var tilt_lower_limit : int = -90
@export_range(60, 90) var tilt_upper_limit : int = 90
@export_group("Crouch Vertical Movement")
@export var crouch_offset: float = 0.5
@export var crouch_speed: float = 3.0

var _rotation : Vector3
var _lock_camera: bool = false


func _ready() -> void:
	for i in components.size():
		components[i] = components[i].duplicate(true)
	_bind_components()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_update_components(delta)
	if not _lock_camera:
		update_camera_rotation(get_component(MouseCaptureComponent).consume_mouse_input())


func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	get_component(MouseCaptureComponent).handle_mouse_input(event)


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


func update_camera_rotation(input: Vector2) -> void: # This will also update a weapon handler node to ensure the weapon is matching what is going on with the viewport
	_rotation.x += input.y
	_rotation.y += input.x
	_rotation.x = clamp(_rotation.x, deg_to_rad(tilt_lower_limit), deg_to_rad(tilt_upper_limit))
	
	var _player_rotation = Vector3(0.0, _rotation.y, 0.0)
	var _camera_rotation = Vector3(_rotation.x, 0.0, 0.0)
	transform.basis = Basis.from_euler(_camera_rotation)
	#head.rotate_y(_rotation.y)
	player_controller.update_rotation(input.x)
	
	rotation.z = 0.0


func _on_player_controller_lock_camera() -> void:
	_lock_camera = true


func update_camera_height(delta: float, direction: int) -> void:
	if position.y >= crouch_offset and position.y <= DEFAULT_HEIGHT:
		position.y = clampf(position.y + (crouch_speed * direction) * delta, crouch_offset, DEFAULT_HEIGHT)
