extends Node2D
## Sala 01 · O Apagão.
##
## A sala está escura e só o BIT ilumina. Ele procura a porta NOT, pulando os
## buracos, e depois usa a NOT no painel da porta de saída: o 0 vira 1, a
## porta abre e as luzes voltam. Se o BIT já aprendeu a NOT antes, ela não
## aparece de novo.

## A planta da sala, um caractere por ladrilho: "#" é um servidor, "o" é um
## buraco e "." é chão. A primeira linha fica na parede da porta de saída.
const MAPA := [
	".....#....#...........",
	".....#....#...........",
	".....#....#...........",
	".....#....#...#.......",
	"..........#...#.......",
	"..........#...#.......",
	"..#########...#.......",
	"ooo.......#...........",
	"..........#...........",
	"......................",
	"......................",
	"......................",
	"################oooooo",
	"......................",
	"......................",
	"........#....#........",
	"........#....#........",
	"......................",
]
const TAMANHO := Vector2(22, 18) * Iso.LADRILHO
# Posições no chão da sala.
const INICIO := Vector2(40, 248)
const POSICAO_NOT := Vector2(136, 24)
const POSICAO_SAIDA := Vector2(296, 3)
## Passando desta linha, o BIT atravessou a porta aberta.
const LIMITE_SAIDA := -6.0
const PROXIMA_FASE := "res://cenas/fase_02.tscn"
## Distância em que o BIT encontra a NOT.
const ALCANCE_PECA := 16.0
const COR_ESCURO := Color(0.035, 0.035, 0.06)
const COR_ACESO := Color.WHITE
const TITULO := "SALA 01 · O APAGÃO"
const OBJETIVO_PAINEL := "Objetivo: use a NOT no painel da porta"
const MENU := "res://cenas/menu.tscn"

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "BIT? Você ainda brilha! Sou M.I.L.E.N.E, a voz que sobrou do sistema. O vírus NULO apagou Silício: todo sinal virou 0."},
	{"texto": "Você é o último 1, por isso só você ilumina. A porta de saída desta sala só abre com 1, mas o circuito dela só recebe 0."},
]
## A última fala do começo muda se o BIT já tem a NOT.
const PROCURE_A_NOT := {"texto": "Procure pela sala escura a porta lógica NOT. Cuidado com os buracos no chão: aperte Espaço para pular por cima deles."}
const JA_TEM_A_NOT := {"texto": "Mas você já aprendeu a porta NOT! Pule o fosso com Espaço, vá até a porta de saída e aperte E para abrir o painel do circuito."}
const FALA_NOT: Array[Dictionary] = [
	{"texto": "Você encontrou a porta NOT, a porta do NÃO! É a primeira das nove Portas Lógicas que o NULO arrancou do Núcleo.", "figura": "not"},
	{"texto": "A NOT inverte o sinal: o que entra, sai ao contrário. Se entra 0, sai 1. Se entra 1, sai 0.", "figura": "not"},
	{"texto": "Porta aprendida fica com você até o fim da jornada. Vá até a porta de saída, aperte E para abrir o painel e coloque a NOT no encaixe.", "figura": "not"},
]
const FALA_LUZES: Array[Dictionary] = [
	{"texto": "Isso! O 0 entrou na NOT e saiu 1. A porta recebeu 1... e as luzes voltaram!"},
	{"texto": "A sala tem energia de novo. Atravesse a porta: a próxima sala te espera."},
]

var _peca: PecaPorta
var _saida: PortaSaida
var _painel_da_porta: Interativo
var _colisao_porta: StaticBody2D
var _blocos: Array[Bloco] = []
var _concluida := false

@onready var _escuridao: CanvasModulate = $Escuridao
@onready var _sala: SalaIso = $Sala
@onready var _objetos: Node2D = $Objetos
@onready var _colisoes: Node2D = $Colisoes
@onready var _bit: Bit = $Objetos/Bit
@onready var _hud: InterfaceFase = $Interface/Hud
@onready var _dialogo: Dialogo = $Interface/Dialogo
@onready var _painel: PainelCircuito = $Interface/Painel


func _ready() -> void:
	assert(_sala.tamanho == TAMANHO, "O tamanho da Sala na cena precisa ser o mesmo do MAPA.")
	_escuridao.color = COR_ESCURO
	_montar_moveis()
	_montar_porta()

	var ja_tem_not := ProgressoPortas.esta_liberada(PortaLogica.Tipo.NOT)
	if not ja_tem_not:
		_peca = PecaPorta.new()
		_peca.tipo = PortaLogica.Tipo.NOT
		_peca.position = Iso.para_tela(POSICAO_NOT)
		_objetos.add_child(_peca)

	_bit.position = Iso.para_tela(INICIO)
	_bit.inicio = _bit.position
	_bit.sala = _sala
	var camera: Camera2D = _bit.get_node("Camera2D")
	camera.limit_left = int(Iso.para_tela(Vector2(0, TAMANHO.y)).x - 16)
	camera.limit_right = int(Iso.para_tela(Vector2(TAMANHO.x, 0)).x + 16)
	camera.limit_top = int(-_sala.altura_parede - 40)
	# Folga embaixo para o BIT não ficar atrás da caixa de fala.
	camera.limit_bottom = int(Iso.para_tela(TAMANHO).y + 90)

	_hud.titulo = TITULO
	_hud.objetivo = OBJETIVO_PAINEL if ja_tem_not else "Objetivo: encontre a porta NOT"
	_hud.portas = ProgressoPortas.liberadas()
	_dialogo.terminou.connect(_ao_fechar_dialogo)
	var fala: Array[Dictionary] = []
	fala.append_array(FALA_INICIO)
	fala.append(JA_TEM_A_NOT if ja_tem_not else PROCURE_A_NOT)
	_falar(fala)


