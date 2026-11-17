extends Node2D
## Sala 04 · A Trava.
##
## Duas grades dividem a sala em compartimentos, um atrás do outro. Cada grade
## abre com um circuito de placas, que o BIT lê no terminal ao lado dela:
##   grade 1 = A NIMPLY B
##   grade 2 = (C AND D) NIMPLY E
## As travas B e E ficam no único caminho até a grade, entre buracos: pisar
## nelas fecha a grade. Na grade 1, o BIT põe a caixa em A e pula
## a trava B. Na grade 2, o NULO deixou uma caixa em cima da trava E: o BIT tira
## a caixa de lá, põe uma caixa em C e outra em D (a segunda está num canto
## cercado de buracos) e pula E. Do outro lado, ele liberta a NIMPLY e usa
## NIMPLY, NOT e OR no painel da porta. Se o BIT já aprendeu a NIMPLY antes, ela
## não aparece de novo.

## A planta da sala, um caractere por ladrilho: "#" é um servidor, "o" é um
## buraco e "." é chão. A primeira linha fica na parede da porta de saída. Os
## buracos dos lados de cada trava não deixam contornar a placa andando, e não
## tapam a grade nem a letra da placa como um servidor taparia.
const MAPA := [
	"#..................#",
	"#..................#",
	"....................",
	"....................",
	"#############..#####",
	"############o.oo####",
	"...o................",
	"...o................",
	"...o................",
	"oooo................",
	"....................",
	"....................",
	"....................",
	"####..##############",
	"###o.oo#############",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
]
const TAMANHO := Vector2(20, 22) * Iso.LADRILHO
# Posições no chão da sala.
const INICIO := Vector2(232, 328)
const POSICAO_NIMPLY := Vector2(280, 40)
const POSICAO_SAIDA := Vector2(72, 3)
## As placas: A e a trava B na frente; C, D e a trava E no meio.
const PLACAS := [Vector2(168, 264), Vector2(72, 232), Vector2(104, 120), Vector2(296, 152), Vector2(216, 88)]
const NOMES_PLACAS := ["A", "B", "C", "D", "E"]
## As placas que a M.I.L.E.N.E acompanha para explicar a trava.
const PLACA_A := 0
const PLACA_B := 1
## A primeira caixa fica na frente. A segunda começa em cima da trava E, e a
## terceira num canto cercado de buracos: é preciso pular.
const CAIXAS := [Vector2(280, 312), Vector2(216, 88), Vector2(24, 120)]
const LARGURA_GRADE := 32.0
## As grades, da frente para o fundo. Cada uma tem o canto esquerdo dela no
## vão da parede, o terminal, as placas que entram no circuito (na ordem das
## fontes "f0", "f1"...) e o circuito, como no painel.
const GRADES := [
	{
		"posicao": Vector2(64, 216), "terminal": Vector2(40, 248), "placas": [0, 1],
		"encaixes": [{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.NIMPLY}],
		"saida": "e0",
	},
	{
		"posicao": Vector2(208, 72), "terminal": Vector2(184, 104), "placas": [2, 3, 4],
		"encaixes": [
			{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.AND},
			{"entradas": ["e0", "f2"], "tipo": PortaLogica.Tipo.NIMPLY},
		],
		"saida": "e1",
	},
]
## Passando desta linha, o BIT passou pela grade 1.
const LIMITE_MEIO := 208.0
## Passando desta linha, o BIT chegou ao compartimento do fundo.
const LIMITE_FUNDO := 64.0
## Passando desta linha, o BIT atravessou a porta aberta.
const LIMITE_SAIDA := -6.0
const PROXIMA_FASE := "res://cenas/fase_05.tscn"
## Distância em que o BIT encontra a NIMPLY.
const ALCANCE_PECA := 16.0
const TITULO := "SALA 04 · A TRAVA"
const OBJETIVO_GRADE_1 := "Objetivo: passe pela trava da grade 1"
const OBJETIVO_GRADE_2 := "Objetivo: abra a grade 2"
const OBJETIVO_PAINEL := "Objetivo: use as portas no painel da porta"
const MENU := "res://cenas/menu.tscn"

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "Esta sala tem travas, BIT. Cada grade abre com 1, mas tem uma placa que trava o sinal: com peso nela, a grade fecha."},
	{"texto": "Aperte E no terminal ao lado da grade para ver o circuito. A placa A liga a grade; a placa B, bem na frente dela, é a trava."},
	{"texto": "Coloque a caixa em A e não pise em B: pule por cima dela com Espaço."},
]
const FALA_TRAVA: Array[Dictionary] = [
	{"texto": "Viu? A placa A está ligada, mas o peso em B travou a grade. Saia da placa B e pule por cima dela com Espaço."},
]
const FALA_MEIO: Array[Dictionary] = [
	{"texto": "Passou pela trava! Na grade 2, as placas C e D entram numa AND, e a placa E trava. Veja no terminal."},
	{"texto": "O NULO deixou uma caixa em cima da trava E. Tire a caixa de lá e use-a como chave: C e D precisam de peso ao mesmo tempo."},
]
const FALA_NIMPLY: Array[Dictionary] = [
	{"texto": "Você libertou a porta NIMPLY, a porta da INIBIÇÃO! Era ela que travava as grades desta sala.", "figura": "nimply"},
	{"texto": "A NIMPLY manda 1 só quando A vale 1 e B vale 0. Se B ligar, ela trava em 0, não importa o A.", "figura": "nimply"},
	{"texto": "O painel da saída tem duas fontes em 1. Às vezes, travar um sinal é o que abre a porta.", "figura": "nimply"},
]
const JA_TEM_A_NIMPLY := {"texto": "Você já aprendeu a NIMPLY. Passe pelas grades, vá até a porta de saída e aperte E para abrir o painel do circuito."}
const FALA_SAIDA: Array[Dictionary] = [
	{"texto": "Isso! A e B em 1 travaram a NIMPLY em 0, a NOT virou o 0 em 1, e a OR deixou o 1 passar. A porta abriu!"},
	{"texto": "Quatro portas lógicas já são suas. Atravesse a porta: a próxima sala te espera."},
]

