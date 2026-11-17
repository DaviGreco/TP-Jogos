extends Node2D
## Sala 03 · As Rotas.
##
## Três grades dividem a sala em compartimentos, um atrás do outro. Em cada
## compartimento há uma alavanca: A no começo, B e C atrás de buracos. Cada
## grade abre com um circuito das alavancas, que o BIT lê no terminal ao lado
## dela:
##   grade 1 = A OU B
##   grade 2 = (NÃO A E B) OU C
##   grade 3 = NÃO B
## Uma alavanca mexe em mais de uma grade, então o BIT precisa voltar atrás:
## liga A, passa, liga B, volta e desliga A (a grade 1 continua aberta por B),
## passa, liga C (a grade 2 continua aberta por C), volta e desliga B. É a OR
## que deixa passar "pela outra rota". Do outro lado, ele liberta a OR e usa
## AND, NOT e OR no painel da porta. Nenhum estado prende o BIT: em cada
## compartimento, a alavanca dali sempre reabre uma grade.

## A planta da sala, um caractere por ladrilho: "#" é um servidor, "o" é um
## buraco e "." é chão. A primeira linha fica na parede da porta de saída.
const MAPA := [
	"#..................#",
	"#..................#",
	"....................",
	"....................",
	"....................",
	"#########..#########",
	"................o...",
	"................o...",
	"................o...",
	"................o...",
	"##############..####",
	"...o................",
	"...o................",
	"...o................",
	"...o................",
	"####..##############",
	"....................",
	"....................",
	"....................",
	"....................",
]
const TAMANHO := Vector2(20, 20) * Iso.LADRILHO
# Posições no chão da sala.
const INICIO := Vector2(152, 296)
const POSICAO_OR := Vector2(264, 40)
const POSICAO_SAIDA := Vector2(88, 3)
## As alavancas: A no começo, B e C atrás dos buracos.
const ALAVANCAS := [Vector2(264, 296), Vector2(24, 200), Vector2(296, 120)]
const NOMES_ALAVANCAS := ["A", "B", "C"]
const LARGURA_GRADE := 32.0
## As grades, da frente para o fundo. Cada uma tem o canto esquerdo dela no
## corredor da parede, o terminal, as alavancas que entram no circuito (na
## ordem das fontes "f0", "f1"...) e o circuito, como no painel.
const GRADES := [
	{
		"posicao": Vector2(64, 248), "terminal": Vector2(120, 264), "alavancas": [0, 1],
		"encaixes": [{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.OR}],
		"saida": "e0",
	},
	{
		"posicao": Vector2(224, 168), "terminal": Vector2(200, 184), "alavancas": [0, 1, 2],
		"encaixes": [
			{"entradas": ["f0"], "tipo": PortaLogica.Tipo.NOT},
			{"entradas": ["e0", "f1"], "tipo": PortaLogica.Tipo.AND},
			{"entradas": ["e1", "f2"], "tipo": PortaLogica.Tipo.OR},
		],
		"saida": "e2",
	},
	{
		"posicao": Vector2(144, 88), "terminal": Vector2(200, 104), "alavancas": [1],
		"encaixes": [{"entradas": ["f0"], "tipo": PortaLogica.Tipo.NOT}],
		"saida": "e0",
	},
]
## Passando desta linha, o BIT chegou ao compartimento do fundo.
const LIMITE_FUNDO := 80.0
## Passando desta linha, o BIT atravessou a porta aberta.
const LIMITE_SAIDA := -6.0
const PROXIMA_FASE := "res://cenas/fase_04.tscn"
## Distância em que o BIT encontra a OR.
const ALCANCE_PECA := 16.0
const TITULO := "SALA 03 · AS ROTAS"
const OBJETIVO_GRADES := "Objetivo: passe pelas três grades"
const OBJETIVO_PAINEL := "Objetivo: use as portas no painel da porta"
const MENU := "res://cenas/menu.tscn"

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "Esta sala tem três grades, uma atrás da outra. A próxima porta lógica e a saída estão depois da última."},
	{"texto": "Cada grade abre com 1. Ao lado de cada uma há um terminal: aperte E nele para ver o circuito que abre a grade. As fontes são as alavancas A, B e C."},
	{"texto": "Cuidado: uma alavanca mexe em mais de uma grade. Às vezes é preciso voltar e mudar uma alavanca que você já usou."},
]
const FALA_ROTAS: Array[Dictionary] = [
	{"texto": "A grade 2 abriu! E repare: a grade 1 continua aberta, mesmo com A desligada, porque B está ligada."},
	{"texto": "O circuito da grade 1 é uma OR: qualquer caminho aceso serve. Guarde isso para as próximas grades."},
]
const FALA_OR: Array[Dictionary] = [
	{"texto": "Você libertou a porta OR, a porta do OU! Ela estava nos circuitos das grades o tempo todo.", "figura": "or"},
	{"texto": "A OR manda 1 quando A OU B vale 1, ou os dois. Ela só manda 0 quando as duas entradas são 0.", "figura": "or"},
	{"texto": "O painel da saída tem três encaixes. Pense de trás para frente: o que a última porta precisa receber para mandar 1?", "figura": "or"},
]
const JA_TEM_A_OR := {"texto": "Você já aprendeu a OR. Passe pelas grades, vá até a porta de saída e aperte E para abrir o painel do circuito."}
const FALA_SAIDA: Array[Dictionary] = [
	{"texto": "Perfeito! A AND deu 0, a NOT virou o 0 em 1, e a OR só precisava de uma entrada acesa. A porta abriu!"},
	{"texto": "Agora você tem três portas lógicas. Atravesse a porta: a próxima sala te espera."},
]

