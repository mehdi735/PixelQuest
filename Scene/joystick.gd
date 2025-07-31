extends Area2D

signal changed(direction:Vector2)
signal action

@onready var joystick_button: Sprite2D = $JoystickButton

const MAX_DISTANCE: int = 150

var pressed: bool
var index: int = -1
var input_point: Vector2


func _input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and pressed and index == event.index:
		input_point = event.position - joystick_button.global_position
		joystick_button.global_position = joystick_button.global_position.lerp(to_global(input_point.limit_length(MAX_DISTANCE)), 0.5)
		var direction: Vector2 = global_position.direction_to(event.position)
		changed.emit(direction)
	elif event is InputEventScreenTouch and event.is_released() and event.index == index:
		index = -1
		pressed = false
		joystick_button.position = Vector2.ZERO
		input_point = Vector2.ZERO
		changed.emit(Vector2.ZERO)
		action.emit()

func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventScreenTouch and event.is_pressed():
		pressed = true
		index = event.index
