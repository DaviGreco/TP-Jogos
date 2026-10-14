class_name LabDevice
extends Node2D
## Elemento interativo reutilizável: posição no chão, desenho acima da origem.

var kind := "pickup"
var active := false
var highlighted := false
var installed := false
var bit_value := 0
var elapsed := 0.0
var available := true
var door_body: StaticBody2D


func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()


func prompt() -> String:
	match kind:
		"pickup": return "Recolher porta NOT"
		"socket": return "Examinar encaixe" if not installed else "Examinar NOT instalada"
		"lever": return "Testar circuito"
		"source": return "Examinar fonte de bit 0"
		"milenene": return "Conversar com M.I.L.E.N.E.N.E"
		"bench": return "Experimentar NOT: trocar entrada"
		"door": return "Examinar portão" if not active else "Atravessar portão"
	return "Interagir"


func _draw() -> void:
	if not available:
		return
	var mint := Color("80f2cd")
	var gold := Color("ffc56b")
	var ink := Color("102c3e")
	if highlighted:
		draw_arc(Vector2(0, 1), 33, 0, TAU, 48, Color(0.5, 0.95, 0.8, 0.6), 2, true)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.3))
	draw_circle(Vector2(0, 6), 33, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	match kind:
		"pickup":
			box(Rect2(-28, -15, 56, 17), Color("244556"))
			box(Rect2(-28, -24, 56, 14), Color("396174"))
			var float_y := sin(elapsed * 3) * 4
			box(Rect2(-23, -68 + float_y, 46, 36), gold, 7)
			draw_gate(Vector2(0, -50 + float_y), ink)
			label(Vector2(-32, -87), "NOT", gold, 18)
			label(Vector2(-53, 29), "MÓDULO 01", Color("9bb5c8"), 13)
		"socket":
			box(Rect2(-44, -45, 88, 46), Color("1a384a"))
			box(Rect2(-44, -56, 88, 37), Color("345367"))
			box(Rect2(-29, -53, 58, 31), gold if installed else Color("102435"))
			if installed:
				draw_gate(Vector2(0, -38), ink)
			else:
				draw_rect(Rect2(-24, -49, 48, 23), Color("8096a8"), false, 1)
				label(Vector2(-5, -31), "?", Color("aabfcb"), 19)
			label(Vector2(-45, 29), "NOT" if installed else "ENCAIXE", gold if installed else Color("9bb5c8"), 15)
		"source":
			box(Rect2(-33, -54, 66, 56), Color("243f54"))
			box(Rect2(-29, -61, 58, 36), Color("3e5b70"))
			box(Rect2(-21, -55, 42, 29), ink)
			label(Vector2(-9, -32), "0", Color("dce6f2"), 27)
			for i in range(3):
				draw_line(Vector2(-16 + i * 15, -14), Vector2(-9 + i * 15, -14), Color("80a0b4"), 2)
			label(Vector2(-32, 29), "FONTE", Color("9bb5c8"), 15)
		"lever":
			box(Rect2(-29, -17, 58, 21), Color("29485d"))
			box(Rect2(-29, -26, 58, 15), Color("52647a"))
			draw_line(Vector2.ZERO, Vector2(13 if active else -13, -51), Color("a6bccc"), 7, true)
			draw_circle(Vector2(13 if active else -13, -51), 10, mint if active else gold)
			label(Vector2(-29, 30), "TESTAR", gold, 15)
		"bench":
			box(Rect2(-77, -46, 154, 47), Color("203b50"))
			box(Rect2(-77, -57, 154, 30), Color("345366"))
			label(Vector2(-62, -36), "%d  →  NOT  →  %d" % [bit_value, 1 - bit_value], mint, 17)
			label(Vector2(-68, 27), "BANCADA LIVRE", Color("9bb5c8"), 13)
		"milenene":
			var hover := sin(elapsed * 2.8) * 4
			draw_set_transform(Vector2(0, hover))
			draw_circle(Vector2(0, -38), 21, Color("8da5ef"))
			box(Rect2(-19, -46, 38, 18), ink, 8)
			draw_circle(Vector2(-7, -38), 3, Color("d4ceff"))
			draw_circle(Vector2(7, -38), 3, Color("d4ceff"))
			draw_arc(Vector2(0, -38), 29, -0.4, 3.6, 30, Color("8da5ef"), 2, true)
			draw_line(Vector2(-7, -10), Vector2(7, -10), mint, 3, true)
			draw_set_transform(Vector2.ZERO)
			label(Vector2(-59, 27), "M.I.L.E.N.E.N.E", Color("b6baf8"), 13)
		"door":
			box(Rect2(-14, -115, 35, 142), Color("36546a"), 4)
			box(Rect2(-9, -108, 24, 128), Color("0c1c2c"), 3)
			if not active:
				box(Rect2(-7, -104, 20, 120), Color("718499"), 2)
				for y in range(-93, 12, 16):
					draw_line(Vector2(-6, y), Vector2(12, y - 8), Color("4a617a"), 3)
			else:
				draw_rect(Rect2(-7, -103, 19, 15), mint)
			box(Rect2(-41, -144, 83, 25), Color("1e3a4e"), 5)
			label(Vector2(-32, -125), "SAÍDA  1", mint if active else gold, 15)
			draw_circle(Vector2(3, -132), 2, mint if active else gold)


func draw_gate(center: Vector2, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([center + Vector2(-13, -11), center + Vector2(-13, 11), center + Vector2(7, 0)]), color)
	draw_arc(center + Vector2(11, 0), 3.5, 0, TAU, 16, color, 2, true)
	draw_line(center + Vector2(-20, 0), center + Vector2(-13, 0), color, 2)
	draw_line(center + Vector2(15, 0), center + Vector2(22, 0), color, 2)


func box(rect: Rect2, color: Color, radius: int = 4) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)


func label(at: Vector2, text: String, color: Color, size: int) -> void:
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
