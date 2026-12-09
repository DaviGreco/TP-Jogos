extends Fase
## Sala 08 · A Encruzilhada.
##
## Três pontes saem da entrada para três plataformas. Cada ponte só depende
## das alavancas: fica abaixada enquanto a regra dela vale 1 e levantada
## enquanto vale 0, então o que o BIT vê é o que acontece.
##   leste = A IMPLY C               (A está na entrada, ligada no começo)
##   oeste = A IMPLY B               (B está na plataforma leste)
##   norte = (B IMPLY C) AND B       (C está na plataforma oeste)
## No começo as três estão levantadas: A em 1 com B e C em 0 quebra as duas
## promessas. A lição da IMPLY: com A desligada, "se A, então..." não tem como
## quebrar, e as pontes leste e oeste descem. Aí o BIT liga B no leste, liga C
## no oeste e a ponte norte desce. Ninguém fica preso: a alavanca de cada
## plataforma não mexe na ponte que leva até ela. A M.I.L.E.N.E aconselha
## deixar A ligada, o que trava as duas pontes.

## "=" é um buraco onde uma ponte desce.
const MAPA := [
	"#.....#......#.....#",
	"......#......#......",
	"......#......#......",
	"......#......#......",
	"......#......#......",
	"......#......#......",
	"......#......#......",
	"......#......#......",
	"ooo==ooooo==oooo==oo",
	"ooo==ooooo==oooo==oo",
	"ooo==ooooo==oooo==oo",
	"ooo==ooooo==oooo==oo",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
]
const INICIO := Vector2(168, 296)
## As alavancas A (entrada), B (plataforma leste) e C (plataforma oeste).
const ALAVANCAS := [Vector2(40, 232), Vector2(280, 56), Vector2(40, 56)]
const NOMES_ALAVANCAS := ["A", "B", "C"]
## A alavanca A começa ligada; B e C, desligadas.
const LIGADAS := [true, false, false]
## Cada ponte: o pedaço do chão que ela cobre, o terminal, as alavancas que
## entram na regra (a primeira é a fonte "f0") e o circuito. A primeira
## entrada da IMPLY é o "se"; ela fica embaixo no símbolo, então a alavanca do
## "se" vem por último na lista, para os fios não cruzarem.
const PONTES := [
	{
		"nome": "LESTE", "area": Rect2(256, 128, 32, 64), "terminal": Vector2(232, 216), "alavancas": [2, 0],
		"encaixes": [{"entradas": ["f1", "f0"], "tipo": PortaLogica.Tipo.IMPLY}],
		"saida": "e0",
	},
	{
		"nome": "OESTE", "area": Rect2(48, 128, 32, 64), "terminal": Vector2(88, 216), "alavancas": [1, 0],
		"encaixes": [{"entradas": ["f1", "f0"], "tipo": PortaLogica.Tipo.IMPLY}],
		"saida": "e0",
	},
	{
		"nome": "NORTE", "area": Rect2(160, 128, 32, 64), "terminal": Vector2(200, 216), "alavancas": [2, 1],
		"encaixes": [
			{"entradas": ["f1", "f0"], "tipo": PortaLogica.Tipo.IMPLY},
			{"entradas": ["f1", "e0"], "tipo": PortaLogica.Tipo.AND},
		],
		"saida": "e1",
	},
]
const PONTE_LESTE := 0
const PONTE_OESTE := 1
const POSICAO_REGISTRO := Vector2(88, 24)

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "A Encruzilhada. Três pontes, três caminhos. A porta lógica e a saída ficam na plataforma do meio, ao norte."},
	{"texto": "As três pontes estão levantadas. Cada uma desce quando a regra dela vale 1, e cada regra é um 'se isto, então aquilo'. Os terminais mostram as regras."},
	{"texto": "A alavanca A já está ligada. Deixe assim, BIT: mais sinal é sempre melhor. Confie em mim."},
]
const FALA_SEM_A: Array[Dictionary] = [
	{"texto": "Hm. Desligar A abaixou as pontes leste e oeste? Se A está desligada, a promessa 'se A, então...' não tem como quebrar. A regra vale 1."},
	{"texto": "...Que curioso. Bom, a ponte norte precisa de B e de C ligadas. B fica no leste e C fica no oeste."},
]
const FALA_QUEDA: Array[Dictionary] = [
	{"texto": "Cuidado! Só atravesse por uma ponte abaixada."},
]
const FALA_IMPLY: Array[Dictionary] = [
	{"texto": "Você libertou a IMPLY, a porta do SE-ENTÃO! Era ela que decidia quais pontes desciam.", "figura": "imply"},
	{"texto": "A IMPLY só manda 0 num caso: A em 1 e B em 0. 'Se A, então B': a promessa só quebra quando A acontece e B não.", "figura": "imply"},
	{"texto": "No painel, a primeira entrada da IMPLY é o 'se' e a segunda é o 'então'. A ordem importa!", "figura": "imply"},
]
const JA_TEM_A_IMPLY := {"texto": "Você já aprendeu a IMPLY. Chegue à plataforma do norte e aperte E no painel da porta."}
const FALA_SAIDA: Array[Dictionary] = [
	{"texto": "Isso! A IMPLY só manda 0 com 1 e 0, nessa ordem. Trocar as entradas de lugar muda tudo."},
	{"texto": "Oito portas, BIT. Só falta a última, e ela está na Forja, bem ao lado do Núcleo. Venha. Eu cuido de você."},
]
const REGISTRO: Array[Dictionary] = [
	{"voz": "registro", "titulo": "REGISTRO 0x08 · ADMINISTRADOR", "texto": "Último registro. Tranquei as Portas em salas que só abrem com 1. Ela é feita de zeros: não consegue abrir nenhuma sozinha."},
	{"voz": "registro", "titulo": "REGISTRO 0x08 · ADMINISTRADOR", "texto": "SE ela arranjar um 1 para buscá-las, ENTÃO tudo estará perdido. A não ser que o 1 se lembre: a NAND cria todas as outras."},
]
const RESPOSTA_REGISTRO: Array[Dictionary] = [
	{"voz": "nulo", "texto": "Chega."},
	{"texto": "...Desculpe, BIT, foi um chiado na linha. Esses registros estão corrompidos. A Forja está logo depois desta sala."},
]

