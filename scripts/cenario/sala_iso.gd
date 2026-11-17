class_name SalaIso
extends Node2D
## O chão e as duas paredes do fundo de uma sala, com as colisões das bordas
## e os buracos do chão. O canto do fundo da sala fica no ponto (0, 0).

## Distância entre as faixas de luz das paredes e a altura delas.
const ESPACO_LUMINARIAS := 64.0
const ALTURA_LUMINARIAS := 34.0
## Quanto o BIT consegue entrar no vão da porta.
const FUNDO_DA_PASSAGEM := 16.0
## Profundidade dos buracos no desenho.
const FUNDURA_BURACO := 8.0

## Tamanho do chão.
@export var tamanho := Vector2(512, 512)
@export var altura_parede := 56.0
## Acende as faixas de luz das paredes.
@export var iluminada := true:
	set(valor):
		iluminada = valor
		queue_redraw()

var _portas_na_parede: Array[Dictionary] = []
var _parede_do_fundo: StaticBody2D
## Os ladrilhos (coluna, linha) que são buracos.
var _buracos := {}


func _ready() -> void:
	# Paredes invisíveis nas quatro bordas.
	_parede_do_fundo = Iso.criar_colisao(self, Rect2(-32, -32, tamanho.x + 64, 32))
	for borda in [
		Rect2(-32, 0, 32, tamanho.y), Rect2(tamanho.x, 0, 32, tamanho.y),
		Rect2(-32, tamanho.y, tamanho.x + 64, 32),
	]:
		Iso.criar_colisao(self, borda)


## Abre um vão na parede do fundo para a porta de saída. Enquanto a porta está
## fechada, a colisão da própria porta tapa o vão.
func abrir_passagem(x: float, largura: float) -> void:
	_parede_do_fundo.queue_free()
	var inicio := x - largura / 2.0
	var fim := x + largura / 2.0
	Iso.criar_colisao(self, Rect2(-32, -32, inicio + 32, 32))
	Iso.criar_colisao(self, Rect2(fim, -32, tamanho.x + 32 - fim, 32))
	Iso.criar_colisao(self, Rect2(inicio, -32, largura, 32 - FUNDO_DA_PASSAGEM))


## Transforma um ladrilho (coluna, linha) em buraco. O BIT só passa por cima
## pulando.
func abrir_buraco(ladrilho: Vector2i) -> void:
	_buracos[ladrilho] = true
	queue_redraw()


## Tapa o buraco de um ladrilho, como quando uma ponte desce sobre ele.
func fechar_buraco(ladrilho: Vector2i) -> void:
	_buracos.erase(ladrilho)
	queue_redraw()


## Diz se há um buraco no ponto do chão. Com folga, conta também os buracos
## que estão perto do ponto.
func tem_buraco(ponto: Vector2, folga := 0.0) -> bool:
	for canto: Vector2 in [Vector2(-folga, -folga), Vector2(folga, -folga), Vector2(-folga, folga), Vector2(folga, folga)]:
		if _buracos.has(Vector2i(((ponto + canto) / Iso.LADRILHO).floor())):
			return true
	return false


## Pinta uma porta fechada na parede do fundo, com um nome em cima.
func adicionar_porta_na_parede(x: float, rotulo: String) -> void:
	_portas_na_parede.append({"x": x, "rotulo": rotulo})
	queue_redraw()


func _draw() -> void:
	_desenhar_chao()
	_desenhar_paredes()


func _desenhar_chao() -> void:
	var losango := Iso.losango(Rect2(Vector2.ZERO, tamanho))
	# A grossura do piso na frente da sala.
	var descer := Vector2(0, 10)
	draw_colored_polygon(PackedVector2Array([losango[3], losango[2], losango[2] + descer, losango[3] + descer]), Paleta.BORDA_CHAO)
	draw_colored_polygon(PackedVector2Array([losango[2], losango[1], losango[1] + descer, losango[2] + descer]), Paleta.SUBSOLO)
	draw_colored_polygon(losango, Paleta.LADRILHO_A)
	var colunas := int(tamanho.x / Iso.LADRILHO)
	var linhas := int(tamanho.y / Iso.LADRILHO)
	for i in colunas:
		for j in linhas:
			if (i + j) % 2 == 0:
				draw_colored_polygon(Iso.losango(Rect2(i * Iso.LADRILHO, j * Iso.LADRILHO, Iso.LADRILHO, Iso.LADRILHO)), Paleta.LADRILHO_B)
	for i in colunas + 1:
		var x := i * Iso.LADRILHO
		draw_line(Iso.para_tela(Vector2(x, 0)), Iso.para_tela(Vector2(x, tamanho.y)), Paleta.LINHA_CHAO)
	for j in linhas + 1:
		var y := j * Iso.LADRILHO
		draw_line(Iso.para_tela(Vector2(0, y)), Iso.para_tela(Vector2(tamanho.x, y)), Paleta.LINHA_CHAO)

	# Primeiro o fundo dos buracos, depois as paredes de dentro.
	for ladrilho: Vector2i in _buracos:
		draw_colored_polygon(_losango_do_ladrilho(ladrilho), Paleta.BURACO)
	for ladrilho: Vector2i in _buracos:
		_desenhar_paredes_do_buraco(ladrilho)


