class_name Dialogo
extends Control
## A caixa de fala da M.I.L.E.N.E (Módulo de Inteligência Lógica para
## Emergências do Núcleo Eletrônico), com o retrato dela. E passa a página;
## na última, a caixa fecha.

signal terminou
## Uma página com "evento" abriu. A fase usa isto para mudar a sala no meio
## da conversa (apagar as luzes, revelar a M.I.L.E.N.E...).
signal evento(nome: String)

const RETRATO := preload("res://assets/sprites/milene.png")
const ALTURA_LINHA := 10.0
const CAIXA := Rect2(8, 184, 464, 84)
## Espaço à direita do texto para a figura da página.
const LARGURA_FIGURA := 104.0
## O exemplo de cada figura de duas entradas: a porta, a entrada A e a B. As
## entradas foram escolhidas para a porta mandar 1.
const FIGURAS := {
	"and": [PortaLogica.Tipo.AND, true, true],
	"or": [PortaLogica.Tipo.OR, true, false],
	"nimply": [PortaLogica.Tipo.NIMPLY, true, false],
	"nor": [PortaLogica.Tipo.NOR, false, false],
	"xor": [PortaLogica.Tipo.XOR, false, true],
	"xnor": [PortaLogica.Tipo.XNOR, true, true],
	"imply": [PortaLogica.Tipo.IMPLY, false, true],
	"nand": [PortaLogica.Tipo.NAND, true, false],
}
const COR_MILENE := Color("8f97e8")
const COR_NOME_MILENE := Color("b6baf8")
## A M.I.L.E.N.E sem disfarce: o NULO.
const COR_NULO := Color("e0484a")
## Os registros antigos do administrador do Núcleo.
const COR_REGISTRO := Color("6fe0a0")
const COR_TEXTO_REGISTRO := Color("c8f5da")

## Cada página tem um "texto" e pode ter "figura": "not", "and", "or",
## "nimply", "nor", "xor", "xnor", "imply" ou "nand" (o desenho da porta ao
## lado). "voz" diz quem fala: "milene" (o padrão), "nulo" (a M.I.L.E.N.E
## mostrando quem é) ou "registro" (um registro antigo, sem retrato, com o
## "titulo" embaixo). "evento" avisa a fase quando a página abre.
var _paginas: Array[Dictionary] = []
var _pagina := 0
var _linhas := PackedStringArray()


func _ready() -> void:
	visible = false


## Com a voz do NULO, o retrato treme: redesenha a cada quadro.
func _process(_delta: float) -> void:
	if visible and _voz() == "nulo":
		queue_redraw()


func mostrar(paginas: Array[Dictionary]) -> void:
	_paginas = paginas
	_abrir_pagina(0)
	visible = true


func aberto() -> bool:
	return visible


func _unhandled_input(evento: InputEvent) -> void:
	if not visible or not evento.is_action_pressed("interagir"):
		return
	get_viewport().set_input_as_handled()
	if _pagina + 1 < _paginas.size():
		_abrir_pagina(_pagina + 1)
	else:
		visible = false
		terminou.emit()


func _abrir_pagina(indice: int) -> void:
	_pagina = indice
	# O registro não tem retrato, então o texto começa mais à esquerda.
	var margem := 24.0 if _voz() == "registro" else 84.0
	var largura := CAIXA.size.x - margem - (LARGURA_FIGURA if _paginas[indice].has("figura") else 0.0)
	_linhas = _quebrar_linhas(_paginas[indice]["texto"], largura)
	queue_redraw()
	if _paginas[indice].has("evento"):
		evento.emit(_paginas[indice]["evento"])


## Quem fala na página aberta: "milene", "nulo" ou "registro".
func _voz() -> String:
	if _paginas.is_empty():
		return "milene"
	return _paginas[_pagina].get("voz", "milene")


## Quebra o texto em linhas que cabem na largura, palavra por palavra.
func _quebrar_linhas(texto: String, largura: float) -> PackedStringArray:
	var linhas := PackedStringArray()
	var atual := ""
	for palavra in texto.split(" "):
		var tentativa := palavra if atual.is_empty() else atual + " " + palavra
		if _largura(tentativa) > largura and not atual.is_empty():
			linhas.append(atual)
			atual = palavra
		else:
			atual = tentativa
	linhas.append(atual)
	return linhas


