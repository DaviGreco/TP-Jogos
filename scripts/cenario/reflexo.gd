class_name Reflexo
extends Node2D
## O reflexo do BIT do outro lado do vidro. Ele repete cada passo do BIT,
## espelhado na linha x = "eixo" do chão, e pesa nas placas do lado dele.
## É só um reflexo: atravessa o que tiver no caminho e não cai em buraco.

var bit: Bit
## A linha do chão onde fica o vidro.
var eixo := 0.0

var _sprite := AnimatedSprite2D.new()
var _anterior := Vector2.ZERO
var _vista := "frente"


func _ready() -> void:
	add_to_group(PlacaPressao.GRUPO_PESOS)
	var original: AnimatedSprite2D = bit.get_node("Sprite")
	_sprite.sprite_frames = original.sprite_frames
	_sprite.offset = original.offset
	_sprite.modulate = Color(0.75, 0.95, 1.0, 0.5)
	add_child(_sprite)
	_seguir()
	_anterior = position
	_sprite.play(&"parado_frente")


func _physics_process(_delta: float) -> void:
	_seguir()
	var passo := position - _anterior
	_anterior = position
	_animar(passo)
	_sprite.position.y = -roundf(maxf(bit.altura, 0.0))
	# Quando o BIT cai num buraco, o reflexo some junto.
	visible = bit.altura > -8.0
	queue_redraw()


## O reflexo sempre pesa: até no meio do pulo do BIT, a placa dele continua
## apertada. Só deixa de pesar quando o BIT cai num buraco.
func no_chao() -> bool:
	return bit.altura > -8.0


func _seguir() -> void:
	var chao := Iso.para_mundo(bit.global_position)
	position = Iso.para_tela(Vector2(2.0 * eixo - chao.x, chao.y))


## Escolhe a animação pelo caminho que o reflexo andou na tela.
func _animar(passo: Vector2) -> void:
	if passo.length() > 0.1:
		if absf(passo.x) > absf(passo.y) + 0.1:
			_vista = "lado"
			_sprite.flip_h = passo.x < 0.0
		else:
			_vista = "frente" if passo.y > 0.0 else "costas"
			_sprite.flip_h = false
	var estado := "correndo_" if passo.length() > 0.3 else "parado_"
	_sprite.play(StringName(estado + _vista))


func _draw() -> void:
	if visible:
		Iso.desenhar_mancha(self, Vector2.ZERO, 9.0, Color(0.3, 0.6, 1.0, 0.25))
