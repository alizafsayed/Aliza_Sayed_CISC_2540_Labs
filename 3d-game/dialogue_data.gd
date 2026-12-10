class_name DialogueData
extends Resource

@export var npc_name: String = "Mochi"
@export var required_item: String = "Ember Flower"
@export var required_amount: int = 2
@export_multiline var quest_lines: Array[String] = [
	"Hi there! I'm so glad you're here.", 
	"I have a case of the chills.", 
	"Could you get me two red ember flowers?",
	"I'd like to make tea with them so I can feel better."
]
@export_multiline var completed_lines: Array[String] = [
	"You found the ember flowers! Thank you so much!"
]
