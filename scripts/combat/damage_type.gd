class_name DamageType
extends RefCounted
## Tipi di danno, con colore (numeri di danno, interfaccia) e nome leggibile.

enum Type { PHYSICAL, FIRE, ACID, ELECTRIC, BIO }

## Colore dei numeri dei colpi critici (zona critica).
const CRITICAL_COLOR := Color(1.0, 0.3, 0.6)


static func get_color(type: Type) -> Color:
	match type:
		Type.FIRE:
			return Color(1.0, 0.55, 0.15)
		Type.ACID:
			return Color(0.6, 1.0, 0.25)
		Type.ELECTRIC:
			return Color(0.55, 0.85, 1.0)
		Type.BIO:
			return Color(0.8, 0.5, 1.0)
	return Color(1.0, 0.9, 0.45)


static func get_display_name(type: Type) -> String:
	match type:
		Type.FIRE:
			return "fuoco"
		Type.ACID:
			return "acido"
		Type.ELECTRIC:
			return "elettrico"
		Type.BIO:
			return "bio"
	return "fisico"
