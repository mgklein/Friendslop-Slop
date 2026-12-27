class_name Train
extends AnimatableBody3D

@export_category("Interactables")
@export_subgroup("Direction Lever")
@export var direction_lever_mesh: MeshInstance3D
@export var direction_lever_collider: CollisionShape3D
@export_subgroup("Engine Lever")
@export var engine_lever_mesh: MeshInstance3D
@export var engine_lever_collider: CollisionShape3D

#var mesh_dictionary: Dictionary[StringName, MeshInstance3D] = {
#	direction_lever_collider.name:direction_lever_mesh,
#	engine_lever_collider.name:engine_lever_mesh
#	}
#var outline: MeshInstance3D # this holds the outline mesh of whatever interactable the player is looking at

@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	TrainController.train = self
	TrainController.animation_player = animation_player


func interact(name_of_interactable: StringName):
	match name_of_interactable:
		direction_lever_collider.name:
			rpc("sync_train_direction")
		engine_lever_collider.name:
			rpc("sync_train_moving")
		_:
			print("Bad interact call")


@rpc("any_peer", "call_local", "reliable")
func sync_train_direction():
	TrainController.update_train_direction.emit()


@rpc("any_peer", "call_local", "reliable")
func sync_train_moving():
	TrainController.update_train_moving.emit()
