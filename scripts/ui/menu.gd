extends Control
## Menu inicial no estilo do Minecraft, em preto e laranja, com o BIT ao lado.

const CENA_FASE := "res://cenas/fase_01.tscn"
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
@onready var _tela_cheia: BotaoMenu = $Opcoes/TelaCheia
@onready var _clique: AudioStreamPlayer = $Clique


func _ready() -> void:
	# Voltar ao menu começa uma partida nova.
	ProgressoPortas.reiniciar()
	_textos.draw.connect(_desenhar_textos)
	_pedestal.draw.connect(_desenhar_pedestal)
	_clique.stream = _gerar_clique()
	# Todo botão faz o som de clique.
	for botao in _botoes(self):
		botao.pressed.connect(_clique.play)

	$Principal/Jogar.pressed.connect(get_tree().change_scene_to_file.bind(CENA_FASE))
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
	for cada in [_principal, _creditos, _opcoes]:
		cada.visible = cada == tela
	_textos.queue_redraw()
	var botoes := _botoes(tela)
	if not botoes.is_empty():
		botoes[0].grab_focus()


func _botoes(dentro_de: Node) -> Array[BotaoMenu]:
	var botoes: Array[BotaoMenu] = []
	for no in dentro_de.find_children("*", "Button"):
		if no is BotaoMenu:
			botoes.append(no)
	return botoes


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

	if _creditos.visible:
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
