extends Area3D

@export var item_name: String = "Ember Flower"
@export var pulse_speed: float = 2.5

@onready var light_orb: MeshInstance3D = get_node_or_null("Glow")
@onready var plant: Node3D = get_node_or_null("PlantA")

var _plant_base_scale: Vector3 = Vector3.ONE

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if plant != null:
		_plant_base_scale = plant.scale

func _process(_delta: float) -> void:
	var pulse: float = (sin(Time.get_ticks_msec() * 0.001 * pulse_speed) + 1.0) * 0.5
	if light_orb != null:
		var orb_scale: float = lerpf(0.95, 1.08, pulse)
		light_orb.scale = Vector3(orb_scale, orb_scale, orb_scale)
	if plant != null:
		var flower_scale: float = lerpf(0.93, 1.07, pulse)
		plant.scale = _plant_base_scale * flower_scale

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("add_item"):
		body.add_item(item_name)
		queue_free()
