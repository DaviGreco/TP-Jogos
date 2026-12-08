extends Fase
## Sala 07 · Os Espelhos.
##
## Um vidro divide a sala ao meio. Do outro lado anda o reflexo do BIT, que
## repete cada passo dele, espelhado, e pesa nas placas do lado de lá. Cada
## grade é uma XNOR de uma placa do BIT com uma placa do reflexo: só abre com
## os dois lados iguais.
##   grade 1 = A XNOR R1. R1 fica no espelho da passagem da grade 1, então o
##   reflexo pisa nela justo quando o BIT chega. Começa aberta (0 e 0) e fecha
##   na cara do BIT. A solução é a caixa em A: 1 e 1.
##   grade 2 = B XNOR R2. O NULO deixou uma caixa em B, e R2 fica longe do
##   espelho da passagem. A solução é tirar a caixa: 0 e 0.
## Do outro lado, ele liberta a XNOR e monta a tabela com XNOR, AND e OR.

## A metade do BIT. A outra metade é o espelho desta.
const METADE := [
	"#.........",
	"#.........",
	"..........",
	"..........",
	"######..##",
	"..........",
	"..........",
	"..........",
	"..........",
	"..........",
	"..........",
	"###..#####",
	"..........",
	"..........",
	"..........",
	"..........",
	"..........",
	"..........",
	"..........",
	"..........",
]
## A linha do chão onde fica o vidro.
const EIXO := 160.0
const INICIO := Vector2(88, 296)
const POSICAO_CAIXA := Vector2(24, 296)
## As placas do BIT e as do reflexo. R1 é grande: cobre todo o espelho da
## passagem da grade 1.
const PLACA_A := Vector2(120, 248)
const PLACA_R1 := Vector2(256, 184)
const TAMANHO_R1 := Vector2(32, 48)
const PLACA_B := Vector2(40, 136)
const PLACA_R2 := Vector2(296, 104)
const GRADES := [Vector2(48, 184), Vector2(96, 72)]
const TERMINAIS := [Vector2(104, 216), Vector2(136, 88)]
const POSICAO_REGISTRO := Vector2(136, 168)
const CIRCUITO_GRADE := [{"entradas": ["f0", "f1"], "tipo": PortaLogica.Tipo.XNOR}]
## Passando desta linha, o BIT passou pela grade 1.
const LIMITE_MEIO := 176.0

const FALA_INICIO: Array[Dictionary] = [
	{"texto": "Os Espelhos. Do outro lado do vidro anda o seu reflexo, BIT: ele repete tudo o que você faz, espelhado. E ele também pesa nas placas do lado de lá."},
	{"texto": "Cada grade compara uma placa sua com uma placa do reflexo, usando uma porta nova. Leia os terminais antes de passar."},
]
const FALA_ESPELHO: Array[Dictionary] = [
	{"texto": "Viu? Quando você chegou na grade, o seu reflexo pisou na placa R1, e a grade fechou. Ela quer os dois lados IGUAIS: os dois em 1 ou os dois em 0."},
	{"texto": "Do lado de lá vai ter 1 quando você passar. Faça o seu lado valer 1 também."},
]
const FALA_MEIO: Array[Dictionary] = [
	{"texto": "Passou! Aqui o NULO deixou uma caixa na placa B. E a placa R2, do reflexo, fica longe da grade 2."},
	{"texto": "Iguale os lados de novo. Às vezes igualar é tirar, não colocar."},
]
const FALA_XNOR: Array[Dictionary] = [
	{"texto": "Você libertou a XNOR, a porta da COINCIDÊNCIA! Ela compara: manda 1 quando as entradas são iguais.", "figura": "xnor"},
	{"texto": "0 e 0 dá 1, 1 e 1 dá 1, e entradas diferentes dão 0. É o contrário da XOR.", "figura": "xnor"},
	{"texto": "O painel da saída tem três entradas e oito linhas. Olhe primeiro as linhas onde só a A muda.", "figura": "xnor"},
]
const JA_TEM_A_XNOR := {"texto": "Você já aprendeu a XNOR. Passe pelas grades e aperte E no painel da porta."}
const FALA_SAIDA: Array[Dictionary] = [
	{"texto": "Perfeito! A XNOR comparou A e B, a AND conferiu A e C, e a OR juntou as duas."},
	{"texto": "Sete portas. Só faltam duas, BIT. Estamos quase no Núcleo."},
]
const REGISTRO: Array[Dictionary] = [
	{"voz": "registro", "titulo": "REGISTRO 0x07", "texto": "Teste de espelho: comparar a assinatura do processo NULO com a do módulo M.I.L.E.N.E. Resultado da XNOR: 1. As duas são IGUAIS."},
	{"voz": "registro", "titulo": "REGISTRO 0x07", "texto": "Repetir o teste. Repetir o teste. Repetir o tes"},
]
const RESPOSTA_REGISTRO: Array[Dictionary] = [
	{"texto": "...Um teste velho e quebrado. Espelhos mostram tudo ao contrário, BIT. Não acredite em tudo o que vê."},
]

var _reflexo := Reflexo.new()
var _placas: Array[PlacaPressao] = []
var _grades: Array[Grade] = []
var _terminais: Array[Terminal] = []
var _espelho_explicado := false
var _passou_grade_1 := false


