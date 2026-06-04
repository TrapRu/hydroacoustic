extends Control

@onready var distance: Label = $CanvasLayer/Distance
@onready var sonar_switch: TextureButton = $CanvasLayer/Sonar_switch
@onready var sprite_switch: Sprite2D = $CanvasLayer/Sonar_switch/Sprite_switch
@onready var sprite_right: Sprite2D = $CanvasLayer/LeftRight/Button_right/Sprite_right
@onready var sprite_left: Sprite2D = $CanvasLayer/LeftRight/Button_left/Sprite_left
@onready var sprite_down: Sprite2D = $CanvasLayer/UpDown/Button_down/Sprite_down
@onready var sprite_up: Sprite2D = $CanvasLayer/UpDown/Button_up/Sprite_up
@onready var speed_bar_left_right: Sprite2D = $CanvasLayer/SpeedBarLeftRight
@onready var speed_bar_up_down: Sprite2D = $CanvasLayer/SpeedBarUpDown
@onready var black_screen: MeshInstance2D = $CanvasLayer/BlackScreen
@onready var timer: Timer = $Timer
@onready var sprite_mode: Sprite2D = $CanvasLayer/SonarMode/Sprite_switch

var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	black_screen.visible = true
	visible = true
	Global.player_take_hit.connect(update_ui)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
	if Global.sonar_work:
		sprite_switch.frame = 0
	else:
		sprite_switch.frame = 1
		
	if Global.sonar_mode:
		sprite_mode.frame = 0
	else:
		sprite_mode.frame = 1
	
	if get_tree().get_nodes_in_group("player").is_empty():
		return
	var distance_to_finish = int(Global.finish_position.distance_to(get_tree().get_nodes_in_group("player").pop_back().global_position) - Global.finish_radius / 2)
	if distance_to_finish <= 0:
		distance.text = "launch nuke"
	else:
		distance.text = str(distance_to_finish)
	
	var rotation_speed = get_tree().get_nodes_in_group("player").pop_back().rotation_speed
	speed_bar_left_right.frame = round(rotation_speed * 10) + 5
	var speed = get_tree().get_nodes_in_group("player").pop_back().speed
	speed_bar_up_down.frame = round(speed / 10) + 5
	

func _on_button_up_pressed() -> void:
	Global.btn_up.emit()


func _on_button_down_pressed() -> void:
	Global.btn_down.emit()


func _on_button_left_pressed() -> void:
	Global.btn_left.emit()


func _on_button_right_pressed() -> void:
	Global.btn_right.emit()


func _on_sonar_mode_toggled(toggled_on: bool) -> void:
	Global.sonar_mode = toggled_on

func update_ui():
	timer.start()
	black_screen.modulate.a = 1
	sonar_switch.button_pressed = Global.sonar_work

func _on_finish_game_pressed() -> void:
	var distance_to_finish = int(Global.finish_position.distance_to(get_tree().get_nodes_in_group("player").pop_back().global_position) - Global.finish_radius)
	if distance_to_finish <= 0:
		print("win")


func _on_sonar_switch_toggled(toggled_on: bool) -> void:
	Global.sonar_work = toggled_on

func _on_button_up_button_up() -> void:
	sprite_up.frame = 0

func _on_button_up_button_down() -> void:
	sprite_up.frame = 1

func _on_button_down_button_up() -> void:
	sprite_down.frame = 0

func _on_button_down_button_down() -> void:
	sprite_down.frame = 1


func _on_button_left_button_up() -> void:
	sprite_left.frame = 0


func _on_button_left_button_down() -> void:
	sprite_left.frame = 1


func _on_button_right_button_up() -> void:
	sprite_right.frame = 0

func _on_button_right_button_down() -> void:
	sprite_right.frame = 1


func _on_timer_timeout() -> void:
	if tween and tween.is_valid():
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(black_screen, "modulate", Color(0,0,0,0), 1)
	
