extends CanvasLayer

signal hint_requested
signal restart_requested
signal pause_requested

const MINT := Color("80f2cd")
const GOLD := Color("ffc56b")
const TEXT := Color("e0e9f2")
const MUTED := Color("93abc0")

var objective: Label
var inventory: Label
var step_label: Label
var dialogue: Label
var speaker: Label
var prompt_label: Label
var overlay: Panel
var overlay_title: Label
var overlay_body: Label
var resume_button: Button
var root: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var header := panel(root, Rect2(30, 22, 1220, 96), Color("112338"))
	text_label(header, Rect2(22, 12, 580, 17), "BIT / SISTEMAS LÓGICOS DIGITAIS", 12, MINT)
	text_label(header, Rect2(22, 35, 600, 34), "O laboratório da inversão", 27, TEXT)
	step_label = text_label(header, Rect2(22, 73, 600, 19), "FASE 01    /    PORTA NOT", 12, MUTED)
	inventory = text_label(header, Rect2(610, 17, 245, 25), "MOCHILA  /  vazia", 15, GOLD)
	button(header, Rect2(903, 12, 139, 32), "Dica [H]", func(): hint_requested.emit())
	button(header, Rect2(1053, 12, 150, 32), "Pausar [Esc]", func(): pause_requested.emit())
	objective = text_label(header, Rect2(610, 56, 590, 27), "01  Encontre a porta lógica NOT", 17, TEXT)
	var bottom := panel(root, Rect2(30, 657, 1220, 119), Color("14273b"))
	text_label(bottom, Rect2(20, 12, 250, 22), "M.I.L.E.N.E.N.E", 16, Color("b6baf8"))
	speaker = text_label(bottom, Rect2(218, 13, 960, 21), "SUA COMPANHEIRA DE LABORATÓRIO", 11, MUTED)
	dialogue = text_label(bottom, Rect2(20, 40, 1170, 70), "", 18, TEXT)
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label(root, Rect2(35, 630, 960, 24), "WASD / SETAS  mover     E / ESPAÇO  interagir     H  dica     R  reiniciar", 13, MUTED)
	prompt_label = text_label(root, Rect2(360, 590, 560, 37), "", 16, Color("102435"))
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	prompt_label.add_theme_stylebox_override("normal", style(MINT, 8))
	prompt_label.visible = false
	build_overlay()


func set_objective(step: int, text: String, pocket: String) -> void:
	objective.text = "%02d  %s" % [step, text]
	inventory.text = "MOCHILA  /  " + pocket
	step_label.text = "FASE 01    /    PORTA NOT     •     ETAPA %d DE 4" % step


func say(text: String, context := "SUA COMPANHEIRA DE LABORATÓRIO") -> void:
	dialogue.text = text
	speaker.text = context


func show_prompt(text: String) -> void:
	prompt_label.visible = not text.is_empty()
	prompt_label.text = "[E]  " + text


func build_overlay() -> void:
	overlay = panel(root, Rect2(0, 0, 1280, 800), Color(0.025, 0.047, 0.08, 0.94), 0)
	var card := panel(overlay, Rect2(295, 195, 690, 410), Color("172e43"), 18)
	text_label(card, Rect2(38, 32, 614, 25), "BIT / LABORATÓRIO 01", 14, MINT)
	overlay_title = text_label(card, Rect2(38, 80, 614, 55), "", 35, TEXT)
	overlay_body = text_label(card, Rect2(38, 146, 614, 155), "", 19, TEXT)
	overlay_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resume_button = button(card, Rect2(38, 326, 278, 48), "Continuar [Esc]", func(): pause_requested.emit())
	button(card, Rect2(332, 326, 320, 48), "Recomeçar fase [R]", func(): restart_requested.emit())
	overlay.visible = false


func show_pause(paused: bool) -> void:
	overlay.visible = paused
	if paused:
		overlay_title.text = "Uma pausa para pensar."
		overlay_body.text = "Encontre a NOT, instale-a no encaixe e teste o circuito.\n\nNOT inverte a entrada: 0 → 1 e 1 → 0.\nA alavanca executa o teste; a fonte continua em 0."
		resume_button.visible = true
		resume_button.grab_focus()


func show_completion() -> void:
	overlay.visible = true
	overlay_title.text = "Sinal 1. Caminho aberto!"
	overlay_body.text = "Você ajudou Bit a completar seu primeiro circuito.\n\n0 → NOT → 1     |     1 → NOT → 0\n\nFase 01 concluída. As próximas fases ainda serão construídas."
	resume_button.visible = false


func panel(parent: Node, rect: Rect2, color: Color, radius := 12) -> Panel:
	var node := Panel.new()
	node.position = rect.position
	node.size = rect.size
	node.add_theme_stylebox_override("panel", style(color, radius))
	node.mouse_filter = Control.MOUSE_FILTER_STOP if parent == root and rect.size.x == 1280 else Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node


func text_label(parent: Node, rect: Rect2, text: String, size: int, color: Color) -> Label:
	var node := Label.new()
	node.position = rect.position
	node.size = rect.size
	node.text = text
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node


func button(parent: Node, rect: Rect2, title: String, action: Callable) -> Button:
	var node := Button.new()
	node.position = rect.position
	node.size = rect.size
	node.text = title
	node.add_theme_font_size_override("font_size", 15)
	node.add_theme_color_override("font_color", TEXT)
	node.add_theme_stylebox_override("normal", style(Color("294359"), 7))
	node.add_theme_stylebox_override("hover", style(Color("3d5b70"), 7))
	node.add_theme_stylebox_override("pressed", style(Color("446b77"), 7))
	var focus_style := StyleBoxFlat.new()
	focus_style.bg_color = Color.TRANSPARENT
	focus_style.border_color = MINT
	focus_style.set_border_width_all(2)
	focus_style.set_corner_radius_all(7)
	node.add_theme_stylebox_override("focus", focus_style)
	node.pressed.connect(action)
	parent.add_child(node)
	return node


func style(color: Color, radius: int) -> StyleBoxFlat:
	var result := StyleBoxFlat.new()
	result.bg_color = color
	result.set_corner_radius_all(radius)
	return result
