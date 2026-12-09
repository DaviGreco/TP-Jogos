class_name PainelCircuito
extends Control
## A tela do circuito da porta de saída. À esquerda ficam as fontes, no meio
## os encaixes e à direita a porta, que só abre com 1. Embaixo ficam as portas
## lógicas que o BIT já aprendeu: o jogador escolhe uma e coloca num encaixe.
##
## Teclado: A/D escolhem, W/S trocam entre as portas e os encaixes, E coloca
## ou tira a porta e Esc fecha. Também dá para usar o mouse.
##
## No modo leitura (mostrar_circuito), o painel só mostra um circuito pronto,
## como o de uma grade, com os valores atuais; E ou Esc fecha.
##
## Um encaixe pode vir com uma porta fixa, que não sai do circuito. O painel
## também pode exigir uma porta: aí a porta só abre se receber 1 e o circuito
## usar essa porta em algum encaixe.

## A porta recebeu 1.
signal resolvido
## O jogador fechou o painel com Esc.
signal fechado

const CAIXA := Rect2(6, 4, 468, 262)
## Onde ficam as fontes, os encaixes e a porta. Embaixo dela passam os fios que
## pulam colunas, e mais embaixo vêm o aviso e as portas disponíveis.
const AREA_CIRCUITO := Rect2(24, 36, 432, 120)
## A altura da primeira barra embaixo do circuito e a distância entre as barras.
const PRIMEIRA_BARRA := 162.0
const ESPACO_BARRA := 5.0
## Folga entre as faixas dos fios e as caixas de cada lado do vão.
const FOLGA_FAIXA := 7.0
const Y_AVISO := 188.0
const Y_PORTAS := 198.0
const TAMANHO_FONTE := Vector2(32, 24)
const TAMANHO_ENCAIXE := Vector2(48, 36)
const TAMANHO_PORTA := Vector2(26, 40)
const TAMANHO_CARTAO := Vector2(52, 40)
const TEMPO_RESULTADO := 1.2

var _fontes: Array[bool] = []
## Cada encaixe guarda o que entra nele, a porta colocada (-1 se vazio) e se
## ela é fixa.
var _encaixes: Array[Dictionary] = []
var _saida := ""
var _disponiveis: Array[int] = []
## true quando a seleção está nas portas; false quando está nos encaixes.
var _nas_portas := true
var _porta_escolhida := 0
var _encaixe_marcado := 0
var _aviso := ""
var _resolvido := false
## No modo leitura, o circuito já vem com as portas e não dá para mexer.
var _leitura := false
var _titulo := "CIRCUITO DA PORTA"
## O que recebe o sinal no fim do circuito: "PORTA" ou "GRADE".
var _nome_saida := "PORTA"
## Os nomes das fontes, como as alavancas "A" e "B". Vazio mostra "FONTE".
var _nomes_fontes: Array[String] = []
## O que aparece em cima das fontes com nome, como "ALAVANCAS" ou "PLACAS".
var _rotulo_fontes := "ALAVANCAS"
## A porta que o circuito precisa usar para a porta abrir, ou -1.
var _obrigatoria := -1
## Os fios já traçados: de onde vem o sinal ("f0", "e1"...) e os pontos de cada
## um. O traçado só depende das ligações, então é feito ao montar o circuito.
var _rotas: Array[Dictionary] = []
## Nomes trocados que a M.I.L.E.N.E pôs nas portas: tipo -> nome falso.
var _nomes_falsos: Dictionary = {}


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP


## Monta o circuito. "fontes" tem o valor de cada fonte. Para cada encaixe,
## "encaixes" diz o que entra nele: "f0" é a fonte 0 e "e1" é a saída do
## encaixe 1. Um encaixe com porta fixa vem como {"entradas": [...], "tipo":
## PortaLogica.Tipo.AND}. "saida" é o que chega na porta. Com "obrigatoria", a
## porta só abre se o circuito usar essa porta.
## Na Sala 01 (fonte 0, um encaixe, porta): configurar([false], [["f0"]], "e0")
func configurar(fontes: Array[bool], encaixes: Array, saida: String, obrigatoria := -1) -> void:
	_leitura = false
	_resolvido = false
	_aviso = ""
	_titulo = "CIRCUITO DA PORTA"
	_nome_saida = "PORTA"
	_nomes_fontes = []
	_nomes_falsos = {}
	_obrigatoria = obrigatoria
	_fontes = fontes
	_encaixes.clear()
	for encaixe in encaixes:
		if encaixe is Dictionary:
			_encaixes.append({"entradas": encaixe["entradas"], "tipo": encaixe["tipo"], "fixa": true})
		else:
			_encaixes.append({"entradas": encaixe, "tipo": -1, "fixa": false})
	_saida = saida
	# A seleção começa no primeiro encaixe que aceita porta.
	_encaixe_marcado = maxi(_encaixes.find_custom(func(e: Dictionary) -> bool: return not e["fixa"]), 0)
	_rotear()


