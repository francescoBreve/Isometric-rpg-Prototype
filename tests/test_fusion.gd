extends SceneTree
## Test della risoluzione delle fusioni (logica pura, senza scena).
## Esecuzione: godot --headless --path . -s tests/test_fusion.gd
## Codice di uscita 0 = tutti i test passati.
##
## Prototipo 03: le armi sono 11 (caricate da res://data/weapons) e le fusioni
## firmate 7. I controlli sulle 3 armi originali restano invariati; cambiano solo
## i conteggi (3 -> 7 override) e la validazione, che ora considera tutte le armi
## (con solo 3 armi, gli override nuovi puntano ad armi "inesistenti").

const LegacyFingerprint := preload("res://tests/support/legacy_fingerprint.gd")

var _failures: int = 0
var _checks: int = 0
var registry: FusionRegistry
var blade: WeaponData
var gland: WeaponData
var sac: WeaponData
var weapons: Array[WeaponData] = []
## Tutte le armi del gioco (originali + prototipo 03).
var all_weapons: Array[WeaponData] = []


func _initialize() -> void:
	var hashes_before := _hash_data_files()
	registry = FusionRegistry.new()
	registry.load_directory("res://data/fusions")
	blade = load("res://data/weapons/blade_arm.tres")
	gland = load("res://data/weapons/flame_gland.tres")
	sac = load("res://data/weapons/acid_sac.tres")
	weapons.assign([blade, gland, sac])
	for file: String in ResourceLoader.list_directory("res://data/weapons"):
		if file.ends_with(".tres"):
			all_weapons.append(load("res://data/weapons/" + file) as WeaponData)
	var snapshot_before := _snapshot_resources()

	_test_registry_and_validation()
	_test_blade_without_modules()
	_test_blade_with_gland()
	_test_every_pair_changes_something()
	_test_each_module_differs_per_host()
	_test_scaling()
	_test_two_modules_in_slot_order()
	_test_extend_and_replace()
	_test_code_only_weapon()
	_test_insert_rejections()
	_test_neutrality()
	_test_coverage()
	_test_all_pairs_change_something()
	_test_uniqueness_both_ways()
	_test_charge_scaling()
	_test_new_overrides()

	_section("I .tres originali non vengono modificati")
	_check(hashes_before.size() >= 30, "hash calcolati su %d file .tres" % hashes_before.size())
	_check(_snapshot_resources() == snapshot_before, "i Resource caricati hanno gli stessi valori di prima")
	_check(_hash_data_files() == hashes_before, "i file in res://data hanno lo stesso hash di prima")

	print("\n%s: %d controlli, %d falliti" % ["PASS" if _failures == 0 else "FAIL", _checks, _failures])
	quit(1 if _failures > 0 else 0)


# --- Test -------------------------------------------------------------------

func _test_registry_and_validation() -> void:
	_section("Registro e validazione")
	_check(registry.overrides.size() == 7, "7 override caricati da res://data/fusions (%d)" % registry.overrides.size())
	_check(all_weapons.size() == 11, "11 armi in res://data/weapons (%d)" % all_weapons.size())
	_check(registry.load_errors.is_empty(), "nessun errore di caricamento")
	var problems := FusionValidator.validate(all_weapons, registry, false)
	_check(problems.is_empty(), "nessun problema di validazione su tutte le armi %s" % str(problems))
	# La validazione deve accorgersi dei problemi.
	var broken := _make_test_weapon(&"broken", false)
	var broken_problems := FusionValidator.validate([broken] as Array[WeaponData], null, false)
	_check(broken_problems.size() >= 3, "segnala le regole di forma mancanti (%d problemi)" % broken_problems.size())


