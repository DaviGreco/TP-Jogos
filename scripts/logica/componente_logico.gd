class_name ComponenteLogico
extends Node2D
## Base das peças de um circuito: alavanca, porta lógica e porta de saída.
## Cada peça tem entradas e uma saída. Quando a saída muda, ela avisa os fios.

signal saida_alterada(valor: bool)

var saida := false
var entradas: Array[bool] = []


func _ready() -> void:
	_recalcular()


## Os fios chamam isto. A entrada 0 é a A e a 1 é a B.
func definir_entrada(indice: int, valor: bool) -> void:
	if entradas[indice] == valor:
		return
	entradas[indice] = valor
	queue_redraw()
	_recalcular()


## Onde o fio de saída se prende, no chão.
func ponto_saida() -> Vector2:
	return Vector2.ZERO


## Onde o fio de uma entrada se prende, no chão.
func ponto_entrada(_indice: int) -> Vector2:
	return Vector2.ZERO


## A regra da peça. Cada tipo de peça troca esta função.
func _calcular_saida() -> bool:
	return false


func _recalcular() -> void:
	var valor := _calcular_saida()
	if valor == saida:
		return
	saida = valor
	queue_redraw()
	saida_alterada.emit(saida)
