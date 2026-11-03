class_name PortaSaida
extends ComponenteLogico
## A porta no fim da sala. Abre quando recebe 1.

signal aberta

## Tamanho da porta no chão.
const MOLDURA := Rect2(-12, -3, 24, 6)
const ALTURA := 34.0

## Se a porta continua aberta mesmo quando a entrada volta para 0.
@export var permanece_aberta := true


func _init() -> void:
	entradas.resize(1)
	saida_alterada.connect(_ao_mudar)


func _calcular_saida() -> bool:
	return entradas[0] or (permanece_aberta and saida)


func _ao_mudar(abriu: bool) -> void:
	if abriu:
		aberta.emit()


func ponto_entrada(_indice: int) -> Vector2:
	return Vector2(0, MOLDURA.end.y)


func _draw() -> void:
	if saida:
		Iso.desenhar_mancha(self, Vector2(0, 2), 30.0, Color(Paleta.LIGADO, 0.06))
		Iso.desenhar_mancha(self, Vector2(0, 2), 20.0, Color(Paleta.LIGADO, 0.10))
	# A porta fica de pé, virada para a câmera.
	var esquerda := Iso.para_tela(Vector2(MOLDURA.position.x, MOLDURA.end.y))
	var direita := Iso.para_tela(MOLDURA.end)
	var fundo_direita := Iso.para_tela(Vector2(MOLDURA.end.x, MOLDURA.position.y))
	var subir := Vector2(0, -ALTURA)
	# Lateral, moldura, vão e lâmpada.
	draw_colored_polygon(PackedVector2Array([direita, fundo_direita, fundo_direita + subir, direita + subir]),
		Paleta.LIGADO_ESCURO if saida else Paleta.DESLIGADO_ESCURO)
	draw_colored_polygon(PackedVector2Array([esquerda, direita, direita + subir, esquerda + subir]),
		Paleta.LIGADO if saida else Paleta.DESLIGADO)
	var margem := (direita - esquerda) / (MOLDURA.size.x / 3.0)
	draw_colored_polygon(PackedVector2Array([
		esquerda + margem, direita - margem, direita - margem + subir + Vector2(0, 3), esquerda + margem + subir + Vector2(0, 3),
	]), Paleta.LUZ if saida else Paleta.SUBSOLO)
	var meio := (esquerda + direita) / 2.0 + subir + Vector2(0, -3)
	draw_colored_polygon(PackedVector2Array([
		meio - margem, meio + margem, meio + margem + Vector2(0, -3), meio - margem + Vector2(0, -3),
	]), Paleta.AMARELO if saida else Paleta.DESLIGADO)