func _test_blade_without_modules() -> void:
	_section("Braccio-lama senza moduli = AttackData di base")
	var instance := WeaponInstance.new(blade)
	for entry: WeaponData.AttackEntry in blade.get_attack_entries():
		var a := entry.attack
		var r := FusionResolver.resolve(instance, a, entry.kind, registry)
		var same := r.attack == a and r.combo_source == a and is_equal_approx(r.damage, a.damage) \
			and r.damage_type == a.damage_type and is_equal_approx(r.knockback, a.knockback) \
			and is_equal_approx(r.hitstop, a.hitstop) and is_equal_approx(r.screen_shake, a.screen_shake) \
			and r.hitbox_size.is_equal_approx(a.hitbox_size) and r.hitbox_offset.is_equal_approx(a.hitbox_offset) \
			and r.hitbox_shape == a.hitbox_shape and is_equal_approx(r.hit_interval, a.hit_interval) \
			and r.melee_enabled == a.melee_hitbox_enabled and r.slash_color.is_equal_approx(a.slash_color) \
			and r.on_hit_effects.is_empty() and r.spawns.size() == a.spawns.size() \
			and r.applied.is_empty() and r.fusion_names.is_empty() and r.behaviors.is_empty()
		_check(same, "%s (%s) identico" % [entry.path, a.id])


func _test_blade_with_gland() -> void:
	_section("Lama + lanciafiamme")
	var host := _host(blade, [gland])
	var light_1 := _resolve(host, &"light_1")
	var light_3 := _resolve(host, &"light_3")
	_check(_has_status(light_3, &"burn"), "light_3 riceve la Bruciatura")
	_check(_has_spawn(light_3, "esplosione di fuoco"), "light_3 (finisher) riceve l'esplosione")
	_check(_has_status(light_1, &"burn"), "light_1 riceve la Bruciatura")
	_check(not _has_spawn(light_1, "esplosione di fuoco"), "light_1 NON riceve l'esplosione")
	var original := blade.find_attack(&"light_light_heavy")
	var llh := _resolve(host, &"light_light_heavy")
	_check(llh.replaced and llh.attack.id == &"incandescent_thrust", "light_light_heavy sostituito (%s)" % llh.attack.id)
	_check(llh.fusion_names.has("Lama Incandescente"), "nome della fusione: Lama Incandescente")
	_check(llh.combo_source == original and llh.get_next(AttackData.Kind.LIGHT) == original.next_light \
		and llh.get_next(AttackData.Kind.HEAVY) == original.next_heavy, "next_light/next_heavy restano quelli originali")
	var light_2 := _resolve(host, &"light_2")
	_check(light_2.get_next(AttackData.Kind.HEAVY) == original, "L-L porta ancora allo slot di L-L-H (albero invariato)")


func _test_every_pair_changes_something() -> void:
	_section("Ogni coppia ospite != modulo modifica qualcosa")
	for host_data: WeaponData in weapons:
		for module: WeaponData in weapons:
			if host_data == module:
				continue
			var changed := 0
			var bare := WeaponInstance.new(host_data)
			var fused := _host(host_data, [module])
			for entry: WeaponData.AttackEntry in host_data.get_attack_entries():
				var base := FusionResolver.resolve(bare, entry.attack, entry.kind, registry).fingerprint()
				var with_module := FusionResolver.resolve(fused, entry.attack, entry.kind, registry).fingerprint()
				if base != with_module:
					changed += 1
			_check(changed > 0, "%s in %s: %d attacchi modificati" % [module.id, host_data.id, changed])


func _test_each_module_differs_per_host() -> void:
	_section("Per ogni modulo, ospiti diversi danno risultati diversi")
	for module: WeaponData in weapons:
		var seen := {}
		for host_data: WeaponData in weapons:
			if host_data == module:
				continue
			var description := "\n".join(FusionResolver.describe_module_on_host(module, host_data, registry))
			_check(not seen.has(description), "%s in %s: descrizione unica" % [module.id, host_data.id])
			seen[description] = true


func _test_scaling() -> void:
	_section("Scalatura sull'ospite")
	var host := _host(blade, [gland])
	var light_3 := _resolve(host, &"light_3")
	var heavy_heavy := _resolve(host, &"heavy_heavy")
	var r1 := _spawn_by_label(light_3, "esplosione di fuoco").radius
	var r2 := _spawn_by_label(heavy_heavy, "esplosione di fuoco").radius
	_check(not is_equal_approx(r1, r2), "raggio dell'esplosione diverso su light_3 (%.2f) e heavy_heavy (%.2f)" % [r1, r2])
	_check(r1 >= 1.2 and r1 <= 4.0 and r2 >= 1.2 and r2 <= 4.0, "raggi dentro il clamp [1.2, 4.0]")
	var i1 := _status_effect(_resolve(host, &"light_1"), &"burn").intensity
	var i2 := _status_effect(_resolve(host, &"heavy_1"), &"burn").intensity
	_check(not is_equal_approx(i1, i2), "intensità della Bruciatura diversa su light_1 (%.2f) e heavy_1 (%.2f)" % [i1, i2])
	_check(i1 >= 0.5 and i1 <= 3.0 and i2 >= 0.5 and i2 <= 3.0, "intensità dentro il clamp [0.5, 3.0]")
	var value := ScaledValue.make(1.0, 2.0, ScaledValue.Source.HOST_DAMAGE, 0.0, 10.0)
	var metrics := HostMetrics.new()
	metrics.damage = 100.0
	_check(is_equal_approx(value.evaluate(metrics), 10.0), "ScaledValue rispetta il massimo del clamp")


