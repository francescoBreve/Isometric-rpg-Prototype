class_name HordeRecords
extends RefCounted
## Record personale della stanza dell'orda (tempo e uccisioni), salvato con
## ConfigFile in user://horde_records.cfg.

const PATH := "user://horde_records.cfg"
const SECTION := "horde"


static func load_records() -> Dictionary:
	var file := ConfigFile.new()
	file.load(PATH)
	return {"best_time": float(file.get_value(SECTION, "best_time", 0.0)),
		"best_kills": int(file.get_value(SECTION, "best_kills", 0)),
		"best_level": int(file.get_value(SECTION, "best_level", 0))}


## Aggiorna i record con una partita; restituisce true se ne è stato battuto uno.
static func submit(time: float, kills: int, level: int) -> bool:
	var records := load_records()
	var improved := false
	var file := ConfigFile.new()
	file.load(PATH)
	if time > float(records["best_time"]):
		file.set_value(SECTION, "best_time", time)
		improved = true
	if kills > int(records["best_kills"]):
		file.set_value(SECTION, "best_kills", kills)
		improved = true
	if level > int(records["best_level"]):
		file.set_value(SECTION, "best_level", level)
		improved = true
	if improved:
		file.save(PATH)
	return improved