## Abre o painel só para mostrar um circuito pronto. Cada item de "encaixes"
## tem "entradas" e "tipo"; "nomes" dá o nome de cada fonte e "rotulo_fontes",
## o que elas são.
func mostrar_circuito(titulo: String, nomes: Array[String], fontes: Array[bool], encaixes: Array, saida: String, nome_saida := "GRADE", rotulo_fontes := "ALAVANCAS") -> void:
	_leitura = true
	_titulo = titulo
	_nome_saida = nome_saida
	_nomes_fontes = nomes
	_rotulo_fontes = rotulo_fontes
	_obrigatoria = -1
	_fontes = fontes
	_encaixes.clear()
	for encaixe: Dictionary in encaixes:
		_encaixes.append({"entradas": encaixe["entradas"], "tipo": encaixe["tipo"], "fixa": false})
	_saida = saida
	_rotear()
	_disponiveis.clear()
	_nas_portas = false
	_encaixe_marcado = -1
	_aviso = ""
	_resolvido = false
	visible = true
	queue_redraw()


## Abre o painel com as portas lógicas que o BIT tem.
func abrir(disponiveis: Array) -> void:
	_disponiveis.assign(disponiveis)
	_nas_portas = not _disponiveis.is_empty()
	_porta_escolhida = 0
	_aviso = "" if _nas_portas else "Nenhuma porta lógica ainda. Procure pela sala."
	visible = true
	queue_redraw()


## Troca os nomes das portas no painel (tipo -> nome falso). Os símbolos
## continuam mostrando a porta de verdade.
func disfarcar(nomes: Dictionary) -> void:
	_nomes_falsos = nomes
	queue_redraw()


## O nome que aparece para a porta: o falso, se a M.I.L.E.N.E trocou.
func _nome(tipo: int) -> String:
	return _nomes_falsos.get(tipo, PortaLogica.nome(tipo as PortaLogica.Tipo))


## A porta que está no encaixe, ou -1 se ele estiver vazio.
func porta_no_encaixe(indice: int) -> int:
	return _encaixes[indice]["tipo"]


## O valor que sai de "f0", "e1"...: 1, 0, ou -1 se falta porta em algum
## encaixe do caminho.
func valor(ref: String) -> int:
	return calcular(_fontes, _encaixes, ref)


## O valor que sai de "f0", "e1"... num circuito qualquer: 1, 0, ou -1 se falta
## porta em algum encaixe do caminho. Cada encaixe tem "entradas" e "tipo"
## (-1 se vazio). As fases usam isto para os circuitos do cenário também.
static func calcular(fontes: Array[bool], encaixes: Array, ref: String) -> int:
	var indice := int(ref.substr(1))
	if ref.begins_with("f"):
		return int(fontes[indice])
	var encaixe: Dictionary = encaixes[indice]
	if encaixe["tipo"] < 0:
		return -1
	var entradas: Array[bool] = []
	for entrada: String in encaixe["entradas"]:
		var v := calcular(fontes, encaixes, entrada)
		if v < 0:
			return -1
		entradas.append(v == 1)
	return int(PortaLogica.avaliar(encaixe["tipo"], entradas))


#region Interação

