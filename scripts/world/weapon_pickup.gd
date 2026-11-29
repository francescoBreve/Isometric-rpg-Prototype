class_name WeaponPickup
extends Area3D
## Arma a terra: si raccoglie passandoci sopra (auto_pickup) oppure con `interact` (E).
## Finisce nell'inventario del PlayerArsenal del giocatore.

@export var weapon: WeaponData
## Se true basta passarci sopra; altrimenti serve `interact`.
@export var auto_pickup: bool = true
@export_range(0.0, 2.0, 0.05, "suffix:m") var bob_height: float = 0.25
@export_range(0.1, 10.0, 0.1, "suffix:s") var bob_period: float = 1.6

var _player: Player
var _time: float = 0.0

@onready var _visual: MeshInstance3D = $Visual
@onready var _label: Label3D = $Label


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	if weapon == null:
		return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = weapon.growth_color
	mat.emission_enabled = true
	mat.emission = weapon.growth_color
	mat.emission_energy_multiplier = 1.2
	_visual.material_override = mat
	_label.text = weapon.display_name + ("" if auto_pickup else "\n[E] raccogli")


func _process(delta: float) -> void:
	_time += delta
	_visual.position.y = 0.8 + sin(_time * TAU / bob_period) * bob_height
	_visual.rotate_y(delta * 1.5)


func _unhandled_input(event: InputEvent) -> void:
	if _player != null and event.is_action_pressed("interact"):
		_collect(_player)
		get_viewport().set_input_as_handled()


func _on_body_entered(body: Node3D) -> void:
	var player := body as Player
	if player == null:
		return
	_player = player
	if auto_pickup:
		_collect(player)


func _on_body_exited(body: Node3D) -> void:
	if body == _player:
		_player = null


func _collect(player: Player) -> void:
	if weapon == null or player.arsenal == null:
		return
	player.arsenal.add_weapon(weapon)
	DamageNumber.spawn(get_tree().current_scene, global_position + Vector3(0.0, 1.8, 0.0), 0.0, weapon.growth_color).text = "+ " + weapon.display_name
	set_deferred("monitoring", false)
	queue_free()
