class_name SensorPresenca
extends ComponenteLogico
## Uma área do chão que manda 1 enquanto o BIT está nela, com os pés no chão
## (ou caindo num buraco dela). O nó fica no canto do fundo da sala.

## A área vigiada, no chão.
var area := Rect2()
## Quem o sensor procura: o BIT.
var alvo: Node2D

var _dentro := false


func _physics_process(_delta: float) -> void:
	var dentro: bool = area.has_point(Iso.para_mundo(alvo.global_position)) and alvo.no_chao()
	if dentro != _dentro:
		_dentro = dentro
		_recalcular()


func _calcular_saida() -> bool:
	return _dentro


func _draw() -> void:
	# Uma faixa na entrada da área, como o feixe de um sensor.
	var de := Iso.para_tela(Vector2(area.position.x, area.end.y))
	var ate := Iso.para_tela(area.end)
	var cor := Color("ff3a2e") if saida else Color(Paleta.TEXTO, 0.5)
	for k in range(0, 8, 2):
		draw_line(de.lerp(ate, k / 8.0), de.lerp(ate, (k + 1) / 8.0), cor, 1.0)
