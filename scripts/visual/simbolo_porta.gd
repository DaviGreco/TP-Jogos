class_name SimboloPorta
extends RefCounted
## Desenha o símbolo de cada porta lógica, como nos livros de eletrônica.
## O símbolo fica deitado da esquerda para a direita: as entradas ficam em
## x = -20 e a saída em x = 20.

const PINO := 20.0


## Onde fica uma entrada. Com duas entradas, a A fica embaixo e a B em cima.
static func pino_entrada(quantidade: int, indice: int) -> Vector2:
	if quantidade == 1:
		return Vector2(-PINO, 0)
	return Vector2(-PINO, 5.0 if indice == 0 else -5.0)


## Desenha o símbolo. Os fios das entradas e da saída ficam laranja quando
## valem 1.
static func desenhar(item: CanvasItem, tipo: PortaLogica.Tipo, entradas: Array[bool], saida: bool) -> void:
	var cor := Paleta.LIGADO if saida else Paleta.DESLIGADO
	var corpo := Paleta.CORPO_PORTA_ACESA if saida else Paleta.CORPO_PORTA
	for i in entradas.size():
		var pino := pino_entrada(entradas.size(), i)
		var fim := Vector2(_borda_traseira(tipo, pino.y), pino.y)
		var cor_entrada := Paleta.LIGADO if entradas[i] else Paleta.DESLIGADO
		var bolinha := (tipo == PortaLogica.Tipo.IMPLY and i == 0) or (tipo == PortaLogica.Tipo.NIMPLY and i == 1)
		if bolinha:
			fim.x -= 7.0
		item.draw_line(pino, fim, cor_entrada, 2.0)
		if bolinha:
			_bolinha(item, fim + Vector2(3.5, 0), cor_entrada)
	item.draw_line(Vector2(_ponta(tipo) + (7.0 if _inverte(tipo) else 0.0), 0), Vector2(PINO, 0), cor, 2.0)

	var contorno := _contorno(tipo)
	item.draw_colored_polygon(contorno, corpo)
	contorno.append(contorno[0])
	item.draw_polyline(contorno, cor, 2.0)
	if tipo in [PortaLogica.Tipo.XOR, PortaLogica.Tipo.XNOR]:
		item.draw_polyline(_curva(Vector2(-16, -10), Vector2(-10, 0), Vector2(-16, 10)), cor, 2.0)
	if _inverte(tipo):
		_bolinha(item, Vector2(_ponta(tipo) + 3.5, 0), cor)


static func _inverte(tipo: PortaLogica.Tipo) -> bool:
	return tipo in [PortaLogica.Tipo.NOT, PortaLogica.Tipo.NAND, PortaLogica.Tipo.NOR, PortaLogica.Tipo.XNOR]


static func _formato(tipo: PortaLogica.Tipo) -> String:
	match tipo:
		PortaLogica.Tipo.NOT:
			return "triangulo"
		PortaLogica.Tipo.AND, PortaLogica.Tipo.NAND, PortaLogica.Tipo.NIMPLY:
			return "d"
	return "escudo"


static func _ponta(tipo: PortaLogica.Tipo) -> float:
	match _formato(tipo):
		"triangulo":
			return 8.0
		"d":
			return 11.0
	return 12.0


## Onde o fio de entrada encontra o corpo da porta, na altura y.
static func _borda_traseira(tipo: PortaLogica.Tipo, y: float) -> float:
	match _formato(tipo):
		"triangulo":
			return -10.0
		"d":
			return -11.0
	var t := (y + 10.0) / 20.0
	var recuo := 12.0 * t * (1.0 - t)
	if tipo in [PortaLogica.Tipo.XOR, PortaLogica.Tipo.XNOR]:
		return -16.0 + recuo
	return -12.0 + recuo


static func _contorno(tipo: PortaLogica.Tipo) -> PackedVector2Array:
	match _formato(tipo):
		"triangulo":
			return PackedVector2Array([Vector2(-10, -9), Vector2(8, 0), Vector2(-10, 9)])
		"d":
			var pontos := PackedVector2Array([Vector2(-11, -10)])
			for grau in range(-90, 91, 15):
				pontos.append(Vector2(1, 0) + Vector2.from_angle(deg_to_rad(grau)) * 10.0)
			pontos.append(Vector2(-11, 10))
			return pontos
	var cima := _curva(Vector2(-12, -10), Vector2(2, -10), Vector2(12, 0))
	var baixo := _curva(Vector2(12, 0), Vector2(2, 10), Vector2(-12, 10))
	var costas := _curva(Vector2(-12, 10), Vector2(-6, 0), Vector2(-12, -10))
	baixo.remove_at(0)
	costas.remove_at(0)
	costas.remove_at(costas.size() - 1)
	return cima + baixo + costas


static func _curva(inicio: Vector2, controle: Vector2, fim: Vector2) -> PackedVector2Array:
	var pontos := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		pontos.append(inicio.lerp(controle, t).lerp(controle.lerp(fim, t), t))
	return pontos


static func _bolinha(item: CanvasItem, centro: Vector2, cor: Color) -> void:
	item.draw_circle(centro, 3.5, cor)
	item.draw_circle(centro, 1.5, Paleta.CORPO_PORTA)