func _unhandled_input(evento: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()
	if _resolvido:
		return
	if _leitura:
		if evento.is_action_pressed("voltar") or _apertou(evento, "ui_accept", "interagir"):
			visible = false
			fechado.emit()
		return
	if evento.is_action_pressed("voltar"):
		visible = false
		fechado.emit()
	elif _apertou(evento, "ui_left", "mover_esquerda"):
		_mover(-1)
	elif _apertou(evento, "ui_right", "mover_direita"):
		_mover(1)
	elif _apertou(evento, "ui_up", "mover_cima"):
		_nas_portas = false
	elif _apertou(evento, "ui_down", "mover_baixo"):
		_nas_portas = not _disponiveis.is_empty()
	elif _apertou(evento, "ui_accept", "interagir"):
		if _nas_portas:
			_colocar(_disponiveis[_porta_escolhida] as PortaLogica.Tipo, _encaixe_marcado)
		else:
			_tirar(_encaixe_marcado)
	queue_redraw()


func _gui_input(evento: InputEvent) -> void:
	if _resolvido or _leitura or not (evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT):
		return
	accept_event()
	var ponto: Vector2 = evento.position
	for k in _disponiveis.size():
		if _retangulo_cartao(k).has_point(ponto):
			_nas_portas = true
			_porta_escolhida = k
			_colocar(_disponiveis[k] as PortaLogica.Tipo, _encaixe_marcado)
	var encaixes := _retangulos_encaixes()
	for i in encaixes.size():
		if encaixes[i].has_point(ponto):
			if _encaixes[i]["fixa"]:
				_aviso = "Esta %s é fixa: não sai do circuito." % _nome(porta_no_encaixe(i))
				break
			if i == _encaixe_marcado and porta_no_encaixe(i) >= 0:
				_tirar(i)
			_encaixe_marcado = i
			_nas_portas = false
	queue_redraw()


func _apertou(evento: InputEvent, acao_menu: StringName, acao_jogo: StringName) -> bool:
	return evento.is_action_pressed(acao_menu) or evento.is_action_pressed(acao_jogo)


func _mover(passo: int) -> void:
	if _nas_portas and not _disponiveis.is_empty():
		_porta_escolhida = posmod(_porta_escolhida + passo, _disponiveis.size())
	elif not _nas_portas:
		# Pula os encaixes com porta fixa.
		var i := _encaixe_marcado
		for _k in _encaixes.size():
			i = posmod(i + passo, _encaixes.size())
			if not _encaixes[i]["fixa"]:
				break
		_encaixe_marcado = i


func _colocar(tipo: PortaLogica.Tipo, indice: int) -> void:
	if _encaixes[indice]["fixa"]:
		return
	var quantidade: int = _encaixes[indice]["entradas"].size()
	if quantidade != PortaLogica.quantas_entradas(tipo):
		_aviso = "A %s não cabe aqui: este encaixe tem %d entrada(s)." % [_nome(tipo), quantidade]
		return
	_encaixes[indice]["tipo"] = tipo
	_aviso = ""
	match valor(_saida):
		1:
			if not _usa_obrigatoria():
				_aviso = "A porta recebeu 1, mas o circuito precisa usar %s." % _texto_obrigatoria()
				return
			_resolvido = true
			_aviso = "A porta recebeu 1!"
			get_tree().create_timer(TEMPO_RESULTADO).timeout.connect(_terminar)
		0:
			_aviso = "A porta recebeu 0. Tente outra porta."


## Se o circuito usa a porta exigida (ou se nenhuma é exigida).
func _usa_obrigatoria() -> bool:
	if _obrigatoria < 0:
		return true
	return _encaixes.any(func(e: Dictionary) -> bool: return e["tipo"] == _obrigatoria)


## Como o painel chama a porta exigida. Com os nomes trocados, o nome mentiria:
## aí ele aponta para o símbolo no alto.
func _texto_obrigatoria() -> String:
	if _nomes_falsos.is_empty():
		return "a " + _nome(_obrigatoria)
	return "a porta do símbolo no alto"


func _tirar(indice: int) -> void:
	if _encaixes[indice]["fixa"]:
		return
	_encaixes[indice]["tipo"] = -1
	_aviso = ""


func _terminar() -> void:
	visible = false
	resolvido.emit()

#endregion


#region Montagem do desenho

## Em que coluna o encaixe fica: quanto mais longe das fontes, mais à direita.
func _profundidade(indice: int) -> int:
	var profundidade := 1
	for entrada: String in _encaixes[indice]["entradas"]:
		if entrada.begins_with("e"):
			profundidade = maxi(profundidade, _profundidade(int(entrada.substr(1))) + 1)
	return profundidade


## A coluna dos encaixes mais à direita. A porta fica na seguinte.
func _maior_profundidade() -> int:
	var maior := 0
	for i in _encaixes.size():
		maior = maxi(maior, _profundidade(i))
	return maior


func _x_da_coluna(coluna: int) -> float:
	var inicio := AREA_CIRCUITO.position.x + TAMANHO_FONTE.x / 2.0
	var fim := AREA_CIRCUITO.end.x - TAMANHO_PORTA.x / 2.0
	return roundf(inicio + (fim - inicio) * coluna / (_maior_profundidade() + 1))


## Cada item da coluna fica no meio de uma faixa igual da área, para dois
## encaixes na mesma coluna não se encostarem.
func _y_na_coluna(posicao: int, quantidade: int) -> float:
	return roundf(AREA_CIRCUITO.position.y + AREA_CIRCUITO.size.y * (posicao + 0.5) / quantidade)


func _centro_fonte(indice: int) -> Vector2:
	return Vector2(_x_da_coluna(0), _y_na_coluna(indice, _fontes.size()))


func _centro_encaixe(indice: int) -> Vector2:
	var coluna := _profundidade(indice)
	var na_coluna := []
	for i in _encaixes.size():
		if _profundidade(i) == coluna:
			na_coluna.append(i)
	return Vector2(_x_da_coluna(coluna), _y_na_coluna(na_coluna.find(indice), na_coluna.size()))


func _centro_porta() -> Vector2:
	return Vector2(AREA_CIRCUITO.end.x - TAMANHO_PORTA.x / 2.0, _y_na_coluna(0, 1))


func _retangulos_encaixes() -> Array[Rect2]:
	var retangulos: Array[Rect2] = []
	for i in _encaixes.size():
		retangulos.append(Rect2(_centro_encaixe(i) - TAMANHO_ENCAIXE / 2.0, TAMANHO_ENCAIXE))
	return retangulos


## Com muitas portas, os cartões ficam mais estreitos para caber na linha.
func _retangulo_cartao(indice: int) -> Rect2:
	var quantidade := maxi(_disponiveis.size(), 1)
	var largura := minf(TAMANHO_CARTAO.x, floorf((CAIXA.size.x - 32.0 - 4.0 * (quantidade - 1)) / quantidade))
	var passo := largura + (8.0 if largura >= TAMANHO_CARTAO.x else 4.0)
	return Rect2(Vector2(CAIXA.position.x + 16 + indice * passo, Y_PORTAS + 4), Vector2(largura, TAMANHO_CARTAO.y))


## De onde sai o sinal de "f0", "e1"... na tela.
func _pino_saida(ref: String) -> Vector2:
	var indice := int(ref.substr(1))
	if ref.begins_with("f"):
		return _centro_fonte(indice) + Vector2(TAMANHO_FONTE.x / 2.0, 0)
	return _centro_encaixe(indice) + Vector2(TAMANHO_ENCAIXE.x / 2.0, 0)


## Em que coluna fica "f0", "e1"...: as fontes ficam na coluna 0.
func _coluna(ref: String) -> int:
	return 0 if ref.begins_with("f") else _profundidade(int(ref.substr(1)))

#endregion


#region Traçado dos fios

## Traça todos os fios em ângulo reto. Cada fio que muda de altura num vão
## entre colunas ganha uma faixa vertical só dele, e a ordem das faixas é a que
## cruza menos fios. Um fio que pula colunas desce até uma barra embaixo do
## circuito, para não passar por trás dos encaixes nem dos nomes deles.
func _rotear() -> void:
	_rotas.clear()
	var ligacoes: Array[Dictionary] = []
	for i in _encaixes.size():
		var entradas: Array = _encaixes[i]["entradas"]
		for j in entradas.size():
			var chegada := _centro_encaixe(i) + Vector2(-TAMANHO_ENCAIXE.x / 2.0, SimboloPorta.pino_entrada(entradas.size(), j).y)
			ligacoes.append(_ligacao(entradas[j], chegada, _profundidade(i)))
	ligacoes.append(_ligacao(_saida, _centro_porta() - Vector2(TAMANHO_PORTA.x / 2.0, 0), _maior_profundidade() + 1))

	# O fio mais comprido fica na barra mais de baixo: assim os mais curtos,
	# por dentro, não cruzam com ele.
	var longas := ligacoes.filter(func(l: Dictionary) -> bool: return l["c1"] - l["c0"] > 1)
	longas.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["c1"] - a["c0"] < b["c1"] - b["c0"])
	for k in longas.size():
		longas[k]["barra"] = PRIMEIRA_BARRA + ESPACO_BARRA * k

	# Os pedaços de fio em cada vão: coluna à esquerda do vão -> pedaços.
	var vaos := {}
	for l in ligacoes:
		var de: Vector2 = l["de"]
		var ate: Vector2 = l["ate"]
		if l.has("barra"):
			_juntar_trecho(vaos, l["c0"], l, de.y, l["barra"], "x0")
			_juntar_trecho(vaos, l["c1"] - 1, l, l["barra"], ate.y, "x1")
		else:
			_juntar_trecho(vaos, l["c0"], l, de.y, ate.y, "x0")
	for coluna: int in vaos:
		_distribuir_faixas(coluna, vaos[coluna])

	for l in ligacoes:
		var de: Vector2 = l["de"]
		var ate: Vector2 = l["ate"]
		var pontos := PackedVector2Array([de])
		if l.has("barra"):
			pontos.append_array([Vector2(l["x0"], de.y), Vector2(l["x0"], l["barra"]), Vector2(l["x1"], l["barra"]), Vector2(l["x1"], ate.y)])
		elif de.y != ate.y:
			pontos.append_array([Vector2(l["x0"], de.y), Vector2(l["x0"], ate.y)])
		pontos.append(ate)
		_rotas.append({"ref": l["ref"], "pontos": pontos})


