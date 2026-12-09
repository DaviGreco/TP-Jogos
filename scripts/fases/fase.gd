class_name Fase
extends Node2D
## Base das salas 05 a 09. Cada sala preenche os dados dela em _init() e monta
## o que é só dela em _montar(). A base cuida do mapa, do BIT, da câmera, da
## porta de saída com o painel, da porta lógica perdida, das falas e da tela
## de sala concluída.
##
## A cena de cada sala tem os nós Sala, Piso, Fios, Objetos (com o Bit),
## Colisoes e Interface (com Hud, Dialogo, Painel e Leitura).

const MENU := "res://cenas/menu.tscn"
## Distância em que o BIT encontra a porta lógica da sala.
const ALCANCE_PECA := 16.0
## Passando desta linha, o BIT atravessou a porta de saída aberta.
const LIMITE_SAIDA := -6.0

#region Dados da sala, preenchidos em _init()

var numero := 0
## A planta da sala, um caractere por ladrilho: "#" é um servidor, "o" é um
## buraco e "." é chão. Outros caracteres vão para _ladrilho_especial(). A
## primeira linha fica na parede da porta de saída.
var mapa: Array = []
var inicio := Vector2.ZERO
## A porta lógica que o BIT liberta nesta sala.
var tipo_porta: PortaLogica.Tipo = PortaLogica.Tipo.NOT
var posicao_peca := Vector2.ZERO
## Onde fica a porta de saída. Vector2.ZERO: a sala não tem porta de saída.
var posicao_saida := Vector2.ZERO
var proxima_fase := ""
var objetivo_inicial := ""
var objetivo_painel := "Objetivo: use as portas no painel da porta"
var fala_inicio: Array[Dictionary] = []
## A fala extra do começo quando o BIT já aprendeu a porta desta sala.
var fala_ja_tem: Dictionary = {}
var fala_peca: Array[Dictionary] = []
var fala_saida: Array[Dictionary] = []
## O circuito do painel da saída: o valor de cada fonte, os encaixes (os com
## porta fixa vêm como {"entradas", "tipo"}) e o que chega na porta. A porta
## abre com 1, e o circuito precisa usar a porta desta sala.
var fontes_painel: Array[bool] = []
var encaixes_painel: Array = []
var saida_painel := ""
var conclusao: Array[String] = []

#endregion

var _peca: PecaPorta
var _saida: PortaSaida
var _painel_da_porta: Interativo
var _colisao_porta: StaticBody2D
var _caixas: Array[Caixa] = []
var _concluida := false
## Tinge a sala inteira (alarme, traição...). Branco é a cor normal.
var _luz := CanvasModulate.new()

@onready var _sala: SalaIso = $Sala
@onready var _piso: Node2D = $Piso
@onready var _fios: Node2D = $Fios
@onready var _objetos: Node2D = $Objetos
@onready var _colisoes: Node2D = $Colisoes
@onready var _bit: Bit = $Objetos/Bit
@onready var _hud: InterfaceFase = $Interface/Hud
@onready var _dialogo: Dialogo = $Interface/Dialogo
@onready var _painel: PainelCircuito = $Interface/Painel
@onready var _leitura: PainelCircuito = $Interface/Leitura


func _ready() -> void:
	var tamanho := Vector2(mapa[0].length(), mapa.size()) * Iso.LADRILHO
	assert(_sala.tamanho == tamanho, "O tamanho da Sala na cena precisa ser o mesmo do mapa.")
	# Quem chega aqui aprendeu as portas das salas anteriores. Também deixa
	# abrir a sala direto pelo editor.
	for tipo in PortaLogica.Tipo.values():
		if PortaLogica.ficha(tipo)["sala"] < numero:
			ProgressoPortas.liberar(tipo)
	add_child(_luz)
	_bit.position = Iso.para_tela(inicio)
	_bit.inicio = _bit.position
	_bit.sala = _sala
	# As salas já estão acesas: a luz voltou na Sala 01.
	_bit.ilumina = false
	_bit.add_to_group(PlacaPressao.GRUPO_PESOS)
	_bit.caiu.connect(_ao_cair)

	_montar_mapa()
	if posicao_saida != Vector2.ZERO:
		_montar_porta()
	_montar()

	var ja_tem := ProgressoPortas.esta_liberada(tipo_porta)
	if not ja_tem:
		_peca = PecaPorta.new()
		_peca.tipo = tipo_porta
		_peca.position = Iso.para_tela(posicao_peca)
		_objetos.add_child(_peca)

	var camera: Camera2D = _bit.get_node("Camera2D")
	camera.limit_left = int(Iso.para_tela(Vector2(0, tamanho.y)).x - 16)
	camera.limit_right = int(Iso.para_tela(Vector2(tamanho.x, 0)).x + 16)
	camera.limit_top = int(-_sala.altura_parede - 40)
	# Folga embaixo para o BIT não ficar atrás da caixa de fala.
	camera.limit_bottom = int(Iso.para_tela(tamanho).y + 90)

	var ficha := PortaLogica.ficha(tipo_porta)
	_hud.titulo = "SALA %02d · %s" % [numero, String(ficha["nome_sala"]).to_upper()]
	_hud.objetivo = objetivo_inicial
	_hud.portas = ProgressoPortas.liberadas()
	_dialogo.terminou.connect(_ao_fechar_dialogo)
	_painel.resolvido.connect(_ao_resolver_painel)
	_painel.fechado.connect(_ao_fechar_painel)
	_leitura.fechado.connect(_ao_fechar_painel)
	var fala: Array[Dictionary] = []
	fala.append_array(fala_inicio)
	if ja_tem and not fala_ja_tem.is_empty():
		fala.append(fala_ja_tem)
	_falar(fala)


