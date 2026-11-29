class_name HostMetrics
extends RefCounted
## Grandezze di un attacco ospite su cui si possono scalare i valori dei moduli
## (vedi ScaledValue). Calcolate una volta per attacco da FusionResolver.compute_host_metrics().
## Solo dati, senza dipendenze da altri script.

## Danno di un singolo colpo (melee) o di un singolo proiettile/area.
var damage: float = 0.0
## "Raggio equivalente" della zona colpita, in metri.
var hitbox_size: float = 0.0
## Durata totale dell'attacco (anticipazione + colpo + recupero).
var total_time: float = 0.0
## Numero di colpi o proiettili che l'attacco produce.
var hit_count: float = 1.0


## source: valore di ScaledValue.Source (int, per non dipendere da ScaledValue:
## un riferimento ciclico tra script fa trattenere gli script all'uscita).
func get_value(source: int) -> float:
	match source:
		1:
			return damage
		2:
			return hitbox_size
		3:
			return total_time
		4:
			return hit_count
	return 0.0
