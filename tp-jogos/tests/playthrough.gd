extends SceneTree
## Teste de integração: cena real, movimento por Input e progressão completa.
## godot --headless --path tp-jogos --script res://tests/playthrough.gd
## Sem --headless, acrescente -- --screenshots=C:/caminho para capturas.

var level: Node2D
var failures := 0
var screenshot_dir := ""


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--screenshots="):
			screenshot_dir = argument.trim_prefix("--screenshots=")
	call_deferred("run")


func run() -> void:
	level = load("res://main.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	await frames(3)
	check(level.player.position == Vector2(200, 510), "Bit inicia na entrada")
	check(not level.circuit.solved and not level.door_collider.disabled, "Portão inicia bloqueado")
	await capture("01-inicio")
	# Interação remota deve ser rejeitada.
	level.interact_device(level.devices["pickup"])
	check(not level.has_not, "Não permite coletar de longe")
	# Proximidade e input reais, sem atalhos de estado.
	await walk_to(Vector2(590, 450))
	await interact()
	check(not level.circuit.running and not level.circuit.solved, "Alavanca rejeita circuito incompleto")
	check(level.ui.dialogue.text.contains("incompleto"), "Erro orienta o jogador")
	# Portão fechado impede passagem física.
	level.player.position = Vector2(1130, 397)
	Input.action_press("move_right")
	await frames(36)
	Input.action_release("move_right")
	check(level.player.position.x < 1180, "Portão fechado bloqueia Bit")
	# Pausa congela o movimento e retorna normalmente.
	level.toggle_pause()
	var paused_position: Vector2 = level.player.position
	Input.action_press("move_left")
	await frames(5)
	Input.action_release("move_left")
	check(level.player.position == paused_position, "Pausa congela personagem")
	level.toggle_pause()
	# Reinício da rota a partir do corredor, sem modificar o puzzle.
	level.player.position = Vector2(245, 430)
	await walk_to(Vector2(245, 371))
	await interact()
	check(level.has_not and level.player.carrying_not, "Coleta e carrega NOT")
	check(not level.devices["pickup"].available, "Peça coletada sai da vitrine")
	await walk_to(Vector2(400, 439))
	await walk_to(Vector2(720, 425))
	await interact()
	check(level.circuit.installed and not level.has_not, "Instala NOT e limpa inventário")
	check(level.devices["socket"].installed, "Encaixe mostra a instalação")
	check(not level.circuit.solved, "Instalar não dispensa teste na alavanca")
	# Bancada independente demonstra as duas linhas da tabela verdade.
	level.player.position = Vector2(955, 604)
	await frames(2)
	await interact()
	check(level.devices["bench"].bit_value == 1, "Bancada aceita entrada 1")
	check(level.ui.dialogue.text.contains("saída 0"), "NOT 1 produz 0")
	await interact()
	check(level.ui.dialogue.text.contains("saída 1"), "NOT 0 produz 1")
	check(not level.circuit.solved, "Bancada não abre portão")
	level.player.position = Vector2(590, 455)
	await frames(2)
	await interact()
	check(level.circuit.running, "Alavanca inicia animação de teste")
	# Repetir interação não reinicia nem duplica a demonstração.
	await interact()
	await frames(175)
	check(level.circuit.solved and level.circuit.output_bit == 1, "Circuito produz bit 1")
	check(level.door_collider.disabled, "Sinal 1 remove colisão do portão")
	check(level.devices["door"].active, "Portão mostra estado aberto")
	await capture("02-circuito-resolvido")
	await walk_to(Vector2(1090, 475))
	await walk_to(Vector2(1090, 397))
	await walk_to(Vector2(1208, 397))
	await frames(2)
	check(level.completed and not level.player.enabled, "Cruzar a saída conclui a fase")
	check(level.ui.overlay.visible, "Exibe conclusão")
	await capture("03-conclusao")
	level.restart()
	await frames(5)
	level = current_scene
	check(not level.completed and not level.circuit.installed and not level.has_not, "Reinício limpa progressão")
	check(level.devices["pickup"].available and not level.door_collider.disabled, "Reinício restaura peça e portão")
	print("RESULTADO: %d falha(s) no percurso completo." % failures)
	quit(1 if failures > 0 else 0)


func frames(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame


func interact() -> void:
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	Input.parse_input_event(event)
	await frames(1)
	event = InputEventAction.new()
	event.action = "interact"
	event.pressed = false
	Input.parse_input_event(event)
	await frames(1)


func walk_to(target: Vector2) -> void:
	for i in range(400):
		var difference: Vector2 = target - level.player.position
		for action in ["move_left", "move_right", "move_up", "move_down"]:
			Input.action_release(action)
		if difference.length() < 7 or level.completed:
			return
		if absf(difference.x) > 4:
			Input.action_press("move_right" if difference.x > 0 else "move_left")
		if absf(difference.y) > 4:
			Input.action_press("move_down" if difference.y > 0 else "move_up")
		await frames(1)
	for action in ["move_left", "move_right", "move_up", "move_down"]:
		Input.action_release(action)
	check(false, "Rota até %s não encontrou passagem; posição %s" % [target, level.player.position])


func capture(title: String) -> void:
	if screenshot_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(screenshot_dir.path_join(title + ".png"))
	check(result == OK, "Captura " + title)


func check(condition: bool, description: String) -> void:
	if condition:
		print("OK: " + description)
	else:
		failures += 1
		push_error("FALHOU: " + description)
