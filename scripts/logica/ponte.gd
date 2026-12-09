class_name Ponte
extends ComponenteLogico
## Uma ponte levadiça sobre os buracos da sala. Fica em pé, presa por
## dobradiças na borda da frente, do lado de quem chega. Com 1, ela tomba
## para o fundo, por cima dos buracos, e quica ao bater no chão; com 0, ela se
## levanta de novo. Só depois de assentada os ladrilhos embaixo dela deixam de
## ser buraco.

## A ponte terminou de cair e já dá para atravessar.
signal desceu

## Ângulo da ponte em pé.
const DE_PE := PI / 2.0
## Quanto a queda acelera, em radianos por segundo ao quadrado.
const GRAVIDADE := 9.0
## Quanto da velocidade sobra depois de bater no chão.
const QUIQUE := 0.3
## Abaixo desta velocidade, a ponte para de quicar.
const PARAR := 2.0
## Velocidade com que a ponte se levanta.
const SUBIDA := 1.5
const ESPESSURA := 3.0

## A sala com os buracos que a ponte cobre.
var sala: SalaIso
## O pedaço do chão que a ponte cobre, a partir do canto do fundo. As
## dobradiças ficam na borda da frente.
var tamanho := Vector2.ZERO
## Os ladrilhos (coluna, linha) embaixo da ponte.
var ladrilhos: Array[Vector2i] = []
## Com parapeito, as laterais da ponte seguram o BIT: andando torto na
## isometria, ele escorrega pela borda em vez de cair no buraco do lado.
var parapeito := false

## 0 é deitada sobre os buracos e DE_PE é em pé.
var _angulo := DE_PE
## Velocidade do giro. Positiva quando a ponte está caindo.
var _giro := 0.0
var _assentada := false
## Enquanto a ponte não está deitada, ela barra a passagem pela borda.
var _barreira: CollisionPolygon2D


func _init() -> void:
	entradas.resize(1)
	saida_alterada.connect(_ao_mudar)


func _ready() -> void:
	_barreira = Iso.criar_colisao(self, Rect2(0, tamanho.y - 4, tamanho.x, 4)).get_child(0)
	if parapeito:
		Iso.criar_colisao(self, Rect2(-2, 0, 2, tamanho.y))
		Iso.criar_colisao(self, Rect2(tamanho.x, 0, 2, tamanho.y))
	super()


func _process(delta: float) -> void:
	if saida:
		if _assentada and _giro == 0.0:
			return
		_giro += GRAVIDADE * delta
		_angulo -= _giro * delta
		if _angulo <= 0.0:
			_angulo = 0.0
			_giro = -_giro * QUIQUE if _giro > PARAR else 0.0
			if not _assentada:
				_assentada = true
				_barreira.set_deferred("disabled", true)
				for ladrilho in ladrilhos:
					sala.fechar_buraco(ladrilho)
				desceu.emit()
	elif _angulo < DE_PE:
		_angulo = minf(_angulo + SUBIDA * delta, DE_PE)
	else:
		return
	queue_redraw()


func _calcular_saida() -> bool:
	return entradas[0]


## O fio chega no chão, logo na frente da ponte.
func ponto_entrada(_indice: int) -> Vector2:
	return Vector2(6, tamanho.y + 8)


## Ao perder o sinal, os buracos voltam na hora: quem estiver em cima cai.
func _ao_mudar(descida: bool) -> void:
	if descida:
		return
	_giro = 0.0
	_assentada = false
	_barreira.set_deferred("disabled", false)
	for ladrilho in ladrilhos:
		sala.abrir_buraco(ladrilho)


func _draw() -> void:
	var largura := tamanho.x
	var comprimento := tamanho.y
	var borda := Paleta.LIGADO if saida else Paleta.DESLIGADO
	# A ponta e a lateral da direita, que a câmera vê enquanto a ponte gira.
	draw_colored_polygon(PackedVector2Array([
		_ponto(largura, 0, 0), _ponto(largura, comprimento, 0),
		_ponto(largura, comprimento, -ESPESSURA), _ponto(largura, 0, -ESPESSURA),
	]), Paleta.BLOCO_DIREITA)
	draw_colored_polygon(PackedVector2Array([
		_ponto(0, comprimento, 0), _ponto(largura, comprimento, 0),
		_ponto(largura, comprimento, -ESPESSURA), _ponto(0, comprimento, -ESPESSURA),
	]), Paleta.BLOCO_ESQUERDA)

	# O tampo, com as tábuas atravessadas e as bordas acesas com 1.
	draw_colored_polygon(PackedVector2Array([
		_ponto(0, 0, 0), _ponto(largura, 0, 0), _ponto(largura, comprimento, 0), _ponto(0, comprimento, 0),
	]), Paleta.METAL_ESCURO)
	for d in range(8, int(comprimento), 8):
		draw_line(_ponto(0, d, 0), _ponto(largura, d, 0), Paleta.BLOCO_DIREITA)
	for x in [1.0, largura - 1.0]:
		draw_line(_ponto(x, 0, 0), _ponto(x, comprimento, 0), borda)

	# As dobradiças, no chão na frente da ponte.
	for x in [-2.0, largura - 2.0]:
		Iso.desenhar_bloco(self, Rect2(x, comprimento, 4, 6), 8.0, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)


## Um ponto da ponte na tela: "x" na largura, "d" a partir das dobradiças e
## "h" na espessura (0 é o tampo).
func _ponto(x: float, d: float, h: float) -> Vector2:
	var y := tamanho.y - d * cos(_angulo) + h * sin(_angulo)
	var altura := d * sin(_angulo) + h * cos(_angulo)
	return Iso.para_tela(Vector2(x, y)) - Vector2(0, altura)
