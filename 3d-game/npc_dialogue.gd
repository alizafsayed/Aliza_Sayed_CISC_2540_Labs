extends CharacterBody3D

@export var dialogue_data: DialogueData
@export var dialogue_ui_path: NodePath
@export var ending_ui_path: NodePath

const EMBER_FLOWER_ID := "Ember Flower"
const BLUE_TOADSTOOL_ID := "Blue Toadstool"
const TOTAL_NPCS := 3

static var completed_npcs: Dictionary = {}

var player_in_range: bool = false
var quest_started: bool = false
var task_completed: bool = false
var waiting_for_ending: bool = false
var player_ref: Node = null

@onready var talk_zone: Area3D = $TalkZone
@onready var interact_prompt: Label3D = get_node_or_null("InteractPrompt")

func _ready() -> void:
	completed_npcs.clear()
	talk_zone.body_entered.connect(_on_body_entered)
	talk_zone.body_exited.connect(_on_body_exited)
	if interact_prompt != null:
		interact_prompt.hide()

func _process(_delta: float) -> void:
	if waiting_for_ending:
		var ui := get_node_or_null(dialogue_ui_path)
		if ui != null and not ui.is_open:
			waiting_for_ending = false
			var ending_ui := get_node_or_null(ending_ui_path)
			if ending_ui != null and ending_ui.has_method("show_ending"):
				ending_ui.show_ending()

	if interact_prompt == null:
		return
	var ui := get_node_or_null(dialogue_ui_path)
	var dialogue_open: bool = ui != null and ui.is_open
	interact_prompt.visible = player_in_range and not dialogue_open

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

func _mark_npc_completed() -> void:
	completed_npcs[dialogue_data.npc_name] = true
	if completed_npcs.size() >= TOTAL_NPCS:
		waiting_for_ending = true

func _check_quest_and_talk(ui: CanvasLayer) -> void:
	if not quest_started:
		quest_started = true
		ui.start_dialogue(dialogue_data.npc_name, dialogue_data.quest_lines)
		return

	# --- BABY GROOT: 3 Ember Flowers AND 3 Blue Toadstools ---
	if dialogue_data.npc_name == "Baby Groot":
		var flowers: int = 0
		var toadstools: int = 0
		if player_ref != null and player_ref.has_method("get_item_count"):
			flowers = player_ref.get_item_count(EMBER_FLOWER_ID)
			toadstools = player_ref.get_item_count(BLUE_TOADSTOOL_ID)

		if not task_completed and flowers >= 3 and toadstools >= 3:
			task_completed = true
			if player_ref.has_method("remove_item"):
				player_ref.remove_item(EMBER_FLOWER_ID, 3)
				player_ref.remove_item(BLUE_TOADSTOOL_ID, 3)
			_mark_npc_completed()

		if task_completed:
			ui.start_dialogue(dialogue_data.npc_name, dialogue_data.completed_lines)
		elif flowers > 0 or toadstools > 0:
			var f_left: int = max(0, 3 - flowers)
			var t_left: int = max(0, 3 - toadstools)
			var progress_lines: Array[String] = [
				"I am Groot! (Oh, you need %d more ember flowers and %d more blue toadstools!)" % [f_left, t_left]
			]
			ui.start_dialogue(dialogue_data.npc_name, progress_lines)
		else:
			ui.start_dialogue(dialogue_data.npc_name, dialogue_data.quest_lines)
		return

	# --- EXISTING SINGLE-ITEM LOGIC (Sprout, Mochi, etc.) ---
	var amount_needed: int = dialogue_data.required_amount
	var current_count: int = 0

	if player_ref != null and player_ref.has_method("get_item_count"):
		current_count = player_ref.get_item_count(dialogue_data.required_item)

	if not task_completed and current_count >= amount_needed:
		task_completed = true
		if player_ref.has_method("remove_item"):
			player_ref.remove_item(dialogue_data.required_item, amount_needed)
		_mark_npc_completed()

	if task_completed:
		ui.start_dialogue(dialogue_data.npc_name, dialogue_data.completed_lines)
	elif current_count > 0 and current_count < amount_needed:
		var progress_lines: Array[String] = []
		if dialogue_data.npc_name == "Sprout":
			progress_lines = ["Oh, you got one! Almost there!"]
		else:
			var remaining: int = amount_needed - current_count
			progress_lines = [
				"Oh, you found %d %s! Could you bring me %d more?" % [current_count, dialogue_data.required_item, remaining]
			]
		ui.start_dialogue(dialogue_data.npc_name, progress_lines)
	else:
		ui.start_dialogue(dialogue_data.npc_name, dialogue_data.quest_lines)