func _test_two_modules_in_slot_order() -> void:
	_section("Lama + lanciafiamme + acida (ordine degli slot)")
	var host := _host(blade, [gland, sac])
	var light_1 := _resolve(host, &"light_1")
	var burn_index := _status_index(light_1, &"burn")
	var corrosion_index := _status_index(light_1, &"corrosion")
	_check(burn_index >= 0 and corrosion_index >= 0, "light_1 ha sia Bruciatura sia Corrosione")
	_check(burn_index < corrosion_index, "prima gli effetti dello slot 1, poi dello slot 2")
	var light_3 := _resolve(host, &"light_3")
	var explosion := _spawn_index(light_3, "esplosione di fuoco")
	var pool := _spawn_index(light_3, "pozza acida")
	_check(explosion >= 0 and pool >= 0 and explosion < pool, "light_3: esplosione (slot 1) prima della pozza (slot 2)")
	_check(light_1.slash_color != blade.find_attack(&"light_1").slash_color, "l'arco prende la tinta dello slot 1")
	_check(light_1.secondary_color.a > 0.0, "lo slot 2 dà un colore secondario")
	var reversed := _resolve(_host(blade, [sac, gland]), &"light_1")
	_check(_status_index(reversed, &"corrosion") < _status_index(reversed, &"burn"), "invertendo gli slot si inverte l'ordine")


func _test_extend_and_replace() -> void:
	_section("Override EXTEND e REPLACE")
	var acid_host := _host(sac, [gland])
	var pool := _resolve(acid_host, &"acid_pool")
	var spit := _resolve(acid_host, &"acid_spit")
	_check(pool.fusion_names.has("Napalm"), "Napalm attivo sulla pozza")
	_check(_applied_contains(pool, "forma AREA"), "EXTEND: la regola generica di forma resta")
	_check(_count_status(pool, &"burn") >= 2, "EXTEND: Bruciatura generica + quella del Napalm")
	_check(not spit.fusion_names.has("Napalm") and _applied_contains(spit, "forma PROJECTILE"), "lo sputo (non pozza) ha solo il generico")
	var blade_host := _host(blade, [gland])
	var llh := _resolve(blade_host, &"light_light_heavy")
	var light_1 := _resolve(blade_host, &"light_1")
	_check(not _applied_contains(llh, "forma MELEE"), "REPLACE: niente regola generica sull'attacco sostituito")
	_check(_applied_contains(light_1, "forma MELEE") and not light_1.replaced, "REPLACE: gli altri attacchi restano generici")
	var gland_host := _host(gland, [sac])
	var cone := _resolve(gland_host, &"flame_cone")
	_check(cone.fusion_names.has("Fiamma Corrosiva") and cone.behaviors.size() == 1, "Fiamma Corrosiva porta il suo FusionBehavior")
	var run := AttackRun.new(cone, null, null, Vector3.FORWARD)
	_check(run.behaviors.size() == 1 and run.behaviors[0] is FusionBehavior, "il behavior si istanzia ed estende FusionBehavior")


func _test_code_only_weapon() -> void:
	_section("Arma creata solo nel test (nessun override)")
	var test_weapon := _make_test_weapon(&"test_spore", true)
	for host_data: WeaponData in all_weapons:
		var changed := _changes(host_data, test_weapon)
		_check(changed > 0, "come modulo in %s: %d attacchi modificati" % [host_data.id, changed])
	for module: WeaponData in all_weapons:
		var changed := _changes(test_weapon, module)
		_check(changed > 0, "come ospite di %s: %d attacchi modificati" % [module.id, changed])
	var with_test: Array[WeaponData] = all_weapons.duplicate()
	with_test.append(test_weapon)
	var problems := FusionValidator.validate(with_test, registry, false)
	_check(problems.is_empty(), "l'arma di test supera la validazione %s" % str(problems))