func _ligacao(ref: String, ate: Vector2, coluna: int) -> Dictionary:
	return {"ref": ref, "de": _pino_saida(ref), "ate": ate, "c0": _coluna(ref), "c1": coluna}


## Um pedaço de fio num vão: entra pela esquerda na altura "y_in" e sai pela
## direita na altura "y_out". A faixa escolhida vai para ligacao[chave].
func _juntar_trecho(vaos: Dictionary, coluna: int, ligacao: Dictionary, y_in: float, y_out: float, chave: String) -> void:
	if not vaos.has(coluna):
		vaos[coluna] = []
	vaos[coluna].append({"ligacao": ligacao, "ref": ligacao["ref"], "y_in": y_in, "y_out": y_out, "chave": chave, "x": 0.0})


## Espalha as faixas dos fios que mudam de altura pelo vão e testa todas as
## ordens, ficando com a que tem menos cruzamentos.
func _distribuir_faixas(coluna: int, trechos: Array) -> void:
	var esquerda := _x_da_coluna(coluna) + (TAMANHO_FONTE.x if coluna == 0 else TAMANHO_ENCAIXE.x) / 2.0
	var proxima := coluna + 1
	var direita := _x_da_coluna(proxima) - (TAMANHO_PORTA.x if proxima > _maior_profundidade() else TAMANHO_ENCAIXE.x) / 2.0
	var curvos := trechos.filter(func(t: Dictionary) -> bool: return t["y_in"] != t["y_out"])
	for t: Dictionary in trechos:
		t["x"] = direita  # um fio reto atravessa o vão inteiro
	var faixas: Array[float] = []
	for k in curvos.size():
		faixas.append(roundf(esquerda + FOLGA_FAIXA + (direita - esquerda - 2.0 * FOLGA_FAIXA) * (k + 0.5) / curvos.size()))
	var melhor: Array = []
	var menor := INF
	for ordem: Array in _permutacoes(curvos.size()):
		for k in ordem.size():
			curvos[ordem[k]]["x"] = faixas[k]
		var custo := _custo_vao(trechos, esquerda, direita)
		if custo < menor:
			menor = custo
			melhor = ordem
	for k in melhor.size():
		curvos[melhor[k]]["x"] = faixas[k]
	for t: Dictionary in trechos:
		t["ligacao"][t["chave"]] = t["x"]


