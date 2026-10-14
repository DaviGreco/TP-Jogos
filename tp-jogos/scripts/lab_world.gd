extends Node2D
## Cenário vetorial em 3/4. Coordenadas são as mesmas da física top-down.

var installed := false
var powered := false
var pulse := -1.0
var elapsed := 0.0
var input_path := PackedVector2Array([Vector2(480, 375), Vector2(565, 375), Vector2(565, 355), Vector2(688, 355)])
var output_path := PackedVector2Array([Vector2(752, 355), Vector2(935, 355), Vector2(935, 395), Vector2(1165, 395)])


func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()


func _draw() -> void:
	var mint := Color("80f2cd")
	var gold := Color("ffc56b")
	draw_rect(Rect2(0, 0, 1280, 800), Color("091321"))
	# Fundo com uma malha discreta.
	for x in range(0, 1280, 32):
		for y in range(130, 665, 32):
			draw_circle(Vector2(x, y), 0.8, Color("1b2b3d"))
	draw_colored_polygon(PackedVector2Array([Vector2(78, 610), Vector2(1205, 610), Vector2(1230, 637), Vector2(102, 637)]), Color("060d18"))
	draw_rect(Rect2(80, 190, 1120, 425), Color("172c3d"))
	# Ladrilhos em losango sugerem profundidade, sem alterar o movimento.
	for row in range(1, 10):
		for col in range(1, 14):
			var center := Vector2(90 + col * 78 + (row % 2) * 39, 195 + row * 39)
			if center.x > 1150:
				continue
			var points := PackedVector2Array([center + Vector2(-37, 0), center + Vector2(0, -18), center + Vector2(37, 0), center + Vector2(0, 18), center + Vector2(-37, 0)])
			draw_polyline(points, Color("203849"), 1, true)
	# Parede de fundo, lateral e borda frontal.
	draw_rect(Rect2(80, 143, 1120, 47), Color("294254"))
	draw_rect(Rect2(80, 139, 1120, 8), Color("537185"))
	draw_rect(Rect2(80, 188, 1120, 4), Color("3e6270"))
	draw_rect(Rect2(80, 190, 10, 425), Color("355163"))
	draw_rect(Rect2(1190, 190, 10, 153), Color("355163"))
	draw_rect(Rect2(1190, 444, 10, 171), Color("355163"))
	draw_rect(Rect2(80, 615, 1120, 12), Color("263f51"))
	draw_line(Vector2(80, 615), Vector2(1200, 615), Color("537185"), 2)
	for x in [140, 450, 780, 1100]:
		draw_rect(Rect2(x, 153, 64, 5), Color("80f2cd"))
		for i in range(3):
			draw_rect(Rect2(x + i * 20, 173, 10, 2), Color("536f83"))
	label(Vector2(120, 225), "01 / ARQUIVO DE COMPONENTES", Color("688599"), 13)
	label(Vector2(470, 265), "CIRCUITO DE ACESSO", Color("688599"), 13)
	label(Vector2(895, 225), "LABORATÓRIO • SETOR N", Color("688599"), 13)
	# Demarcação da vitrine NOT.
	draw_rect(Rect2(142, 248, 212, 143), Color("1c3545"))
	draw_rect(Rect2(142, 248, 212, 143), Color("38576b"), false, 2)
	for x in [151, 327]:
		draw_line(Vector2(x, 380), Vector2(x + 17, 380), gold, 3)
	# Cabos do circuito no chão.
	wire(input_path, Color("647e93"))
	wire(output_path, mint if powered else Color("344e63"))
	var control_wire := PackedVector2Array([Vector2(590, 506), Vector2(720, 506), Vector2(720, 385)])
	draw_polyline(control_wire, Color("3b5065"), 3, true)
	for x in range(755, 1040, 32):
		draw_line(Vector2(x, 561), Vector2(x + 12, 561), Color("40596a"), 2)
	label(Vector2(538, 413), "ENTRADA  0", Color("b1c4d3"), 14)
	label(Vector2(848, 331), "SAÍDA  " + ("1" if powered else "—"), mint if powered else Color("8da5b7"), 14)
	# Indicadores de sentido.
	for x in [610, 815, 1015]:
		var y := 355 if x < 940 else 395
		draw_polyline(PackedVector2Array([Vector2(x - 5, y - 5), Vector2(x, y), Vector2(x - 5, y + 5)]), Color("9db5c6"), 2, true)
	if pulse >= 0.0:
		var on_input := pulse < 0.45
		var point := sample_path(input_path if on_input else output_path, pulse / 0.45 if on_input else (pulse - 0.45) / 0.55)
		draw_circle(point, 17, Color(0.5, 0.95, 0.8, 0.10))
		draw_circle(point, 11, gold if on_input else mint)
		label(point + Vector2(-5, 6), "0" if on_input else "1", Color("102435"), 18)
	if powered:
		draw_rect(Rect2(1200, 345, 47, 98), Color(0.5, 0.95, 0.8, 0.11))
		label(Vector2(1207, 402), "→", mint, 28)


func wire(points: PackedVector2Array, color: Color) -> void:
	draw_polyline(points, Color("0a1825"), 13, true)
	draw_polyline(points, color, 5, true)
	for point in [points[0], points[points.size() - 1]]:
		draw_circle(point, 6, color)


func sample_path(points: PackedVector2Array, weight: float) -> Vector2:
	var total := 0.0
	for i in range(1, points.size()):
		total += points[i - 1].distance_to(points[i])
	var distance := clampf(weight, 0, 1) * total
	for i in range(1, points.size()):
		var segment := points[i - 1].distance_to(points[i])
		if distance <= segment:
			return points[i - 1].lerp(points[i], distance / segment)
		distance -= segment
	return points[points.size() - 1]


func label(at: Vector2, text: String, color: Color, size: int) -> void:
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
