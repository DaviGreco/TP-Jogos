class_name Nucleo
extends ComponenteLogico
## O Núcleo de Silício, com a M.I.L.E.N.E dentro: um bloco grande com uma tela
## de pé em cima, onde aparece o rosto dela, e três selos acesos. Cada Bigorna
## resolvida quebra um selo. No golpe final, a entrada do Núcleo precisa ficar
## em 1 sem parar até a carga encher.

## A carga encheu: o Núcleo reinicia sem ela.
signal sobrecarregou

const RETRATO := preload("res://assets/sprites/milene.png")
## Tamanho do Núcleo no chão e altura do bloco.
const BASE := Rect2(-32, -16, 64, 32)
const ALTURA := 30.0
## A tela, de pé em cima do bloco.
const TELA := Rect2(-30, -ALTURA - 62, 60, 56)
const SELOS := 3
## Quantos segundos com 1 na entrada, sem cair para 0, enchem a carga.
const TEMPO_CARGA := 4.0
const COR_NULO := Color("e0484a")

## Vermelho, depois que ela mostra quem é.
var corrompido := false
## A carga só sobe no golpe final.
var carregando := false
## Depois do golpe final: a tela mostra o Núcleo de volta, sem ela.
var reiniciado := false

var _selos := SELOS
var _carga := 0.0
var _tempo := 0.0


func _init() -> void:
	entradas.resize(1)


func _calcular_saida() -> bool:
	return entradas[0]


func _process(delta: float) -> void:
	_tempo += delta
	if carregando:
		if entradas[0]:
			_carga += delta
			if _carga >= TEMPO_CARGA:
				_carga = TEMPO_CARGA
				carregando = false
				sobrecarregou.emit()
		else:
			# Um 0 no meio do caminho zera a carga.
			_carga = 0.0
	queue_redraw()


func quebrar_selo() -> void:
	_selos = maxi(_selos - 1, 0)


## O fio chega na frente do bloco, no meio.
func ponto_entrada(_indice: int) -> Vector2:
	return Vector2(0, BASE.end.y + 4)


func _draw() -> void:
	var cor := COR_NULO if corrompido and not reiniciado else Paleta.LIGADO
	var pulso := 0.5 + 0.5 * sin(_tempo * 3.0)
	Iso.desenhar_mancha(self, Vector2.ZERO, 60.0, Color(cor, 0.05 + 0.04 * pulso))
	Iso.desenhar_mancha(self, Vector2.ZERO, 44.0, Color(cor, 0.06 + 0.04 * pulso))
	Iso.desenhar_bloco(self, BASE, ALTURA, Paleta.METAL_ESCURO, Paleta.BLOCO_ESQUERDA, Paleta.BLOCO_DIREITA)
	# As frestas de luz nas faces da frente.
	var chao := Iso.losango(BASE)
	for altura in [8.0, 16.0, 24.0]:
		var subir := Vector2(0, -altura)
		draw_polyline(PackedVector2Array([chao[3] + subir, chao[2] + subir, chao[1] + subir]), Color(cor, 0.6), 1.0)

	# A tela com o rosto dela.
	draw_rect(TELA.grow(2), Paleta.SUBSOLO)
	draw_rect(TELA, Color(0.05, 0.05, 0.09))
	if reiniciado:
		var texto := "NÚCLEO OK"
		var largura := Paleta.FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE).x
		draw_string(Paleta.FONTE, TELA.get_center() + Vector2(-largura / 2.0, 3), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, Paleta.LIGADO)
	else:
		var tremor := Vector2.ZERO
		if corrompido and floori(_tempo * 14.0) % 6 == 0:
			tremor = Vector2(randi_range(-3, 3), 0)
		draw_texture(RETRATO, TELA.position + Vector2(6, 4) + tremor, Color(1.0, 0.45, 0.45) if corrompido else Color.WHITE)
		if corrompido:
			# Linhas de interferência passando pela tela.
			var y := TELA.position.y + fmod(_tempo * 40.0, TELA.size.y)
			draw_line(Vector2(TELA.position.x, y), Vector2(TELA.end.x, y), Color(COR_NULO, 0.5), 1.0)
	draw_rect(TELA.grow(0.5), cor, false, 1.0)

	# Os selos, em cima da tela: acesos enquanto não quebram.
	for i in SELOS:
		var centro := Vector2(-16 + 16 * i, TELA.position.y - 8)
		if i < _selos:
			draw_circle(centro, 3.5, cor)
		else:
			draw_line(centro + Vector2(-3, -3), centro + Vector2(3, 3), Paleta.DESLIGADO, 1.0)
			draw_line(centro + Vector2(-3, 3), centro + Vector2(3, -3), Paleta.DESLIGADO, 1.0)

	# A carga do golpe final, embaixo da tela.
	if carregando or _carga > 0.0:
		var barra := Rect2(TELA.position.x, -ALTURA - 4, TELA.size.x, 3)
		draw_rect(barra, Paleta.SUBSOLO)
		draw_rect(Rect2(barra.position, Vector2(barra.size.x * _carga / TEMPO_CARGA, barra.size.y)), Paleta.AMARELO)