var _peca: PecaPorta
var _saida: PortaSaida
var _painel_da_porta: Interativo
var _colisao_porta: StaticBody2D
var _alavancas: Array[Alavanca] = []
var _grades: Array[Grade] = []
var _terminais: Array[Terminal] = []
var _rotas_explicadas := false
var _chegou_ao_fundo := false
var _concluida := false

@onready var _sala: SalaIso = $Sala
@onready var _objetos: Node2D = $Objetos
@onready var _colisoes: Node2D = $Colisoes
@onready var _bit: Bit = $Objetos/Bit
@onready var _hud: InterfaceFase = $Interface/Hud
@onready var _dialogo: Dialogo = $Interface/Dialogo
@onready var _painel: PainelCircuito = $Interface/Painel
@onready var _leitura: PainelCircuito = $Interface/Leitura


func _ready() -> void:
	assert(_sala.tamanho == TAMANHO, "O tamanho da Sala na cena precisa ser o mesmo do MAPA.")
	# Quem chega aqui passou pelas salas 01 e 02. Também deixa abrir esta sala
	# direto pelo editor.
	ProgressoPortas.liberar(PortaLogica.Tipo.NOT)
	ProgressoPortas.liberar(PortaLogica.Tipo.AND)
	_bit.position = Iso.para_tela(INICIO)
	_bit.inicio = _bit.position
	_bit.sala = _sala
	# A sala já está acesa: a luz voltou na Sala 01.
	_bit.ilumina = false

	_montar_mapa()
	_montar_grades()
	_montar_porta()

	var ja_tem_or := ProgressoPortas.esta_liberada(PortaLogica.Tipo.OR)
	if not ja_tem_or:
		_peca = PecaPorta.new()
		_peca.tipo = PortaLogica.Tipo.OR
		_peca.position = Iso.para_tela(POSICAO_OR)
		_objetos.add_child(_peca)

	var camera: Camera2D = _bit.get_node("Camera2D")
	camera.limit_left = int(Iso.para_tela(Vector2(0, TAMANHO.y)).x - 16)
	camera.limit_right = int(Iso.para_tela(Vector2(TAMANHO.x, 0)).x + 16)
	camera.limit_top = int(-_sala.altura_parede - 40)
	# Folga embaixo para o BIT não ficar atrás da caixa de fala.
	camera.limit_bottom = int(Iso.para_tela(TAMANHO).y + 90)

	_hud.titulo = TITULO
	_hud.objetivo = OBJETIVO_GRADES
	_hud.portas = ProgressoPortas.liberadas()
	_dialogo.terminou.connect(_ao_fechar_dialogo)
	var fala: Array[Dictionary] = []
	fala.append_array(FALA_INICIO)
	if ja_tem_or:
		fala.append(JA_TEM_A_OR)
	_falar(fala)


func _physics_process(_delta: float) -> void:
	var objeto := _bit.interativo_proximo()
	_hud.aviso = "[E] " + objeto.texto_interacao() if objeto else ""

	var chao := Iso.para_mundo(_bit.global_position)
	if not _chegou_ao_fundo and chao.y < LIMITE_FUNDO:
		_chegou_ao_fundo = true
		_hud.objetivo = "Objetivo: pegue a porta OR" if _peca else OBJETIVO_PAINEL
	if _peca and chao.distance_to(POSICAO_OR) < ALCANCE_PECA and not _dialogo.aberto():
		_encontrar_or()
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