## Desenha as paredes de dentro do buraco que a câmera vê, nas duas bordas de
## trás. Entre dois buracos vizinhos não há parede.
func _desenhar_paredes_do_buraco(ladrilho: Vector2i) -> void:
	var canto := _losango_do_ladrilho(ladrilho)  # 0 = cima, 1 = direita, 2 = baixo, 3 = esquerda
	var descer := Vector2(0, FUNDURA_BURACO)
	# Borda de trás, à esquerda.
	if not _buracos.has(ladrilho + Vector2i(-1, 0)):
		var ponta := canto[3] + (descer if _buracos.has(ladrilho + Vector2i(0, 1)) else Vector2(FUNDURA_BURACO, FUNDURA_BURACO / 2.0))
		draw_colored_polygon(PackedVector2Array([canto[3], canto[0], canto[0] + descer, ponta]), Paleta.BURACO_ESQUERDA)
	# Borda de trás, à direita.
	if not _buracos.has(ladrilho + Vector2i(0, -1)):
		var ponta := canto[1] + (descer if _buracos.has(ladrilho + Vector2i(1, 0)) else Vector2(-FUNDURA_BURACO, FUNDURA_BURACO / 2.0))
		draw_colored_polygon(PackedVector2Array([canto[0], canto[1], ponta, canto[0] + descer]), Paleta.BURACO_DIREITA)


func _losango_do_ladrilho(ladrilho: Vector2i) -> PackedVector2Array:
	return Iso.losango(Rect2(Vector2(ladrilho) * Iso.LADRILHO, Vector2.ONE * Iso.LADRILHO))


func _desenhar_paredes() -> void:
	var subir := Vector2(0, -altura_parede)
	var canto := Iso.para_tela(Vector2.ZERO)
	var fim_direita := Iso.para_tela(Vector2(tamanho.x, 0))
	var fim_esquerda := Iso.para_tela(Vector2(0, tamanho.y))
	draw_colored_polygon(PackedVector2Array([canto, fim_direita, fim_direita + subir, canto + subir]), Paleta.PAREDE_DIREITA)
	draw_colored_polygon(PackedVector2Array([canto, fim_esquerda, fim_esquerda + subir, canto + subir]), Paleta.PAREDE_ESQUERDA)

	# Faixas de luz, rodapé e o topo das paredes.
	var luz_direita := Color(Paleta.LIGADO, 0.55) if iluminada else Paleta.DESLIGADO_ESCURO
	var luz_esquerda := Color(Paleta.LIGADO, 0.4) if iluminada else Paleta.DESLIGADO_ESCURO
	for x in range(24, int(tamanho.x), int(ESPACO_LUMINARIAS)):
		_faixa_na_parede(Vector2(x, 0), Vector2(x + 28, 0), ALTURA_LUMINARIAS, 3.0, luz_direita)
	for y in range(24, int(tamanho.y), int(ESPACO_LUMINARIAS)):
		_faixa_na_parede(Vector2(0, y), Vector2(0, y + 28), ALTURA_LUMINARIAS, 3.0, luz_esquerda)
	_faixa_na_parede(Vector2.ZERO, Vector2(tamanho.x, 0), 0.0, 4.0, Paleta.BORDA_CHAO)
	_faixa_na_parede(Vector2.ZERO, Vector2(0, tamanho.y), 0.0, 4.0, Paleta.BORDA_CHAO)
	var topo_direita := Iso.losango(Rect2(-6, -6, tamanho.x + 6, 6))
	var topo_esquerda := Iso.losango(Rect2(-6, 0, 6, tamanho.y))
	for i in 4:
		topo_direita[i] += subir
		topo_esquerda[i] += subir
	draw_colored_polygon(topo_direita, Paleta.TOPO_PAREDE)
	draw_colored_polygon(topo_esquerda, Paleta.TOPO_PAREDE)

	for porta in _portas_na_parede:
		_desenhar_porta_na_parede(porta["x"], porta["rotulo"])


func _desenhar_porta_na_parede(x: float, rotulo: String) -> void:
	var esquerda := Iso.para_tela(Vector2(x - 16, 0))
	var direita := Iso.para_tela(Vector2(x + 16, 0))
	var altura := Vector2(0, -44)
	draw_colored_polygon(PackedVector2Array([esquerda, direita, direita + altura, esquerda + altura]), Paleta.DESLIGADO)
	var margem := (direita - esquerda) / 8.0
	draw_colored_polygon(PackedVector2Array([
		esquerda + margem, direita - margem, direita - margem + altura + Vector2(0, 4), esquerda + margem + altura + Vector2(0, 4),
	]), Paleta.SUBSOLO)
	var meio := (esquerda + direita) / 2.0 + altura
	draw_string(Paleta.FONTE, meio + Vector2(-30, -6), rotulo, HORIZONTAL_ALIGNMENT_CENTER, 60, Paleta.TAMANHO_FONTE, Paleta.TEXTO)


## Pinta uma faixa na parede, de "de" até "ate", começando na altura "base".
func _faixa_na_parede(de: Vector2, ate: Vector2, base: float, espessura: float, cor: Color) -> void:
	var a := Iso.para_tela(de) - Vector2(0, base)
	var b := Iso.para_tela(ate) - Vector2(0, base)
	var grossura := Vector2(0, -espessura)
	draw_colored_polygon(PackedVector2Array([a, b, b + grossura, a + grossura]), cor)
