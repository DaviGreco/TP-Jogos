class_name Bit
extends CharacterBody2D
## O BIT, o último 1 que sobrou. Anda com WASD, interage com E e pula com
## Espaço. No escuro, ele tem luz própria.

## O BIT pisou num buraco e começou a cair.
signal caiu

@export var velocidade := 85.0
@export var aceleracao := 900.0
## Até que distância o BIT alcança um objeto.
@export var alcance := 28.0
## Força do pulo e da gravidade.
@export var impulso_pulo := 150.0
@export var gravidade := 600.0
## Quanto o BIT afunda no buraco antes de voltar ao início da fase.
@export var fundo_da_queda := 120.0
## Quantos segundos o BIT fica sumido no fundo do buraco antes de voltar.
@export var espera_no_fundo := 0.5
## Velocidade com que o BIT escorrega para o meio do buraco ao cair.
@export var escorregar_no_buraco := 120.0
## Liga a luz em volta do BIT. Em salas acesas, fica desligada.
@export var ilumina := true:
	set(valor):
		ilumina = valor
		if is_node_ready():
			_aplicar_iluminacao()

## Quando false, o BIT fica parado (nas falas e no painel).
var habilitado := true
## A sala onde o BIT está, para saber onde há buracos.
var sala: SalaIso
## Altura do BIT no pulo. 0 é no chão.
var altura := 0.0
var _subida := 0.0
## Se o BIT cair num buraco, ele volta para cá (o início da fase).
var inicio := Vector2.ZERO
var _caindo := false
## Há quanto tempo o BIT está no fundo do buraco.
var _tempo_no_fundo := 0.0
## O meio do buraco em que o BIT está caindo, na tela.
var _meio_do_buraco := Vector2.ZERO
var _vista := "frente"
var _interativo_proximo: Node2D

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _brilho: Sprite2D = $Brilho
@onready var _luz: PointLight2D = $Luz
@onready var _sprite_y := _sprite.position.y
@onready var _brilho_y := _brilho.position.y
@onready var _energia_luz := _luz.energy
## Esconde o que afundou abaixo do chão.
@onready var _queda: ShaderMaterial = material


func _ready() -> void:
	_aplicar_iluminacao()


func _physics_process(delta: float) -> void:
	var direcao := Input.get_vector("mover_esquerda", "mover_direita", "mover_cima", "mover_baixo") if habilitado and not _caindo else Vector2.ZERO
	var alvo := Vector2.ZERO
	if direcao != Vector2.ZERO:
		# Deixa a velocidade igual em todas as direções da isometria.
		var passo_no_chao := Iso.para_mundo(direcao).length()
		alvo = direcao * velocidade * direcao.length() / passo_no_chao
	velocity = velocity.move_toward(alvo, aceleracao * delta)
	move_and_slide()
	_atualizar_pulo(delta)
	_animar(direcao)
	_procurar_interativo()


func _draw() -> void:
	# A sombra no chão. No buraco não há chão para ela.
	if not _caindo:
		Iso.desenhar_mancha(self, Vector2.ZERO, 9.0, Paleta.SOMBRA)


func _unhandled_input(evento: InputEvent) -> void:
	if not habilitado or _caindo:
		return
	if evento.is_action_pressed("interagir") and _interativo_proximo:
		get_viewport().set_input_as_handled()
		_interativo_proximo.interagir()
	elif evento.is_action_pressed("pular") and no_chao():
		get_viewport().set_input_as_handled()
		_subida = impulso_pulo


func no_chao() -> bool:
	return altura <= 0.0 and _subida <= 0.0


## O objeto que o BIT pode acionar agora, ou null.
func interativo_proximo() -> Node2D:
	return _interativo_proximo if habilitado else null


