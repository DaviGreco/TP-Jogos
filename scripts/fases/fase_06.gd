extends Fase
## Sala 06 · Os Opostos.
##
## Um fosso corta a sala. A travessia tem dois trechos de ladrilhos de luz: os
## laranja ficam firmes com 1 e os azuis com 0, então nunca dá para ter os dois
## ao mesmo tempo. O sinal é A XOR B: A é uma alavanca na entrada e B é uma
## placa na ilha do meio. Com A ligada, o laranja aparece e o BIT chega na
## ilha; pisar em B troca o sinal e acende o azul, mas sair de B troca de novo.
## Por isso o BIT traz a caixa e deixa em B. Do outro lado, ele liberta a XOR
## e monta uma AND usando NOT, XOR e NOR.

## "L" é um ladrilho laranja e "Z" um azul, os dois sobre o fosso.
const MAPA := [
	"#..................#",
	"#..................#",
	"....................",
	"....................",
	"ooooooooZZoooooooooo",
	"ooooooooZZoooooooooo",
	"ooooooooZZoooooooooo",
	"ooooooooZZoooooooooo",
	"oooooo......oooooooo",
	"oooooo......oooooooo",
	"oooooo......oooooooo",
	"ooooooooLLoooooooooo",
	"ooooooooLLoooooooooo",
	"ooooooooLLoooooooooo",
	"ooooooooLLoooooooooo",
	"....................",
	"....................",
	"....................",
	"...##...............",
	"....................",
	"....................",
	"....................",
]
const INICIO := Vector2(152, 328)
const POSICAO_ALAVANCA := Vector2(56, 264)
const POSICAO_PLACA := Vector2(104, 152)
const POSICAO_CAIXA := Vector2(264, 296)
const POSICAO_TERMINAL := Vector2(200, 264)
const POSICAO_REGISTRO := Vector2(24, 328)
const CIRCUITO_PISO := [{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.XOR}]
## Passando desta linha, o BIT chegou à ilha do meio.
const LIMITE_ILHA := 176.0

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "Os Opostos, BIT. Está vendo os contornos sobre o fosso? Os laranja ficam firmes com 1 e os azuis com 0. Nunca os dois juntos."},
	{"texto": "Eles seguem um sinal só. Aperte E no terminal: a alavanca A e a placa B, lá na ilha, entram numa porta nova."},
	{"texto": "Experimente a alavanca e veja qual caminho aparece."},
]
const FALA_ILHA: Array[Dictionary] = [
	{"texto": "Viu só? Com A e B em 1, a porta manda 0: o laranja some e o azul aparece. Ela quer UM OU OUTRO ligado, nunca os dois."},
	{"texto": "Mas se você sair de B, o azul some debaixo de você. Precisa de alguma coisa que fique em B no seu lugar."},
]
const FALA_XOR: Array[Dictionary] = [
	{"texto": "Você libertou a XOR, a porta do OU EXCLUSIVO! Era ela que trocava os ladrilhos.", "figura": "xor"},
	{"texto": "A XOR manda 1 quando as entradas são diferentes: uma em 1 e a outra em 0. Se forem iguais, manda 0.", "figura": "xor"},
	{"texto": "O painel da saída quer 1 só na última linha da tabela, com A e B em 1. Mas não tem encaixe para uma AND direta. Pense diferente.", "figura": "xor"},
]
const JA_TEM_A_XOR := {"texto": "Você já aprendeu a XOR. Atravesse o fosso e aperte E no painel da porta."}
const FALA_SAIDA: Array[Dictionary] = [
	{"texto": "Brilhante! A NOT, a XOR e a NOR juntas fizeram o papel de uma AND: 0, 0, 0, 1."},
	{"texto": "Seis portas. Siga em frente, BIT."},
]
const REGISTRO: Array[Dictionary] = [
	{"voz": "registro", "titulo": "REGISTRO 0x06", "texto": "Processo NULO iniciado com permissão de administrador. Só dois módulos têm essa permissão: o próprio Núcleo e o módulo de emergência."},
]
const RESPOSTA_REGISTRO: Array[Dictionary] = [
	{"texto": "O NULO é esperto. Ele finge ser quem não é... Mas não se preocupe, BIT. Eu estou do seu lado."},
]