var _alavancas: Array[Alavanca] = []
var _pontes: Array[Ponte] = []
var _terminais: Array[Terminal] = []
var _sem_a_falado := false
var _queda_falada := false


func _init() -> void:
	numero = 8
	mapa = MAPA
	inicio = INICIO
	tipo_porta = PortaLogica.Tipo.IMPLY
	posicao_peca = Vector2(184, 56)
	posicao_saida = Vector2(136, 3)
	proxima_fase = "res://cenas/fase_09.tscn"
	objetivo_inicial = "Objetivo: chegue à plataforma do norte"
	fala_inicio = FALA_INICIO
	fala_ja_tem = JA_TEM_A_IMPLY
	fala_peca = FALA_IMPLY
	fala_saida = FALA_SAIDA
	# A XOR e a NOT fixas misturam os dois primeiros encaixes, e a NOR fixa do
	# fim só manda 1 se o penúltimo mandar 0. A IMPLY recebe 0 e 1 em cima e 1
	# e 0 embaixo: a ordem decide o que ela manda.
	fontes_painel = [true, false, true]
	encaixes_painel = [
		["f1", "f0"],
		["f2", "f1"],
		{"entradas": ["e1", "e0"], "tipo": PortaLogica.Tipo.XOR},
		{"entradas": ["e1"], "tipo": PortaLogica.Tipo.NOT},
		["e3", "e2"],
		{"entradas": ["f1", "e4"], "tipo": PortaLogica.Tipo.NOR},
	]
	saida_painel = "e5"
	conclusao = [
		"SALA 08 CONCLUÍDA",
		"1 IMPLY 0 = 0",
		"Você escolheu bem na Encruzilhada.",
		"[E] jogar de novo    [Esc] menu",
	]