## Quantos cruzamentos há entre fios de sinais diferentes no vão. Dois fios
## deitados um em cima do outro contam muito mais: um esconderia o outro.
func _custo_vao(trechos: Array, esquerda: float, direita: float) -> float:
	var custo := 0.0
	for a: Dictionary in trechos:
		var deitados_a := [[a["y_in"], esquerda, a["x"]], [a["y_out"], a["x"], direita]]
		for b: Dictionary in trechos:
			if a == b or a["ref"] == b["ref"]:
				continue
			var y1: float = minf(b["y_in"], b["y_out"])
			var y2: float = maxf(b["y_in"], b["y_out"])
			var deitados_b := [[b["y_in"], esquerda, b["x"]], [b["y_out"], b["x"], direita]]
			for h: Array in deitados_a:
				# O pedaço deitado de "a" cruza o pedaço em pé de "b".
				if h[1] < b["x"] and b["x"] < h[2] and y1 < h[0] and h[0] < y2:
					custo += 1.0
				for g: Array in deitados_b:
					if is_equal_approx(h[0], g[0]) and minf(h[2], g[2]) - maxf(h[1], g[1]) > 0.5:
						custo += 10.0
	return custo


## Todas as ordens de 0..n-1.
func _permutacoes(n: int) -> Array:
	if n == 0:
		return [[]]
	var resultado := []
	for menor: Array in _permutacoes(n - 1):
		for k in n:
			var ordem := menor.duplicate()
			ordem.insert(k, n - 1)
			resultado.append(ordem)
	return resultado

