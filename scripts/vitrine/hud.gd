class_name Hud
extends Control
## O que aparece por cima da vitrine: o cartão da sala onde o BIT está, com a
## tabela-verdade, e o aviso de interação.

## A sala onde o BIT está, ou null no corredor.
var estacao: Estacao
## O aviso embaixo, como "[E] Alavanca A". Vazio esconde o aviso.
var aviso := ""


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if estacao:
		_desenhar_cartao()
	else:
		_desenhar_abertura()
	if aviso:
		var largura := _largura(aviso) + 16
		var caixa := Rect2((size.x - largura) / 2.0, size.y - 34, largura, 15)
		draw_rect(caixa, Paleta.LIGADO)
		_texto(Vector2(caixa.position.x + 8, caixa.position.y + 11), aviso, Paleta.CORPO_PORTA)
	_texto(Vector2(8, size.y - 8), "WASD: andar   E: alavanca   Esc: menu", Paleta.TEXTO)


func _desenhar_abertura() -> void:
	_painel(Rect2(8, 8, 172, 62))
	draw_string(Paleta.FONTE_NEGRITO, Vector2(16, 30), "O ÚLTIMO BIT", HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2, Paleta.LIGADO)
	_texto(Vector2(16, 46), "O mundo virou zero.", Paleta.TEXTO_FORTE)
	_texto(Vector2(16, 56), "Você é o último 1.", Paleta.TEXTO_FORTE)


func _desenhar_cartao() -> void:
	var ficha := PortaLogica.ficha(estacao.tipo)
	var titulo := "SALA %02d · %s" % [ficha["sala"], ficha["nome_sala"]]
	var dica: String = ficha["dica"]
	var nome: String = ficha["nome"]
	var largura_nome := Paleta.FONTE_NEGRITO.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2).x
	var larguras := [
		_largura(titulo), _largura(dica), largura_nome + 6 + _largura(ficha["nome_pt"]),
	]
	var quantidade := estacao.porta.entradas.size()
	_painel(Rect2(8, 8, larguras.max() + 16, 65 + 10 * (1 << quantidade)))

	_texto(Vector2(16, 22), titulo, Paleta.TEXTO)
	draw_string(Paleta.FONTE_NEGRITO, Vector2(16, 40), nome, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2, Paleta.LIGADO)
	_texto(Vector2(22 + largura_nome, 40), ficha["nome_pt"], Paleta.TEXTO)
	_texto(Vector2(16, 54), dica, Paleta.TEXTO_FORTE)
	_desenhar_tabela(Vector2(16, 68))


## A tabela-verdade da porta, com a linha atual destacada.
func _desenhar_tabela(origem: Vector2) -> void:
	var entradas := estacao.porta.entradas
	var quantidade := entradas.size()
	var tabela := PortaLogica.tabela_verdade(estacao.tipo)
	var linha_atual := 0
	for valor in entradas:
		linha_atual = linha_atual * 2 + int(valor)

	var x_saida := origem.x + 10.0 * quantidade + 8.0
	for i in quantidade:
		_texto(origem + Vector2(10 * i, 0), "AB"[i], Paleta.TEXTO)
	_texto(Vector2(x_saida, origem.y), "S", Paleta.TEXTO)
	for linha in tabela.size():
		var y := origem.y + 10.0 * (linha + 1)
		var atual := linha == linha_atual
		if atual:
			draw_rect(Rect2(origem.x - 3, y - 7, x_saida - origem.x + 12, 9), Paleta.DESTAQUE)
		for i in quantidade:
			var bit := (linha >> (quantidade - 1 - i)) & 1
			_texto(Vector2(origem.x + 10 * i, y), str(bit), Paleta.TEXTO_FORTE if atual else Paleta.TEXTO)
		var quadrado := Rect2(x_saida, y - 5, 5, 5)
		if tabela[linha]:
			draw_rect(quadrado, Paleta.LIGADO)
		else:
			draw_rect(quadrado.grow(-0.5), Paleta.TEXTO if atual else Paleta.DESLIGADO, false, 1.0)


func _painel(retangulo: Rect2) -> void:
	draw_rect(retangulo, Paleta.PAINEL)
	draw_rect(retangulo.grow(-0.5), Paleta.BORDA_TAPETE, false, 1.0)


func _largura(texto: String) -> float:
	return Paleta.FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE).x


func _texto(posicao: Vector2, texto: String, cor: Color) -> void:
	draw_string(Paleta.FONTE, posicao, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, cor)
