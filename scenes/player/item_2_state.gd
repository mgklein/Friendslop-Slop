extends PlayerState


func _on_item_2_state_exited() -> void:
	if Global.game_controller.current_hud is PlayerHUD:
		Global.game_controller.current_hud.item_2_box.add_theme_stylebox_override("panel", Global.game_controller.current_hud.INACTIVE_BORDER)


func _on_item_2_state_entered() -> void:
	if Global.game_controller.current_hud is PlayerHUD:
		Global.game_controller.current_hud.item_2_box.add_theme_stylebox_override("panel", Global.game_controller.current_hud.ACTIVE_BORDER)
	if item_controller:
		item_controller.unload_item.rpc()
		item_controller.load_item.rpc(2)


func _on_item_2_state_processing(_delta: float) -> void:
	if !is_multiplayer_authority():
		return
	if Input.is_action_just_pressed("inventory1"):
		player_controller.state_chart.send_event("onItem1")
	if Input.is_action_just_pressed("inventory2"):
		player_controller.state_chart.send_event("onNoItem")
