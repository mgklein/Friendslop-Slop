class_name PlayerHUD
extends Control


@onready var item_1_box: PanelContainer = %Item1Box
@onready var item_1_texture: TextureRect = %Item1Texture
@onready var item_2_box: PanelContainer = %Item2Box
@onready var item_2_texture: TextureRect = %Item2Texture
@onready var hit_marker: Label = %HitMarker
@onready var health_int: Label = %HealthInt
@onready var score_int: Label = %ScoreInt
@onready var revive_text: Label = $Container/ReviveText
@onready var interactable_label: Label = %InteractableLabel

var revive_status = 1 # positive is alive, negative means revive text should show

var ACTIVE_BORDER := preload("uid://biq53sukhx62x")
var INACTIVE_BORDER := preload("uid://bm0ybhaadnejs")


func _ready() -> void:
	hit_marker.hide()
	interactable_label.hide()
	health_int.text = "100"
	revive_text.hide()

func update_score():
	pass

func update_health(current_health):
	health_int.text = str(current_health)

func revive_text_visible():
	if revive_status == 1:
		revive_status = -1
		revive_text.show()
	else:
		revive_status = 1
		revive_text.hide()
