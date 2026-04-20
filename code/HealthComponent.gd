class_name HealthComponent
extends Node

@export var max_health = 1
@onready var health = max_health
var cd_damage_taken: float = 0
var can_take_hit: bool = true 

signal health_changed
signal damage_received
signal health_restored
signal died

func _process(delta: float) -> void:
	if not can_take_hit:
		cd_damage_taken += delta
		if cd_damage_taken >= 1:
			can_take_hit = true
			cd_damage_taken = 0.0

func get_hit(damage: int):
	if can_take_hit != true:
		return
		
	health = clamp(health - damage, 0, max_health)
	
	can_take_hit = false
	
	damage_received.emit()
	health_changed.emit()
	
	if health <= 0:
		died.emit()

func heal(value: int):
	health = clamp(health + value, 0, max_health)
	
	health_restored.emit()
	health_changed.emit()
