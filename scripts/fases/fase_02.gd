extends Node2D
## Sala 02 · A Ponte Dupla.
##
## Um fosso largo demais para pular separa o BIT da porta AND e da saída. A
## ponte só desce quando as placas A e B estão apertadas ao mesmo tempo, porque
## as duas passam por uma AND. O BIT só aperta uma placa por vez, então usa as
## caixas. Do outro lado, ele liberta a AND e usa NOT e AND no painel da porta.
## Se o BIT já aprendeu a AND antes, ela não aparece de novo.

## A planta da sala, um caractere por ladrilho: "#" é um servidor, "o" é um
## buraco, "=" é um buraco onde a ponte desce e "." é chão. A primeira linha
## fica na parede da porta de saída.
const MAPA := [
	"#.........##.......#",
	"#.........##.......#",
	"#..................#",
	"#.....####.........#",
	"....................",
	"...........###......",
	"....................",
	"ooooooooo==ooooooooo",
	"ooooooooo==ooooooooo",
	"ooooooooo==ooooooooo",
	"ooooooooo==ooooooooo",
	"...o................",
	"...o................",
	"...o................",
	"oooo................",
	"....................",
	"...............##...",
	"...............##...",
	"....................",
	"....................",
]
const TAMANHO := Vector2(20, 20) * Iso.LADRILHO
# Posições no chão da sala.
const INICIO := Vector2(160, 296)
const POSICAO_AND := Vector2(56, 40)
const POSICAO_SAIDA := Vector2(248, 3)
## O bloco da AND que move a ponte.
const POSICAO_PORTA_PONTE := Vector2(104, 224)
## As placas, na ordem das entradas da AND: A e depois B.
const PLACAS := [Vector2(200, 280), Vector2(40, 280)]
## A segunda caixa fica num canto cercado de buracos: é preciso pular.
const CAIXAS := [Vector2(296, 216), Vector2(24, 200)]
## Passando desta linha, o BIT atravessou a porta aberta.
const LIMITE_SAIDA := -6.0
const PROXIMA_FASE := "res://cenas/fase_03.tscn"
## Distância em que o BIT encontra a AND.
const ALCANCE_PECA := 16.0
const TITULO := "SALA 02 · A PONTE DUPLA"
const OBJETIVO_PLACAS := "Objetivo: aperte as placas A e B juntas"
const OBJETIVO_PAINEL := "Objetivo: use NOT e AND no painel da porta"
const MENU := "res://cenas/menu.tscn"

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "A luz voltou, BIT! Mas o NULO escondeu a próxima porta lógica do outro lado deste fosso, e ele é largo demais para pular."},
	{"texto": "Veja o circuito no chão: as placas A e B entram num bloco, e a saída dele vai para a ponte. A ponte só desce quando A e B valem 1 ao mesmo tempo."},
	{"texto": "Você só consegue pisar numa placa por vez. Use as caixas: aperte E para pegar e E de novo para soltar. Caixa em cima da placa deixa a placa apertada."},
]
const FALA_PONTE: Array[Dictionary] = [
	{"texto": "A ponte desceu! A entrou 1 e B entrou 1, então o bloco mandou 1. Se você tirar uma caixa, a ponte recolhe. Atravesse!"},
]
const FALA_AND: Array[Dictionary] = [
	{"texto": "Você libertou a porta AND, a porta do E! É a mesma lógica do bloco que move a ponte.", "figura": "and"},
	{"texto": "A AND só manda 1 quando A E B valem 1. Se qualquer entrada for 0, sai 0. Das quatro combinações, só 1 e 1 dão 1.", "figura": "and"},
	{"texto": "O painel da porta de saída tem duas fontes, 0 e 1. Use as portas que você já aprendeu para entregar 1 na porta.", "figura": "and"},
]
const JA_TEM_A_AND := {"texto": "Você já aprendeu a AND. Do outro lado, vá até a porta de saída e aperte E para abrir o painel do circuito."}
const FALA_SAIDA: Array[Dictionary] = [
	{"texto": "Isso! A NOT virou o 0 em 1, e a AND recebeu 1 e 1. A porta recebeu 1 e abriu."},
	{"texto": "Você já combina duas portas lógicas. Atravesse a porta: a próxima sala te espera."},
]

var _peca: PecaPorta
var _saida: PortaSaida
var _painel_da_porta: Interativo
var _colisao_porta: StaticBody2D
var _ponte: Ponte
var _caixas: Array[Caixa] = []
var _ponte_ja_desceu := false
var _concluida := false

@onready var _sala: SalaIso = $Sala
@onready var _piso: Node2D = $Piso
@onready var _fios: Node2D = $Fios
@onready var _objetos: Node2D = $Objetos
@onready var _colisoes: Node2D = $Colisoes
@onready var _bit: Bit = $Objetos/Bit
@onready var _hud: InterfaceFase = $Interface/Hud
@onready var _dialogo: Dialogo = $Interface/Dialogo
@onready var _painel: PainelCircuito = $Interface/Painel


