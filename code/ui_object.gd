extends Node2D

@onready var label: Label = $Name
@onready var line_2d: Line2D = $Line2D

var text: String = "text"
var life_time: float = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	modulate = Color(5, 0, 0, 5)
	

	var player_position: Vector2 = get_tree().get_nodes_in_group("player").pop_back().global_position
	var buf = global_position
	var line_node: int
	
	if player_position.x > global_position.x:
		line_node = -1
		global_position = global_position + Vector2(-100,0)
	else:
		line_node = 0
		global_position = global_position + Vector2(100,0)
	
	if player_position.y > global_position.y:
		global_position = global_position + Vector2(0,-75)
	else:
		global_position = global_position + Vector2(0,75)
	
	line_2d.add_point(to_local(buf), line_node)
	label.text = text

func _physics_process(delta: float) -> void:
	modulate.a = life_time * 5
	if life_time > 0:
		life_time = life_time - delta
	else:
		queue_free()
