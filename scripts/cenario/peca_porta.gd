class_name PecaPorta
extends Node2D
## Uma porta lógica perdida na sala: um chip dourado em cima de um pedestal.

@export var tipo: PortaLogica.Tipo = PortaLogica.Tipo.NOT


## Tira a peça da sala quando o BIT a encontra.
func coletar() -> void:
	queue_free()


func _draw() -> void:
	Iso.desenhar_mancha(self, Vector2.ZERO, 11.0, Paleta.SOMBRA)
	Iso.desenhar_bloco(self, Rect2(-7, -7, 14, 14), 8.0, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)
	# O chip, com o símbolo da porta.
	var centro := Vector2(0, -26)
	draw_rect(Rect2(centro + Vector2(-10, -7), Vector2(20, 14)), Paleta.AMARELO)
	draw_rect(Rect2(centro + Vector2(-10, 5), Vector2(20, 2)), Color("e09a14"))
	if tipo == PortaLogica.Tipo.NOT:
		var tinta := Paleta.CORPO_PORTA
		draw_line(centro + Vector2(-8, 0), centro + Vector2(-4, 0), tinta, 1.0)
		draw_colored_polygon(PackedVector2Array([centro + Vector2(-4, -4), centro + Vector2(3, 0), centro + Vector2(-4, 4)]), tinta)
		draw_circle(centro + Vector2(5, 0), 1.5, tinta)
		draw_line(centro + Vector2(7, 0), centro + Vector2(9, 0), tinta, 1.0)
	else:
		draw_string(Paleta.FONTE, centro + Vector2(-10, 3), PortaLogica.nome(tipo), HORIZONTAL_ALIGNMENT_CENTER, 20, Paleta.TAMANHO_FONTE, Paleta.CORPO_PORTA)
