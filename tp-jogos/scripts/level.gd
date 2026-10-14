extends Node2D
## Orquestra a fase: progressão, proximidade, feedback e circuito demonstrativo.

const WorldScript = preload("res://scripts/lab_world.gd")
const UiScript = preload("res://scripts/lab_ui.gd")
const PlayerScript = preload("res://scripts/bit.gd")
const DeviceScript = preload("res://scripts/device.gd")
const CircuitScript = preload("res://scripts/circuit.gd")

var player: BitPlayer
var circuit: NotCircuit
var world: Node2D
var ui: CanvasLayer
var objects: Node2D
var devices: Dictionary = {}
var nearest: LabDevice
var door_collider: CollisionShape2D
var has_not := false
var completed := false
var paused := false
var elapsed_test := 0.0
var sound: AudioStreamPlayer
const TEST_DURATION := 2.6


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	configure_input()
	world = WorldScript.new()
	world.name = "Laboratory"
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)
	objects = Node2D.new()
	objects.name = "Objects"
	objects.y_sort_enabled = true
	objects.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(objects)
	build_collisions()
	player = PlayerScript.new()
	player.name = "Bit"
	player.position = Vector2(200, 510)
	objects.add_child(player)
	add_device("milenene", Vector2(300, 520))
	add_device("pickup", Vector2(245, 330))
	add_device("source", Vector2(470, 375))
	add_device("socket", Vector2(720, 355))
	add_device("lever", Vector2(590, 510))
	add_device("bench", Vector2(955, 560))
	add_device("door", Vector2(1180, 405))
	# Obstáculos ocupam só a base dos objetos, permitindo passar atrás deles.
	for key in ["pickup", "source", "socket", "bench"]:
		var device: LabDevice = devices[key]
		var width := 125.0 if key == "bench" else 46.0
		wall(device.position + Vector2(0, -10), Vector2(width, 30))
	circuit = CircuitScript.new()
	circuit.name = "CircuitController"
	add_child(circuit)
	circuit.test_rejected.connect(func():
		ui.say("O circuito está incompleto. Recolha a porta NOT na vitrine e coloque-a no encaixe. Sem conexão, ainda não existe um resultado.", "AINDA FALTA UMA PEÇA")
		play_tone(190, 0.12)
	)
	circuit.test_finished.connect(on_test_finished)
	ui = UiScript.new()
	ui.name = "Interface"
	add_child(ui)
	ui.hint_requested.connect(give_hint)
	ui.restart_requested.connect(restart)
	ui.pause_requested.connect(toggle_pause)
	sound = AudioStreamPlayer.new()
	sound.volume_db = -16
	add_child(sound)
	ui.set_objective(1, "Encontre a porta lógica NOT", "vazia")
	ui.say("Olá, Bit! Sou M.I.L.E.N.E.N.E. O portão precisa receber 1, mas nossa fonte envia 0. Vamos buscar a peça NOT na vitrine à esquerda!", "BEM-VINDO AO LABORATÓRIO")


func configure_input() -> void:
	var bindings := {
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"interact": [KEY_E, KEY_SPACE], "hint": [KEY_H],
		"restart": [KEY_R], "pause_game": [KEY_ESCAPE],
	}
	for action: String in bindings:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: int in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart()
	elif event.is_action_pressed("pause_game"):
		toggle_pause()
	elif not paused and not completed:
		if event.is_action_pressed("hint"):
			give_hint()
		elif event.is_action_pressed("interact") and is_instance_valid(nearest):
			interact_device(nearest)


func _physics_process(delta: float) -> void:
	if paused or completed:
		return
	update_nearest()
	if circuit.running:
		elapsed_test += delta
		world.pulse = minf(elapsed_test / TEST_DURATION, 1.0)
		if elapsed_test >= TEST_DURATION:
			world.pulse = -1.0
			circuit.finish_test()
	if circuit.solved and player.position.x > 1203 and player.position.y > 343 and player.position.y < 445:
		complete_level()


func update_nearest() -> void:
	nearest = null
	var closest := 91.0
	for device: LabDevice in devices.values():
		device.highlighted = false
		if not device.available:
			continue
		var distance := player.position.distance_to(device.position)
		if distance < closest:
			closest = distance
			nearest = device
	if nearest:
		nearest.highlighted = true
		var message := nearest.prompt()
		if nearest.kind == "socket" and has_not:
			message = "Instalar porta NOT"
		ui.show_prompt(message)
	else:
		ui.show_prompt("")


