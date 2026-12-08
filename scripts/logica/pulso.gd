class_name Pulso
extends ComponenteLogico
## O sinal da M.I.L.E.N.E na Forja: troca entre 0 e 1 sozinho, sem parar,
## enquanto está ativo. Fica numa esfera vermelha em cima de um poste.

const BASE := Rect2(-4, -4, 8, 8)
const ALTURA := 14.0

## Quantos segundos o sinal fica em cada valor.
var periodo := 0.6
var ativo := false

var _valor := false
var _tempo := 0.0


func _process(delta: float) -> void:
	if not ativo:
		return
	_tempo += delta
	if _tempo >= periodo:
		_tempo = 0.0
		_valor = not _valor
		_recalcular()


func _calcular_saida() -> bool:
	return _valor


func _draw() -> void:
	Iso.desenhar_mancha(self, Vector2.ZERO, 7.0, Paleta.SOMBRA)
	Iso.desenhar_bloco(self, BASE, ALTURA, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)
	var centro := Vector2(0, -ALTURA - 6)
	if saida:
		draw_circle(centro, 9.0, Color(1.0, 0.2, 0.15, 0.25))
	draw_circle(centro, 5.0, Color("ff3a2e") if saida else Color("5a1a16"))
	draw_string(Paleta.FONTE, centro + Vector2(-10, -10), "1" if saida else "0", HORIZONTAL_ALIGNMENT_CENTER, 20, Paleta.TAMANHO_FONTE, Color("ff6a5e"))
