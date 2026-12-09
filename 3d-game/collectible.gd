extends Area3D

@export var item_name: String = "Ember Flower"
@export var pulse_speed: float = 2.5

@onready var light_orb: MeshInstance3D = get_node_or_null("Glow")

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _process(_delta: float) -> void:
	if light_orb != null:
		var pulse: float = (sin(Time.get_ticks_msec() * 0.001 * pulse_speed) + 1.0) * 0.5
		var s: float = lerpf(0.95, 1.08, pulse)
		light_orb.scale = Vector3(s, s, s)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player") and body.has_method("add_item"):
		body.add_item(item_name)
		queue_free()
