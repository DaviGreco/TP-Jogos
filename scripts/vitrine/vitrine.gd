extends Node2D
## Vitrine das portas: um salão com as 9 portas lógicas, uma por sala, para
## testar como cada uma funciona com as alavancas.

## Lado do salão no chão (32 ladrilhos).
const TAMANHO := 512.0
const MARGEM := 32.0
## Distância de uma sala para a próxima.
const PASSO := 160.0
## Onde fica cada sala (linha, coluna), na ordem das portas.
const ORDEM := [
	Vector2i(2, 2), Vector2i(2, 1), Vector2i(2, 0),
	Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2),
	Vector2i(0, 2), Vector2i(0, 1), Vector2i(0, 0),
]
const INICIO := Vector2(416, 496)
## Onde fica a porta do Núcleo na parede do fundo.
const NUCLEO_X := 176.0
## Quanto a câmera pode passar das bordas do salão.
const FOLGA_CAMERA := Vector2(24, 48)

var _estacoes: Array[Estacao] = []

@onready var _sala: SalaIso = $Sala
@onready var _piso: Node2D = $Piso
@onready var _fios: Node2D = $Fios
@onready var _objetos: Node2D = $Objetos
@onready var _colisoes: Node2D = $Colisoes
@onready var _bit: Bit = $Objetos/Bit
@onready var _hud: Hud = $Interface/Hud


func _ready() -> void:
	for tipo in PortaLogica.Tipo.values():
		var lugar: Vector2i = ORDEM[tipo]
		var estacao := Estacao.new(tipo, Vector2(MARGEM + lugar.y * PASSO, MARGEM + lugar.x * PASSO))
		_piso.add_child(estacao)
		estacao.montar(_objetos, _fios, _colisoes)
		_estacoes.append(estacao)

	_sala.adicionar_porta_na_parede(NUCLEO_X, "NÚCLEO")

	# O salão é aceso, então o BIT não precisa de luz própria.
	_bit.ilumina = false
	_bit.position = Iso.para_tela(INICIO)
	var camera: Camera2D = _bit.get_node("Camera2D")
	camera.limit_left = int(-TAMANHO - FOLGA_CAMERA.x)
	camera.limit_right = int(TAMANHO + FOLGA_CAMERA.x)
	camera.limit_top = int(-_sala.altura_parede - 40)
	camera.limit_bottom = int(TAMANHO + FOLGA_CAMERA.y)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("voltar"):
		get_tree().change_scene_to_file("res://cenas/menu.tscn")


func _physics_process(_delta: float) -> void:
	var chao := Iso.para_mundo(_bit.global_position)
	_hud.estacao = null
	for estacao in _estacoes:
		if estacao.contem(chao):
			_hud.estacao = estacao
			break
	var objeto := _bit.interativo_proximo()
	_hud.aviso = "[E] " + objeto.texto_interacao() if objeto else ""
