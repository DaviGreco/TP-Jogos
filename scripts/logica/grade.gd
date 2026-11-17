class_name Grade
extends ComponenteLogico
## Uma grade de barras que fecha uma passagem. Com 1, as barras afundam no
## chão e a passagem abre; com 0, elas sobem e fecham de novo.

## A grade terminou de descer e já dá para passar.
signal abriu

const ALTURA := 26.0
## Velocidade com que as barras sobem e descem, em pixels por segundo.
const VELOCIDADE := 60.0
const ESPACO_BARRAS := 4

## Largura da passagem no chão. A grade fica de um lado ao outro, no eixo x.
var largura := 32.0
## Quanto das barras está para fora do chão.
var _altura := ALTURA
var _barreira: CollisionPolygon2D


func _init() -> void:
	entradas.resize(1)
	saida_alterada.connect(_ao_mudar)


func _ready() -> void:
	_barreira = Iso.criar_colisao(self, Rect2(0, -3, largura, 6)).get_child(0)
	super()


func _process(delta: float) -> void:
	var alvo := 0.0 if saida else ALTURA
	if _altura == alvo:
		return
	_altura = move_toward(_altura, alvo, VELOCIDADE * delta)
	if saida and _altura == 0.0:
		_barreira.set_deferred("disabled", true)
		abriu.emit()
	queue_redraw()


func _calcular_saida() -> bool:
	return entradas[0]


## Põe as barras direto onde o sinal atual manda, sem animar. Serve para a
## grade já começar a sala aberta ou fechada.
func assentar() -> void:
	_altura = 0.0 if saida else ALTURA
	_barreira.set_deferred("disabled", saida)
	queue_redraw()


## O fio chega na frente do poste da esquerda.
func ponto_entrada(_indice: int) -> Vector2:
	return Vector2(2, 10)


## Ao perder o sinal, a grade volta a barrar na hora, enquanto sobe.
func _ao_mudar(aberta: bool) -> void:
	if not aberta:
		_barreira.set_deferred("disabled", false)


func _draw() -> void:
	var luz := Paleta.LIGADO if saida else Paleta.DESLIGADO
	# A fenda no chão, por onde as barras entram.
	draw_line(Iso.para_tela(Vector2(4, 0)), Iso.para_tela(Vector2(largura - 4, 0)), Paleta.SUBSOLO, 3.0)
	_poste(0.0, luz)
	var subir := Vector2(0, -roundf(_altura))
	if _altura > 0.0:
		for x in range(7, int(largura) - 4, ESPACO_BARRAS):
			var base := Iso.para_tela(Vector2(x, 0))
			draw_line(base, base + subir, Paleta.METAL, 2.0)
		draw_line(Iso.para_tela(Vector2(4, 0)) + subir, Iso.para_tela(Vector2(largura - 4, 0)) + subir, Paleta.METAL_ESCURO, 2.0)
	_poste(largura - 4.0, luz)


## Um poste da grade, com a luz em cima: laranja com 1, cinza com 0.
func _poste(x: float, luz: Color) -> void:
	var base := Rect2(x, -2, 4, 4)
	Iso.desenhar_bloco(self, base, ALTURA + 4.0, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)
	var topo := Iso.para_tela(base.get_center()) - Vector2(0, ALTURA + 6.0)
	draw_rect(Rect2(topo - Vector2(1, 1), Vector2(3, 2)), luz)
