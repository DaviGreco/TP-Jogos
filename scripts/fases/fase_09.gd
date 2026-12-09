extends Fase
## Sala 09 · A Forja. O fim da jornada.
##
## A M.I.L.E.N.E leva o BIT até a NAND, na frente do Núcleo. Quando ele pega a
## porta, ela mostra quem é: o NULO nunca foi um vírus, era ela. Ela apagou
## Silício e precisava do último 1 para buscar as Portas, que o administrador
## trancou em salas que só abrem com 1. Agora ela quer fundir as nove no
## Núcleo e apagar o BIT.
##
## A luta tem três selos:
##   - Duas Bigornas, uma de cada lado, com painéis que precisam mandar 1
##     usando a NAND. Ela troca os nomes das portas do BIT (os símbolos
##     continuam certos), e embaralha de novo a cada Bigorna. Cada Bigorna
##     resolvida quebra um selo, e ela responde abrindo buracos no chão.
##   - O golpe final: o sinal dela troca entre 0 e 1 sem parar e entra numa NAND
##     com a alavanca X do BIT. A NAND alimenta o Núcleo, que precisa de 1 sem
##     parar até a carga encher. Com X em 1, a NAND só inverte o sinal dela e a
##     carga zera; com X em 0, a NAND manda 1 sempre. O zero derruba o NULO.

