class_name CombatTeam
extends RefCounted
## Squadre di combattimento: decidono quali hurtbox colpisce una hitbox.
## Giocatore e alleati (larve) colpiscono il layer 4, i nemici il layer 5.

enum Team { PLAYER, ENEMY, ALLY }

const WORLD_LAYER := 1
const ENEMY_BODY_LAYER := 4
const ENEMY_HURTBOX_LAYER := 8
const PLAYER_HURTBOX_LAYER := 16
const ALLY_LAYER := 32


static func hurtbox_mask(team: Team) -> int:
	return PLAYER_HURTBOX_LAYER if team == Team.ENEMY else ENEMY_HURTBOX_LAYER


static func are_hostile(a: Team, b: Team) -> bool:
	return (a == Team.ENEMY) != (b == Team.ENEMY)
