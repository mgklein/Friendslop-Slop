class_name PlayerHUD
extends Control


@onready var item_1_box: PanelContainer = %Item1Box
@onready var item_1_texture: TextureRect = %Item1Texture
@onready var item_2_box: PanelContainer = %Item2Box
@onready var item_2_texture: TextureRect = %Item2Texture
@onready var hit_marker: Label = %HitMarker


var ACTIVE_BORDER := preload("uid://biq53sukhx62x")
var INACTIVE_BORDER := preload("uid://bm0ybhaadnejs")


func _ready() -> void:
	hit_marker.hide()
