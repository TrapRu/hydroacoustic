extends Control

@onready var intro_text: RichTextLabel = $CanvasLayer/IntroText

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_timer_timeout() -> void:
	intro_text.visible = true
