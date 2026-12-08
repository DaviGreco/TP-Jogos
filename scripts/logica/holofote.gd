class_name Holofote
extends ComponenteLogico
## Um holofote de alarme. Ligado (entrada 1), ele gira e varre o chão com
## feixes vermelhos: o BIT que entrar num feixe dispara o alarme. Desligado,
## ele para e apaga.
##
## Os feixes ficam no chão, então o holofote vai na camada do piso. O poste
## dele vai na camada dos objetos ("camada_poste"), para ficar na frente ou
## atrás do BIT do jeito certo.

## Até onde o feixe alcança no chão.
const RAIO := 80.0
## Metade da abertura de cada feixe, em radianos.
const ABERTURA := 0.34
## Velocidade do giro, em radianos por segundo.
const VELOCIDADE := 1.0
const FEIXES := 2
const COR_FEIXE := Color(1.0, 0.16, 0.12, 0.16)
const COR_BORDA := Color(1.0, 0.3, 0.25, 0.5)
## Tamanho do poste no chão e altura dele.
const BASE := Rect2(-5, -5, 10, 10)
const ALTURA := 18.0

## Para onde o primeiro feixe aponta, no chão, e o sentido do giro.
var angulo := 0.0
var sentido := 1.0
## Onde o poste é desenhado (a camada dos objetos da sala).
var camada_poste: Node2D

var _poste := Node2D.new()


func _init() -> void:
	entradas.resize(1)


func _ready() -> void:
	_poste.position = position
	_poste.draw.connect(_desenhar_poste)
	camada_poste.add_child.call_deferred(_poste)
	super()


func _calcular_saida() -> bool:
	return entradas[0]


func _process(delta: float) -> void:
	if saida:
		angulo = wrapf(angulo + sentido * VELOCIDADE * delta, -PI, PI)
		queue_redraw()
	# A lâmpada pisca enquanto o alarme toca.
	_poste.queue_redraw()


## Diz se um ponto do chão está dentro de algum feixe aceso.
func ve(ponto: Vector2) -> bool:
	if not saida:
		return false
	var distancia := ponto - Iso.para_mundo(global_position)
	if distancia.length() > RAIO:
		return false
	for i in FEIXES:
		if absf(angle_difference(angulo + TAU * i / FEIXES, distancia.angle())) <= ABERTURA:
			return true
	return false


func _draw() -> void:
	if not saida:
		return
	for i in FEIXES:
		var centro := angulo + TAU * i / FEIXES
		var pontos := PackedVector2Array([Vector2.ZERO])
		for k in 9:
			var direcao := Vector2.from_angle(centro - ABERTURA + 2.0 * ABERTURA * k / 8.0)
			pontos.append(Iso.para_tela(direcao * RAIO))
		draw_colored_polygon(pontos, COR_FEIXE)
		pontos.append(Vector2.ZERO)
		draw_polyline(pontos, COR_BORDA, 1.0)


func _desenhar_poste() -> void:
	Iso.desenhar_mancha(_poste, Vector2.ZERO, 8.0, Paleta.SOMBRA)
	Iso.desenhar_bloco(_poste, BASE, ALTURA, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)
	var piscando := saida and floori(Time.get_ticks_msec() / 250.0) % 2 == 0
	var cor := Paleta.DESLIGADO
	if saida:
		cor = Color("ff3a2e") if piscando else Color("8a2a24")
	_poste.draw_circle(Vector2(0, -ALTURA - 4), 3.5, cor)