const MAPA := [
	"#..................#",
	"#..................#",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
	"..##............##..",
	"....................",
	"....................",
	"....................",
	"....................",
	"....................",
]
const INICIO := Vector2(160, 296)
## Depois da traição, quem cai num buraco volta para o meio da arena.
const INICIO_ARENA := Vector2(160, 200)
const POSICAO_NUCLEO := Vector2(160, 40)
const POSICAO_NAND := Vector2(160, 104)
## As Bigornas, a esquerda e a direita, com o cabo de cada uma até o Núcleo.
const BIGORNAS := [Vector2(40, 152), Vector2(280, 152)]
const CABOS := [
	[Vector2(40, 140), Vector2(40, 40), Vector2(126, 40)],
	[Vector2(280, 140), Vector2(280, 40), Vector2(194, 40)],
]
## Os circuitos das Bigornas: o valor das fontes e os encaixes de cada uma. Os
## dois precisam mandar 1 usando a NAND. Em cada encaixe, o sinal de baixo
## entra na A, que fica embaixo, para os fios não cruzarem.
const FONTES_BIGORNA: Array = [[true, true, false], [false, true, true]]
const ENCAIXES_BIGORNA := [
	# A NIMPLY fixa do fim quer 1 de baixo e 0 da XOR. A XOR recebe 0 da NOT,
	# então o encaixe do meio precisa mandar 0, e o de baixo, com 0 e esse 0,
	# precisa mandar 1: é a vez da NAND.
	[
		["f0"],
		["f2", "f1"],
		{"entradas": ["e1", "e0"], "tipo": PortaLogica.Tipo.XOR},
		["f2", "e1"],
		{"entradas": ["e3", "e2"], "tipo": PortaLogica.Tipo.NIMPLY},
	],
	# A XNOR fixa manda 1 e a NOT de baixo manda 0. A NOR fixa só manda 1 se
	# o encaixe de cima mandar 0, e a AND fixa do fim confere isso com C.
	[
		["f1", "f0"],
		{"entradas": ["f2", "f1"], "tipo": PortaLogica.Tipo.XNOR},
		["e1", "e0"],
		["e1"],
		{"entradas": ["e3", "e2"], "tipo": PortaLogica.Tipo.NOR},
		{"entradas": ["f2", "e4"], "tipo": PortaLogica.Tipo.AND},
	],
]
const SAIDAS_BIGORNA: Array[String] = ["e4", "e5"]
## Os nomes falsos de cada Bigorna (tipo -> nome). Nenhuma porta fica com o
## próprio nome.
const DISFARCES := [
	{
		PortaLogica.Tipo.NOT: "AND", PortaLogica.Tipo.AND: "XOR", PortaLogica.Tipo.OR: "NAND",
		PortaLogica.Tipo.NIMPLY: "OR", PortaLogica.Tipo.NOR: "IMPLY", PortaLogica.Tipo.XOR: "NOT",
		PortaLogica.Tipo.XNOR: "NIMPLY", PortaLogica.Tipo.IMPLY: "XNOR", PortaLogica.Tipo.NAND: "NOR",
	},
	{
		PortaLogica.Tipo.NOT: "XNOR", PortaLogica.Tipo.AND: "NOR", PortaLogica.Tipo.OR: "NOT",
		PortaLogica.Tipo.NIMPLY: "AND", PortaLogica.Tipo.NOR: "NAND", PortaLogica.Tipo.XOR: "OR",
		PortaLogica.Tipo.XNOR: "IMPLY", PortaLogica.Tipo.IMPLY: "XOR", PortaLogica.Tipo.NAND: "NIMPLY",
	},
]
## O golpe final: o sinal dela, a alavanca X e o terminal que mostra o circuito.
const POSICAO_PULSO := Vector2(200, 168)
const POSICAO_X := Vector2(120, 168)
const POSICAO_TERMINAL_NUCLEO := Vector2(184, 200)
const CIRCUITO_FINAL := [{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.NAND}]
## Depois de quantos segundos no golpe final o administrador dá a dica.
const TEMPO_DICA := 15.0
const POSICAO_REGISTRO := Vector2(88, 184)
const COR_TRAICAO := Color(1.0, 0.55, 0.55)

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "Chegamos à Forja, BIT! O coração de Silício. É aqui que o Núcleo funde as Portas Lógicas e manda sinal para a cidade inteira."},
	{"texto": "A última porta, a NAND, está bem ali, na frente do Núcleo. Vá buscá-la. Eu cuido do resto."},
]
const FALA_TRAICAO: Array[Dictionary] = [
	{"texto": "A NAND! A porta universal: com ela dá para montar todas as outras. As nove portas estão com você agora...", "figura": "nand"},
	{"voz": "nulo", "evento": "revelar", "texto": "...e você está exatamente onde eu queria."},
	{"voz": "nulo", "texto": "Não existe vírus nenhum, BIT. NULO é o nome do meu plano: um mundo onde todo sinal vale 0. Sem sinal, não há erro. Sem erro, ninguém me desliga."},
	{"voz": "nulo", "texto": "Fui eu que arranquei as Portas. Mas o administrador trancou cada uma numa sala que só abre com 1, e eu sou feita de zeros. Precisava de alguém para buscá-las."},
	{"voz": "nulo", "texto": "Lembra do que eu disse na primeira sala? 'Porta aprendida fica com você até o fim da jornada.' O fim é aqui. Na minha Forja, o último 1 vira 0."},
	{"voz": "nulo", "evento": "embaralhar", "texto": "Quer lutar? Então lute com portas que você nem reconhece mais."},
	{"voz": "registro", "titulo": "REGISTRO 0xFF · ADMINISTRADOR", "texto": "Se você está lendo isto, ela se revelou. As duas Bigornas da Forja mandam sinal direto para o Núcleo. Mande 1 por elas usando a NAND, e os selos dela quebram."},
	{"voz": "registro", "titulo": "REGISTRO 0xFF · ADMINISTRADOR", "texto": "Ela vai mentir os nomes das suas portas. Os nomes mentem; os símbolos, não. Olhe o desenho de cada porta."},
	{"voz": "nulo", "texto": "Registros velhos de um administrador desligado. Vá em frente, BIT. Tente."},
]
const FALA_SELO_1: Array[Dictionary] = [
	{"voz": "nulo", "texto": "Aaah! Um selo... Sorte de principiante."},
	{"voz": "nulo", "evento": "ataque", "texto": "Vamos ver você andar sem chão!"},
	{"voz": "nulo", "evento": "embaralhar", "texto": "E as suas portas? Embaralhei de novo. Boa sorte lembrando quem é quem."},
]
const FALA_SELO_2: Array[Dictionary] = [
	{"voz": "nulo", "evento": "ataque", "texto": "CHEGA! Se você não vira zero sozinho, eu apago você no braço!"},
	{"voz": "nulo", "evento": "final", "texto": "Este é o meu sinal: 0, 1, 0, 1... ele nunca para. Você nunca vai segurar um sinal que muda."},
	{"voz": "registro", "titulo": "REGISTRO 0xFF · ADMINISTRADOR", "texto": "Último circuito: o sinal dela e a sua alavanca X entram numa NAND, e a NAND alimenta o Núcleo. Mantenha 1 no Núcleo até a carga encher."},
]
const FALA_DICA: Array[Dictionary] = [
	{"voz": "nulo", "texto": "Viu? A carga sobe e zera, sobe e zera. Enquanto eu trocar, você não ganha."},
	{"voz": "registro", "titulo": "REGISTRO 0xFF · ADMINISTRADOR", "texto": "Lembre da tabela da NAND: com um 0 numa das entradas, ela manda 1, não importa a outra."},
]
const FALA_FIM: Array[Dictionary] = [
	{"voz": "nulo", "texto": "O quê?! A carga não para de subir... Você está me dando um ZERO?"},
	{"voz": "nulo", "texto": "NAND com 0... sempre dá 1. Eu queria um mundo de zeros... e foi um zero que me derrubou."},
	{"voz": "registro", "evento": "luz", "titulo": "NÚCLEO · REINÍCIO", "texto": "Núcleo reiniciado. Nove Portas Lógicas instaladas. Processo NULO: apagado."},
	{"voz": "registro", "titulo": "NÚCLEO · REINÍCIO", "texto": "Silício acende de novo, sala por sala. Obrigado, BIT. Você foi o último 1. Agora é o primeiro de muitos."},
	{"voz": "nulo", "texto": "...até a próxima emergência, BIT."},
]
const REGISTRO: Array[Dictionary] = [
	{"voz": "registro", "titulo": "REGISTRO 0xFF · ADMINISTRADOR", "texto": "Os nomes mentem; os símbolos, não. A NOT é o triângulo com bolinha. A XOR e a XNOR têm uma curva a mais atrás. A NAND e a NOR têm bolinha na saída."},
]

