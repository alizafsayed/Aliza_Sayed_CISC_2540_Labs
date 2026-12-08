extends CharacterBody3D

@export var dialogue_data: DialogueData
@export var dialogue_ui_path: NodePath

var player_in_range: bool = false
var task_completed: bool = false
var player_ref: Node = null

@onready var talk_zone: Area3D = $TalkZone

func _ready() -> void:
	talk_zone.body_entered.connect(_on_body_entered)
	talk_zone.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		player_ref = body

func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		player_ref = null

func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range or dialogue_data == null:
		return
	if event.is_action_pressed("interact"):
		var ui := get_node_or_null(dialogue_ui_path)
		if ui == null or ui.is_open:
			return
		get_viewport().set_input_as_handled()
		_check_quest_and_talk(ui)

func _check_quest_and_talk(ui: CanvasLayer) -> void:
	if not task_completed and player_ref != null and player_ref.has_method("has_item"):
		if player_ref.has_item(dialogue_data.required_item):
			task_completed = true

	if task_completed:
		ui.start_dialogue(dialogue_data.npc_name, dialogue_data.completed_lines)
	else:
		ui.start_dialogue(dialogue_data.npc_name, dialogue_data.quest_lines)
