extends Node2D

@onready var sprite_2d: Sprite2D = $Sprite2D

var life_time: float = 2
var color: Color = Color(0,0,0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite_2d.modulate = color
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	modulate.a = life_time
	if life_time > 0:
		life_time = life_time - delta
	else:
		queue_free()