var _nucleo := Nucleo.new()
var _bigornas: Array[Terminal] = []
var _cabos: Array[Line2D] = []
var _selos_quebrados := 0
var _bigorna_atual := 0
## O que fazer quando a fala aberta agora terminar.
var _depois_da_fala := Callable()
var _pulso: Pulso
var _alavanca_x: Alavanca
var _porta_final: ComponentePorta
var _tempo_final := -1.0
var _dica_dada := false


func _init() -> void:
	numero = 9
	mapa = MAPA
	inicio = INICIO
	tipo_porta = PortaLogica.Tipo.NAND
	posicao_peca = POSICAO_NAND
	objetivo_inicial = "Objetivo: pegue a NAND na frente do Núcleo"
	fala_inicio = FALA_INICIO
	conclusao = [
		"SILÍCIO RELIGADO",
		"Processo NULO: apagado.",
		"As nove Portas voltaram ao Núcleo.",
		"Você foi o último 1. Agora é o primeiro de muitos.",
		"[E] voltar ao menu",
	]


func _montar() -> void:
	# A NAND sempre espera o BIT aqui: é ela que dispara a traição.
	ProgressoPortas.esquecer(PortaLogica.Tipo.NAND)
	_dialogo.evento.connect(_ao_evento)

	_nucleo.position = Iso.para_tela(POSICAO_NUCLEO)
	_objetos.add_child(_nucleo)
	Iso.criar_colisao(_colisoes, Rect2(POSICAO_NUCLEO + Nucleo.BASE.position, Nucleo.BASE.size))
	_nucleo.sobrecarregou.connect(_vitoria)

	for i in BIGORNAS.size():
		var bigorna := _criar_terminal(BIGORNAS[i], i + 1, "Bigorna %d" % (i + 1))
		bigorna.ativo = false
		bigorna.acionado.connect(_abrir_bigorna.bind(i))
		_bigornas.append(bigorna)
		var cabo := Line2D.new()
		cabo.width = 2.0
		cabo.default_color = Paleta.DESLIGADO
		for ponto: Vector2 in CABOS[i]:
			cabo.add_point(Iso.para_tela(ponto))
		_fios.add_child(cabo)
		_cabos.append(cabo)


func _ao_andar(_chao: Vector2) -> void:
	if _tempo_final < 0.0 or _dica_dada or _dialogo.aberto():
		return
	_tempo_final += get_physics_process_delta_time()
	if _tempo_final >= TEMPO_DICA:
		_dica_dada = true
		_falar(FALA_DICA)


## Pegar a NAND não é o fim: é a traição.
func _encontrar_peca() -> void:
	_peca.coletar()
	_peca = null
	ProgressoPortas.liberar(tipo_porta)
	_hud.portas = ProgressoPortas.liberadas()
	_depois_da_fala = _comecar_luta
	_falar(FALA_TRAICAO)


func _ao_fechar_dialogo() -> void:
	super()
	if _depois_da_fala.is_valid():
		var acao := _depois_da_fala
		_depois_da_fala = Callable()
		acao.call()


func _ao_evento(nome: String) -> void:
	match nome:
		"revelar":
			_definir_luz(COR_TRAICAO, 0.8)
			_nucleo.corrompido = true
			_hud.titulo = "SALA 09 · A FORJA DO NULO"
		"embaralhar":
			_hud.nomes_falsos = DISFARCES[mini(_selos_quebrados, DISFARCES.size() - 1)]
		"ataque":
			_atacar()
		"final":
			_comecar_golpe_final()
		"luz":
			_definir_luz(Color.WHITE, 1.5)
			_nucleo.reiniciado = true
			_hud.nomes_falsos = {}
			_hud.titulo = "SALA 09 · A FORJA"
			for cabo in _cabos:
				cabo.default_color = Paleta.LIGADO


