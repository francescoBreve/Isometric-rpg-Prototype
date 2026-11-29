class_name ScaledValue
extends Resource
## Un numero che può dipendere dall'attacco ospite:
##   valore = base + factor × grandezza(source), eventualmente limitato da [min, max].
## È ciò che fa "suonare" diversa la stessa regola su ospiti diversi: per esempio
## un'esplosione che scala con la hitbox è piccola su un'arma rapida e grande su una lenta.

enum Source {
	NONE, ## Valore fisso: solo base.
	HOST_DAMAGE, ## Danno del colpo ospite.
	HOST_HITBOX_SIZE, ## Raggio equivalente della hitbox/area ospite (m).
	HOST_TOTAL_TIME, ## Durata totale dell'attacco ospite (s).
	HOST_HIT_COUNT, ## Numero di colpi o proiettili dell'attacco ospite.
}

@export var base: float = 0.0
@export var factor: float = 0.0
@export var source: Source = Source.NONE
@export var clamp_enabled: bool = false
@export var min_value: float = 0.0
@export var max_value: float = 100.0


## host: un HostMetrics. Il parametro è Object e la lettura è dinamica perché
## ScaledValue non deve dipendere da altri script: un riferimento ciclico tra
## script (ModuleRule -> ScaledValue -> HostMetrics, AttackSpawn -> ScaledValue)
## fa trattenere gli script da Godot all'uscita.
func evaluate(host: Object) -> float:
	var value := base
	if source != Source.NONE and host != null:
		value += factor * float(host.call(&"get_value", source))
	if clamp_enabled:
		value = clampf(value, min_value, max_value)
	return value


## Valuta value se presente, altrimenti restituisce fallback.
static func resolve_or(value: ScaledValue, host: Object, fallback: float) -> float:
	return value.evaluate(host) if value != null else fallback


## Costruttore comodo (test, strumenti).
static func make(base_value: float, scale_factor: float = 0.0, scale_source: Source = Source.NONE,
		minimum: float = -INF, maximum: float = INF) -> ScaledValue:
	var v := ScaledValue.new()
	v.base = base_value
	v.factor = scale_factor
	v.source = scale_source
	v.clamp_enabled = minimum > -INF or maximum < INF
	v.min_value = minimum if minimum > -INF else -1.0e9
	v.max_value = maximum if maximum < INF else 1.0e9
	return v
