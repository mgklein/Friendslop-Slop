extends PlayerState


func _on_no_item_state_entered() -> void:
	item_controller.unload_item.rpc()


func _on_no_item_state_processing(_delta: float) -> void:
	if !is_multiplayer_authority():
		return
	if Input.is_action_just_pressed("inventory1"):
		player_controller.state_chart.send_event("onItem1")
	if Input.is_action_just_pressed("inventory2"):
		player_controller.state_chart.send_event("onItem2")