func _ready() -> void:
	assert(_sala.tamanho == TAMANHO, "O tamanho da Sala na cena precisa ser o mesmo do MAPA.")
	# Quem chega aqui passou pela Sala 01. Também deixa abrir esta sala direto
	# pelo editor.
	ProgressoPortas.liberar(PortaLogica.Tipo.NOT)
	_bit.position = Iso.para_tela(INICIO)
	_bit.inicio = _bit.position
	_bit.sala = _sala
	# A sala já está acesa: a luz voltou na Sala 01.
	_bit.ilumina = false
	_bit.add_to_group(PlacaPressao.GRUPO_PESOS)
	_bit.caiu.connect(_ao_cair)

	_montar_mapa()
	_montar_ponte()
	_montar_caixas()
	_montar_porta()

	var ja_tem_and := ProgressoPortas.esta_liberada(PortaLogica.Tipo.AND)
	if not ja_tem_and:
		_peca = PecaPorta.new()
		_peca.tipo = PortaLogica.Tipo.AND
		_peca.position = Iso.para_tela(POSICAO_AND)
		_objetos.add_child(_peca)

	var camera: Camera2D = _bit.get_node("Camera2D")
	camera.limit_left = int(Iso.para_tela(Vector2(0, TAMANHO.y)).x - 16)
	camera.limit_right = int(Iso.para_tela(Vector2(TAMANHO.x, 0)).x + 16)
	camera.limit_top = int(-_sala.altura_parede - 40)
	# Folga embaixo para o BIT não ficar atrás da caixa de fala.
	camera.limit_bottom = int(Iso.para_tela(TAMANHO).y + 90)

	_hud.titulo = TITULO
	_hud.objetivo = OBJETIVO_PLACAS
	_hud.portas = ProgressoPortas.liberadas()
	_dialogo.terminou.connect(_ao_fechar_dialogo)
	var fala: Array[Dictionary] = []
	fala.append_array(FALA_INICIO)
	if ja_tem_and:
		fala.append(JA_TEM_A_AND)
	_falar(fala)


func _physics_process(_delta: float) -> void:
	var objeto := _bit.interativo_proximo()
	_hud.aviso = "[E] " + objeto.texto_interacao() if objeto else ""

	var chao := Iso.para_mundo(_bit.global_position)
	if _peca and chao.distance_to(POSICAO_AND) < ALCANCE_PECA and not _dialogo.aberto():
		_encontrar_and()
	if chao.y < LIMITE_SAIDA and not _concluida:
		_atravessar_porta()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("recomecar") or (_concluida and evento.is_action_pressed("interagir")):
		get_tree().reload_current_scene()
	elif evento.is_action_pressed("voltar"):
		get_tree().change_scene_to_file(MENU)


#region Montagem

## Coloca um servidor em cada "#" e um buraco em cada "o" e "=" do MAPA.
func _montar_mapa() -> void:
	for linha in MAPA.size():
		for coluna in MAPA[linha].length():
			match MAPA[linha][coluna]:
				"#":
					_colocar_servidor((Vector2(coluna, linha) + Vector2(0.5, 0.5)) * Iso.LADRILHO)
				"o", "=":
					_sala.abrir_buraco(Vector2i(coluna, linha))


func _colocar_servidor(no_chao: Vector2) -> void:
	var servidor := Bloco.new()
	servidor.ligado = true
	servidor.position = Iso.para_tela(no_chao)
	_objetos.add_child(servidor)
	Iso.criar_colisao(_colisoes, Rect2(no_chao + Bloco.BASE.position, Bloco.BASE.size))


## Monta a ponte sobre os "=" do MAPA e o circuito dela: as placas A e B
## entram numa AND, e a saída da AND vai para a ponte.
func _montar_ponte() -> void:
	_ponte = Ponte.new()
	_ponte.sala = _sala
	var area := Rect2()
	for linha in MAPA.size():
		for coluna in MAPA[linha].length():
			if MAPA[linha][coluna] == "=":
				var ladrilho := Rect2(Vector2(coluna, linha) * Iso.LADRILHO, Vector2.ONE * Iso.LADRILHO)
				area = ladrilho if _ponte.ladrilhos.is_empty() else area.merge(ladrilho)
				_ponte.ladrilhos.append(Vector2i(coluna, linha))
	_ponte.tamanho = area.size
	_ponte.position = Iso.para_tela(area.position)
	# Em pé, a ponte tampa o que está atrás dela, então entra na ordem dos
	# objetos.
	_objetos.add_child(_ponte)
	_ponte.desceu.connect(_ao_descer_ponte)

	var porta := ComponentePorta.new(PortaLogica.Tipo.AND)
	porta.position = Iso.para_tela(POSICAO_PORTA_PONTE)
	_objetos.add_child(porta)
	Iso.criar_colisao(_colisoes, Rect2(POSICAO_PORTA_PONTE + ComponentePorta.BASE.position, ComponentePorta.BASE.size))

	for i in PLACAS.size():
		var placa := PlacaPressao.new()
		placa.rotulo = "AB"[i]
		placa.position = Iso.para_tela(PLACAS[i])
		_piso.add_child(placa)
		_fios.add_child(Fio.ligar(placa, porta, i))
	_fios.add_child(Fio.ligar(porta, _ponte))


