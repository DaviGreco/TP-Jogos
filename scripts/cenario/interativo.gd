class_name Interativo
extends Node2D
## Um ponto da sala com que o BIT pode interagir. Com o BIT perto, aparece a
## tecla E; apertando E, o sinal "acionado" avisa a fase.
##
## Tudo o que o BIT pode acionar (como a Alavanca) fica no grupo GRUPO e tem
## as funções pode_interagir(), texto_interacao() e interagir().

signal acionado

const GRUPO := &"interativos"

@export var texto := "Examinar"
@export var ativo := true
## Altura da tecla E acima do ponto.
@export var altura_tecla := 24.0

## Fica true quando o BIT está perto (mostra a tecla E).
var destacada := false:
	set(valor):
		destacada = valor
		queue_redraw()


func _ready() -> void:
	add_to_group(GRUPO)


func pode_interagir() -> bool:
	return ativo


func texto_interacao() -> String:
	return texto


func interagir() -> void:
	acionado.emit()


func _draw() -> void:
	if destacada:
		desenhar_tecla(self, Vector2(0, -altura_tecla))


## Desenha a tecla E em cima do que o BIT pode acionar.
static func desenhar_tecla(item: CanvasItem, centro: Vector2) -> void:
	item.draw_rect(Rect2(centro + Vector2(-5, -5), Vector2(11, 11)), Paleta.TEXTO_FORTE, false, 1.0)
	item.draw_string(Paleta.FONTE, centro + Vector2(-10, 4), "E", HORIZONTAL_ALIGNMENT_CENTER, 21, Paleta.TAMANHO_FONTE, Paleta.TEXTO_FORTE)
