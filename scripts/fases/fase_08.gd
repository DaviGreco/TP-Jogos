extends Fase
## Sala 08 · A Encruzilhada.
##
## Três pontes saem da entrada para três plataformas. Cada ponte tem um sensor
## (P), que vale 1 com o BIT em cima dela, e fica abaixada enquanto P IMPLY
## (a condição dela) valer 1. Ou seja: SE o BIT está na ponte, ENTÃO a condição
## precisa valer 1, senão a ponte recolhe e ele cai.
##   leste = P IMPLY A           (A é a alavanca da entrada)
##   oeste = P IMPLY (A XOR B)   (B está na plataforma leste)
##   norte = P IMPLY C           (C está na plataforma oeste)
## O caminho: liga A, vai ao leste e liga B, volta, desliga A, vai ao oeste e
## liga C, volta e atravessa ao norte. Ninguém fica preso: quem chegou numa
## plataforma consegue voltar pela mesma ponte, porque as alavancas da regra
## dela ficam longe dali. A M.I.L.E.N.E manda o BIT pela ponte leste logo de
## cara, com A desligada... e ele cai.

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
## Cada ponte: o pedaço do chão que ela cobre, o terminal, as alavancas que
## entram na regra (depois do sensor, que é a fonte "f0") e o circuito.
const PONTES := [
	{
		"nome": "LESTE", "area": Rect2(256, 128, 32, 64), "terminal": Vector2(232, 216), "alavancas": [0],
		"encaixes": [{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.IMPLY}],
		"saida": "e0",
	},
	{
		"nome": "OESTE", "area": Rect2(48, 128, 32, 64), "terminal": Vector2(88, 216), "alavancas": [0, 1],
		"encaixes": [
			{"entradas": ["f1", "f2"], "tipo": PortaLogica.Tipo.XOR},
			{"entradas": ["f0", "e0"], "tipo": PortaLogica.Tipo.IMPLY},
		],
		"saida": "e1",
	},
	{
		"nome": "NORTE", "area": Rect2(160, 128, 32, 64), "terminal": Vector2(200, 216), "alavancas": [2],
		"encaixes": [{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.IMPLY}],
		"saida": "e0",
	},
]
const PONTE_LESTE := 0
const POSICAO_REGISTRO := Vector2(88, 24)

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "A Encruzilhada. Três pontes, três caminhos. A porta lógica e a saída ficam na plataforma do meio, ao norte."},
	{"texto": "Cada ponte tem um sensor que vale 1 quando você pisa nela. E cada uma segue uma regra de 'se isto, então aquilo'."},
	{"texto": "A ponte da direita parece bem firme. Pode ir por ela, BIT. Confie em mim."},
]
const FALA_OPS: Array[Dictionary] = [
	{"texto": "Ops. Acho que calculei errado... Acontece até com o melhor módulo de emergência."},
	{"texto": "Leia o terminal antes de atravessar. SE você está na ponte, ENTÃO a alavanca A precisa estar ligada. Senão, ela recolhe."},
]
const FALA_QUEDA: Array[Dictionary] = [
	{"texto": "Cuidado! Confira a regra no terminal antes de pisar numa ponte."},
]
const FALA_IMPLY: Array[Dictionary] = [
	{"texto": "Você libertou a IMPLY, a porta do SE-ENTÃO! Era ela que decidia se cada ponte aguentava você.", "figura": "imply"},
	{"texto": "A IMPLY só manda 0 num caso: A em 1 e B em 0. 'Se A, então B': a promessa só quebra quando A acontece e B não.", "figura": "imply"},
	{"texto": "No painel, a primeira entrada da IMPLY é o 'se' e a segunda é o 'então'. A ordem importa!", "figura": "imply"},
]
const JA_TEM_A_IMPLY := {"texto": "Você já aprendeu a IMPLY. Chegue à plataforma do norte e aperte E no painel da porta."}
const FALA_SAIDA: Array[Dictionary] = [
	{"texto": "Isso! A AND, a IMPLY e a OR acertaram a tabela inteira."},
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
var _sensores: Array[SensorPresenca] = []
var _terminais: Array[Terminal] = []
var _ops_falado := false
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
	# (A AND B) OR (C IMPLY B).
	entradas_painel = ["A", "B", "C"]
	tabela_painel = [true, false, true, true, true, false, true, true]
	encaixes_painel = [["f0", "f1"], ["f2", "f1"], ["e0", "e1"]]
	saida_painel = "e2"
	conclusao = [
		"SALA 08 CONCLUÍDA",
		"(A AND B) OR (C IMPLY B)",
		"Você escolheu bem na Encruzilhada.",
		"[E] jogar de novo    [Esc] menu",
	]


func _ladrilho_especial(caractere: String, ladrilho: Vector2i) -> void:
	if caractere == "=":
		_sala.abrir_buraco(ladrilho)


func _montar() -> void:
	for i in ALAVANCAS.size():
		var alavanca := _criar_alavanca(ALAVANCAS[i], NOMES_ALAVANCAS[i])
		alavanca.saida_alterada.connect(_atualizar.unbind(1))
		_alavancas.append(alavanca)

	for i in PONTES.size():
		var area: Rect2 = PONTES[i]["area"]
		var ponte := Ponte.new()
		ponte.sala = _sala
		ponte.tamanho = area.size
		ponte.position = Iso.para_tela(area.position)
		for x in range(int(area.position.x), int(area.end.x), int(Iso.LADRILHO)):
			for y in range(int(area.position.y), int(area.end.y), int(Iso.LADRILHO)):
				ponte.ladrilhos.append(Vector2i(Vector2(x, y) / Iso.LADRILHO))
		# Em pé, a ponte tampa o que está atrás dela, então entra na ordem dos
		# objetos.
		_objetos.add_child(ponte)
		_pontes.append(ponte)

		var sensor := SensorPresenca.new()
		# O sensor começa um pouco depois da borda: quando ele dispara, o BIT já
		# está todo em cima da ponte, longe da barreira das dobradiças.
		sensor.area = Rect2(area.position, area.size - Vector2(0, 12))
		sensor.alvo = _bit
		_piso.add_child(sensor)
		sensor.saida_alterada.connect(_atualizar.unbind(1))
		_sensores.append(sensor)

		var terminal := _criar_terminal(PONTES[i]["terminal"], i + 1, "Terminal da ponte " + String(PONTES[i]["nome"]).to_lower())
		terminal.acionado.connect(_abrir_terminal.bind(i))
		_terminais.append(terminal)

	_criar_registro(POSICAO_REGISTRO, REGISTRO, RESPOSTA_REGISTRO)
	_atualizar()


func _ao_andar(chao: Vector2) -> void:
	if chao.y < 120.0 and chao.x > 112.0 and chao.x < 208.0 and _hud.objetivo == objetivo_inicial:
		_hud.objetivo = "Objetivo: pegue a porta IMPLY" if _peca else objetivo_painel


## O sensor da ponte e, depois dele, as alavancas da regra dela.
func _fontes_da_ponte(indice: int) -> Array[bool]:
	var fontes: Array[bool] = [_sensores[indice].saida]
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
	var nomes: Array[String] = ["P"]
	for alavanca: int in PONTES[indice]["alavancas"]:
		nomes.append(NOMES_ALAVANCAS[alavanca])
	_mostrar_circuito("PONTE " + String(PONTES[indice]["nome"]), nomes, _fontes_da_ponte(indice), PONTES[indice]["encaixes"], PONTES[indice]["saida"], "PONTE", "ENTRADAS")


## A primeira queda da ponte leste é culpa da M.I.L.E.N.E, e ela finge que foi
## engano.
func _ao_cair() -> void:
	super()
	if _sensores[PONTE_LESTE].saida and not _ops_falado:
		_ops_falado = true
		_falar(FALA_OPS)
		return
	for sensor in _sensores:
		if sensor.saida and not _queda_falada:
			_queda_falada = true
			_falar(FALA_QUEDA)
