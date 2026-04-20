extends Node2D

@onready var finish: Area2D = $Finish
@onready var collision_shape_2d: CollisionShape2D = $Finish/CollisionShape2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.finish_position = finish.global_position
	Global.finish_radius = collision_shape_2d.shape.radius


func _on_finish_body_entered(body: Node2D) -> void:
	if get_tree().get_nodes_in_group("player").has(body):
		Global.finish.emit()
