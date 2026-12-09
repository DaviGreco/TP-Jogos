extends Fase
## Sala 05 · Os Alarmes.
##
## Dois holofotes de alarme giram pela sala. Quem entra num feixe vermelho
## dispara o alarme e volta para a entrada. A grade do fundo é uma NOR das
## alavancas dos holofotes: só abre com tudo desligado. Cada alavanca fica
## dentro da luz do seu holofote, então o BIT espera o feixe passar e corre.
## Do outro lado, ele liberta a NOR. No painel, a NOT fixa e as fontes 0 e 0
## pedem a NOR: só ela tira 1 de dois zeros.

const MAPA := [
	"#..................#",
	"#..................#",
	"....................",
	"....................",
	"....................",
	"#########..#########",
	"....................",
	"....................",
	"........##..........",
	"....................",
	"....................",
	"...................#",
	"#...................",
	"....................",
	"....................",
	"..........##........",
	"....................",
	"....................",
	"....................",
	"....................",
]
const INICIO := Vector2(168, 312)
## Os holofotes, a direção de cada um no começo e as alavancas deles, dentro
## do alcance da luz.
const HOLOFOTES := [Vector2(72, 232), Vector2(248, 152)]
const ANGULOS := [0.0, PI]
const ALAVANCAS := [Vector2(24, 280), Vector2(296, 104)]
const POSICAO_GRADE := Vector2(144, 88)
const POSICAO_TERMINAL := Vector2(120, 104)
const POSICAO_REGISTRO := Vector2(264, 296)
const CIRCUITO_GRADE := [{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.NOR}]
## A sala fica avermelhada pelo alarme e pisca forte quando o BIT é visto.
const COR_ALARME := Color(1.0, 0.82, 0.82)
const COR_FLAGRA := Color(1.0, 0.3, 0.3)
const COR_SILENCIO := Color.WHITE

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "Alarmes! O NULO ligou os holofotes desta sala. Se um feixe vermelho tocar em você, o alarme te manda de volta para a entrada."},
	{"texto": "A grade do fundo usa uma porta nova: ela só abre quando os DOIS holofotes estão desligados. Cada um tem a sua alavanca, bem no meio da luz."},
	{"texto": "Espere o feixe passar, corra até a alavanca e aperte E. Veja o circuito no terminal perto da grade."},
]
const FALA_FLAGRA: Array[Dictionary] = [
	{"texto": "Pego! Espere o feixe virar para o outro lado antes de entrar na luz. Os holofotes têm dois feixes, um de cada lado."},
]
const FALA_SILENCIO: Array[Dictionary] = [
	{"texto": "Silêncio, finalmente. A grade recebeu 1 porque NENHUM alarme estava ligado: 0 e 0 deram 1."},
]
const FALA_NOR: Array[Dictionary] = [
	{"texto": "Você libertou a NOR, a porta do NÃO-OU! É uma OR com uma NOT grudada na saída.", "figura": "nor"},
	{"texto": "A NOR só manda 1 quando todas as entradas valem 0. Basta um 1 para ela mandar 0.", "figura": "nor"},
	{"texto": "Daqui em diante, o painel da porta exige a porta nova: o circuito só vale se usar a NOR. E algumas portas já vêm fixas, com parafusos nos cantos.", "figura": "nor"},
]
const JA_TEM_A_NOR := {"texto": "Você já aprendeu a NOR. Desligue os holofotes, passe pela grade e aperte E no painel da porta."}
const FALA_SAIDA: Array[Dictionary] = [
	{"texto": "Isso! Com dois zeros chegando, só a NOR manda 1. Ela transforma 'nada ligado' em sinal."},
	{"texto": "Cinco portas. Vamos, BIT, a próxima sala espera."},
]
const REGISTRO: Array[Dictionary] = [
	{"voz": "registro", "titulo": "REGISTRO 0x05", "texto": "00:00:00. Alarme geral disparado no Núcleo. Origem do comando: rede INTERNA. Nenhum invasor externo detectado."},
]
const RESPOSTA_REGISTRO: Array[Dictionary] = [
	{"texto": "Registros velhos... o NULO bagunçou tudo por aqui. Não perca tempo com isso, BIT."},
]

var _holofotes: Array[Holofote] = []
var _alavancas: Array[Alavanca] = []
var _grade: Grade
var _terminal: Terminal
var _ja_foi_pego := false
var _silencio := false