func _test_insert_rejections() -> void:
	_section("Inserimenti rifiutati")
	var a := WeaponInstance.new(blade)
	var b := WeaponInstance.new(gland)
	var c := WeaponInstance.new(sac)
	_check(a.can_insert(a, 0) != "", "un'arma in se stessa: \"%s\"" % a.can_insert(a, 0))
	_check(a.insert(b, 0) == "", "inserimento valido")
	_check(a.can_insert(b, 1) != "", "la stessa arma in due posti: \"%s\"" % a.can_insert(b, 1))
	_check(c.can_insert(b, 0) != "", "la stessa arma in un'altra ospite: \"%s\"" % c.can_insert(b, 0))
	_check(c.can_insert(a, 0) != "", "un'arma con moduli come modulo: \"%s\"" % c.can_insert(a, 0))
	_check(b.can_insert(c, 0) != "", "un modulo che ospita moduli: \"%s\"" % b.can_insert(c, 0))
	_check(a.can_insert(c, 0) != "", "slot occupato: \"%s\"" % a.can_insert(c, 0))
	_check(a.can_insert(c, 5) != "", "slot inesistente: \"%s\"" % a.can_insert(c, 5))
	_check(a.remove(0) == b and b.get_host() == null and c.can_insert(b, 0) == "", "tolto, il modulo si può riusare")


# --- Prototipo 03 -----------------------------------------------------------

func _test_neutrality() -> void:
	_section("Neutralità: le 3 armi originali risolvono come nel prototipo 02")
	var file := FileAccess.open("res://tests/data/baseline_v02.json", FileAccess.READ)
	var baseline: Dictionary = JSON.parse_string(file.get_as_text())
	var current := LegacyFingerprint.collect(weapons, registry)
	_check(baseline.size() == 90 and current.size() == baseline.size(), "%d configurazioni confrontate" % current.size())
	var different: PackedStringArray = []
	for key: String in baseline:
		if String(baseline[key]) != String(current.get(key, "")):
			different.append(key)
	_check(different.is_empty(), "impronte identiche a quelle salvate prima del prototipo 03 %s" % str(different))


func _test_coverage() -> void:
	_section("Copertura: ogni ModuleEffect ha le 4 regole di forma")
	for weapon_data: WeaponData in all_weapons:
		var missing := weapon_data.module_effect.get_missing_forms() if weapon_data.module_effect != null else PackedStringArray(["tutte"])
		_check(missing.is_empty(), "%s: regole di forma complete %s" % [weapon_data.id, str(missing)])


func _test_all_pairs_change_something() -> void:
	_section("Tutte le 110 coppie ospite != modulo modificano qualcosa")
	var pairs := 0
	var unchanged: PackedStringArray = []
	for host_data: WeaponData in all_weapons:
		for module: WeaponData in all_weapons:
			if host_data == module:
				continue
			pairs += 1
			if _changes(host_data, module) == 0:
				unchanged.append("%s in %s" % [module.id, host_data.id])
	_check(pairs == 110, "%d coppie" % pairs)
	_check(unchanged.is_empty(), "nessuna coppia senza effetto %s" % str(unchanged))


func _test_uniqueness_both_ways() -> void:
	_section("Unicità: per ogni modulo ospiti diversi, per ogni ospite moduli diversi")
	var by_module := {}
	var by_host := {}
	for host_data: WeaponData in all_weapons:
		for module: WeaponData in all_weapons:
			if host_data == module:
				continue
			var print_text := _pair_fingerprint(host_data, module)
			var module_key := str(module.id)
			var host_key := str(host_data.id)
			if not by_module.has(module_key):
				by_module[module_key] = {}
			if not by_host.has(host_key):
				by_host[host_key] = {}
			(by_module[module_key] as Dictionary)[print_text] = true
			(by_host[host_key] as Dictionary)[print_text] = true
	for module_key: String in by_module:
		_check((by_module[module_key] as Dictionary).size() == 10, "modulo %s: 10 risultati diversi sui 10 ospiti" % module_key)
	for host_key: String in by_host:
		_check((by_host[host_key] as Dictionary).size() == 10, "ospite %s: 10 risultati diversi con i 10 moduli" % host_key)


