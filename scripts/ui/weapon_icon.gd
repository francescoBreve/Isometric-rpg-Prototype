class_name WeaponIcon
extends RefCounted
## Disegna l'icona di un'arma su qualunque CanvasItem.
## Se il WeaponData ha una texture in `icon` usa quella; altrimenti la costruisce
## dai dati che già descrivono l'aspetto dell'arma (colore del modulo, colore e
## forma del braccio, escrescenza), così ogni arma nuova ha un'icona senza asset.


static func draw(canvas: CanvasItem, data: WeaponData, rect: Rect2, dimmed: bool = false) -> void:
	if data == null:
		return
	var tint := Color(1, 1, 1, 0.45) if dimmed else Color.WHITE
	if data.icon != null:
		canvas.draw_texture_rect(data.icon, rect, false, tint)
		return
	var center := rect.get_center()
	var radius := minf(rect.size.x, rect.size.y) * 0.5
	var accent := data.growth_color
	# Fondo: disco scuro del colore del modulo, con anello.
	canvas.draw_circle(center, radius, accent.darkened(0.75) * tint)
	canvas.draw_arc(center, radius - 1.5, 0.0, TAU, 40, accent.darkened(0.2) * tint, 2.0, true)
	# Il braccio in diagonale (dal basso a sinistra all'alto a destra).
	var direction := Vector2(1.0, -1.0).normalized()
	var normal := Vector2(direction.y * -1.0, direction.x)
	var base := center - direction * radius * 0.62
	var tip := center + direction * radius * 0.62
	var arm := data.arm_color.lightened(0.25)
	var glow := data.arm_emission.lightened(0.3)
	match data.rest_form:
		AttackData.ArmForm.MASS:
			_quad(canvas, base, tip - direction * radius * 0.15, radius * 0.2, normal, arm * tint)
			canvas.draw_circle(tip - direction * radius * 0.15, radius * 0.2, arm * tint)
		AttackData.ArmForm.SPIKE:
			canvas.draw_colored_polygon(PackedVector2Array([
				base + normal * radius * 0.22, base - normal * radius * 0.22, tip]), arm * tint)
		AttackData.ArmForm.TUBE:
			_quad(canvas, base, tip, radius * 0.15, normal, arm * tint)
			canvas.draw_circle(tip, radius * 0.17, glow * tint)
			canvas.draw_circle(tip, radius * 0.08, arm.darkened(0.6) * tint)
		AttackData.ArmForm.WHIP:
			for i in 6:
				canvas.draw_circle(base.lerp(tip, float(i) / 5.0) + normal * sin(i * 1.3) * radius * 0.08, radius * (0.11 - i * 0.01), arm * tint)
		AttackData.ArmForm.CLAWS:
			for i in 3:
				var side := normal * radius * (i - 1) * 0.14
				canvas.draw_line(base + side, tip + side + direction.rotated(0.4) * radius * 0.1, arm * tint, 3.0, true)
		AttackData.ArmForm.FIST:
			_quad(canvas, base, center, radius * 0.1, normal, arm * tint)
			canvas.draw_circle(center + direction * radius * 0.25, radius * 0.32, arm * tint)
		AttackData.ArmForm.ORB:
			_quad(canvas, base, center, radius * 0.08, normal, arm * tint)
			canvas.draw_circle(tip - direction * radius * 0.2, radius * 0.24, glow * tint)
			for i in 6:
				var ray := Vector2.RIGHT.rotated(TAU * i / 6.0)
				var orb_center := tip - direction * radius * 0.2
				canvas.draw_line(orb_center + ray * radius * 0.28, orb_center + ray * radius * 0.4, glow * tint, 1.5, true)
		AttackData.ArmForm.QUILLS:
			_quad(canvas, base, tip, radius * 0.08, normal, arm * tint)
			for i in 4:
				var root_point := base.lerp(tip, 0.2 + i * 0.2)
				canvas.draw_colored_polygon(PackedVector2Array([root_point - direction * radius * 0.06,
					root_point + direction * radius * 0.06, root_point + normal * radius * 0.3]), arm.lightened(0.3) * tint)
		AttackData.ArmForm.TENTACLES:
			for i in 3:
				var points := PackedVector2Array()
				for j in 8:
					var t := float(j) / 7.0
					points.append(base.lerp(tip, t) + normal * (sin(t * 6.0 + i * 2.0) * radius * 0.12 + (i - 1) * radius * 0.1))
				canvas.draw_polyline(points, arm * tint, 2.5, true)
		AttackData.ArmForm.PLATE:
			_quad(canvas, base, center, radius * 0.08, normal, arm * tint)
			var plate := PackedVector2Array([center + normal * radius * 0.4, center + direction * radius * 0.5 + normal * radius * 0.3,
				center + direction * radius * 0.5 - normal * radius * 0.3, center - normal * radius * 0.4])
			canvas.draw_colored_polygon(plate, arm.lightened(0.2) * tint)
		AttackData.ArmForm.POD:
			_quad(canvas, base, tip, radius * 0.16, normal, arm * tint)
			for i in 3:
				canvas.draw_circle(base.lerp(tip, 0.3 + i * 0.25) + normal * radius * 0.2, radius * 0.08, glow * tint)
		_:
			# BLADE: lama sottile con punta.
			var edge := tip - direction * radius * 0.25
			_quad(canvas, base, edge, radius * 0.08, normal, arm * tint)
			canvas.draw_colored_polygon(PackedVector2Array([
				edge + normal * radius * 0.08, edge - normal * radius * 0.08, tip]), arm * tint)
			canvas.draw_line(base, tip, glow * tint, 1.5, true)
	# Escrescenza dell'arma impugnata (sacca, bolla, spuntone).
	var bump := center - direction * radius * 0.05 + normal * radius * 0.22
	var bump_color := data.attachment_color * tint
	match data.attachment_shape:
		WeaponData.GrowthShape.SAC:
			canvas.draw_circle(bump, radius * 0.2, bump_color)
			canvas.draw_circle(bump - Vector2(radius * 0.06, radius * 0.06), radius * 0.07, bump_color.lightened(0.5))
		WeaponData.GrowthShape.BLOB:
			canvas.draw_circle(bump, radius * 0.15, bump_color)
			canvas.draw_circle(bump + normal * radius * 0.16, radius * 0.09, bump_color)
		WeaponData.GrowthShape.SPIKE:
			canvas.draw_colored_polygon(PackedVector2Array([
				bump - direction * radius * 0.1, bump + direction * radius * 0.1, bump + normal * radius * 0.3]), bump_color)


static func _quad(canvas: CanvasItem, from: Vector2, to: Vector2, half_width: float, normal: Vector2, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([
		from + normal * half_width, to + normal * half_width,
		to - normal * half_width, from - normal * half_width]), color)