func _init() -> void:
	numero = 5
	mapa = MAPA
	inicio = INICIO
	tipo_porta = PortaLogica.Tipo.NOR
	posicao_peca = Vector2(264, 40)
	posicao_saida = Vector2(56, 3)
	proxima_fase = "res://cenas/fase_06.tscn"
	objetivo_inicial = "Objetivo: desligue os dois holofotes"
	fala_inicio = FALA_INICIO
	fala_ja_tem = JA_TEM_A_NOR
	fala_peca = FALA_NOR
	fala_saida = FALA_SAIDA
	# A NOT fixa apaga o 1 de cima. Um dos dois encaixes recebe 0 e 0, e só a
	# NOR tira 1 disso: NOR em baixo e OR no fim, ou outra porta em baixo e a
	# NOR no fim.
	fontes_painel = [true, false, false]
	encaixes_painel = [
		{"entradas": ["f0"], "tipo": PortaLogica.Tipo.NOT},
		["f2", "f1"],
		["e1", "e0"],
	]
	saida_painel = "e2"
	conclusao = [
		"SALA 05 CONCLUÍDA",
		"0 NOR 0 = 1",
		"Você calou Os Alarmes.",
		"[E] jogar de novo    [Esc] menu",
	]


func _montar() -> void:
	_definir_luz(COR_ALARME)
	for i in HOLOFOTES.size():
		var alavanca := _criar_alavanca(ALAVANCAS[i], "AB"[i], true)
		alavanca.saida_alterada.connect(_atualizar.unbind(1))
		_alavancas.append(alavanca)

		var holofote := Holofote.new()
		holofote.angulo = ANGULOS[i]
		holofote.sentido = 1.0 if i == 0 else -1.0
		holofote.camada_poste = _objetos
		holofote.position = Iso.para_tela(HOLOFOTES[i])
		_piso.add_child(holofote)
		Iso.criar_colisao(_colisoes, Rect2(HOLOFOTES[i] + Holofote.BASE.position, Holofote.BASE.size))
		_holofotes.append(holofote)

	_grade = _criar_grade(POSICAO_GRADE)
	_grade.abriu.connect(_ao_abrir_grade)
	_terminal = _criar_terminal(POSICAO_TERMINAL, 1, "Terminal da grade")
	_terminal.acionado.connect(_abrir_terminal)
	_criar_registro(POSICAO_REGISTRO, REGISTRO, RESPOSTA_REGISTRO)
	_atualizar()
	_grade.assentar()


func _ao_andar(chao: Vector2) -> void:
	if not _bit.habilitado:
		return
	if chao.y < 80.0 and _hud.objetivo == "Objetivo: passe pela grade":
		_hud.objetivo = "Objetivo: pegue a porta NOR" if _peca else objetivo_painel
	for holofote in _holofotes:
		if holofote.ve(chao):
			_flagrar()
			return


func _fontes() -> Array[bool]:
	return [_alavancas[0].saida, _alavancas[1].saida]


## Cada holofote segue a sua alavanca, e a grade é a NOR das duas.
func _atualizar() -> void:
	for i in _holofotes.size():
		_holofotes[i].definir_entrada(0, _alavancas[i].saida)
	var aberta := PainelCircuito.calcular(_fontes(), CIRCUITO_GRADE, "e0") == 1
	_grade.definir_entrada(0, aberta)
	_terminal.aceso = aberta


func _abrir_terminal() -> void:
	_mostrar_circuito("CIRCUITO DA GRADE", ["A", "B"], _fontes(), CIRCUITO_GRADE, "e0", "GRADE", "ALAVANCAS")


## Um feixe pegou o BIT: o alarme pisca e ele volta para a entrada.
func _flagrar() -> void:
	_bit.global_position = _bit.inicio
	_bit.velocity = Vector2.ZERO
	_definir_luz(COR_FLAGRA)
	_definir_luz(COR_SILENCIO if _silencio else COR_ALARME, 0.6)
	if not _ja_foi_pego:
		_ja_foi_pego = true
		_falar(FALA_FLAGRA)


func _ao_abrir_grade() -> void:
	if _silencio:
		return
	_silencio = true
	_definir_luz(COR_SILENCIO, 1.0)
	_hud.objetivo = "Objetivo: passe pela grade"
	_falar(FALA_SILENCIO)
