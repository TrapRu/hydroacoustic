extends CharacterBody2D

@onready var timer: Timer = $Timer

@export var rotation_speed: float = 0.5

@export_group("Атака")
@export var bullet_scene: PackedScene
@export var projectile_speed: float = 100
@export var shoot_threshold: float = 0.01

var _prev_player_pos: Vector2
var _player_velocity: Vector2
var _last_signal_time: float = 0.0
var _target_point: Vector2 = Vector2.ZERO
var _has_target: bool = false

func _ready() -> void:
	rotation_degrees = randf() * 360

## Получение текущей позицию игрока
func update_player_data(current_pos: Vector2) -> void:
	var current_time = Time.get_unix_time_from_system()
	var delta_t = current_time - _last_signal_time
	
	if _last_signal_time > 0 and delta_t > 0:
		_player_velocity = (current_pos - _prev_player_pos) / delta_t
		_target_point = _calculate_intercept_point(global_position, current_pos, _player_velocity, projectile_speed)
		_has_target = true
	
	_prev_player_pos = current_pos
	_last_signal_time = current_time

func _physics_process(delta: float) -> void:
	if not _has_target:
		return
		
	_rotate_and_fire(delta)
	
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i).get_collider()
		if get_tree().get_nodes_in_group("player").has(collision):
			update_player_data(collision.global_position)

## Вычисление вектора движения игрока с упреждением по времени
func _calculate_intercept_point(shooter_pos: Vector2, target_pos: Vector2, target_vel: Vector2, bullet_spd: float) -> Vector2:
	var to_target = target_pos - shooter_pos
	
	var a = target_vel.length_squared() - pow(bullet_spd, 2)
	var b = 2.0 * to_target.dot(target_vel)
	var c = to_target.length_squared()
	
	var discriminant = b*b - 4.0*a*c
	
	if discriminant < 0:
		return target_pos + target_vel * 1.0 
		
	var t1 = (-b + sqrt(discriminant)) / (2.0 * a)
	var t2 = (-b - sqrt(discriminant)) / (2.0 * a)
	
	var t = 0.0
	if t1 > 0 and t2 > 0: t = min(t1, t2)
	elif t1 > 0: t = t1
	elif t2 > 0: t = t2
	
	return target_pos + target_vel * t

func _rotate_and_fire(delta: float) -> void:
	var angle_to_target = global_position.angle_to_point(_target_point)
	
	global_rotation = rotate_toward(global_rotation, angle_to_target, rotation_speed * delta)
	
	var angle_diff = abs(angle_difference(global_rotation, angle_to_target))
	if angle_diff < shoot_threshold:
		_fire()

func _fire() -> void:
	if not timer.is_stopped():
		_has_target = false
		return
	if bullet_scene:
		timer.start()
		var bullet = bullet_scene.instantiate()
		bullet.global_position = global_position
		bullet.global_rotation = global_rotation
		
		get_tree().root.add_child(bullet)
		
		_has_target = false