func _physics_process(_delta: float) -> void:
	var objeto := _bit.interativo_proximo()
	_hud.aviso = "[E] " + objeto.texto_interacao() if objeto else ""
	var chao := Iso.para_mundo(_bit.global_position)
	if _peca and chao.distance_to(posicao_peca) < ALCANCE_PECA and not _dialogo.aberto():
		_encontrar_peca()
	if _saida and chao.y < LIMITE_SAIDA and not _concluida:
		_atravessar_porta()
	_ao_andar(chao)


func _unhandled_input(evento: InputEvent) -> void:
	if _concluida and evento.is_action_pressed("interagir"):
		_depois_de_concluir()
	elif evento.is_action_pressed("recomecar"):
		get_tree().reload_current_scene()
	elif evento.is_action_pressed("voltar"):
		get_tree().change_scene_to_file(MENU)


#region O que cada sala troca

## Monta o que é só desta sala: alavancas, grades, holofotes...
func _montar() -> void:
	pass


## Chamada a cada quadro com o ponto do chão onde o BIT está.
func _ao_andar(_chao: Vector2) -> void:
	pass


## Um caractere do mapa que não é "#", "o" nem ".".
func _ladrilho_especial(_caractere: String, _ladrilho: Vector2i) -> void:
	pass


## O BIT achou a porta lógica da sala.
func _encontrar_peca() -> void:
	_peca.coletar()
	_peca = null
	ProgressoPortas.liberar(tipo_porta)
	_hud.portas = ProgressoPortas.liberadas()
	_hud.objetivo = objetivo_painel
	_falar(fala_peca)


## O painel mandou 1 para a porta de saída.
func _ao_resolver_painel() -> void:
	_saida.definir_entrada(0, true)


## Depois da tela de sala concluída, E joga a sala de novo.
func _depois_de_concluir() -> void:
	get_tree().reload_current_scene()

#endregion


#region Montagem

func _montar_mapa() -> void:
	for linha in mapa.size():
		for coluna in mapa[linha].length():
			var caractere: String = mapa[linha][coluna]
			var ladrilho := Vector2i(coluna, linha)
			match caractere:
				"#":
					_colocar_servidor((Vector2(ladrilho) + Vector2(0.5, 0.5)) * Iso.LADRILHO)
				"o":
					_sala.abrir_buraco(ladrilho)
				".":
					pass
				_:
					_ladrilho_especial(caractere, ladrilho)


func _colocar_servidor(no_chao: Vector2) -> void:
	var servidor := Bloco.new()
	servidor.ligado = true
	servidor.position = Iso.para_tela(no_chao)
	_objetos.add_child(servidor)
	Iso.criar_colisao(_colisoes, Rect2(no_chao + Bloco.BASE.position, Bloco.BASE.size))


## Monta a porta de saída e o painel do circuito dela.
func _montar_porta() -> void:
	_saida = PortaSaida.new()
	_saida.position = Iso.para_tela(posicao_saida)
	_objetos.add_child(_saida)
	# A porta fica num vão da parede. Fechada, a colisão dela tapa o vão.
	_sala.abrir_passagem(posicao_saida.x, PortaSaida.MOLDURA.size.x)
	_colisao_porta = Iso.criar_colisao(_colisoes, Rect2(posicao_saida + PortaSaida.MOLDURA.position, PortaSaida.MOLDURA.size))
	_saida.aberta.connect(_abrir_saida)

	_painel_da_porta = Interativo.new()
	_painel_da_porta.texto = "Painel da porta"
	_painel_da_porta.altura_tecla = 52.0
	_painel_da_porta.position = Iso.para_tela(posicao_saida + Vector2(0, 14))
	_objetos.add_child(_painel_da_porta)
	_painel_da_porta.acionado.connect(_abrir_painel)
	_painel.configurar(fontes_painel, encaixes_painel, saida_painel, tipo_porta)


