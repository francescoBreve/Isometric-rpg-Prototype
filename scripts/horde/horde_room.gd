class_name HordeRoom
extends Node3D
## La stanza dell'orda: navmesh (cotta all'apertura), punti di comparsa,
## portale d'uscita (tieni premuto E), direttore e HUD. La istanzia e la libera
## l'HordeGateway dell'arena; il giocatore non viene ricreato, quindi arma,
## moduli e inventario restano quelli dell'arena.
##
## Comandi di debug (solo qui): F3 pausa del direttore, F4 +1 livello,
## F6 ondata subito, F7 uccide tutti i nemici.

signal exit_requested

## true mentre una stanza è aperta (l'HUD di debug usa F3 per il direttore).
static var active: bool = false

@export var config: HordeConfig

var player: Player
var countdown_left: float = 0.0
var records: Dictionary = {}

@onready var director: HordeDirector = $Director
@onready var navigation: NavigationRegion3D = $Navigation
@onready var entry: Marker3D = $Entry
@onready var exit_portal: HordePortal = $ExitPortal
@onready var hud: HordeHud = $Hud


func _ready() -> void:
	director.config = config
	director.level_changed.connect(func(new_level: int) -> void: hud.show_center("Livello %d" % new_level, 1.5))
	director.wave_warning.connect(func(index: int) -> void: hud.show_center("Ondata %d in arrivo!" % index, config.wave_warning_time))
	director.wave_started.connect(func(index: int) -> void: hud.show_center("ONDATA %d" % index, 1.5))
	exit_portal.activated.connect(func() -> void: exit_requested.emit())
	records = HordeRecords.load_records()


## Cuoce la navmesh (una volta) dalle collisioni statiche della stanza.
func bake_navigation() -> void:
	if navigation.navigation_mesh.get_polygon_count() == 0:
		navigation.bake_navigation_mesh(false)


func get_entry_position() -> Vector3:
	return entry.global_position


## Nuova partita: conto alla rovescia, poi parte il direttore.
func begin(target: Player) -> void:
	player = target
	active = true
	bake_navigation()
	director.player = target
	director.stop()
	director.clear()
	director.time = 0.0
	director.kills = 0
	countdown_left = config.countdown
	hud.hide_game_over()
	if countdown_left > 0.0:
		hud.show_center("3", 1.0)
	else:
		director.start()


func finish() -> void:
	active = false
	director.stop()
	director.clear()


func _physics_process(delta: float) -> void:
	if countdown_left > 0.0:
		countdown_left -= delta
		if countdown_left <= 0.0:
			hud.show_center("VIA!", 1.0)
			director.start()
		else:
			hud.show_center(str(ceili(countdown_left)), 1.0)
	hud.update_stats(director.time, director.level, director.kills, director.alive.size(), records)


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event.is_action_pressed("horde_pause"):
		director.paused = not director.paused
		hud.show_center("Direttore in pausa" if director.paused else "Direttore attivo", 1.2)
	elif event.is_action_pressed("horde_level_up"):
		director.debug_level_up()
	elif event.is_action_pressed("horde_wave"):
		director.debug_wave_now()
	elif event.is_action_pressed("horde_kill_all"):
		director.debug_kill_all()
	else:
		return
	get_viewport().set_input_as_handled()