func _draw() -> void:
	var voz := _voz()
	var borda := COR_MILENE
	if voz == "nulo":
		borda = COR_NULO
	elif voz == "registro":
		borda = COR_REGISTRO
	draw_rect(CAIXA, Paleta.CORPO_PORTA)
	draw_rect(CAIXA.grow(-0.5), borda, false, 1.0)

	var x := CAIXA.position.x + 76.0
	var cor_texto := Paleta.TEXTO_FORTE
	if voz == "registro":
		x = CAIXA.position.x + 12.0
		cor_texto = COR_TEXTO_REGISTRO
		_texto(Vector2(x, CAIXA.end.y - 6), _paginas[_pagina].get("titulo", "REGISTRO"), COR_REGISTRO)
	else:
		var moldura := Rect2(CAIXA.position + Vector2(8, 8), Vector2(56, 56))
		draw_rect(moldura, Paleta.CORPO_PORTA)
		if voz == "nulo":
			# O rosto de sempre, vermelho e falhando.
			var tremor := Vector2.ZERO
			if floori(Time.get_ticks_msec() / 70.0) % 5 == 0:
				tremor = Vector2(randi_range(-2, 2), 0)
			draw_texture(RETRATO, moldura.position + Vector2(4, 8) + tremor, Color(1.0, 0.4, 0.4))
		else:
			draw_texture(RETRATO, moldura.position + Vector2(4, 8))
		draw_rect(moldura.grow(-0.5), borda, false, 1.0)
		var nome := "N.U.L.O" if voz == "nulo" else "M.I.L.E.N.E"
		_texto(Vector2(moldura.position.x, CAIXA.end.y - 6), nome, COR_NULO if voz == "nulo" else COR_NOME_MILENE)

	for i in _linhas.size():
		_texto(Vector2(x, CAIXA.position.y + 18 + i * ALTURA_LINHA), _linhas[i], cor_texto)

	var origem_figura := Vector2(CAIXA.end.x - LARGURA_FIGURA + 4, CAIXA.position.y + 10)
	var figura: String = _paginas[_pagina].get("figura", "")
	if figura == "not":
		_desenhar_figura_not(origem_figura)
	elif FIGURAS.has(figura):
		var exemplo: Array = FIGURAS[figura]
		_desenhar_figura_duas_entradas(origem_figura, exemplo[0], exemplo[1], exemplo[2])

	var dica := "[E] continuar" if _pagina + 1 < _paginas.size() else "[E] fechar"
	_texto(Vector2(CAIXA.end.x - _largura(dica) - 8, CAIXA.end.y - 6), dica, borda if voz != "milene" else Paleta.LIGADO)


## Desenha o símbolo da NOT (entra 0, sai 1) e a tabela-verdade dela.
func _desenhar_figura_not(origem: Vector2) -> void:
	var linha := origem + Vector2(0, 10)
	var cinza := Paleta.TEXTO
	var laranja := Paleta.LIGADO
	_texto(linha + Vector2(0, 3), "0", cinza)
	draw_line(linha + Vector2(8, 0), linha + Vector2(24, 0), Paleta.DESLIGADO, 2.0)
	draw_colored_polygon(PackedVector2Array([linha + Vector2(24, -9), linha + Vector2(40, 0), linha + Vector2(24, 9)]), Paleta.CORPO_PORTA_ACESA)
	draw_polyline(PackedVector2Array([linha + Vector2(24, -9), linha + Vector2(40, 0), linha + Vector2(24, 9), linha + Vector2(24, -9)]), laranja, 2.0)
	draw_circle(linha + Vector2(44, 0), 3.5, laranja)
	draw_circle(linha + Vector2(44, 0), 1.5, Paleta.CORPO_PORTA)
	draw_line(linha + Vector2(48, 0), linha + Vector2(64, 0), laranja, 2.0)
	_texto(linha + Vector2(68, 3), "1", laranja)
	_texto(linha + Vector2(24, 20), "NOT", laranja)

	var tabela := origem + Vector2(16, 41)
	_texto(tabela, "A", cinza)
	_texto(tabela + Vector2(16, 0), "0", Paleta.TEXTO_FORTE)
	_texto(tabela + Vector2(28, 0), "1", Paleta.TEXTO_FORTE)
	_texto(tabela + Vector2(0, 10), "S", cinza)
	_texto(tabela + Vector2(16, 10), "1", laranja)
	_texto(tabela + Vector2(28, 10), "0", cinza)


## Desenha o símbolo de uma porta de duas entradas com um exemplo (as
## entradas A e B e a saída) e a tabela-verdade dela.
func _desenhar_figura_duas_entradas(origem: Vector2, tipo: PortaLogica.Tipo, a: bool, b: bool) -> void:
	var cinza := Paleta.TEXTO
	var laranja := Paleta.LIGADO
	var centro := origem + Vector2(40, 10)
	var entradas: Array[bool] = [a, b]
	var saida := PortaLogica.avaliar(tipo, entradas)
	draw_set_transform(centro)
	SimboloPorta.desenhar(self, tipo, entradas, saida)
	draw_set_transform(Vector2.ZERO)
	# A entrada A fica embaixo e a B em cima.
	_texto(centro + Vector2(-28, -2), str(int(b)), laranja if b else cinza)
	_texto(centro + Vector2(-28, 9), str(int(a)), laranja if a else cinza)
	_texto(centro + Vector2(24, 3), str(int(saida)), laranja if saida else cinza)

	# As quatro combinações de A e B.
	var tabela := origem + Vector2(8, 36)
	var saidas := PortaLogica.tabela_verdade(tipo)
	_texto(tabela, "A", cinza)
	_texto(tabela + Vector2(0, 9), "B", cinza)
	_texto(tabela + Vector2(0, 18), "S", cinza)
	for linha in 4:
		var x := 16 + linha * 12
		_texto(tabela + Vector2(x, 0), str(linha >> 1), Paleta.TEXTO_FORTE)
		_texto(tabela + Vector2(x, 9), str(linha & 1), Paleta.TEXTO_FORTE)
		_texto(tabela + Vector2(x, 18), "1" if saidas[linha] else "0", laranja if saidas[linha] else cinza)


func _largura(texto: String) -> float:
	return Paleta.FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE).x


func _texto(posicao: Vector2, texto: String, cor: Color) -> void:
	draw_string(Paleta.FONTE, posicao, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, cor)
