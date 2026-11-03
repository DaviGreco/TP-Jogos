class_name Estacao
extends Node2D
## Uma sala da vitrine: um tapete com as alavancas, a porta lógica e a porta de
## saída de um tipo de porta.

## Lado do tapete no chão (8 ladrilhos).
const TAMANHO := 128.0
const POSICAO_PORTA := Vector2(64, 58)
const POSICAO_SAIDA := Vector2(64, 12)
const ALAVANCAS_Y := 114.0
## Onde fica cada alavanca, para portas de 1 ou de 2 entradas.
const ALAVANCAS_X := {1: [64.0], 2: [88.0, 40.0]}

var tipo: PortaLogica.Tipo
## Canto de cima do tapete, no chão.
var canto: Vector2
var porta: ComponentePorta


func _init(tipo_da_estacao := PortaLogica.Tipo.NOT, canto_no_mundo := Vector2.ZERO) -> void:
	tipo = tipo_da_estacao
	canto = canto_no_mundo


## Cria as alavancas, a porta lógica, a porta de saída e os fios entre elas.
func montar(objetos: Node2D, fios: Node2D, colisoes: Node2D) -> void:
	position = Iso.para_tela(canto)
	var quantidade := PortaLogica.quantas_entradas(tipo)
	var alavancas: Array[Alavanca] = []
	for i in quantidade:
		var alavanca := Alavanca.new()
		alavanca.rotulo = "AB"[i]
		_colocar(alavanca, Vector2(ALAVANCAS_X[quantidade][i], ALAVANCAS_Y), objetos, colisoes, Rect2(-5, -5, 10, 10))
		alavancas.append(alavanca)

	porta = ComponentePorta.new(tipo)
	_colocar(porta, POSICAO_PORTA, objetos, colisoes, ComponentePorta.BASE)
	# A borda do tapete acende junto com a porta.
	porta.saida_alterada.connect(func(_valor: bool) -> void: queue_redraw())

	var saida := PortaSaida.new()
	saida.permanece_aberta = false
	_colocar(saida, POSICAO_SAIDA, objetos, colisoes, PortaSaida.MOLDURA)

	for i in quantidade:
		fios.add_child(Fio.ligar(alavancas[i], porta, i))
	fios.add_child(Fio.ligar(porta, saida))


## Diz se um ponto do chão está dentro desta sala.
func contem(ponto: Vector2) -> bool:
	return Rect2(canto, Vector2(TAMANHO, TAMANHO)).grow(16).has_point(ponto)


func _colocar(peca: Node2D, local: Vector2, camada: Node2D, colisoes: Node2D, base: Rect2) -> void:
	var no_mundo := canto + local
	peca.position = Iso.para_tela(no_mundo)
	camada.add_child(peca)
	Iso.criar_colisao(colisoes, Rect2(no_mundo + base.position, base.size))


func _draw() -> void:
	var tapete := Iso.losango(Rect2(0, 0, TAMANHO, TAMANHO))
	draw_colored_polygon(tapete, Paleta.TAPETE)
	tapete.append(tapete[0])
	var acesa := porta != null and porta.saida
	draw_polyline(tapete, Paleta.LIGADO_ESCURO if acesa else Paleta.BORDA_TAPETE, 1.0)

	# Número da sala no canto da frente do tapete.
	var sala: int = PortaLogica.ficha(tipo)["sala"]
	var posicao := Iso.para_tela(Vector2(14, TAMANHO - 6))
	draw_string(Paleta.FONTE_NEGRITO, posicao, "%02d" % sala, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2, Paleta.BORDA_TAPETE)