var _peca: PecaPorta
var _saida: PortaSaida
var _painel_da_porta: Interativo
var _colisao_porta: StaticBody2D
var _placas: Array[PlacaPressao] = []
var _caixas: Array[Caixa] = []
var _grades: Array[Grade] = []
var _terminais: Array[Terminal] = []
var _trava_explicada := false
var _passou_grade_1 := false
var _chegou_ao_fundo := false
var _concluida := false

@onready var _sala: SalaIso = $Sala
@onready var _piso: Node2D = $Piso
@onready var _objetos: Node2D = $Objetos
@onready var _colisoes: Node2D = $Colisoes
@onready var _bit: Bit = $Objetos/Bit
@onready var _hud: InterfaceFase = $Interface/Hud
@onready var _dialogo: Dialogo = $Interface/Dialogo
@onready var _painel: PainelCircuito = $Interface/Painel
@onready var _leitura: PainelCircuito = $Interface/Leitura


func _ready() -> void:
	assert(_sala.tamanho == TAMANHO, "O tamanho da Sala na cena precisa ser o mesmo do MAPA.")
	# Quem chega aqui passou pelas salas 01 a 03. Também deixa abrir esta sala
	# direto pelo editor.
	ProgressoPortas.liberar(PortaLogica.Tipo.NOT)
	ProgressoPortas.liberar(PortaLogica.Tipo.AND)
	ProgressoPortas.liberar(PortaLogica.Tipo.OR)
	_bit.position = Iso.para_tela(INICIO)
	_bit.inicio = _bit.position
	_bit.sala = _sala
	# A sala já está acesa: a luz voltou na Sala 01.
	_bit.ilumina = false
	_bit.add_to_group(PlacaPressao.GRUPO_PESOS)
	_bit.caiu.connect(_ao_cair)

	_montar_mapa()
	_montar_grades()
	_montar_caixas()
	_montar_porta()

	var ja_tem_nimply := ProgressoPortas.esta_liberada(PortaLogica.Tipo.NIMPLY)
	if not ja_tem_nimply:
		_peca = PecaPorta.new()
		_peca.tipo = PortaLogica.Tipo.NIMPLY
		_peca.position = Iso.para_tela(POSICAO_NIMPLY)
		_objetos.add_child(_peca)

	var camera: Camera2D = _bit.get_node("Camera2D")
	camera.limit_left = int(Iso.para_tela(Vector2(0, TAMANHO.y)).x - 16)
	camera.limit_right = int(Iso.para_tela(Vector2(TAMANHO.x, 0)).x + 16)
	camera.limit_top = int(-_sala.altura_parede - 40)
	# Folga embaixo para o BIT não ficar atrás da caixa de fala.
	camera.limit_bottom = int(Iso.para_tela(TAMANHO).y + 90)

	_hud.titulo = TITULO
	_hud.objetivo = OBJETIVO_GRADE_1
	_hud.portas = ProgressoPortas.liberadas()
	_dialogo.terminou.connect(_ao_fechar_dialogo)
	var fala: Array[Dictionary] = []
	fala.append_array(FALA_INICIO)
	if ja_tem_nimply:
		fala.append(JA_TEM_A_NIMPLY)
	_falar(fala)