## Monta as alavancas, as grades e os terminais, e deixa cada grade no estado
## inicial das alavancas, sem animar.
func _montar_grades() -> void:
	for i in ALAVANCAS.size():
		var alavanca := Alavanca.new()
		alavanca.rotulo = NOMES_ALAVANCAS[i]
		alavanca.position = Iso.para_tela(ALAVANCAS[i])
		_objetos.add_child(alavanca)
		Iso.criar_colisao(_colisoes, Rect2(ALAVANCAS[i] + Vector2(-5, -5), Vector2(10, 10)))
		alavanca.saida_alterada.connect(_atualizar_grades.unbind(1))
		_alavancas.append(alavanca)

	for i in GRADES.size():
		var grade := Grade.new()
		grade.largura = LARGURA_GRADE
		grade.position = Iso.para_tela(GRADES[i]["posicao"])
		_objetos.add_child(grade)
		grade.abriu.connect(_ao_abrir_grade.bind(i))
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


## Monta a porta de saída e o painel do circuito dela: as fontes 1 e 0 entram
## num encaixe de duas entradas, que vai para um de uma entrada, que vai com o
## 0 para o último. A resposta é AND, NOT e OR: a última recebe 0 da fonte, então
## precisa ser OR, e só recebe 1 da NOT se a primeira mandar 0.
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

	var fontes: Array[bool] = [true, false]
	# O 0 entra embaixo no último encaixe, pelo fio que contorna os outros.
	_painel.configurar(fontes, [["f0", "f1"], ["e0"], ["f1", "e1"]], "e2")
	_painel.resolvido.connect(_ao_resolver_painel)
	_painel.fechado.connect(_ao_fechar_painel)
	_leitura.fechado.connect(_ao_fechar_painel)


#endregion


#region Grades

## As alavancas ligadas de uma grade, na ordem das fontes do circuito dela.
func _fontes_da_grade(indice: int) -> Array[bool]:
	var fontes: Array[bool] = []
	for alavanca: int in GRADES[indice]["alavancas"]:
		fontes.append(_alavancas[alavanca].saida)
	return fontes


## Recalcula o circuito de cada grade com as alavancas de agora.
func _atualizar_grades() -> void:
	for i in GRADES.size():
		var aberta := PainelCircuito.calcular(_fontes_da_grade(i), GRADES[i]["encaixes"], GRADES[i]["saida"]) == 1
		_grades[i].definir_entrada(0, aberta)
		_terminais[i].aceso = aberta


func _abrir_terminal(indice: int) -> void:
	var nomes: Array[String] = []
	for alavanca: int in GRADES[indice]["alavancas"]:
		nomes.append(NOMES_ALAVANCAS[alavanca])
	_bit.habilitado = false
	_leitura.mostrar_circuito("CIRCUITO DA GRADE %d" % (indice + 1), nomes, _fontes_da_grade(indice), GRADES[indice]["encaixes"], GRADES[indice]["saida"])


## Quando a grade 2 abre pela primeira vez, a grade 1 está aberta só por B: a
## M.I.L.E.N.E aproveita para explicar a OR.
func _ao_abrir_grade(indice: int) -> void:
	if indice != 1 or _rotas_explicadas:
		return
	_rotas_explicadas = true
	_falar(FALA_ROTAS)

#endregion


#region Roteiro

func _falar(paginas: Array[Dictionary]) -> void:
	_bit.habilitado = false
	_dialogo.mostrar(paginas)


func _ao_fechar_dialogo() -> void:
	if not _concluida:
		_bit.habilitado = true


func _encontrar_or() -> void:
	_peca.coletar()
	_peca = null
	ProgressoPortas.liberar(PortaLogica.Tipo.OR)
	_hud.portas = ProgressoPortas.liberadas()
	_hud.objetivo = OBJETIVO_PAINEL
	_falar(FALA_OR)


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
	ProgressoPortas.concluir_fase(3)
	if ResourceLoader.exists(PROXIMA_FASE):
		get_tree().change_scene_to_file(PROXIMA_FASE)
	else:
		_concluir()


func _concluir() -> void:
	_concluida = true
	_bit.habilitado = false
	_hud.aviso = ""
	_hud.conclusao = [
		"SALA 03 CONCLUÍDA",
		"AND > NOT > OR > 1",
		"Você encontrou as rotas certas.",
		"Próxima: Sala 04 · A Trava (em construção)",
		"[E] jogar de novo    [Esc] menu",
	]

#endregion
