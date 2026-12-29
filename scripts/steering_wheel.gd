extends Control
class_name SteeringWheelControl

signal steering_changed(value: float)

var steering_value := 0.0
var dragging := false

func _ready():
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(152, 74)

func _gui_input(event: InputEvent):
	if event is InputEventScreenTouch:
		dragging = event.pressed
		if not dragging:
			steering_value = 0.0
			steering_changed.emit(steering_value)
			queue_redraw()
	elif event is InputEventScreenDrag and dragging:
		steering_value = clampf(steering_value + event.relative.x / maxf(size.x, 1.0) * 2.8, -1.0, 1.0)
		steering_changed.emit(steering_value)
		queue_redraw()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed
		if not dragging:
			steering_value = 0.0
			steering_changed.emit(steering_value)
			queue_redraw()
	elif event is InputEventMouseMotion and dragging:
		steering_value = clampf(steering_value + event.relative.x / maxf(size.x, 1.0) * 2.8, -1.0, 1.0)
		steering_changed.emit(steering_value)
		queue_redraw()
	accept_event()

func _draw():
	var center := size * 0.5
	var radius := minf(size.x * 0.44, size.y * 0.44)
	draw_circle(center, radius + 6.0, Color(0.02, 0.03, 0.05, 0.72))
	draw_set_transform(center, steering_value * 0.9, Vector2.ONE)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(0.82, 0.85, 0.9), 6.0, true)
	draw_line(Vector2.ZERO, Vector2(0, -radius * 0.9), Color(0.92, 0.47, 0.22), 5.0, true)
	draw_line(Vector2.ZERO, Vector2(-radius * 0.68, radius * 0.55), Color(0.82, 0.85, 0.9), 4.0, true)
	draw_line(Vector2.ZERO, Vector2(radius * 0.68, radius * 0.55), Color(0.82, 0.85, 0.9), 4.0, true)
	draw_circle(Vector2.ZERO, radius * 0.17, Color(0.92, 0.47, 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