func _physics_process(_delta: float) -> void:
	var objeto := _bit.interativo_proximo()
	_hud.aviso = "[E] " + objeto.texto_interacao() if objeto else ""

	var chao := Iso.para_mundo(_bit.global_position)
	if not _passou_grade_1 and chao.y < LIMITE_MEIO:
		_passou_grade_1 = true
		_hud.objetivo = OBJETIVO_GRADE_2
		_falar(FALA_MEIO)
	if not _chegou_ao_fundo and chao.y < LIMITE_FUNDO:
		_chegou_ao_fundo = true
		_hud.objetivo = "Objetivo: pegue a porta NIMPLY" if _peca else OBJETIVO_PAINEL
	if _peca and chao.distance_to(POSICAO_NIMPLY) < ALCANCE_PECA and not _dialogo.aberto():
		_encontrar_nimply()
	if chao.y < LIMITE_SAIDA and not _concluida:
		_atravessar_porta()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("recomecar") or (_concluida and evento.is_action_pressed("interagir")):
		get_tree().reload_current_scene()
	elif evento.is_action_pressed("voltar"):
		get_tree().change_scene_to_file(MENU)


#region Montagem

## Coloca um servidor em cada "#" e um buraco em cada "o" do MAPA.
func _montar_mapa() -> void:
	for linha in MAPA.size():
		for coluna in MAPA[linha].length():
			match MAPA[linha][coluna]:
				"#":
					_colocar_servidor((Vector2(coluna, linha) + Vector2(0.5, 0.5)) * Iso.LADRILHO)
				"o":
					_sala.abrir_buraco(Vector2i(coluna, linha))


func _colocar_servidor(no_chao: Vector2) -> void:
	var servidor := Bloco.new()
	servidor.ligado = true
	servidor.position = Iso.para_tela(no_chao)
	_objetos.add_child(servidor)
	Iso.criar_colisao(_colisoes, Rect2(no_chao + Bloco.BASE.position, Bloco.BASE.size))


## Monta as placas, as grades e os terminais, e deixa cada grade no estado
## inicial das placas, sem animar.
func _montar_grades() -> void:
	for i in PLACAS.size():
		var placa := PlacaPressao.new()
		placa.rotulo = NOMES_PLACAS[i]
		placa.position = Iso.para_tela(PLACAS[i])
		_piso.add_child(placa)
		placa.saida_alterada.connect(_atualizar_grades.unbind(1))
		_placas.append(placa)
	_placas[PLACA_B].saida_alterada.connect(_ao_mudar_trava)

	for i in GRADES.size():
		var grade := Grade.new()
		grade.largura = LARGURA_GRADE
		grade.position = Iso.para_tela(GRADES[i]["posicao"])
		_objetos.add_child(grade)
		_grades.append(grade)

		var terminal := Terminal.new()
		terminal.numero = i + 1
		terminal.texto = "Terminal da grade %d" % (i + 1)
		terminal.altura_tecla = 32.0
		terminal.position = Iso.para_tela(GRADES[i]["terminal"])
		_objetos.add_child(terminal)
		Iso.criar_colisao(_colisoes, Rect2(GRADES[i]["terminal"] + Terminal.BASE.position, Terminal.BASE.size))
		terminal.acionado.connect(_abrir_terminal.bind(i))
		_terminais.append(terminal)

	_atualizar_grades()
	for grade in _grades:
		grade.assentar()