#endregion


#region Desenho

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.85))
	draw_rect(CAIXA, Paleta.CORPO_PORTA)
	draw_rect(CAIXA.grow(-0.5), Paleta.LIGADO, false, 1.0)
	_texto(CAIXA.position + Vector2(16, 18), _titulo, Paleta.LIGADO)
	_desenhar_lembrete()

	_desenhar_fios()
	for i in _fontes.size():
		_desenhar_fonte(i)
	for i in _encaixes.size():
		_desenhar_encaixe(i)
	_desenhar_porta()

	if _aviso:
		var cor := Paleta.LIGADO if _resolvido else Paleta.TEXTO_FORTE
		_texto(Vector2(roundf(CAIXA.get_center().x - _largura(_aviso) / 2.0), Y_AVISO), _aviso, cor)

	var ajuda := "E ou Esc: fechar"
	if not _leitura:
		_texto(Vector2(CAIXA.position.x + 16, Y_PORTAS), "PORTAS DISPONÍVEIS", Paleta.TEXTO)
		for k in _disponiveis.size():
			_desenhar_cartao(k)
		ajuda = "A/D: escolher   W/S: trocar   E: colocar/tirar   Esc: sair"
	_texto(Vector2(roundf(CAIXA.get_center().x - _largura(ajuda) / 2.0), CAIXA.end.y - 8), ajuda, Paleta.TEXTO)


## No alto, à direita: quando a porta abre e, se houver, a porta que o
## circuito precisa usar. Com os nomes trocados, mostra o símbolo dela.
func _desenhar_lembrete() -> void:
	var y := CAIXA.position.y + 18
	var x := CAIXA.end.x - 16
	if _obrigatoria < 0:
		var lembrete := "A %s só abre com 1" % _nome_saida.to_lower()
		_texto(Vector2(x - _largura(lembrete), y), lembrete, Paleta.TEXTO)
		return
	var fim := " · só abre com 1"
	x -= _largura(fim)
	_texto(Vector2(x, y), fim, Paleta.TEXTO)
	if _nomes_falsos.is_empty():
		var exigida := "Use a " + _nome(_obrigatoria)
		_texto(Vector2(x - _largura(exigida), y), exigida, Paleta.LIGADO)
		return
	var entradas: Array[bool] = []
	entradas.resize(PortaLogica.quantas_entradas(_obrigatoria as PortaLogica.Tipo))
	draw_set_transform(Vector2(x - 14, y - 4), 0.0, Vector2(0.5, 0.5))
	SimboloPorta.desenhar(self, _obrigatoria as PortaLogica.Tipo, entradas, true)
	draw_set_transform(Vector2.ZERO)
	_texto(Vector2(x - 28 - _largura("Use "), y), "Use ", Paleta.LIGADO)


