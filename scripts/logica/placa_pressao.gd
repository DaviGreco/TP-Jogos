class_name PlacaPressao
extends ComponenteLogico
## Placa no chão que manda 1 enquanto algo pesa em cima dela: o BIT ou uma
## caixa.

## Quem aperta as placas. Cada um tem a função no_chao().
const GRUPO_PESOS := &"pesos"
## Metade do lado da placa no chão (um ladrilho inteiro conta).
const METADE := 8.0
## Tamanho do desenho da placa no chão.
const BASE := Rect2(-6, -6, 12, 12)

## Letra que aparece ao lado da placa, como "A" ou "B".
@export var rotulo := ""

var _apertada := false


func _physics_process(_delta: float) -> void:
	var apertada := false
	for peso: Node2D in get_tree().get_nodes_in_group(GRUPO_PESOS):
		var distancia := Iso.para_mundo(peso.global_position) - Iso.para_mundo(global_position)
		if absf(distancia.x) <= METADE and absf(distancia.y) <= METADE and peso.no_chao():
			apertada = true
			break
	if apertada != _apertada:
		_apertada = apertada
		_recalcular()


func _calcular_saida() -> bool:
	return _apertada


func _draw() -> void:
	if saida:
		# Afundada no chão e acesa.
		var borda := Iso.losango(BASE)
		draw_colored_polygon(borda, Paleta.LIGADO_ESCURO)
		borda.append(borda[0])
		draw_polyline(borda, Paleta.LIGADO, 1.0)
	else:
		Iso.desenhar_bloco(self, BASE, 2.0, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)
	draw_string(Paleta.FONTE, Vector2(-32, 3), rotulo, HORIZONTAL_ALIGNMENT_CENTER, 16, Paleta.TAMANHO_FONTE, Paleta.LIGADO if saida else Paleta.TEXTO)
