extends Control
## Menu inicial no estilo do Minecraft, em preto e laranja, com o BIT ao lado.

const CENA_VITRINE := "res://cenas/vitrine.tscn"
const CREDITOS := [
	"André Chagas Lima",
	"Davi Greco Resende Freitas",
	"Lucas Eduardo Bernardes de Paula",
	"Messias Feres Curi Melo",
	"",
	"Universidade Federal de São João del-Rei · 2026",
	"Fonte Silkscreen (SIL Open Font License)",
]

@onready var _textos: Control = $Textos
@onready var _pedestal: Node2D = $Pedestal
@onready var _principal: Control = $Principal
@onready var _creditos: Control = $Creditos
@onready var _opcoes: Control = $Opcoes
@onready var _fases: Control = $Fases
@onready var _tela_cheia: BotaoMenu = $Opcoes/TelaCheia
@onready var _clique: AudioStreamPlayer = $Clique


func _ready() -> void:
	ProgressoPortas.reiniciar()
	_montar_lista_fases()
	_textos.draw.connect(_desenhar_textos)
	_pedestal.draw.connect(_desenhar_pedestal)
	_clique.stream = _gerar_clique()
	# Todo botão faz o som de clique.
	for botao in _botoes(self):
		botao.pressed.connect(_clique.play)

	$Principal/Jogar.pressed.connect(_mostrar.bind(_fases))
	$Fases/Acoes/Continuar.pressed.connect(_jogar_fase.bind(ProgressoPortas.fase_para_jogar()))
	$Fases/Acoes/Reiniciar.pressed.connect(_jogar_fase.bind(1))
	$Fases/Voltar.pressed.connect(_mostrar.bind(_principal))
	$Principal/Vitrine.pressed.connect(get_tree().change_scene_to_file.bind(CENA_VITRINE))
	$Principal/Creditos.pressed.connect(_mostrar.bind(_creditos))
	$Principal/Linha/Opcoes.pressed.connect(_mostrar.bind(_opcoes))
	$Principal/Linha/Sair.pressed.connect(get_tree().quit)
	$Creditos/Voltar.pressed.connect(_mostrar.bind(_principal))
	$Opcoes/Voltar.pressed.connect(_mostrar.bind(_principal))
	_tela_cheia.pressed.connect(_alternar_tela_cheia)

	_atualizar_tela_cheia()
	_mostrar(_principal)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("voltar") and not _principal.visible:
		get_viewport().set_input_as_handled()
		_clique.play()
		_mostrar(_principal)


func _mostrar(tela: Control) -> void:
	for cada in [_principal, _creditos, _opcoes, _fases]:
		cada.visible = cada == tela
	_textos.queue_redraw()
	var botoes := _botoes(tela)
	if not botoes.is_empty():
		botoes[0].grab_focus()


func _botoes(dentro_de: Node) -> Array[BotaoMenu]:
	var botoes: Array[BotaoMenu] = []
	for no in dentro_de.find_children("*", "Button", true, false):
		if no is BotaoMenu:
			botoes.append(no)
	return botoes


func _jogar_fase(numero: int) -> void:
	get_tree().change_scene_to_file(ProgressoPortas.caminho_fase(numero))


func _montar_lista_fases() -> void:
	for tipo in PortaLogica.Tipo.values():
		var ficha := PortaLogica.ficha(tipo)
		var numero: int = ficha["sala"]
		if not ResourceLoader.exists(ProgressoPortas.caminho_fase(numero)):
			continue
		var botao := BotaoMenu.new()
		var estado := "Disponível"
		if numero <= ProgressoPortas.ultima_concluida:
			estado = "Concluída"
		elif numero > ProgressoPortas.ultima_concluida + 1:
			estado = "Bloqueada"
			botao.disabled = true
			botao.focus_mode = Control.FOCUS_NONE
		botao.text = "%02d · %s · %s · %s" % [numero, ficha["nome_sala"], ficha["nome"], estado]
		_compactar(botao, 13.0)
		$Fases/Lista.add_child(botao)
		botao.pressed.connect(_jogar_fase.bind(numero), CONNECT_DEFERRED)
	for botao: BotaoMenu in [$Fases/Acoes/Continuar, $Fases/Acoes/Reiniciar, $Fases/Voltar]:
		_compactar(botao, 14.0)


