class_name ComponentePorta
extends ComponenteLogico
## Uma porta lógica no chão da sala: um bloco com o símbolo da porta em cima.
## Fica laranja quando a saída é 1.

const ALTURA := 6.0
## Tamanho do bloco no chão.
const BASE := Rect2(-14, -20, 28, 40)
## Gira o símbolo para o sinal correr em direção ao fundo da sala.
const ORIENTACAO := Transform2D(Vector2(0, -1), Vector2(1, 0), Vector2.ZERO)

var tipo: PortaLogica.Tipo


func _init(tipo_da_porta := PortaLogica.Tipo.NOT) -> void:
	tipo = tipo_da_porta
	entradas.resize(PortaLogica.quantas_entradas(tipo))


func ponto_saida() -> Vector2:
	return ORIENTACAO * Vector2(SimboloPorta.PINO, 0)


func ponto_entrada(indice: int) -> Vector2:
	return ORIENTACAO * SimboloPorta.pino_entrada(entradas.size(), indice)


func _calcular_saida() -> bool:
	return PortaLogica.avaliar(tipo, entradas)


func _draw() -> void:
	if saida:
		Iso.desenhar_mancha(self, Vector2.ZERO, 40.0, Color(Paleta.LIGADO, 0.06))
		Iso.desenhar_mancha(self, Vector2.ZERO, 30.0, Color(Paleta.LIGADO, 0.08))
	var topo := Paleta.CORPO_PORTA_ACESA if saida else Paleta.CORPO_PORTA
	Iso.desenhar_bloco(self, BASE, ALTURA, topo, Paleta.BLOCO_ESQUERDA, Paleta.BLOCO_DIREITA)

	# O símbolo vai deitado em cima do bloco.
	draw_set_transform_matrix(Transform2D(Iso.BASE.x, Iso.BASE.y, Vector2(0, -ALTURA)) * ORIENTACAO)
	SimboloPorta.desenhar(self, tipo, entradas, saida)
	draw_set_transform(Vector2.ZERO)

	var nome := PortaLogica.nome(tipo)
	var cor_texto := Paleta.LIGADO if saida else Paleta.TEXTO
	draw_string(Paleta.FONTE, Vector2(-30, -ALTURA - 26), nome, HORIZONTAL_ALIGNMENT_CENTER, 60, Paleta.TAMANHO_FONTE, cor_texto)
