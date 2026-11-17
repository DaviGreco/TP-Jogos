class_name Caixa
extends Node2D
## Uma caixa que o BIT pega e solta com E. Solta, ela fica no meio do ladrilho
## e pesa sobre as placas. Se cair num buraco, volta para onde estava no
## começo da fase.

## Tamanho da caixa no chão e altura dela.
const BASE := Rect2(-6, -6, 12, 12)
const ALTURA := 12.0
## Altura da caixa quando está na cabeça do BIT.
const NA_CABECA := 22.0
## Quanto o BIT precisa se afastar para a caixa solta voltar a ser sólida.
const AFASTAR := 14.0

var bit: Bit
var sala: SalaIso
## Onde ficam as colisões da sala.
var colisoes: Node2D

## Fica true quando o BIT está perto (mostra a tecla E).
var destacada := false:
	set(valor):
		destacada = valor
		queue_redraw()

var _origem := Vector2.ZERO
var _carregada := false
var _elevacao := 0.0
var _colisao: StaticBody2D


func _ready() -> void:
	add_to_group(Interativo.GRUPO)
	add_to_group(PlacaPressao.GRUPO_PESOS)
	_origem = position
	_criar_colisao()


func _physics_process(_delta: float) -> void:
	if _carregada:
		# Um pouco à frente do BIT, para ser desenhada por cima dele.
		position = bit.position + Vector2(0, 1)
		_elevacao = NA_CABECA + bit.altura
		queue_redraw()
		return
	var chao := Iso.para_mundo(global_position)
	if sala.tem_buraco(chao):
		voltar_a_origem()
		return
	# Solta em cima do BIT, ela só fica sólida depois que ele sai de perto.
	var forma: CollisionPolygon2D = _colisao.get_child(0)
	if forma.disabled and Iso.para_mundo(bit.global_position).distance_to(chao) > AFASTAR:
		forma.set_deferred("disabled", false)


func carregada() -> bool:
	return _carregada


## As placas só contam a caixa quando ela está no chão.
func no_chao() -> bool:
	return not _carregada


func pode_interagir() -> bool:
	if _carregada:
		return true
	# O BIT carrega uma caixa por vez.
	for outra in get_tree().get_nodes_in_group(Interativo.GRUPO):
		if outra is Caixa and outra.carregada():
			return false
	return true


func texto_interacao() -> String:
	return "Soltar caixa" if _carregada else "Pegar caixa"


func interagir() -> void:
	if _carregada:
		_soltar()
	else:
		_carregada = true
		_colisao.queue_free()


func voltar_a_origem() -> void:
	_carregada = false
	_elevacao = 0.0
	position = _origem
	if is_instance_valid(_colisao):
		_colisao.queue_free()
	_criar_colisao()
	queue_redraw()


## Solta a caixa no meio do ladrilho em que o BIT está.
func _soltar() -> void:
	var centro := ((Iso.para_mundo(bit.global_position) / Iso.LADRILHO).floor() + Vector2(0.5, 0.5)) * Iso.LADRILHO
	for outra in get_tree().get_nodes_in_group(Interativo.GRUPO):
		if outra != self and outra is Caixa and not outra.carregada() and Iso.para_mundo(outra.global_position).distance_to(centro) < 1.0:
			return  # já tem uma caixa neste ladrilho
	_carregada = false
	_elevacao = 0.0
	position = Iso.para_tela(centro)
	queue_redraw()
	if sala.tem_buraco(centro):
		voltar_a_origem()
	else:
		_criar_colisao()


## A colisão nasce desligada e liga quando o BIT se afasta.
func _criar_colisao() -> void:
	_colisao = Iso.criar_colisao(colisoes, Rect2(Iso.para_mundo(position) + BASE.position, BASE.size))
	var forma: CollisionPolygon2D = _colisao.get_child(0)
	forma.disabled = true


func _draw() -> void:
	if not _carregada:
		Iso.desenhar_mancha(self, Vector2.ZERO, 8.0, Paleta.SOMBRA)
	var subir := Vector2(0, -roundf(_elevacao))
	draw_set_transform(subir)
	Iso.desenhar_bloco(self, BASE, ALTURA, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)
	# Uma faixa amarela nas faces da frente.
	var chao := Iso.losango(BASE)
	var meio := Vector2(0, -ALTURA / 2.0)
	draw_polyline(PackedVector2Array([chao[3] + meio, chao[2] + meio, chao[1] + meio]), Paleta.AMARELO, 1.0)
	draw_set_transform(Vector2.ZERO)
	if destacada:
		Interativo.desenhar_tecla(self, subir + Vector2(0, -ALTURA - 12))