func _physics_process(_delta: float) -> void:
	var objeto := _bit.interativo_proximo()
	_hud.aviso = "[E] " + objeto.texto_interacao() if objeto else ""

	var chao := Iso.para_mundo(_bit.global_position)
	if _peca and chao.distance_to(POSICAO_NOT) < ALCANCE_PECA and not _dialogo.aberto():
		_encontrar_not()
	if chao.y < LIMITE_SAIDA and not _concluida:
		_atravessar_porta()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("recomecar") or (_concluida and evento.is_action_pressed("interagir")):
		get_tree().reload_current_scene()
	elif evento.is_action_pressed("voltar"):
		get_tree().change_scene_to_file(MENU)


#region Montagem

## Coloca um servidor em cada "#" e um buraco em cada "o" do MAPA.
func _montar_moveis() -> void:
	for linha in MAPA.size():
		for coluna in MAPA[linha].length():
			match MAPA[linha][coluna]:
				"#":
					_colocar_servidor((Vector2(coluna, linha) + Vector2(0.5, 0.5)) * Iso.LADRILHO)
				"o":
					_sala.abrir_buraco(Vector2i(coluna, linha))


func _colocar_servidor(no_chao: Vector2) -> void:
	var servidor := Bloco.new()
	servidor.position = Iso.para_tela(no_chao)
	_objetos.add_child(servidor)
	Iso.criar_colisao(_colisoes, Rect2(no_chao + Bloco.BASE.position, Bloco.BASE.size))
	_blocos.append(servidor)


## Monta a porta de saída e o painel do circuito dela: uma fonte em 0, um
## encaixe vazio e a porta.
func _montar_porta() -> void:
	_saida = PortaSaida.new()
	_saida.position = Iso.para_tela(POSICAO_SAIDA)
	_objetos.add_child(_saida)
	# A porta fica num vão da parede. Fechada, a colisão dela tapa o vão.
	_sala.abrir_passagem(POSICAO_SAIDA.x, PortaSaida.MOLDURA.size.x)
	_colisao_porta = Iso.criar_colisao(_colisoes, Rect2(POSICAO_SAIDA + PortaSaida.MOLDURA.position, PortaSaida.MOLDURA.size))
	_saida.aberta.connect(_acender_luzes)

	_painel_da_porta = Interativo.new()
	_painel_da_porta.texto = "Painel da porta"
	_painel_da_porta.altura_tecla = 52.0
	_painel_da_porta.position = Iso.para_tela(POSICAO_SAIDA + Vector2(0, 14))
	_objetos.add_child(_painel_da_porta)
	_painel_da_porta.acionado.connect(_abrir_painel)

	_painel.configurar([false], [["f0"]], "e0")
	_painel.resolvido.connect(_ao_resolver_painel)
	_painel.fechado.connect(_ao_fechar_painel)


#endregion


#region Roteiro

func _falar(paginas: Array[Dictionary]) -> void:
	_bit.habilitado = false
	_dialogo.mostrar(paginas)


func _ao_fechar_dialogo() -> void:
	if not _concluida:
		_bit.habilitado = true


func _encontrar_not() -> void:
	_peca.coletar()
	_peca = null
	ProgressoPortas.liberar(PortaLogica.Tipo.NOT)
	_hud.portas = ProgressoPortas.liberadas()
	_hud.objetivo = OBJETIVO_PAINEL
	_falar(FALA_NOT)


func _abrir_painel() -> void:
	_bit.habilitado = false
	_painel.abrir(ProgressoPortas.liberadas())


func _ao_fechar_painel() -> void:
	_bit.habilitado = true


## O painel mandou 1 para a porta: ela abre e as luzes acendem.
func _ao_resolver_painel() -> void:
	_saida.definir_entrada(0, true)


func _acender_luzes() -> void:
	_bit.habilitado = false
	_painel_da_porta.ativo = false
	_colisao_porta.queue_free()  # a porta aberta deixa o BIT passar pelo vão
	_hud.objetivo = "Objetivo: atravesse a porta"
	# A sala clareia por igual, então o BIT não precisa mais de luz própria.
	_sala.iluminada = true
	for bloco in _blocos:
		bloco.ligado = true
	_bit.ilumina = false
	_escuridao.color = COR_ACESO
	_falar(FALA_LUZES)


## Vai para a próxima sala. Enquanto ela não existe, mostra que a sala foi
## concluída.
func _atravessar_porta() -> void:
	ProgressoPortas.concluir_fase(1)
	if ResourceLoader.exists(PROXIMA_FASE):
		get_tree().change_scene_to_file(PROXIMA_FASE)
	else:
		_concluir()


func _concluir() -> void:
	_concluida = true
	_bit.habilitado = false
	_hud.aviso = ""
	_hud.conclusao = [
		"SALA 01 CONCLUÍDA",
		"0 > NOT > 1",
		"Você devolveu a luz ao Apagão.",
		"Próxima: Sala 02 · A Ponte Dupla (em construção)",
		"[E] jogar de novo    [Esc] menu",
	]

#endregion
