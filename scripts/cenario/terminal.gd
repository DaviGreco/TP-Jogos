class_name Terminal
extends Interativo
## Um terminal ao lado de uma grade. Com E, a fase mostra o circuito que abre a
## grade. A tela fica laranja quando a grade está aberta.

## Tamanho do terminal no chão e altura dele.
const BASE := Rect2(-5, -4, 10, 8)
const ALTURA := 14.0

## O número da grade, escrito em cima do terminal.
var numero := 1
var aceso := false:
	set(valor):
		aceso = valor
		queue_redraw()


func _draw() -> void:
	Iso.desenhar_mancha(self, Vector2.ZERO, 8.0, Paleta.SOMBRA)
	Iso.desenhar_bloco(self, BASE, ALTURA, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)
	# A tela, na face da frente à esquerda.
	var chao := Iso.losango(BASE)
	var cima := Vector2(0, -ALTURA + 3)
	var baixo := Vector2(0, -4)
	var esquerda := chao[3].lerp(chao[2], 0.15)
	var direita := chao[3].lerp(chao[2], 0.85)
	draw_colored_polygon(PackedVector2Array([esquerda + baixo, direita + baixo, direita + cima, esquerda + cima]), Paleta.LIGADO if aceso else Paleta.SUBSOLO)
	draw_string(Paleta.FONTE_NEGRITO, Vector2(-10, -ALTURA - 4), str(numero), HORIZONTAL_ALIGNMENT_CENTER, 20, Paleta.TAMANHO_FONTE, Paleta.LIGADO if aceso else Paleta.TEXTO)
	super()
