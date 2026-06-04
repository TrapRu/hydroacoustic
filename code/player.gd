extends CharacterBody2D

@onready var health_component: HealthComponent = $HealthComponent
@onready var camera_2d: Camera2D = $Camera2D
@onready var sonar: RayCast2D = $SonarSlot/Sonar
@onready var sonar_slot: Node2D = $SonarSlot
@onready var mesh_instance_2d: MeshInstance2D = $SonarSlot/Sonar/MeshInstance2D
@onready var icon: Sprite2D = $Icon

@export_group("Сигнал")
@export var signal_scene: PackedScene
@export var signal_ui_scene: PackedScene
@export var signal_length: float = 600
@export var signal_rotation: float = 0.075
@export var signal_mode_scale: float = 2

@export_group("Движение")
var speed: float = 0
var current_speed: float = 0
@export var max_speed: float = 50
@export var btn_speed_strength: float = 10

@export_group("Поворот")
var rotation_speed: float = 0
var current_rotation_speed: float = 0
@export var max_rotation_speed: float = 0.5
@export var btn_rotation_strength: float = 0.1

@export_group("Звуки")
@export var target_warning_sound: AudioStream
@export var get_hit_sound: AudioStream
@export var engine_sound: AudioStream

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sonar_slot.modulate = sonar_slot.modulate * 5
	icon.modulate = icon.modulate * 2
	
	health_component.health_changed.connect(health_changed)
	health_component.health_restored.connect(health_restored)
	health_component.damage_received.connect(damage_received)
	health_component.died.connect(died)
	
	Global.btn_up.connect(move_up)
	Global.btn_down.connect(move_down)
	Global.btn_left.connect(rotate_left)
	Global.btn_right.connect(rotate_right)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not Global.sonar_mode:
		camera_2d.zoom = Vector2(0.5, 0.5)
		sonar.target_position = Vector2(0, -signal_length)
		mesh_instance_2d.scale = Vector2(1,1)
		sonar.rotate(signal_rotation)
	else:
		camera_2d.zoom = Vector2(0.5, 0.5) / signal_mode_scale
		sonar.target_position = Vector2(0, -signal_length) * signal_mode_scale
		mesh_instance_2d.scale = Vector2(1, 1) * signal_mode_scale
		sonar.rotate(signal_rotation / signal_mode_scale) 
	
	if Global.sonar_work:
		sonar_slot.visible = true
		sonar_process()
	else:
		sonar_slot.visible = false
	
	#if current_speed > 1:
	#	SoundManager.play_sound_set_volume(engine_sound, current_speed / 10 - 10)
	
	current_rotation_speed = lerpf(current_rotation_speed, rotation_speed, 0.1)
	rotate(current_rotation_speed * delta)
	
	current_speed = lerpf(current_speed, speed, 0.1)
	velocity = -transform.y * current_speed
	
	move_and_slide()
	
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i).get_collider()
		if get_tree().get_nodes_in_group("world").has(collision):
			if current_speed >= 20:
				health_component.get_hit(1)
			speed = 0
			rotation_speed = 0
		if get_tree().get_nodes_in_group("mine").has(collision):
			health_component.get_hit(1)
			collision.queue_free()

func move_up():
	speed = clampf(speed + btn_speed_strength, -max_speed, max_speed)

func move_down():
	speed = clampf(speed - btn_speed_strength, -max_speed, max_speed)

func rotate_left():
	rotation_speed = clampf(rotation_speed - btn_rotation_strength, -max_rotation_speed, max_rotation_speed)

func rotate_right():
	rotation_speed = clampf(rotation_speed + btn_rotation_strength, -max_rotation_speed, max_rotation_speed)

func health_changed():
	pass

func health_restored():
	pass

func damage_received():
	speed = 0
	rotation_speed = 0
	Global.sonar_work = false
	Global.player_take_hit.emit()
	SoundManager.play_sound(get_hit_sound)

func died():
	Global.restart.emit()

func sonar_process():
	sonar_slot.global_rotation = 0
	
	if sonar.is_colliding():
		var hit_position = sonar.get_collision_point()
		var hit_object = sonar.get_collider()
		
		var signal_point = signal_scene.instantiate()
		
		signal_point.global_position = hit_position
		signal_point.color = Color(0.0, 5.0, 0.0, 5.0)
		
		if get_tree().get_nodes_in_group("mine").has(hit_object) or get_tree().get_nodes_in_group("enemy").has(hit_object) or get_tree().get_nodes_in_group("attack").has(hit_object):
			signal_point.color = Color(5.0, 0.0, 0.0, 5.0)
			SoundManager.play_sound(target_warning_sound)
			if get_tree().get_nodes_in_group("mine").has(hit_object):
				var signal_ui = signal_ui_scene.instantiate()
				signal_ui.global_position = hit_object.global_position
				signal_ui.text = "MINE"
				get_tree().root.add_child(signal_ui)
			if get_tree().get_nodes_in_group("enemy").has(hit_object):
				var signal_ui = signal_ui_scene.instantiate()
				signal_ui.global_position = hit_object.global_position
				signal_ui.text = "ENEMY"
				get_tree().root.add_child(signal_ui)
			if get_tree().get_nodes_in_group("attack").has(hit_object):
				var signal_ui = signal_ui_scene.instantiate()
				signal_ui.global_position = hit_object.global_position
				signal_ui.text = "TORPEDO"
				get_tree().root.add_child(signal_ui)
			if hit_object.has_method("update_player_data"):
				hit_object.update_player_data(self.global_position)
			
		get_tree().root.add_child(signal_point)