## Deixa o botão baixo, para a lista das nove salas caber na tela. A altura
## mínima do botão vem da fonte e das margens do tema, então troca as duas
## pelas que o BotaoMenu já desenha.
func _compactar(botao: BotaoMenu, altura: float) -> void:
	for estilo in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
		botao.add_theme_stylebox_override(estilo, StyleBoxEmpty.new())
	botao.add_theme_font_override("font", Paleta.FONTE)
	botao.add_theme_font_size_override("font_size", Paleta.TAMANHO_FONTE)
	botao.custom_minimum_size.y = altura


func _alternar_tela_cheia() -> void:
	var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_FULLSCREEN)
	_atualizar_tela_cheia()


func _atualizar_tela_cheia() -> void:
	var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_tela_cheia.text = "Tela cheia: " + ("Sim" if cheia else "Não")
	_tela_cheia.queue_redraw()


func _desenhar_textos() -> void:
	var fonte := Paleta.FONTE
	var tamanho := Paleta.TAMANHO_FONTE
	var tela := _textos.size

	if _fases.visible:
		_texto_centralizado("FASES", 80, Paleta.LIGADO)
	elif _creditos.visible:
		var y := 104.0
		_texto_centralizado("CRÉDITOS", y, Paleta.LIGADO)
		for linha in CREDITOS:
			y += 12.0
			_texto_centralizado(linha, y, Paleta.TEXTO_FORTE if y < 160.0 else Paleta.TEXTO)

	_textos.draw_string(fonte, Vector2(4, tela.y - 4), "O Último Bit · versão 0.1", HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, Paleta.TEXTO)
	var direita := "UFSJ · 2026"
	var largura_direita := fonte.get_string_size(direita, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	_textos.draw_string(fonte, Vector2(tela.x - largura_direita - 4, tela.y - 4), direita, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, Paleta.TEXTO)


func _texto_centralizado(texto: String, y: float, cor: Color) -> void:
	var largura := Paleta.FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE).x
	var x := roundf((_textos.size.x - largura) / 2.0)
	_textos.draw_string(Paleta.FONTE, Vector2(x + 1, y + 1), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, Color.BLACK)
	_textos.draw_string(Paleta.FONTE, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, cor)


## O pedestal do BIT: um bloco escuro com a borda laranja.
func _desenhar_pedestal() -> void:
	Iso.desenhar_mancha(_pedestal, Vector2(0, 2), 44.0, Color(Paleta.LIGADO, 0.12))
	var base := Rect2(-22, -22, 44, 44)
	Iso.desenhar_bloco(_pedestal, base, 10.0, Color("1c1c22"), Color("15151a"), Color("0f0f13"))
	var topo := Iso.losango(base)
	for i in topo.size():
		topo[i] += Vector2(0, -10)
	topo.append(topo[0])
	_pedestal.draw_polyline(topo, Paleta.LIGADO, 1.0)


## Cria o som de clique dos botões.
func _gerar_clique() -> AudioStreamWAV:
	var som := AudioStreamWAV.new()
	som.format = AudioStreamWAV.FORMAT_16_BITS
	som.mix_rate = 22050
	var amostras := int(0.045 * som.mix_rate)
	var dados := PackedByteArray()
	dados.resize(amostras * 2)
	for i in amostras:
		var t := float(i) / som.mix_rate
		var envelope := 1.0 - float(i) / amostras
		var onda := 1.0 if sin(TAU * 1100.0 * t) > 0.0 else -1.0
		dados.encode_s16(i * 2, int(onda * envelope * envelope * 6000.0))
	som.data = dados
	return som
