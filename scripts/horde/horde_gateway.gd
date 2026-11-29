class_name HordeGateway
extends Node
## Collega l'arena alla stanza dell'orda senza cambiare scena: la stanza viene
## istanziata come figlia (lontana nello spazio), il giocatore ci viene spostato
## e la camera aggiornata di colpo. Il Player non viene ricreato, quindi arma
## impugnata, moduli e inventario si conservano; salute e status si
## ripristinano all'ingresso. Uscendo (o con "Torna all'arena") la stanza viene
## liberata insieme a proiettili, aree e larve rimasti.
## Gestisce anche la morte del giocatore: nella stanza mostra il pannello di
## fine partita (in pausa), nell'arena lo rimette semplicemente in piedi.

@export var player: Player
@export var camera: IsometricCamera
@export var room_scene: PackedScene
@export var entry_portal: HordePortal
## Posizione della stanza nel mondo (lontana dall'arena).
@export var room_offset: Vector3 = Vector3(0.0, 0.0, 400.0)

var room: HordeRoom

var _arena_return: Vector3


func _ready() -> void:
	entry_portal.activated.connect(enter)
	player.health.died.connect(_on_player_died)


func is_in_room() -> bool:
	return room != null


func enter() -> void:
	if room != null:
		return
	room = room_scene.instantiate() as HordeRoom
	# Posizionata prima di entrare nella scena: la regione di navigazione si
	# registra subito con la trasformazione giusta.
	room.position = room_offset
	get_tree().current_scene.add_child(room)
	room.exit_requested.connect(exit)
	room.hud.retry_pressed.connect(retry)
	room.hud.return_pressed.connect(exit)
	_arena_return = entry_portal.global_position + Vector3(0.0, 0.0, 3.0)
	entry_portal.set_enabled(false)
	_prepare_player(room.get_entry_position())
	room.begin(player)


func exit() -> void:
	if room == null:
		return
	get_tree().paused = false
	room.finish()
	room.queue_free()
	room = null
	clear_spawned()
	entry_portal.set_enabled(true)
	_prepare_player(_arena_return)


func retry() -> void:
	if room == null:
		return
	get_tree().paused = false
	room.finish()
	clear_spawned()
	_prepare_player(room.get_entry_position())
	room.begin(player)


## Rimuove proiettili, aree, catene e larve alleate rimasti nella scena.
func clear_spawned() -> void:
	for child: Node in get_tree().current_scene.get_children():
		if child is SpawnCarrier:
			child.queue_free()


func _prepare_player(at: Vector3) -> void:
	player.combat.cancel()
	player.health.reset()
	player.status.clear_all()
	player.global_position = at
	player.velocity = Vector3.ZERO
	camera.snap_to_target()


func _on_player_died() -> void:
	if room == null:
		# Nell'arena non si perde: il giocatore si rialza subito.
		player.health.reset()
		return
	var director := room.director
	director.stop()
	var new_record := HordeRecords.submit(director.time, director.kills, director.max_level)
	room.records = HordeRecords.load_records()
	room.hud.show_game_over(director.time, director.kills, director.max_level, room.records, new_record)
	get_tree().paused = true
