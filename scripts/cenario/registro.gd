class_name Registro
extends Interativo
## Um console velho com um registro do administrador do Núcleo. Com E, a fase
## mostra o texto. A tela fica verde enquanto ninguém leu.

const BASE := Rect2(-5, -4, 10, 8)
const ALTURA := 10.0
const COR_TELA := Color("6fe0a0")

var lido := false:
	set(valor):
		lido = valor
		queue_redraw()


func _draw() -> void:
	Iso.desenhar_mancha(self, Vector2.ZERO, 8.0, Paleta.SOMBRA)
	Iso.desenhar_bloco(self, BASE, ALTURA, Paleta.METAL_ESCURO, Paleta.BLOCO_ESQUERDA, Paleta.BLOCO_DIREITA)
	# A tela, de pé em cima do console e virada para a câmera.
	var tela := Rect2(-6, -ALTURA - 12, 12, 9)
	draw_rect(tela, Paleta.SUBSOLO)
	draw_rect(tela.grow(-1.5), Color(COR_TELA, 0.35 if lido else 0.85))
	draw_rect(Rect2(tela.position + Vector2(3, 3), Vector2(3, 1)), Paleta.SUBSOLO)
	super()
