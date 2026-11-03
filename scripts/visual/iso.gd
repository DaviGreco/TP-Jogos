class_name Iso
extends RefCounted
## Contas da visão isométrica.
##
## O "mundo" é o chão visto de cima, onde cada ladrilho tem 16 x 16. Na tela,
## cada ladrilho vira um losango de 32 x 16. para_tela() e para_mundo()
## convertem de um para o outro.

const LADRILHO := 16.0

## Converte do chão para a tela. Serve para desenhar coisas deitadas no chão.
const BASE := Transform2D(Vector2(1, 0.5), Vector2(-1, 0.5), Vector2.ZERO)


static func para_tela(mundo: Vector2) -> Vector2:
	return Vector2(mundo.x - mundo.y, (mundo.x + mundo.y) * 0.5)


static func para_mundo(tela: Vector2) -> Vector2:
	return Vector2(tela.y + tela.x * 0.5, tela.y - tela.x * 0.5)


## Os quatro cantos de um retângulo do chão, já na tela: cima, direita, baixo
## e esquerda.
static func losango(retangulo: Rect2) -> PackedVector2Array:
	var a := retangulo.position
	var b := retangulo.end
	return PackedVector2Array([
		para_tela(a), para_tela(Vector2(b.x, a.y)), para_tela(b), para_tela(Vector2(a.x, b.y)),
	])


## Desenha um bloco que nasce no retângulo "base" do chão e sobe "altura"
## pixels. Só aparecem as faces que a câmera vê.
static func desenhar_bloco(item: CanvasItem, base: Rect2, altura: float, topo: Color, frente_esquerda: Color, frente_direita: Color) -> void:
	var chao := losango(base)
	var cima := Vector2(0, -altura)
	# chao: 0 = cima, 1 = direita, 2 = baixo, 3 = esquerda
	item.draw_colored_polygon(PackedVector2Array([chao[3], chao[2], chao[2] + cima, chao[3] + cima]), frente_esquerda)
	item.draw_colored_polygon(PackedVector2Array([chao[2], chao[1], chao[1] + cima, chao[2] + cima]), frente_direita)
	item.draw_colored_polygon(PackedVector2Array([chao[0] + cima, chao[1] + cima, chao[2] + cima, chao[3] + cima]), topo)


## Uma elipse achatada no chão, para sombras e brilhos.
static func desenhar_mancha(item: CanvasItem, centro: Vector2, raio: float, cor: Color) -> void:
	item.draw_set_transform(centro, 0.0, Vector2(1.0, 0.5))
	item.draw_circle(Vector2.ZERO, raio, cor)
	item.draw_set_transform(Vector2.ZERO)


## Cria uma colisão com o formato de um retângulo do chão.
static func criar_colisao(pai: Node, base: Rect2) -> StaticBody2D:
	var corpo := StaticBody2D.new()
	var forma := CollisionPolygon2D.new()
	forma.polygon = losango(base)
	corpo.add_child(forma)
	pai.add_child(corpo)
	return corpo
