class_name Fio
extends Line2D
## Fio no chão que leva o sinal de uma peça até a entrada de outra. Fica cinza
## com 0 e laranja com 1, com o valor escrito ao lado.

## Quanto antes do destino o fio faz a curva.
const CURVA := 12.0

var origem: ComponenteLogico
var destino: ComponenteLogico
## Qual entrada do destino o fio alimenta: 0 é a A e 1 é a B.
var indice_entrada := 0
var _valor := false


## Cria um fio entre duas peças. Depois é só colocá-lo na cena.
static func ligar(de: ComponenteLogico, para: ComponenteLogico, indice := 0) -> Fio:
	var fio := Fio.new()
	fio.origem = de
	fio.destino = para
	fio.indice_entrada = indice
	return fio


func _ready() -> void:
	width = 2.0
	_tracar_rota()
	origem.saida_alterada.connect(_transmitir)
	_transmitir(origem.saida)


func _transmitir(valor: bool) -> void:
	_valor = valor
	default_color = Paleta.LIGADO if valor else Paleta.DESLIGADO
	queue_redraw()
	destino.definir_entrada(indice_entrada, valor)


## Traça o caminho do fio em ângulo reto, seguindo as linhas do chão.
func _tracar_rota() -> void:
	var inicio := Iso.para_mundo(origem.global_position) + origem.ponto_saida()
	var fim := Iso.para_mundo(destino.global_position) + destino.ponto_entrada(indice_entrada)
	var rota: Array[Vector2] = [inicio]
	if not is_equal_approx(inicio.x, fim.x):
		var y_curva := fim.y + CURVA * signf(inicio.y - fim.y)
		rota.append(Vector2(inicio.x, y_curva))
		rota.append(Vector2(fim.x, y_curva))
	rota.append(fim)
	for ponto in rota:
		add_point(to_local(Iso.para_tela(ponto)))


func _draw() -> void:
	# Escreve 0 ou 1 ao lado do primeiro trecho.
	var meio := (points[0] + points[1]) / 2.0
	draw_string(Paleta.FONTE, meio + Vector2(4, 8), "1" if _valor else "0", HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, default_color)