## Faz o BIT subir e descer no pulo e cair nos buracos.
func _atualizar_pulo(delta: float) -> void:
	if _caindo:
		# Escorrega para o meio do buraco, afunda e, lá embaixo, volta para o
		# início da fase.
		global_position = global_position.move_toward(_meio_do_buraco, escorregar_no_buraco * delta)
		_queda.set_shader_parameter("pe", global_position)
		_subida -= gravidade * delta
		altura += _subida * delta
		if altura < -fundo_da_queda:
			_tempo_no_fundo += delta
		if _tempo_no_fundo >= espera_no_fundo:
			_tempo_no_fundo = 0.0
			_caindo = false
			_queda.set_shader_parameter("caindo", false)
			queue_redraw()
			altura = 0.0
			_subida = 0.0
			global_position = inicio
	elif not no_chao():
		_subida -= gravidade * delta
		altura = maxf(altura + _subida * delta, 0.0)
		if altura == 0.0:
			_subida = 0.0
	# Só o desenho sobe; a sombra continua no chão.
	_sprite.position.y = _sprite_y - roundf(altura)
	# No buraco, o brilho fica na boca e só vai se apagando.
	_brilho.position.y = _brilho_y - roundf(maxf(altura, 0.0))
	# Escurece aos poucos enquanto cai, e a luz dele junto.
	modulate.a = clampf(1.0 + altura / fundo_da_queda, 0.0, 1.0)
	_luz.energy = _energia_luz * modulate.a
	if _caindo or not no_chao() or sala == null:
		return
	if sala.tem_buraco(Iso.para_mundo(global_position)):
		_comecar_queda()


func _comecar_queda() -> void:
	_caindo = true
	velocity = Vector2.ZERO
	var ladrilho := Vector2i((Iso.para_mundo(global_position) / Iso.LADRILHO).floor())
	_meio_do_buraco = Iso.para_tela((Vector2(ladrilho) + Vector2(0.5, 0.5)) * Iso.LADRILHO)
	# Conta ao shader quais ladrilhos em volta também são buraco.
	var buracos := 0
	for linha in 3:
		for coluna in 3:
			var vizinho := Vector2(ladrilho + Vector2i(coluna - 1, linha - 1)) + Vector2(0.5, 0.5)
			if sala.tem_buraco(vizinho * Iso.LADRILHO):
				buracos |= 1 << (linha * 3 + coluna)
	_queda.set_shader_parameter("ladrilho", Vector2(ladrilho))
	_queda.set_shader_parameter("buracos", buracos)
	_queda.set_shader_parameter("pe", global_position)
	_queda.set_shader_parameter("caindo", true)
	queue_redraw()
	caiu.emit()


func _aplicar_iluminacao() -> void:
	_luz.enabled = ilumina
	_brilho.visible = ilumina


## Escolhe a animação: de frente, de costas ou de lado.
func _animar(direcao: Vector2) -> void:
	if direcao != Vector2.ZERO:
		if absf(direcao.x) > absf(direcao.y) + 0.1:
			_vista = "lado"
			_sprite.flip_h = direcao.x < 0.0
		else:
			_vista = "frente" if direcao.y > 0.0 else "costas"
			_sprite.flip_h = false
	var estado := "correndo_" if velocity.length() > 5.0 else "parado_"
	_sprite.play(StringName(estado + _vista))


## Destaca o objeto mais perto que o BIT pode acionar.
func _procurar_interativo() -> void:
	var meu_chao := Iso.para_mundo(global_position)
	var mais_proximo: Node2D = null
	var menor_distancia := alcance
	for objeto: Node2D in get_tree().get_nodes_in_group(Interativo.GRUPO):
		var distancia := Iso.para_mundo(objeto.global_position).distance_to(meu_chao)
		if distancia <= menor_distancia and objeto.pode_interagir():
			menor_distancia = distancia
			mais_proximo = objeto
	if mais_proximo == _interativo_proximo:
		return
	if is_instance_valid(_interativo_proximo):
		_interativo_proximo.destacada = false
	_interativo_proximo = mais_proximo
	if _interativo_proximo:
		_interativo_proximo.destacada = true
