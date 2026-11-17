class_name PecaPorta
extends Node2D
## Uma porta lógica perdida na sala: o símbolo dela, aceso, flutua em cima de
## um pedestal, com o nome embaixo. O símbolo tem luz própria, então aparece
## mesmo numa sala escura.

@export var tipo: PortaLogica.Tipo = PortaLogica.Tipo.NOT

## Altura do símbolo acima do chão e quanto ele sobe e desce.
const ALTURA := 34.0
const BALANCO := 2.0
## Tamanho do símbolo em relação ao desenho normal das portas.
const ESCALA := 0.75

var _tempo := 0.0
## O símbolo fica num nó à parte, que não escurece com a sala.
var _simbolo := Node2D.new()


func _ready() -> void:
	var sem_sombra := CanvasItemMaterial.new()
	sem_sombra.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_simbolo.material = sem_sombra
	_simbolo.draw.connect(_desenhar_simbolo)
	add_child(_simbolo)


func _process(delta: float) -> void:
	_tempo += delta
	_simbolo.queue_redraw()


## Tira a peça da sala quando o BIT a encontra.
func coletar() -> void:
	queue_free()


func _draw() -> void:
	Iso.desenhar_mancha(self, Vector2.ZERO, 11.0, Paleta.SOMBRA)
	Iso.desenhar_bloco(self, Rect2(-7, -7, 14, 14), 8.0, Paleta.METAL, Paleta.METAL_ESCURO, Paleta.BLOCO_DIREITA)


func _desenhar_simbolo() -> void:
	# O brilho no topo do pedestal, aceso pela porta.
	Iso.desenhar_mancha(_simbolo, Vector2(0, -8), 7.0, Color(Paleta.LIGADO, 0.35))

	var centro := Vector2(0, -ALTURA + roundf(sin(_tempo * 3.0) * BALANCO))
	var pulso := 0.5 + 0.5 * sin(_tempo * 4.0)
	_simbolo.draw_circle(centro, 20.0, Color(Paleta.LUZ, 0.06 + 0.04 * pulso))
	_simbolo.draw_circle(centro, 13.0, Color(Paleta.LUZ, 0.10 + 0.05 * pulso))

	# O símbolo com todos os fios acesos.
	var entradas: Array[bool] = []
	for i in PortaLogica.quantas_entradas(tipo):
		entradas.append(true)
	_simbolo.draw_set_transform(centro, 0.0, Vector2.ONE * ESCALA)
	SimboloPorta.desenhar(_simbolo, tipo, entradas, true)
	_simbolo.draw_set_transform(Vector2.ZERO)

	var nome := PortaLogica.nome(tipo)
	_simbolo.draw_string(Paleta.FONTE_NEGRITO, centro + Vector2(-30, 18), nome, HORIZONTAL_ALIGNMENT_CENTER, 60, Paleta.TAMANHO_FONTE, Paleta.AMARELO)