func _test_charge_scaling() -> void:
	_section("Scalatura con la carica (la carica passa per le HostMetrics)")
	var fist := _weapon(&"tumor_fist")
	var charge_attack := fist.find_attack(&"fist_charge")
	for module_id: StringName in [&"flame_gland", &"blade_arm"]:
		var host := _host(fist, [_weapon(module_id)])
		var low := FusionResolver.resolve(host, charge_attack, AttackData.Kind.HEAVY, registry, charge_attack.make_charged_copy(0.2))
		var high := FusionResolver.resolve(host, charge_attack, AttackData.Kind.HEAVY, registry, charge_attack.make_charged_copy(1.0))
		_check(high.host_metrics.damage > low.host_metrics.damage, "%s: danno ospite %s (20%%) < %s (100%%)" % [module_id,
			FusionText.num(low.host_metrics.damage), FusionText.num(high.host_metrics.damage)])
		_check(low.fingerprint() != high.fingerprint(), "%s: il modulo produce valori diversi al 20%% e al 100%%" % module_id)
	var fire_host := _host(fist, [gland])
	var low_burn := _status_effect(FusionResolver.resolve(fire_host, charge_attack, AttackData.Kind.HEAVY, registry, charge_attack.make_charged_copy(0.2)), &"burn")
	var high_burn := _status_effect(FusionResolver.resolve(fire_host, charge_attack, AttackData.Kind.HEAVY, registry, charge_attack.make_charged_copy(1.0)), &"burn")
	_check(high_burn.intensity > low_burn.intensity, "Bruciatura del lanciafiamme: intensità %s -> %s" % [FusionText.num(low_burn.intensity), FusionText.num(high_burn.intensity)])
	_check(is_equal_approx(charge_attack.damage, 40.0), "il .tres dell'attacco caricato non cambia (danno %s)" % FusionText.num(charge_attack.damage))


func _test_new_overrides() -> void:
	_section("Le 4 fusioni firmate nuove: solo coppie e attacchi giusti")
	var whip := _weapon(&"whip_tail")
	var organ := _weapon(&"bio_organ")
	var spine := _weapon(&"spine_launcher")
	var fist := _weapon(&"tumor_fist")
	var tentacle := _weapon(&"tentacle_mass")
	var carapace := _weapon(&"carapace")
	var whip_organ := _resolve(_host(whip, [organ]), &"whip_lash")
	_check(whip_organ.fusion_names.has("Frusta Voltaica") and _has_spawn(whip_organ, "catena voltaica"), "Frusta Voltaica sulla coda frusta")
	_check(not _resolve(_host(fist, [organ]), &"fist_hook").fusion_names.has("Frusta Voltaica"), "...ma non sul pugno")
	var big := _resolve(_host(spine, [gland]), &"needle_big")
	var burst := _resolve(_host(spine, [gland]), &"needle_burst")
	_check(big.fusion_names.has("Spine Incendiarie") and not burst.fusion_names.has("Spine Incendiarie"), "Spine Incendiarie solo sugli attacchi detonate")
	var detonation := _find_consume(big, &"thorn")
	_check(detonation != null and detonation.consumed_damage_type == DamageType.Type.FIRE and detonation.status_per_consumed_stack != null,
		"la detonazione è di fuoco e applica Bruciatura per carica")
	var original_detonation := _find_consume(_resolve(WeaponInstance.new(spine), &"needle_big"), &"thorn")
	_check(original_detonation.consumed_damage_type == DamageType.Type.PHYSICAL, "senza la ghiandola la detonazione resta fisica")
	var original_double := tentacle.find_attack(&"tentacle_double")
	var thrown := _resolve(_host(tentacle, [fist]), &"tentacle_double")
	_check(thrown.replaced and thrown.attack.id == &"devastating_throw" and thrown.fusion_names.has("Lancio Devastante"), "Lancio Devastante sostituisce L-L-L")
	_check(thrown.get_next(AttackData.Kind.LIGHT) == original_double.next_light and thrown.combo_source == original_double, "la combo resta L-L-L")
	_check(not _resolve(_host(tentacle, [fist]), &"tentacle_grab").replaced, "gli altri attacchi della massa non vengono sostituiti")
	var charge := _resolve(_host(fist, [carapace]), &"fist_charge")
	var hook := _resolve(_host(fist, [carapace]), &"fist_hook")
	_check(charge.fusion_names.has("Pugno Bastione") and charge.behaviors.size() == 1, "Pugno Bastione porta il behavior sulla carica di H")
	_check(not hook.fusion_names.has("Pugno Bastione") and hook.behaviors.is_empty(), "...e non sugli altri attacchi del pugno")


