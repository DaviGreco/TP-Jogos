class_name Bloco
extends Node2D
## Um servidor da sala: um bloco com LEDs na frente. Os LEDs acendem quando a
## sala volta a ter energia.

## Tamanho do servidor no chão (um ladrilho).
const BASE := Rect2(-8, -8, 16, 16)
const ALTURA := 30.0

var ligado := false:
	set(valor):
		ligado = valor
		queue_redraw()


func _draw() -> void:
	Iso.desenhar_mancha(self, BASE.get_center(), BASE.size.x * 0.9, Paleta.SOMBRA)
	Iso.desenhar_bloco(self, BASE, ALTURA, Paleta.METAL_ESCURO, Paleta.BLOCO_ESQUERDA, Paleta.BLOCO_DIREITA)
	# Duas fileiras de 3 LEDs na face da frente.
	for linha in 2:
		for i in 3:
			var no_chao := Vector2(BASE.position.x + 4 + i * 4, BASE.end.y)
			var ponto := Iso.para_tela(no_chao) + Vector2(0, -ALTURA + 8 + linha * 6)
			var cor := Paleta.DESLIGADO
			if ligado:
				cor = Color("6fe0a0") if (i + linha) % 3 else Paleta.LIGADO
			draw_rect(Rect2(ponto, Vector2(2, 1)), cor)