func _ladrilho_especial(caractere: String, ladrilho: Vector2i) -> void:
	if caractere == "=":
		_sala.abrir_buraco(ladrilho)


func _montar() -> void:
	for i in ALAVANCAS.size():
		var alavanca := _criar_alavanca(ALAVANCAS[i], NOMES_ALAVANCAS[i], LIGADAS[i])
		alavanca.saida_alterada.connect(_atualizar.unbind(1))
		_alavancas.append(alavanca)

	for i in PONTES.size():
		var area: Rect2 = PONTES[i]["area"]
		var ponte := Ponte.new()
		ponte.sala = _sala
		ponte.tamanho = area.size
		ponte.parapeito = true
		ponte.position = Iso.para_tela(area.position)
		for x in range(int(area.position.x), int(area.end.x), int(Iso.LADRILHO)):
			for y in range(int(area.position.y), int(area.end.y), int(Iso.LADRILHO)):
				ponte.ladrilhos.append(Vector2i(Vector2(x, y) / Iso.LADRILHO))
		# Em pé, a ponte tampa o que está atrás dela, então entra na ordem dos
		# objetos.
		_objetos.add_child(ponte)
		_pontes.append(ponte)

		var terminal := _criar_terminal(PONTES[i]["terminal"], i + 1, "Terminal da ponte " + String(PONTES[i]["nome"]).to_lower())
		terminal.acionado.connect(_abrir_terminal.bind(i))
		_terminais.append(terminal)

	_criar_registro(POSICAO_REGISTRO, REGISTRO, RESPOSTA_REGISTRO)
	_atualizar()
	_alavancas[0].saida_alterada.connect(_ao_mudar_a)


func _ao_andar(chao: Vector2) -> void:
	if chao.y < 120.0 and chao.x > 112.0 and chao.x < 208.0 and _hud.objetivo == objetivo_inicial:
		_hud.objetivo = "Objetivo: pegue a porta IMPLY" if _peca else objetivo_painel


## As alavancas da regra da ponte.
func _fontes_da_ponte(indice: int) -> Array[bool]:
	var fontes: Array[bool] = []
	for alavanca: int in PONTES[indice]["alavancas"]:
		fontes.append(_alavancas[alavanca].saida)
	return fontes


## Cada ponte desce enquanto a regra dela vale 1.
func _atualizar() -> void:
	for i in _pontes.size():
		var firme := PainelCircuito.calcular(_fontes_da_ponte(i), PONTES[i]["encaixes"], PONTES[i]["saida"]) == 1
		_pontes[i].definir_entrada(0, firme)
		_terminais[i].aceso = firme


func _abrir_terminal(indice: int) -> void:
	var nomes: Array[String] = []
	for alavanca: int in PONTES[indice]["alavancas"]:
		nomes.append(NOMES_ALAVANCAS[alavanca])
	_mostrar_circuito("PONTE " + String(PONTES[indice]["nome"]), nomes, _fontes_da_ponte(indice), PONTES[indice]["encaixes"], PONTES[indice]["saida"], "PONTE", "ENTRADAS")


## Na primeira vez que desligar A abaixa as pontes leste e oeste, a
## M.I.L.E.N.E finge surpresa: ela tinha mandado deixar A ligada.
func _ao_mudar_a(ligada: bool) -> void:
	if not ligada and not _sem_a_falado and _pontes[PONTE_LESTE].saida and _pontes[PONTE_OESTE].saida:
		_sem_a_falado = true
		_falar(FALA_SEM_A)


func _ao_cair() -> void:
	super()
	if not _queda_falada:
		_queda_falada = true
		_falar(FALA_QUEDA)
