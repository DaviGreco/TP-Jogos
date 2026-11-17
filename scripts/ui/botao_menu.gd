class_name BotaoMenu
extends Button
## Botão no estilo do Minecraft: pedra escura, texto com sombra e borda
## laranja quando está selecionado. Este script desenha o botão inteiro.

const COR_TEXTO := Color("e3e5ec")
const COR_TEXTO_ATIVO := Color("ffcf6b")

## A textura de pedra, criada uma vez só para todos os botões.
static var _pedra: ImageTexture


func _init() -> void:
	flat = true
	focus_mode = Control.FOCUS_ALL
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	# Esconde o texto padrão do Godot.
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
		add_theme_color_override(estado, Color.TRANSPARENT)
	# Passar o mouse por cima seleciona o botão.
	mouse_entered.connect(grab_focus)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func _draw() -> void:
	var caixa := Rect2(Vector2.ZERO, size)
	var modo := get_draw_mode()
	var ativo := has_focus()
	var apertado := modo == DRAW_PRESSED or modo == DRAW_HOVER_PRESSED

	draw_rect(caixa, Color.BLACK)
	var dentro := caixa.grow(-1)
	var tom := Color(1, 1, 1)
	if apertado:
		tom = Color(0.8, 0.7, 0.65)
	elif ativo:
		tom = Color(1.45, 1.0, 0.75)
	draw_texture_rect(_textura_pedra(), dentro, true, tom)

	# Borda clara em cima e escura embaixo (trocadas quando apertado).
	var luz := Color(1, 1, 1, 0.16)
	var sombra := Color(0, 0, 0, 0.45)
	if apertado:
		var troca := luz
		luz = sombra
		sombra = troca
	draw_rect(Rect2(dentro.position, Vector2(dentro.size.x, 1)), luz)
	draw_rect(Rect2(dentro.position, Vector2(1, dentro.size.y)), luz)
	draw_rect(Rect2(dentro.position.x, dentro.end.y - 2, dentro.size.x, 2), sombra)
	draw_rect(Rect2(dentro.end.x - 1, dentro.position.y, 1, dentro.size.y), sombra)
	if ativo:
		draw_rect(caixa.grow(-0.5), Paleta.LIGADO, false, 1.0)

	var fonte := Paleta.FONTE
	var largura := fonte.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE).x
	var posicao := Vector2(roundf((size.x - largura) / 2.0), roundf(size.y / 2.0 + 3.0))
	if apertado:
		posicao += Vector2(0, 1)
	var cor := COR_TEXTO_ATIVO if ativo else COR_TEXTO
	if disabled:
		cor = Paleta.TEXTO
	draw_string(fonte, posicao + Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, Color.BLACK)
	draw_string(fonte, posicao, text, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, cor)


static func _textura_pedra() -> ImageTexture:
	if _pedra:
		return _pedra
	var cores := [Color("23232b"), Color("26262f"), Color("1f1f26"), Color("2b2b35"), Color("1c1c22")]
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 7
	var imagem := Image.create(32, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 32:
			imagem.set_pixel(x, y, cores[sorteio.randi_range(0, cores.size() - 1)])
	_pedra = ImageTexture.create_from_image(imagem)
	return _pedra
