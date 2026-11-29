class_name SpitterBrain
extends EnemyBrain
## Sputatore: sta tra preferred_min_distance e preferred_max_distance dal
## giocatore. Sotto retreat_distance indietreggia, o si sposta di lato se dietro
## ha un muro. Spara solo con la linea di vista libera, altrimenti si
## riposiziona con la navigazione. Dal livello alt_min_level può sparare la
## raffica a ventaglio (alt_attack).

## Lato verso cui si sposta (cambia quando incontra un muro).
var _strafe_side: float = 1.0


func _movement_state() -> State:
	return State.POSITION


func _think(_delta: float) -> void:
	var data := enemy.data
	var to_player := enemy.to_player()
	var distance := to_player.length()
	var player := enemy.get_player()
	if player == null:
		return
	if data.retreat_distance > 0.0 and distance < data.retreat_distance:
		var away := -to_player.normalized()
		if enemy.is_blocked(away, 1.5):
			var side := away.cross(Vector3.UP) * _strafe_side
			if enemy.is_blocked(side, 1.2):
				_strafe_side = -_strafe_side
				side = -side
			enemy.move_direction(side, data.move_speed)
		else:
			enemy.move_direction(away, data.move_speed)
		return
	if distance > data.preferred_max_distance or not enemy.has_line_of_sight():
		# Troppo lontano o senza linea di vista: ci si riposiziona verso il giocatore.
		enemy.navigate_to(player.global_position, data.move_speed)
		return
	if distance < data.preferred_min_distance:
		enemy.move_direction(-to_player, data.move_speed * 0.6)
		return
	enemy.stop()
	enemy.face(to_player)
	var use_alt := data.alt_attack != null and enemy.level >= data.alt_min_level and is_ready(data.alt_attack) \
		and CombatRng.next_float() < data.alt_chance
	if use_alt:
		start_attack(data.alt_attack, data.alt_cooldown)
	elif is_ready(data.attack):
		start_attack(data.attack, data.attack_cooldown)