func _pair_fingerprint(host_data: WeaponData, module: WeaponData) -> String:
	var instance := _host(host_data, [module])
	var parts: PackedStringArray = []
	for entry: WeaponData.AttackEntry in host_data.get_attack_entries():
		parts.append(FusionResolver.resolve(instance, entry.attack, entry.kind, registry).fingerprint())
	return "|".join(parts)


func _weapon(id: StringName) -> WeaponData:
	for weapon_data: WeaponData in all_weapons:
		if weapon_data.id == id:
			return weapon_data
	push_error("arma %s non trovata" % id)
	return null


func _find_consume(resolved: ResolvedAttack, status_id: StringName) -> ResolvedHitEffect:
	for spawn: ResolvedSpawn in _all_spawns(resolved):
		for effect: ResolvedHitEffect in spawn.effects:
			if effect.consume_status != null and effect.consume_status.id == status_id:
				return effect
	for effect: ResolvedHitEffect in resolved.on_hit_effects:
		if effect.consume_status != null and effect.consume_status.id == status_id:
			return effect
	return null


# --- Supporto ---------------------------------------------------------------

func _host(data: WeaponData, modules: Array) -> WeaponInstance:
	var instance := WeaponInstance.new(data)
	for i in modules.size():
		instance.insert(WeaponInstance.new(modules[i] as WeaponData), i)
	return instance


func _resolve(host: WeaponInstance, attack_id: StringName) -> ResolvedAttack:
	for entry: WeaponData.AttackEntry in host.data.get_attack_entries():
		if entry.attack.id == attack_id:
			return FusionResolver.resolve(host, entry.attack, entry.kind, registry)
	push_error("attacco %s non trovato" % attack_id)
	return null


func _changes(host_data: WeaponData, module: WeaponData) -> int:
	var changed := 0
	var bare := WeaponInstance.new(host_data)
	var fused := _host(host_data, [module])
	for entry: WeaponData.AttackEntry in host_data.get_attack_entries():
		if FusionResolver.resolve(bare, entry.attack, entry.kind, registry).fingerprint() \
				!= FusionResolver.resolve(fused, entry.attack, entry.kind, registry).fingerprint():
			changed += 1
	return changed


## Tutti gli spawn, compresi quelli agganciati ai portatori.
func _all_spawns(resolved: ResolvedAttack) -> Array[ResolvedSpawn]:
	var result: Array[ResolvedSpawn] = []
	var queue: Array[ResolvedSpawn] = resolved.spawns.duplicate()
	while not queue.is_empty():
		var spawn: ResolvedSpawn = queue.pop_front()
		result.append(spawn)
		queue.append_array(spawn.end_spawns)
		queue.append_array(spawn.path_spawns)
	return result


func _spawn_index(resolved: ResolvedAttack, label: String) -> int:
	var all := _all_spawns(resolved)
	for i in all.size():
		if all[i].get_label() == label:
			return i
	return -1


func _has_spawn(resolved: ResolvedAttack, label: String) -> bool:
	return _spawn_index(resolved, label) >= 0


func _spawn_by_label(resolved: ResolvedAttack, label: String) -> ResolvedSpawn:
	var index := _spawn_index(resolved, label)
	return _all_spawns(resolved)[index] if index >= 0 else ResolvedSpawn.new()


func _status_index(resolved: ResolvedAttack, status_id: StringName) -> int:
	for i in resolved.on_hit_effects.size():
		var effect := resolved.on_hit_effects[i]
		if effect.status != null and effect.status.id == status_id:
			return i
	return -1


func _has_status(resolved: ResolvedAttack, status_id: StringName) -> bool:
	return _status_index(resolved, status_id) >= 0


func _status_effect(resolved: ResolvedAttack, status_id: StringName) -> ResolvedHitEffect:
	var index := _status_index(resolved, status_id)
	return resolved.on_hit_effects[index] if index >= 0 else ResolvedHitEffect.new()