func _montar_caixas() -> void:
	for posicao: Vector2 in CAIXAS:
		var caixa := Caixa.new()
		caixa.bit = _bit
		caixa.sala = _sala
		caixa.colisoes = _colisoes
		caixa.position = Iso.para_tela(posicao)
		_objetos.add_child(caixa)
		_caixas.append(caixa)


## Monta a porta de saída e o painel do circuito dela: as fontes 1 e 1 entram
## num encaixe de duas entradas, que vai para um de uma entrada, que vai com o
## 0 para o último. A resposta é NIMPLY, NOT e OR: só a NIMPLY dá 0 com 1 e 1,
## a NOT vira esse 0 em 1, e a última recebe 0 da fonte, então precisa ser OR.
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

	var fontes: Array[bool] = [true, true, false]
	# O 0 entra embaixo no último encaixe, pelo fio que contorna os outros.
	_painel.configurar(fontes, [["f0", "f1"], ["e0"], ["f2", "e1"]], "e2")
	_painel.resolvido.connect(_ao_resolver_painel)
	_painel.fechado.connect(_ao_fechar_painel)
	_leitura.fechado.connect(_ao_fechar_painel)

#endregion


#region Grades

## As placas apertadas de uma grade, na ordem das fontes do circuito dela.
func _fontes_da_grade(indice: int) -> Array[bool]:
	var fontes: Array[bool] = []
	for placa: int in GRADES[indice]["placas"]:
		fontes.append(_placas[placa].saida)
	return fontes


## Recalcula o circuito de cada grade com as placas de agora.
func _atualizar_grades() -> void:
	for i in GRADES.size():
		var aberta := PainelCircuito.calcular(_fontes_da_grade(i), GRADES[i]["encaixes"], GRADES[i]["saida"]) == 1
		_grades[i].definir_entrada(0, aberta)
		_terminais[i].aceso = aberta


func _abrir_terminal(indice: int) -> void:
	var nomes: Array[String] = []
	for placa: int in GRADES[indice]["placas"]:
		nomes.append(NOMES_PLACAS[placa])
	_bit.habilitado = false
	_leitura.mostrar_circuito("CIRCUITO DA GRADE %d" % (indice + 1), nomes, _fontes_da_grade(indice), GRADES[indice]["encaixes"], GRADES[indice]["saida"], "GRADE", "PLACAS")


## Na primeira vez que a trava B fecha a grade 1 com A ligada, a M.I.L.E.N.E
## explica que é preciso pular a placa.
func _ao_mudar_trava(apertada: bool) -> void:
	if not apertada or _trava_explicada or _passou_grade_1 or not _placas[PLACA_A].saida:
		return
	_trava_explicada = true
	_falar(FALA_TRAVA)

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


func _encontrar_nimply() -> void:
	_peca.coletar()
	_peca = null
	ProgressoPortas.liberar(PortaLogica.Tipo.NIMPLY)
	_hud.portas = ProgressoPortas.liberadas()
	_hud.objetivo = OBJETIVO_PAINEL
	_falar(FALA_NIMPLY)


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
	ProgressoPortas.concluir_fase(4)
	if ResourceLoader.exists(PROXIMA_FASE):
		get_tree().change_scene_to_file(PROXIMA_FASE)
	else:
		_concluir()


func _concluir() -> void:
	_concluida = true
	_bit.habilitado = false
	_hud.aviso = ""
	_hud.conclusao = [
		"SALA 04 CONCLUÍDA",
		"1 NIMPLY 1 > 0 > NOT > 1",
		"Você abriu A Trava.",
		"Próxima: Sala 05 · Os Alarmes (em construção)",
		"[E] jogar de novo    [Esc] menu",
	]

#endregion
