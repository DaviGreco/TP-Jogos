class_name PisoSinal
extends ComponenteLogico
## Ladrilhos de luz sobre um fosso. Os laranja ficam firmes com 1 e os azuis,
## com 0. Quando o sinal muda, um conjunto aparece e o outro some: quem estiver
## em cima do que sumiu cai.
##
## O nó fica no canto do fundo da sala, então os ladrilhos (coluna, linha)
## valem direto no desenho.

const COR_LARANJA := Paleta.LIGADO
const COR_AZUL := Color("4aa8ff")

## A sala onde ficam os buracos que os ladrilhos tapam.
var sala: SalaIso
var ladrilhos: Array[Vector2i] = []
## true: firme com 1 (laranja). false: firme com 0 (azul).
var firme_com := true


func _init() -> void:
	entradas.resize(1)
	saida_alterada.connect(_aplicar.unbind(1))


func _ready() -> void:
	super()
	_aplicar()


## A saída diz se os ladrilhos estão firmes agora.
func _calcular_saida() -> bool:
	return entradas[0] == firme_com


func _aplicar() -> void:
	for ladrilho in ladrilhos:
		if saida:
			sala.fechar_buraco(ladrilho)
		else:
			sala.abrir_buraco(ladrilho)
	queue_redraw()


func _draw() -> void:
	var cor := COR_LARANJA if firme_com else COR_AZUL
	for ladrilho in ladrilhos:
		var chao := Rect2(Vector2(ladrilho) * Iso.LADRILHO, Vector2.ONE * Iso.LADRILHO)
		var borda := Iso.losango(chao.grow(-1))
		if saida:
			draw_colored_polygon(Iso.losango(chao), Color(cor, 0.45))
			draw_colored_polygon(Iso.losango(chao.grow(-4)), Color(cor, 0.35))
		borda.append(borda[0])
		# Apagado, fica só o contorno, para o BIT ver onde o ladrilho aparece.
		draw_polyline(borda, Color(cor, 0.9 if saida else 0.3), 1.0)
