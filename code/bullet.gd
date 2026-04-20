extends RigidBody2D

@export var speed: float = 100
var life_time: float = 20

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var forward_direction = global_transform.x
	var final_impulse = forward_direction * speed
	
	apply_central_impulse(final_impulse)

func _physics_process(delta: float) -> void:
	if life_time > 0:
		life_time = life_time - delta
	else:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if get_tree().get_nodes_in_group("player").has(body):
		body.get_node("HealthComponent").get_hit(1)
		
	queue_free()
