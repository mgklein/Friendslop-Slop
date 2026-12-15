class_name BaseComponent extends Resource


var actor: Node


func update(_delta: float) -> void:
	pass


func bind(p_actor: Node) -> void:
	actor = p_actor
