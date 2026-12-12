extends CanvasLayer

const HOME_SCENE := "res://home.tscn"

@onready var home_button: Button = $PanelContainer/MarginContainer/VBoxContainer/HomeButton

func _ready() -> void:
	hide()
	home_button.pressed.connect(_on_home_button_pressed)

func show_ending() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	home_button.grab_focus()

func _on_home_button_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(HOME_SCENE)