func _desenhar_fios() -> void:
	# Onde cada sinal deixa de seguir reto: um fio que se separa antes disso
	# ganha um ponto na emenda.
	var alcance := {}
	for rota in _rotas:
		var pontos: PackedVector2Array = rota["pontos"]
		alcance[rota["ref"]] = maxf(alcance.get(rota["ref"], 0.0), pontos[1].x)
	for rota in _rotas:
		var pontos: PackedVector2Array = rota["pontos"]
		var sinal := valor(rota["ref"])
		var cor := Paleta.LIGADO if sinal == 1 else Paleta.DESLIGADO
		draw_polyline(pontos, cor, 2.0)
		if pontos.size() > 2 and pontos[1].x < alcance[rota["ref"]]:
			draw_rect(Rect2(pontos[1] - Vector2(2, 2), Vector2(4, 4)), cor)
	# O valor de cada sinal vai uma vez só, logo na saída dele.
	for ref: String in alcance:
		var sinal := valor(ref)
		var texto := "?" if sinal < 0 else str(sinal)
		_texto(_pino_saida(ref) + Vector2(2, -3), texto, Paleta.LIGADO if sinal == 1 else Paleta.TEXTO)


func _desenhar_fonte(indice: int) -> void:
	# Com três fontes ou mais, as caixas ficam mais baixas para caber.
	var tamanho := Vector2(TAMANHO_FONTE.x, minf(TAMANHO_FONTE.y, roundf(AREA_CIRCUITO.size.y / (_fontes.size() + 1)) - 4.0))
	var caixa := Rect2(_centro_fonte(indice) - tamanho / 2.0, tamanho)
	draw_rect(caixa, Paleta.SUBSOLO)
	draw_rect(caixa.grow(-0.5), Paleta.DESLIGADO, false, 1.0)
	var digito := "1" if _fontes[indice] else "0"
	var largura := Paleta.FONTE_NEGRITO.get_string_size(digito, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2).x
	draw_string(Paleta.FONTE_NEGRITO, Vector2(roundf(caixa.get_center().x - largura / 2.0), caixa.end.y - 4), digito,
		HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2, Paleta.LIGADO if _fontes[indice] else Paleta.TEXTO_FORTE)
	if not _nomes_fontes.is_empty():
		# Fontes com nome (alavancas ou placas): o nome vai à esquerda de cada uma.
		_texto(Vector2(caixa.position.x - 10, caixa.get_center().y + 3), _nomes_fontes[indice], Paleta.LIGADO if _fontes[indice] else Paleta.TEXTO)
		if indice == 0:
			_texto_centralizado(caixa.get_center().x, caixa.position.y - 4, _rotulo_fontes, Paleta.TEXTO)
	# Com várias fontes uma embaixo da outra, só a de cima leva o nome.
	elif indice == 0:
		_texto_centralizado(caixa.get_center().x, caixa.position.y - 4, "FONTE" if _fontes.size() == 1 else "FONTES", Paleta.TEXTO)


func _desenhar_encaixe(indice: int) -> void:
	var centro := _centro_encaixe(indice)
	var caixa := Rect2(centro - TAMANHO_ENCAIXE / 2.0, TAMANHO_ENCAIXE)
	var tipo := porta_no_encaixe(indice)
	var marcado := indice == _encaixe_marcado
	draw_rect(caixa, Paleta.SUBSOLO)
	if tipo < 0:
		# Encaixe vazio: borda tracejada e uma interrogação.
		var cor_borda := Paleta.LIGADO if marcado and not _nas_portas else (Paleta.TEXTO if marcado else Paleta.DESLIGADO)
		_tracejado(caixa.grow(-0.5), cor_borda)
		var largura := Paleta.FONTE_NEGRITO.get_string_size("?", HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2).x
		draw_string(Paleta.FONTE_NEGRITO, Vector2(roundf(centro.x - largura / 2.0), centro.y + 6), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE * 2, Paleta.TEXTO)
		_texto_centralizado(centro.x, caixa.end.y + 10, "ENCAIXE", Paleta.TEXTO)
		return

	var entradas: Array[bool] = []
	for entrada: String in _encaixes[indice]["entradas"]:
		entradas.append(valor(entrada) == 1)
	var saida := valor("e%d" % indice) == 1
	# Fios curtos da borda da caixa até o símbolo.
	for j in entradas.size():
		var y := centro.y + SimboloPorta.pino_entrada(entradas.size(), j).y
		draw_line(Vector2(caixa.position.x, y), Vector2(centro.x - SimboloPorta.PINO, y), Paleta.LIGADO if entradas[j] else Paleta.DESLIGADO, 2.0)
	draw_line(Vector2(centro.x + SimboloPorta.PINO, centro.y), Vector2(caixa.end.x, centro.y), Paleta.LIGADO if saida else Paleta.DESLIGADO, 2.0)
	draw_set_transform(centro)
	SimboloPorta.desenhar(self, tipo as PortaLogica.Tipo, entradas, saida)
	draw_set_transform(Vector2.ZERO)
	var cor_borda := Paleta.LIGADO if marcado and not _nas_portas else Paleta.DESLIGADO
	draw_rect(caixa.grow(-0.5), cor_borda, false, 1.0)
	if _encaixes[indice]["fixa"]:
		# Porta fixa: um parafuso em cada canto.
		for canto: Vector2 in [caixa.position, Vector2(caixa.end.x - 4, caixa.position.y), caixa.end - Vector2(4, 4), Vector2(caixa.position.x, caixa.end.y - 4)]:
			draw_rect(Rect2(canto + Vector2(1, 1), Vector2(2, 2)), Paleta.TEXTO)
	_texto_centralizado(centro.x, caixa.end.y + 10, _nome(tipo), Paleta.LIGADO if saida else Paleta.TEXTO)


