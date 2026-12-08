extends CanvasLayer

signal dialogue_finished

@onready var panel: PanelContainer = $PanelContainer
@onready var name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/NameLabel
@onready var text_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TextLabel

var current_lines: Array[String] = []
var line_index: int = 0
var is_open: bool = false

func start_dialogue(npc_name: String, lines: Array[String]) -> void:
	if lines.is_empty():
		return
	current_lines = lines
	line_index = 0
	name_label.text = npc_name
	text_label.text = current_lines[0]
	panel.show()
	is_open = true

func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		line_index += 1
		if line_index < current_lines.size():
			text_label.text = current_lines[line_index]
		else:
			panel.hide()
			is_open = false
			dialogue_finished.emit()
