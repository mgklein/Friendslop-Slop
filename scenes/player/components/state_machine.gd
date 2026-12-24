class_name PlayerStateMachine
extends Node


@export var debug: bool = false
@export_category("References")
@export var player_controller: PlayerController
@export var item_controller: ItemController


func _process(_delta: float) -> void:
	if player_controller:
		if player_controller.looked_at_collision:
			player_controller.state_chart.set_expression_property("Looked_at_collision: ", player_controller.looked_at_collision.name)
		var collision = player_controller.get_last_slide_collision()
		if collision:
			var collider = collision.get_collider()
			player_controller.state_chart.set_expression_property("Standing on", collider.name)
		#if player_controller.interaction_raycast.is_colliding():
		#	var raycast_collider = player_controller.interaction_raycast.get_collider()
		#	if raycast_collider is CollisionObject3D:
		#		var shape_index = player_controller.interaction_raycast.get_collider_shape()
		#		var shape_owner_id = raycast_collider.shape_find_owner(shape_index)
		#		player_controller.state_chart.set_expression_property("Raycast collider: ", raycast_collider.shape_owner_get_owner(shape_owner_id).name)