func _criar_alavanca(posicao: Vector2, rotulo: String, ligada := false) -> Alavanca:
	var alavanca := Alavanca.new()
	alavanca.rotulo = rotulo
	alavanca.ligada = ligada
	alavanca.position = Iso.para_tela(posicao)
	_objetos.add_child(alavanca)
	Iso.criar_colisao(_colisoes, Rect2(posicao + Vector2(-5, -5), Vector2(10, 10)))
	return alavanca


func _criar_placa(posicao: Vector2, rotulo: String, tamanho := Vector2(16, 16)) -> PlacaPressao:
	var placa := PlacaPressao.new()
	placa.rotulo = rotulo
	placa.tamanho = tamanho
	placa.position = Iso.para_tela(posicao)
	_piso.add_child(placa)
	return placa


func _criar_caixa(posicao: Vector2) -> Caixa:
	var caixa := Caixa.new()
	caixa.bit = _bit
	caixa.sala = _sala
	caixa.colisoes = _colisoes
	caixa.position = Iso.para_tela(posicao)
	_objetos.add_child(caixa)
	_caixas.append(caixa)
	return caixa


## Uma grade num vão de 2 ladrilhos. "posicao" é o canto esquerdo dela.
func _criar_grade(posicao: Vector2) -> Grade:
	var grade := Grade.new()
	grade.position = Iso.para_tela(posicao)
	_objetos.add_child(grade)
	return grade


func _criar_terminal(posicao: Vector2, numero_terminal: int, texto: String) -> Terminal:
	var terminal := Terminal.new()
	terminal.numero = numero_terminal
	terminal.texto = texto
	terminal.altura_tecla = 32.0
	terminal.position = Iso.para_tela(posicao)
	_objetos.add_child(terminal)
	Iso.criar_colisao(_colisoes, Rect2(posicao + Terminal.BASE.position, Terminal.BASE.size))
	return terminal


## Um console com um registro antigo. Na primeira leitura, a M.I.L.E.N.E
## comenta com a "resposta".
func _criar_registro(posicao: Vector2, paginas: Array[Dictionary], resposta: Array[Dictionary]) -> Registro:
	var registro := Registro.new()
	registro.texto = "Ler registro"
	registro.altura_tecla = 30.0
	registro.position = Iso.para_tela(posicao)
	_objetos.add_child(registro)
	Iso.criar_colisao(_colisoes, Rect2(posicao + Registro.BASE.position, Registro.BASE.size))
	registro.acionado.connect(_ler_registro.bind(registro, paginas, resposta))
	return registro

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


func _ler_registro(registro: Registro, paginas: Array[Dictionary], resposta: Array[Dictionary]) -> void:
	var fala: Array[Dictionary] = []
	fala.append_array(paginas)
	if not registro.lido:
		fala.append_array(resposta)
	registro.lido = true
	_falar(fala)


## Mostra um circuito pronto, como o de uma grade, sem deixar mexer.
func _mostrar_circuito(titulo: String, nomes: Array[String], fontes: Array[bool], encaixes: Array, saida: String, nome_saida: String, rotulo_fontes: String) -> void:
	_bit.habilitado = false
	_leitura.mostrar_circuito(titulo, nomes, fontes, encaixes, saida, nome_saida, rotulo_fontes)


func _abrir_painel() -> void:
	_bit.habilitado = false
	_painel.abrir(ProgressoPortas.liberadas())


func _ao_fechar_painel() -> void:
	_bit.habilitado = true


func _abrir_saida() -> void:
	_painel_da_porta.ativo = false
	_colisao_porta.queue_free()  # a porta aberta deixa o BIT passar pelo vão
	_hud.objetivo = "Objetivo: atravesse a porta"
	_falar(fala_saida)


## Vai para a próxima sala. Enquanto ela não existe, mostra que a sala foi
## concluída.
func _atravessar_porta() -> void:
	ProgressoPortas.concluir_fase(numero)
	if ResourceLoader.exists(proxima_fase):
		get_tree().change_scene_to_file(proxima_fase)
	else:
		_concluir()


func _concluir() -> void:
	_concluida = true
	_bit.habilitado = false
	_hud.aviso = ""
	_hud.conclusao = conclusao


## Tinge a sala com uma cor, aos poucos se "tempo" for maior que 0.
func _definir_luz(cor: Color, tempo := 0.0) -> void:
	if tempo <= 0.0:
		_luz.color = cor
		return
	create_tween().tween_property(_luz, "color", cor, tempo)

#endregion