func _desenhar_porta() -> void:
	# Sem a porta exigida no circuito, o 1 não abre a porta.
	var aberta := valor(_saida) == 1 and _usa_obrigatoria()
	var centro := _centro_porta()
	var moldura := Rect2(centro - TAMANHO_PORTA / 2.0, TAMANHO_PORTA)
	draw_rect(moldura, Paleta.LIGADO if aberta else Paleta.DESLIGADO)
	draw_rect(moldura.grow(-3), Paleta.LUZ if aberta else Paleta.SUBSOLO)
	_texto_centralizado(centro.x, moldura.position.y - 4, _nome_saida, Paleta.TEXTO)
	_texto_centralizado(centro.x, moldura.end.y + 10, "ABERTA" if aberta else "FECHADA", Paleta.LIGADO if aberta else Paleta.TEXTO)


func _desenhar_cartao(indice: int) -> void:
	var cartao := _retangulo_cartao(indice)
	var escolhido := _nas_portas and indice == _porta_escolhida
	draw_rect(cartao, Paleta.SUBSOLO)
	draw_rect(cartao.grow(-0.5), Paleta.LIGADO if escolhido else Paleta.DESLIGADO, false, 1.0)
	var tipo := _disponiveis[indice] as PortaLogica.Tipo
	var entradas: Array[bool] = []
	entradas.resize(PortaLogica.quantas_entradas(tipo))
	draw_set_transform(cartao.get_center() + Vector2(0, -5), 0.0, Vector2(0.8, 0.8))
	SimboloPorta.desenhar(self, tipo, entradas, escolhido)
	draw_set_transform(Vector2.ZERO)
	_texto_centralizado(cartao.get_center().x, cartao.end.y - 4, _nome(tipo), Paleta.LIGADO if escolhido else Paleta.TEXTO)


func _tracejado(retangulo: Rect2, cor: Color) -> void:
	var cantos := [retangulo.position, Vector2(retangulo.end.x, retangulo.position.y), retangulo.end, Vector2(retangulo.position.x, retangulo.end.y)]
	for i in 4:
		var de: Vector2 = cantos[i]
		var ate: Vector2 = cantos[(i + 1) % 4]
		var passos := int(de.distance_to(ate) / 4.0)
		for k in range(0, passos, 2):
			draw_line(de.lerp(ate, float(k) / passos), de.lerp(ate, float(k + 1) / passos), cor, 1.0)


func _largura(texto: String) -> float:
	return Paleta.FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE).x


func _texto(posicao: Vector2, texto: String, cor: Color) -> void:
	draw_string(Paleta.FONTE, posicao, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, Paleta.TAMANHO_FONTE, cor)


func _texto_centralizado(x: float, y: float, texto: String, cor: Color) -> void:
	_texto(Vector2(roundf(x - _largura(texto) / 2.0), y), texto, cor)

#endregion
