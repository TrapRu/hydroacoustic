extends Node

signal btn_up
signal btn_down
signal btn_left
signal btn_right

signal sonar_mode_changed
signal player_take_hit

signal restart
signal finish

var sonar_work: bool = false
var sonar_mode: bool = false
var finish_position: Vector2
var finish_radius: float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