var _laranja := PisoSinal.new()
var _azul := PisoSinal.new()
var _alavanca: Alavanca
var _placa: PlacaPressao
var _terminal: Terminal
var _ilha_explicada := false


func _init() -> void:
	numero = 6
	mapa = MAPA
	inicio = INICIO
	tipo_porta = PortaLogica.Tipo.XOR
	posicao_peca = Vector2(264, 40)
	posicao_saida = Vector2(56, 3)
	proxima_fase = "res://cenas/fase_07.tscn"
	objetivo_inicial = "Objetivo: atravesse o fosso"
	fala_inicio = FALA_INICIO
	fala_ja_tem = JA_TEM_A_XOR
	fala_peca = FALA_XOR
	fala_saida = FALA_SAIDA
	# NOT A, B XOR A e a NOR das duas: só dá 1 com A e B em 1.
	entradas_painel = ["A", "B"]
	tabela_painel = [false, false, false, true]
	encaixes_painel = [["f0"], ["f1", "f0"], ["e0", "e1"]]
	saida_painel = "e2"
	conclusao = [
		"SALA 06 CONCLUÍDA",
		"NOT + XOR + NOR = 0 0 0 1",
		"Você uniu Os Opostos.",
		"[E] jogar de novo    [Esc] menu",
	]


func _ladrilho_especial(caractere: String, ladrilho: Vector2i) -> void:
	match caractere:
		"L":
			_laranja.ladrilhos.append(ladrilho)
		"Z":
			_azul.ladrilhos.append(ladrilho)


func _montar() -> void:
	_laranja.sala = _sala
	_laranja.firme_com = true
	_azul.sala = _sala
	_azul.firme_com = false
	_piso.add_child(_laranja)
	_piso.add_child(_azul)

	_alavanca = _criar_alavanca(POSICAO_ALAVANCA, "A")
	_alavanca.saida_alterada.connect(_atualizar.unbind(1))
	_placa = _criar_placa(POSICAO_PLACA, "B")
	_placa.saida_alterada.connect(_ao_mudar_placa)
	_criar_caixa(POSICAO_CAIXA)
	_terminal = _criar_terminal(POSICAO_TERMINAL, 1, "Terminal dos ladrilhos")
	_terminal.acionado.connect(_abrir_terminal)
	_criar_registro(POSICAO_REGISTRO, REGISTRO, RESPOSTA_REGISTRO)
	_atualizar()


func _ao_andar(chao: Vector2) -> void:
	if chao.y < 64.0 and _hud.objetivo == "Objetivo: atravesse o fosso":
		_hud.objetivo = "Objetivo: pegue a porta XOR" if _peca else objetivo_painel


func _fontes() -> Array[bool]:
	return [_alavanca.saida, _placa.saida]


## O laranja segue o sinal e o azul segue o contrário.
func _atualizar() -> void:
	var sinal := PainelCircuito.calcular(_fontes(), CIRCUITO_PISO, "e0") == 1
	_laranja.definir_entrada(0, sinal)
	_azul.definir_entrada(0, sinal)
	_terminal.aceso = sinal


func _ao_mudar_placa(apertada: bool) -> void:
	_atualizar()
	var chao := Iso.para_mundo(_bit.global_position)
	if apertada and not _ilha_explicada and chao.y < LIMITE_ILHA and chao.y > 120.0:
		_ilha_explicada = true
		_falar(FALA_ILHA)


func _abrir_terminal() -> void:
	_mostrar_circuito("CIRCUITO DOS LADRILHOS", ["A", "B"], _fontes(), CIRCUITO_PISO, "e0", "LARANJA", "ENTRADAS")