func _count_status(resolved: ResolvedAttack, status_id: StringName) -> int:
	var count := 0
	for effect: ResolvedHitEffect in resolved.on_hit_effects:
		if effect.status != null and effect.status.id == status_id:
			count += 1
	return count


func _applied_contains(resolved: ResolvedAttack, text: String) -> bool:
	for line: String in resolved.applied:
		if line.contains(text):
			return true
	return false


## Arma costruita in codice: un attacco MELEE, uno PROJECTILE e un ModuleEffect
## con le 4 regole di forma (complete se with_rules, altrimenti vuote).
func _make_test_weapon(id: StringName, with_rules: bool) -> WeaponData:
	var melee := AttackData.new()
	melee.id = StringName(str(id) + "_melee")
	melee.display_name = "Colpo di spore"
	melee.damage = 9.0
	var shot := AttackData.new()
	shot.id = StringName(str(id) + "_shot")
	shot.display_name = "Sparo di spore"
	shot.form = AttackData.Form.PROJECTILE
	shot.melee_hitbox_enabled = false
	var projectile := AttackSpawn.new()
	projectile.label = "spora"
	projectile.damage = 6.0
	shot.spawns.assign([projectile])
	var weapon := WeaponData.new()
	weapon.id = id
	weapon.display_name = "Spore (test)"
	weapon.root_light = melee
	weapon.root_heavy = shot
	var effect := ModuleEffect.new()
	effect.display_name = "Spore"
	if with_rules:
		var poison := StatusEffectData.new()
		poison.id = &"test_spores"
		poison.display_name = "Spore"
		var hit := HitEffect.new()
		hit.status = poison
		effect.melee_rule = _test_rule("+{damage} danni", ScaledValue.make(2.0, 0.1, ScaledValue.Source.HOST_DAMAGE))
		effect.projectile_rule = _test_rule("Proiettili +{damage}", ScaledValue.make(1.0))
		effect.area_rule = _test_rule("Aree +{damage}", ScaledValue.make(3.0))
		effect.channel_rule = _test_rule("Canali +{damage}", ScaledValue.make(0.5))
		effect.melee_rule.on_hit_effects.assign([hit])
	weapon.module_effect = effect
	return weapon


func _test_rule(description: String, damage: ScaledValue) -> ModuleRule:
	var rule := ModuleRule.new()
	rule.description = description
	rule.damage_add = damage
	return rule


## Valori degli attacchi, moduli e override caricati (per verificare che non cambino).
func _snapshot_resources() -> String:
	var parts: PackedStringArray = []
	for weapon: WeaponData in weapons:
		parts.append(var_to_str(_props(weapon)))
		parts.append(var_to_str(_props(weapon.module_effect)))
		for entry: WeaponData.AttackEntry in weapon.get_attack_entries():
			parts.append(var_to_str(_props(entry.attack)))
			for spawn: AttackSpawn in entry.attack.spawns:
				parts.append(var_to_str(_props(spawn)))
	for override: FusionOverride in registry.overrides:
		parts.append(var_to_str(_props(override)))
		if override.rule != null:
			parts.append(var_to_str(_props(override.rule)))
	return "\n".join(parts)


func _props(resource: Resource) -> Dictionary:
	var result := {}
	if resource == null:
		return result
	for property: Dictionary in resource.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_STORAGE == 0:
			continue
		var value: Variant = resource.get(property["name"])
		# Per i sotto-Resource basta l'identità (i loro valori sono controllati a parte).
		result[property["name"]] = value.get_instance_id() if value is Object else value
	return result


func _hash_data_files() -> Dictionary:
	var hashes := {}
	_hash_dir("res://data", hashes)
	return hashes


func _hash_dir(path: String, hashes: Dictionary) -> void:
	for entry: String in ResourceLoader.list_directory(path):
		var full := path.path_join(entry)
		if entry.ends_with("/"):
			_hash_dir(full.trim_suffix("/"), hashes)
		elif entry.ends_with(".tres"):
			hashes[full] = FileAccess.get_md5(full)


func _section(title: String) -> void:
	print("\n== " + title)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if condition:
		print("  OK    " + message)
	else:
		_failures += 1
		print("  FAIL  " + message)
