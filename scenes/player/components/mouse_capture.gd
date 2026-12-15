class_name MouseCaptureComponent extends BaseComponent

@export var debug : bool = false
@export_category("Mouse Capture Settings")
@export var current_mouse_mode : Input.MouseMode = Input.MOUSE_MODE_CAPTURED
@export var mouse_sensitivity : float = 0.005


var _capture_mouse : bool
var _mouse_input : Vector2


func bind(owner: Node):
	super.bind(owner)
	Input.mouse_mode = current_mouse_mode


func update(_delta: float) -> void:
	#_mouse_input = Vector2.ZERO
	if not Global.game_controller.current_menu:
		return
	if Global.game_controller.current_menu.visible:
		current_mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		current_mouse_mode = Input.MOUSE_MODE_CAPTURED
	Input.mouse_mode = current_mouse_mode


func handle_mouse_input(event: InputEvent) -> void:
	_capture_mouse = event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if _capture_mouse:
		_mouse_input.x += -event.screen_relative.x * mouse_sensitivity
		_mouse_input.y += -event.screen_relative.y * mouse_sensitivity
	if debug:
		print(_mouse_input)


func consume_mouse_input() -> Vector2:
	var input := _mouse_input
	_mouse_input = Vector2.ZERO
	return input