func _montar_caixas() -> void:
	for posicao: Vector2 in CAIXAS:
		var caixa := Caixa.new()
		caixa.bit = _bit
		caixa.sala = _sala
		caixa.colisoes = _colisoes
		caixa.position = Iso.para_tela(posicao)
		_objetos.add_child(caixa)
		_caixas.append(caixa)


## Monta a porta de saída e o painel do circuito dela: as fontes 0 e 1, um
## encaixe de uma entrada para o 0, um de duas entradas para os dois sinais, e
## a porta. A resposta é NOT no primeiro e AND no segundo.
func _montar_porta() -> void:
	_saida = PortaSaida.new()
	_saida.position = Iso.para_tela(POSICAO_SAIDA)
	_objetos.add_child(_saida)
	# A porta fica num vão da parede. Fechada, a colisão dela tapa o vão.
	_sala.abrir_passagem(POSICAO_SAIDA.x, PortaSaida.MOLDURA.size.x)
	_colisao_porta = Iso.criar_colisao(_colisoes, Rect2(POSICAO_SAIDA + PortaSaida.MOLDURA.position, PortaSaida.MOLDURA.size))
	_saida.aberta.connect(_abrir_saida)

	_painel_da_porta = Interativo.new()
	_painel_da_porta.texto = "Painel da porta"
	_painel_da_porta.altura_tecla = 52.0
	_painel_da_porta.position = Iso.para_tela(POSICAO_SAIDA + Vector2(0, 14))
	_objetos.add_child(_painel_da_porta)
	_painel_da_porta.acionado.connect(_abrir_painel)

	var fontes: Array[bool] = [false, true]
	_painel.configurar(fontes, [["f0"], ["e0", "f1"]], "e1")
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


## Se o BIT cai carregando uma caixa, ela volta para o lugar dela.
func _ao_cair() -> void:
	for caixa in _caixas:
		if caixa.carregada():
			caixa.voltar_a_origem()


## Na primeira vez que a ponte cai, a M.I.L.E.N.E explica o que aconteceu.
func _ao_descer_ponte() -> void:
	if _ponte_ja_desceu:
		return
	_ponte_ja_desceu = true
	var tem_and := ProgressoPortas.esta_liberada(PortaLogica.Tipo.AND)
	_hud.objetivo = OBJETIVO_PAINEL if tem_and else "Objetivo: atravesse e encontre a porta AND"
	_falar(FALA_PONTE)


func _encontrar_and() -> void:
	_peca.coletar()
	_peca = null
	ProgressoPortas.liberar(PortaLogica.Tipo.AND)
	_hud.portas = ProgressoPortas.liberadas()
	_hud.objetivo = OBJETIVO_PAINEL
	_falar(FALA_AND)


func _abrir_painel() -> void:
	_bit.habilitado = false
	_painel.abrir(ProgressoPortas.liberadas())


func _ao_fechar_painel() -> void:
	_bit.habilitado = true


## O painel mandou 1 para a porta.
func _ao_resolver_painel() -> void:
	_saida.definir_entrada(0, true)


func _abrir_saida() -> void:
	_painel_da_porta.ativo = false
	_colisao_porta.queue_free()  # a porta aberta deixa o BIT passar pelo vão
	_hud.objetivo = "Objetivo: atravesse a porta"
	_falar(FALA_SAIDA)


## Vai para a próxima sala. Enquanto ela não existe, mostra que a sala foi
## concluída.
func _atravessar_porta() -> void:
	ProgressoPortas.concluir_fase(2)
	if ResourceLoader.exists(PROXIMA_FASE):
		get_tree().change_scene_to_file(PROXIMA_FASE)
	else:
		_concluir()


func _concluir() -> void:
	_concluida = true
	_bit.habilitado = false
	_hud.aviso = ""
	_hud.conclusao = [
		"SALA 02 CONCLUÍDA",
		"0 > NOT > 1   ·   1 AND 1 > 1",
		"Você atravessou a Ponte Dupla.",
		"Próxima: Sala 03 · As Rotas (em construção)",
		"[E] jogar de novo    [Esc] menu",
	]

#endregion