func interact_device(device: LabDevice) -> void:
	if completed or paused or not device.available or player.position.distance_to(device.position) > 91:
		return
	match device.kind:
		"pickup":
			has_not = true
			player.carrying_not = true
			device.available = false
			ui.set_objective(2, "Instale a NOT no encaixe central", "NOT")
			ui.say("Você encontrou a NOT! Ela inverte o bit: se entra 0, sai 1; se entra 1, sai 0. Leve-a ao encaixe vazio no centro do circuito.", "COMPONENTE DESCOBERTO  /  NOT")
			play_tone(660, 0.16)
		"socket":
			if circuit.installed:
				ui.say("NOT instalada: nossa entrada é 0, então a saída será 1. A pequena bolinha no símbolo representa a inversão. Use a alavanca para ver o sinal viajar.", "0 → NOT → 1")
			elif has_not:
				has_not = false
				player.carrying_not = false
				device.installed = true
				world.installed = true
				circuit.install()
				ui.set_objective(3, "Puxe a alavanca para testar", "NOT instalada")
				ui.say("Encaixe perfeito! A fonte continua enviando 0. A alavanca TESTAR executa o circuito. Observe o bit antes e depois da NOT.", "CIRCUITO MONTADO")
				play_tone(790, 0.15)
			else:
				ui.say("Este é o encaixe do componente. Procure a peça NOT na vitrine à esquerda; depois volte aqui para instalá-la.", "ENCAIXE VAZIO")
		"lever":
			if circuit.solved:
				ui.say("O resultado já está confirmado: NOT 0 = 1. O portão está aberto! Caminhe até a passagem à direita.", "TESTE CONCLUÍDO")
			elif circuit.test_circuit():
				elapsed_test = 0.0
				device.active = true
				ui.say("Acompanhe o sinal: o 0 entra na NOT e sai como 1. Esse 1 chega ao portão e libera a passagem.", "EXECUTANDO  /  0 → NOT → 1")
				play_tone(440, 0.1)
		"source":
			ui.say("Esta fonte fornece o valor lógico 0. Zero é um sinal válido! A NOT vai invertê-lo para 1. A alavanca só inicia a demonstração.", "FONTE DE ENTRADA  /  0")
		"bench":
			device.bit_value = 1 - device.bit_value
			var result := NotCircuit.invert(device.bit_value)
			ui.say("Experimento: entrada %d → NOT → saída %d. A NOT sempre inverte! Esta bancada é independente do circuito do portão. Aperte E novamente para alternar." % [device.bit_value, result], "BANCADA LIVRE  /  EXPERIMENTO OPCIONAL")
			play_tone(520 if device.bit_value == 1 else 690, 0.1)
		"milenene":
			give_hint()
		"door":
			if circuit.solved:
				ui.say("Tudo pronto, Bit. Atravesse a passagem iluminada à direita para concluir a fase!", "CAMINHO LIBERADO")
			else:
				ui.say("Este portão só abre com o valor lógico 1. Conecte a NOT à fonte 0 e teste o circuito para produzir o sinal necessário.", "ACESSO BLOQUEADO  /  REQUER 1")
	update_nearest()


func on_test_finished(_output: int) -> void:
	world.powered = true
	devices["door"].active = true
	door_collider.set_deferred("disabled", true)
	ui.set_objective(4, "Atravesse o portão à direita", "circuito concluído")
	ui.say("Sinal 1 recebido. O portão abriu! Você pode sair ou experimentar a bancada livre: o que acontece quando a entrada é 1?", "SUCESSO  /  NOT INVERTE O BIT")
	play_tone(990, 0.28)


func give_hint() -> void:
	if completed:
		return
	if circuit.solved:
		ui.say("O portão fica na parede direita. Vá até a passagem iluminada e continue andando para a direita. A bancada abaixo permite testar as duas entradas.", "DICA  /  SAÍDA")
	elif circuit.running:
		ui.say("Veja a bolinha percorrendo os fios: antes da NOT ela mostra 0; depois da NOT ela mostra 1.", "DICA  /  OBSERVE O SINAL")
	elif circuit.installed:
		ui.say("A alavanca TESTAR fica abaixo e à esquerda do encaixe. Aproxime-se e pressione E. Nossa fonte 0 será invertida para 1.", "DICA  /  TESTE")
	elif has_not:
		ui.say("Você está carregando a NOT. Vá até o encaixe com um ponto de interrogação, no centro do mapa, e pressione E para instalar.", "DICA  /  INSTALAÇÃO")
	else:
		ui.say("A peça dourada NOT está na vitrine, no canto superior esquerdo. Use WASD ou as setas para se aproximar e E para recolher.", "DICA  /  EXPLORAÇÃO")


func complete_level() -> void:
	completed = true
	player.enabled = false
	player.velocity = Vector2.ZERO
	ui.show_prompt("")
	ui.show_completion()
	play_tone(1175, 0.35)


func toggle_pause() -> void:
	if completed:
		return
	paused = not paused
	get_tree().paused = paused
	ui.show_pause(paused)


func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func add_device(kind: String, location: Vector2) -> void:
	var device := DeviceScript.new()
	device.name = kind.capitalize()
	device.kind = kind
	device.position = location
	objects.add_child(device)
	devices[kind] = device


func build_collisions() -> void:
	wall(Vector2(640, 183), Vector2(1120, 14))
	wall(Vector2(640, 618), Vector2(1120, 10))
	wall(Vector2(82, 400), Vector2(12, 440))
	wall(Vector2(1194, 265), Vector2(12, 154))
	wall(Vector2(1194, 532), Vector2(12, 176))
	door_collider = wall(Vector2(1194, 394), Vector2(12, 102))
	wall(Vector2(1236, 395), Vector2(12, 114))
	wall(Vector2(1220, 343), Vector2(55, 10))
	wall(Vector2(1220, 446), Vector2(55, 10))


func wall(center: Vector2, dimensions: Vector2) -> CollisionShape2D:
	var body := StaticBody2D.new()
	body.position = center
	body.collision_layer = 2
	body.collision_mask = 1
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collider.shape = shape
	body.add_child(collider)
	add_child(body)
	return collider


func play_tone(frequency: float, duration: float) -> void:
	# Pequenos sons sintetizados, sem dependências ou arquivos externos.
	if DisplayServer.get_name() == "headless":
		return
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 22050
	var samples := int(duration * wav.mix_rate)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in range(samples):
		var t := float(i) / wav.mix_rate
		var envelope := sin(PI * float(i) / samples)
		var sample := int(sin(TAU * frequency * t) * envelope * 12000)
		data.encode_s16(i * 2, sample)
	wav.data = data
	sound.stream = wav
	sound.play()
