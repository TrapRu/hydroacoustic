extends Control

@onready var timer: Timer = $Timer
@onready var intro_text: RichTextLabel = $CanvasLayer/IntroText

@export var dialog: Array[String] = ["IT WILL BE YET ANOTHER FAILURE", "we have no choice", "we need to do this"]
@export var dialog_color: Array[Color] = [Color(1.0, 0.0, 0.0, 1.0), Color(1.0, 0.0, 1.0, 1.0), Color(1.0, 0.0, 1.0, 1.0)]
@export var dialog_voice: Array[AudioStream]

var typing_speed: float = 30
var tween: Tween
var _last_visible_count: int = 0
var _parsed_text: String = ""

func _ready() -> void:
	intro_text.text = ""

func _process(_delta: float) -> void:
	if intro_text.visible_characters > _last_visible_count:
		var current_index: int = intro_text.visible_characters - 1
		
		if current_index >= 0 and current_index < _parsed_text.length():
			var character: String = _parsed_text[current_index]
			if character != " " and character != "\n":
				_play_typing_sound()
		
		_last_visible_count = intro_text.visible_characters
		
	if intro_text.visible_characters >= _parsed_text.length():
		set_process(false)

func _play_typing_sound() -> void:
	if not dialog_voice.is_empty():
		SoundManager.play_sound(dialog_voice[0])

func display_text(text_to_show: String, text_color: Color):
	intro_text.text = text_to_show
	_parsed_text = intro_text.get_parsed_text()
	intro_text.add_theme_color_override("default_color", text_color)
	intro_text.visible_characters = 0
	_last_visible_count = 0
	
	if tween and tween.is_valid():
		tween.kill()
		
	var duration: float = text_to_show.length() / typing_speed
	
	tween = create_tween()
	tween.tween_property(intro_text, "visible_characters", text_to_show.length(), duration)
	tween.tween_callback(end_text)
	
	set_process(true)
	
func _on_timer_timeout() -> void:
	if not dialog.is_empty():
		display_text(dialog.pop_front(), dialog_color.pop_front())
	else:
		get_tree().root.add_child(load("res://scene/main.tscn").instantiate())
		queue_free()

func end_text():
	dialog_voice.pop_front()
	timer.start()
