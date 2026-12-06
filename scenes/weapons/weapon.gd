class_name Weapon extends Holdable


@export_category("Shootable Settings")
@export var shootable: bool
@export var max_ammo: int
@export var is_hitscan: bool
@export var range: float
@export_category("Projectile Settings")
@export var projectile_speed: int
@export var projectile_scene: PackedScene