func _init() -> void:
	numero = 7
	mapa = _espelhar(METADE)
	inicio = INICIO
	tipo_porta = PortaLogica.Tipo.XNOR
	posicao_peca = Vector2(120, 24)
	posicao_saida = Vector2(56, 3)
	proxima_fase = "res://cenas/fase_08.tscn"
	objetivo_inicial = "Objetivo: passe pela grade 1"
	fala_inicio = FALA_INICIO
	fala_ja_tem = JA_TEM_A_XNOR
	fala_peca = FALA_XNOR
	fala_saida = FALA_SAIDA
	# (A XNOR B) OR (A AND C).
	entradas_painel = ["A", "B", "C"]
	tabela_painel = [true, true, false, false, false, true, true, true]
	encaixes_painel = [["f0", "f1"], ["f0", "f2"], ["e0", "e1"]]
	saida_painel = "e2"
	conclusao = [
		"SALA 07 CONCLUÍDA",
		"(A XNOR B) OR (A AND C)",
		"Você igualou Os Espelhos.",
		"[E] jogar de novo    [Esc] menu",
	]


## Junta cada linha da metade com ela mesma de trás para frente.
static func _espelhar(metade: Array) -> Array:
	var linhas := []
	for linha: String in metade:
		var invertida := ""
		for i in range(linha.length() - 1, -1, -1):
			invertida += linha[i]
		linhas.append(linha + invertida)
	return linhas


func _montar() -> void:
	_montar_vidro()
	_reflexo.bit = _bit
	_reflexo.eixo = EIXO
	_objetos.add_child(_reflexo)

	for dados in [[PLACA_A, "A", Vector2(16, 16)], [PLACA_R1, "R1", TAMANHO_R1], [PLACA_B, "B", Vector2(16, 16)], [PLACA_R2, "R2", Vector2(16, 16)]]:
		var placa := _criar_placa(dados[0], dados[1], dados[2])
		placa.saida_alterada.connect(_atualizar.unbind(1))
		_placas.append(placa)
	_placas[1].saida_alterada.connect(_ao_mudar_r1)
	_criar_caixa(POSICAO_CAIXA)
	# A caixa que o NULO deixou em cima de B.
	_criar_caixa(PLACA_B)

	for i in GRADES.size():
		_grades.append(_criar_grade(GRADES[i]))
		var terminal := _criar_terminal(TERMINAIS[i], i + 1, "Terminal da grade %d" % (i + 1))
		terminal.acionado.connect(_abrir_terminal.bind(i))
		_terminais.append(terminal)
	_criar_registro(POSICAO_REGISTRO, REGISTRO, RESPOSTA_REGISTRO)
	_atualizar()
	for grade in _grades:
		grade.assentar()


## O vidro: uma faixa de luz no chão, com postes de vidro em cima, e uma
## colisão fina que o BIT não atravessa.
func _montar_vidro() -> void:
	var tamanho := Vector2(mapa[0].length(), mapa.size()) * Iso.LADRILHO
	Iso.criar_colisao(_colisoes, Rect2(EIXO - 2, -32, 4, tamanho.y + 64))
	var faixa := Node2D.new()
	faixa.draw.connect(func() -> void:
		faixa.draw_colored_polygon(Iso.losango(Rect2(EIXO - 2, 0, 4, tamanho.y)), Color(0.5, 0.85, 1.0, 0.35)))
	_piso.add_child(faixa)
	for y in range(16, int(tamanho.y), 32):
		var poste := Node2D.new()
		poste.position = Iso.para_tela(Vector2(EIXO, y))
		poste.draw.connect(func() -> void:
			Iso.desenhar_bloco(poste, Rect2(-2, -2, 4, 4), 40.0, Color(0.7, 0.92, 1.0, 0.55), Color(0.45, 0.7, 0.9, 0.45), Color(0.35, 0.55, 0.75, 0.45)))
		_objetos.add_child(poste)


func _ao_andar(chao: Vector2) -> void:
	if not _passou_grade_1 and chao.y < LIMITE_MEIO:
		_passou_grade_1 = true
		_hud.objetivo = "Objetivo: passe pela grade 2"
		_falar(FALA_MEIO)
	if chao.y < 64.0 and _hud.objetivo == "Objetivo: passe pela grade 2":
		_hud.objetivo = "Objetivo: pegue a porta XNOR" if _peca else objetivo_painel


func _fontes_da_grade(indice: int) -> Array[bool]:
	return [_placas[indice * 2].saida, _placas[indice * 2 + 1].saida]


func _atualizar() -> void:
	for i in _grades.size():
		var aberta := PainelCircuito.calcular(_fontes_da_grade(i), CIRCUITO_GRADE, "e0") == 1
		_grades[i].definir_entrada(0, aberta)
		_terminais[i].aceso = aberta


## Na primeira vez que o reflexo fecha a grade 1 com A vazia, a M.I.L.E.N.E
## explica.
func _ao_mudar_r1(apertada: bool) -> void:
	if apertada and not _placas[0].saida and not _espelho_explicado and not _passou_grade_1:
		_espelho_explicado = true
		_falar(FALA_ESPELHO)


func _abrir_terminal(indice: int) -> void:
	var nomes: Array[String] = []
	nomes.assign(["A", "R1"] if indice == 0 else ["B", "R2"])
	_mostrar_circuito("CIRCUITO DA GRADE %d" % (indice + 1), nomes, _fontes_da_grade(indice), CIRCUITO_GRADE, "e0", "GRADE", "PLACAS")
