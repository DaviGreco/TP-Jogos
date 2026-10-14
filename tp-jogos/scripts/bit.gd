class_name BitPlayer
extends CharacterBody2D
## Movimento top-down. O desenho tem origem nos pés, para ordenação por Y.

@export var speed: float = 235.0
var enabled := true
var carrying_not := false
var elapsed := 0.0
var facing := Vector2.DOWN


func _ready() -> void:
	collision_layer = 1
	collision_mask = 2
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var collider := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 13.0
	collider.shape = shape
	add_child(collider)


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down") if enabled else Vector2.ZERO
	if direction != Vector2.ZERO:
		facing = direction
	velocity = direction * speed
	move_and_slide()
	elapsed += delta
	queue_redraw()


func _draw() -> void:
	var bob := sin(elapsed * 14.0) * 2.2 if velocity.length() > 0.0 else sin(elapsed * 3.0) * 0.8
	draw_set_transform(Vector2.ZERO, 0, Vector2(1.0, 0.35))
	draw_circle(Vector2(0, 6), 21, Color(0.0, 0.0, 0.0, 0.35))
	draw_set_transform(Vector2(0, bob))
	draw_style_box(_box(Color("113a4b"), 5), Rect2(-16, -23, 32, 23))
	draw_rect(Rect2(-13, -3, 9, 7), Color("62dce3"))
	draw_rect(Rect2(4, -3, 9, 7), Color("62dce3"))
	draw_style_box(_box(Color("b9f3dd"), 9), Rect2(-23, -59, 46, 39))
	draw_style_box(_box(Color("12354a"), 5), Rect2(-18, -52, 36, 23))
	var eye_offset := facing.x * 3.0
	draw_rect(Rect2(-11 + eye_offset, -46, 5, 10), Color("80f2cd"))
	draw_rect(Rect2(6 + eye_offset, -46, 5, 10), Color("80f2cd"))
	draw_line(Vector2(0, -60), Vector2(0, -68), Color("b9f3dd"), 3)
	draw_circle(Vector2(0, -70), 4, Color("ffc56b"))
	draw_circle(Vector2(0, -14), 4, Color("ffc56b"))
	draw_rect(Rect2(-23, -24, 6, 16), Color("75c5ba"))
	draw_rect(Rect2(17, -24, 6, 16), Color("75c5ba"))
	if carrying_not:
		draw_style_box(_box(Color("ffc56b"), 4), Rect2(22, -43, 28, 26))
		draw_string(ThemeDB.fallback_font, Vector2(25, -26), "¬", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, Color("142434"))
	draw_set_transform(Vector2.ZERO)


func _box(color: Color, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	return box
