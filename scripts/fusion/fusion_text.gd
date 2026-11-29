class_name FusionText
extends RefCounted
## Utilità di testo per le descrizioni delle regole: numeri compatti e segnaposto.

## Numero compatto: 3 -> "3", 2.25 -> "2.3" (per descrizioni e impronte).
static func num(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	return "%.1f" % value


## Sostituisce i segnaposto {chiave} con i valori; quelli senza valore restano.
static func fill(template: String, values: Dictionary) -> String:
	var text := template
	for key: Variant in values:
		var value: Variant = values[key]
		var shown := num(float(value)) if (value is float or value is int) else str(value)
		text = text.replace("{%s}" % str(key), shown)
	return text


## Unisce nomi (StringName, String, ...) con un separatore.
static func join(items: Array, separator: String) -> String:
	var parts: PackedStringArray = []
	for item: Variant in items:
		parts.append(str(item))
	return separator.join(parts)


## Segnaposto ancora presenti nel testo (cioè senza valore).
static func find_placeholders(text: String) -> PackedStringArray:
	var regex := RegEx.create_from_string("\\{([a-z_]+)\\}")
	var found: PackedStringArray = []
	for result: RegExMatch in regex.search_all(text):
		found.append(result.get_string(1))
	return found