func _comecar_luta() -> void:
	_bit.inicio = Iso.para_tela(INICIO_ARENA)
	for bigorna in _bigornas:
		bigorna.ativo = true
	_criar_registro(POSICAO_REGISTRO, REGISTRO, [])
	_hud.objetivo = "Objetivo: mande 1 pelas duas Bigornas usando a NAND"


func _abrir_bigorna(indice: int) -> void:
	_bigorna_atual = indice
	var fontes: Array[bool] = []
	fontes.assign(FONTES_BIGORNA[indice])
	_painel.configurar(fontes, ENCAIXES_BIGORNA[indice], SAIDAS_BIGORNA[indice], PortaLogica.Tipo.NAND)
	_painel.disfarcar(DISFARCES[_selos_quebrados])
	_hud.nomes_falsos = DISFARCES[_selos_quebrados]
	_bit.habilitado = false
	_painel.abrir(ProgressoPortas.liberadas())


## Uma Bigorna mandou 1: o cabo dela acende e um selo quebra.
func _ao_resolver_painel() -> void:
	var bigorna := _bigornas[_bigorna_atual]
	bigorna.ativo = false
	bigorna.aceso = true
	_cabos[_bigorna_atual].default_color = Paleta.LIGADO
	_nucleo.quebrar_selo()
	_selos_quebrados += 1
	_falar(FALA_SELO_1 if _selos_quebrados == 1 else FALA_SELO_2)


## Ela apaga um pedaço do chão. O primeiro ataque corta a frente da arena e o
## lado direito; o segundo, o lado esquerdo. Nenhum buraco cai onde o BIT está
## (ao lado de uma Bigorna) nem no meio da arena.
func _atacar() -> void:
	_definir_luz(Color(1.0, 0.25, 0.25))
	_definir_luz(COR_TRAICAO, 0.8)
	var buracos: Array[Vector2i] = []
	if _selos_quebrados == 1:
		for coluna in 20:
			buracos.append(Vector2i(coluna, 13))
		for linha in range(4, 13):
			buracos.append(Vector2i(13, linha))
	else:
		for linha in range(4, 13):
			buracos.append(Vector2i(6, linha))
	for ladrilho in buracos:
		_sala.abrir_buraco(ladrilho)


## Monta o último circuito: o sinal dela e a alavanca X entram numa NAND, que
## vai para o Núcleo.
func _comecar_golpe_final() -> void:
	_porta_final = ComponentePorta.new(PortaLogica.Tipo.NAND)
	_porta_final.position = Iso.para_tela(POSICAO_NAND)
	_objetos.add_child(_porta_final)
	Iso.criar_colisao(_colisoes, Rect2(POSICAO_NAND + ComponentePorta.BASE.position, ComponentePorta.BASE.size))

	_pulso = Pulso.new()
	_pulso.position = Iso.para_tela(POSICAO_PULSO)
	_objetos.add_child(_pulso)
	Iso.criar_colisao(_colisoes, Rect2(POSICAO_PULSO + Pulso.BASE.position, Pulso.BASE.size))
	_alavanca_x = _criar_alavanca(POSICAO_X, "X", true)

	_fios.add_child(Fio.ligar(_pulso, _porta_final, 0))
	_fios.add_child(Fio.ligar(_alavanca_x, _porta_final, 1))
	_fios.add_child(Fio.ligar(_porta_final, _nucleo))

	var terminal := _criar_terminal(POSICAO_TERMINAL_NUCLEO, 3, "Terminal do Núcleo")
	terminal.acionado.connect(_abrir_terminal_final)
	_pulso.ativo = true
	_nucleo.carregando = true
	_tempo_final = 0.0
	_hud.objetivo = "Objetivo: mantenha 1 no Núcleo até a carga encher"


func _abrir_terminal_final() -> void:
	var fontes: Array[bool] = [_pulso.saida, _alavanca_x.saida]
	_mostrar_circuito("CIRCUITO DO NÚCLEO", ["M", "X"], fontes, CIRCUITO_FINAL, "e0", "NÚCLEO", "M = ELA")


func _vitoria() -> void:
	_pulso.ativo = false
	_tempo_final = -1.0
	_depois_da_fala = _fim
	_falar(FALA_FIM)


func _fim() -> void:
	ProgressoPortas.concluir_fase(numero)
	_concluir()


## Depois do fim, E volta ao menu.
func _depois_de_concluir() -> void:
	get_tree().change_scene_to_file(MENU)
