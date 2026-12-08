class_name InterfaceFase
extends Control
## O que aparece por cima da fase: nome da sala, objetivo, portas aprendidas,
## o aviso de interação e a tela de sala concluída.

var titulo := ""
var objetivo := ""
## As portas lógicas que o BIT já aprendeu.
var portas: Array[PortaLogica.Tipo] = []
## Nomes trocados que a M.I.L.E.N.E pôs nas portas: tipo -> nome falso.
var nomes_falsos: Dictionary = {}
## O aviso embaixo, como "[E] Painel da porta". Vazio esconde o aviso.
var aviso := ""
## As linhas da tela de sala concluída. Vazio esconde a tela.
var conclusao: Array[String] = []


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not conclusao.is_empty():
		_desenhar_conclusao()
		return
	var largura := maxf(maxf(_largura(titulo), _largura(objetivo)), _largura_portas()) + 16
	_painel(Rect2(8, 8, largura, 34.0 if portas.is_empty() else 46.0))
	_texto(Vector2(16, 21), titulo, Paleta.TEXTO)
	_texto(Vector2(16, 34), objetivo, Paleta.TEXTO_FORTE)
	if not portas.is_empty():
		_texto(Vector2(16, 46), "Portas:", Paleta.TEXTO)
		var x := 18 + _largura("Portas:")
		for tipo in portas:
			var nome := _nome(tipo)
			draw_rect(Rect2(x, 38, _largura(nome) + 6, 10), Paleta.AMARELO)
			_texto(Vector2(x + 3, 46), nome, Paleta.CORPO_PORTA)
			x += _largura(nome) + 9

	if aviso:
		var caixa_largura := _largura(aviso) + 16
		var caixa := Rect2((size.x - caixa_largura) / 2.0, size.y - 34, caixa_largura, 15)
		draw_rect(caixa, Paleta.LIGADO)
		_texto(Vector2(caixa.position.x + 8, caixa.position.y + 11), aviso, Paleta.CORPO_PORTA)
	_texto(Vector2(8, size.y - 8), "WASD: andar   Espaço: pular   E: interagir   R: recomeçar   Esc: menu", Paleta.TEXTO)


func _desenhar_conclusao() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Paleta.FUNDO, 0.92))
	var y := size.y / 2.0 - conclusao.size() * 7.0
	for i in conclusao.size():
		var linha := conclusao[i]
		if i == 0:
			var largura := Paleta.FONTE_NEGRITO.get_string_size(linha, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2).x
			draw_string(Paleta.FONTE_NEGRITO, Vector2((size.x - largura) / 2.0, y), linha, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2, Paleta.LIGADO)
			y += 22
		else:
			_texto(Vector2((size.x - _largura(linha)) / 2.0, y), linha, Paleta.TEXTO_FORTE if i < conclusao.size() - 1 else Paleta.LIGADO)
			y += 12


func _painel(retangulo: Rect2) -> void:
	draw_rect(retangulo, Paleta.PAINEL)
	draw_rect(retangulo.grow(-0.5), Paleta.BORDA_TAPETE, false, 1.0)


## Largura da linha "Portas:".
func _largura_portas() -> float:
	if portas.is_empty():
		return 0.0
	var total := 2 + _largura("Portas:")
	for tipo in portas:
		total += _largura(_nome(tipo)) + 9
	return total - 3


func _nome(tipo: PortaLogica.Tipo) -> String:
	return nomes_falsos.get(tipo, PortaLogica.nome(tipo))


func _largura(texto: String) -> float:
	return Paleta.FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE).x


func _texto(posicao: Vector2, texto: String, cor: Color) -> void:
	draw_string(Paleta.FONTE, posicao, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, cor)
