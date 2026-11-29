class_name CombatRng
extends RefCounted
## Generatore pseudo-casuale controllato per le probabilità del combattimento
## (HitEffect.chance). È deterministico: i test fissano il seed con set_seed(),
## così ogni "possibilità di..." è riproducibile.

const _MODULUS := 2147483648

static var _state: int = 1234567


static func set_seed(value: int) -> void:
	_state = posmod(value, _MODULUS)


static func next_float() -> float:
	_state = (_state * 1103515245 + 12345) % _MODULUS
	return float(_state) / float(_MODULUS)


## true con probabilità chance (1 = sempre, senza consumare numeri).
static func roll(chance: float) -> bool:
	if chance >= 1.0:
		return true
	if chance <= 0.0:
		return false
	return next_float() < chance
