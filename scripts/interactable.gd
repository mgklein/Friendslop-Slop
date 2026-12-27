class_name Interactable extends Node


@export var interactable_mesh: MeshInstance3D


var outline: MeshInstance3D


func _ready() -> void:
	outline = MeshInstance3D.new()
	outline.mesh = interactable_mesh.mesh.create_outline(0.03)
	outline.material_override = preload("res://assets/textures/train_lever_highlight.tres")
	interactable_mesh.add_child(outline)
	outline.hide()


func interact():
	owner.interact(name)


#func show_highlight():
#	owner.show_highlight(name)
#
#
#func hide_highlight():
#	owner.hide_highlight(name)


func show_highlight():
	outline.show()


func hide_highlight():
	outline.hide()
