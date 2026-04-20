extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.restart.connect(restart)
	Global.finish.connect(finish)

func restart():
	get_tree().root.add_child(load("res://scene/start_scene.tscn").instantiate())
	queue_free()

func finish():
	get_tree().root.add_child(load("res://scene/finish_scene.tscn").instantiate())
	queue_free()
