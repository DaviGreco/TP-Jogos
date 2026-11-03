class_name Alavanca
extends ComponenteLogico
## Alavanca que o BIT liga e desliga com E. Manda 1 quando está ligada.

@export var ligada := false
## Letra que aparece em cima da alavanca, como "A" ou "B".
@export var rotulo := ""

## Fica true quando o BIT está perto (mostra a tecla E).
var destacada := false:
	set(valor):
		destacada = valor
		queue_redraw()


func _ready() -> void:
	add_to_group(Interativo.GRUPO)
	super()


func pode_interagir() -> bool:
	return true


func texto_interacao() -> String:
	return "Alavanca " + rotulo


func interagir() -> void:
	ligada = not ligada
	_recalcular()


func _calcular_saida() -> bool:
	return ligada


func _draw() -> void:
	Iso.desenhar_mancha(self, Vector2.ZERO, 9.0, Paleta.SOMBRA)
	Iso.desenhar_bloco(self, Rect2(-5, -5, 10, 10), 3.0, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)
	var topo := Vector2(6, -14) if ligada else Vector2(-6, -11)
	draw_line(Vector2(0, -4), topo, Paleta.METAL, 2.0)
	draw_circle(topo, 2.5, Paleta.LIGADO if ligada else Paleta.TEXTO)
	draw_string(Paleta.FONTE, Vector2(-10, -20), rotulo, HORIZONTAL_ALIGNMENT_CENTER, 20, Paleta.TAMANHO_FONTE, Paleta.TEXTO)
	if destacada:
		Interativo.desenhar_tecla(self, Vector2(0, -32))
