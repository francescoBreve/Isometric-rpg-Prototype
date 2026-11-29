class_name DevourerBrain
extends EnemyBrain
## Divoratore: insegue il giocatore con la navigazione. Vicino (attack_range)
## usa il fendente; a media distanza (alt_min_range..alt_max_range) il balzo,
## con preavviso più lungo e cooldown (alt_attack in EnemyData).


func _movement_state() -> State:
	return State.CHASE


func _think(_delta: float) -> void:
	var data := enemy.data
	var distance := enemy.distance_to_player()
	if distance <= data.attack_range and is_ready(data.attack):
		start_attack(data.attack, data.attack_cooldown)
		return
	if data.alt_attack != null and enemy.level >= data.alt_min_level and is_ready(data.alt_attack) \
			and distance >= data.alt_min_range and distance <= data.alt_max_range and enemy.has_line_of_sight():
		start_attack(data.alt_attack, data.alt_cooldown)
		return
	var player := enemy.get_player()
	if player != null and distance > data.attack_range * 0.8:
		enemy.navigate_to(player.global_position, data.move_speed)
	else:
		enemy.stop()
		enemy.face(enemy.to_player())
