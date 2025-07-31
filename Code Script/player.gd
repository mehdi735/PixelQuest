extends CharacterBody2D

@onready var hip: Bone2D = $Skeleton2D/Hip
@onready var dodge_roll: TouchScreenButton = $CanvasLayer/DodgeRoll
@onready var point_direction: Node2D = $ManageDirection/PointDirection
@onready var manage_direction: Node2D = $ManageDirection
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_player_2: AnimationPlayer = $AnimationPlayer2
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var state_machine: AnimationNodeStateMachinePlayback = animation_tree["parameters/playback"]

const SPEED: int = 400

func _ready() -> void:
	animation_player.play("idle")
	animation_player_2.play("move_trail")

func _physics_process(_delta: float) -> void:
	move_and_slide()


@rpc("any_peer", "call_local") #for LAN
func set_dir(direction:int) -> void:
	hip.scale.x = direction # for hip x. flip_h = true = -scale and flip_h = false = scale

func pressed_button(button:Node2D, color:Color, default_color:Color) -> void:
	button.modulate = color
	await get_tree().create_timer(0.1).timeout
	button.modulate = default_color

func _on_joystick_changed(direction: Vector2) -> void:
	velocity = direction * SPEED
	var target_dir: Vector2 = manage_direction.global_position + direction
	manage_direction.look_at(target_dir)

	animation_tree["parameters/conditions/is_run"] = velocity != Vector2.ZERO
	animation_tree["parameters/conditions/is_idle"] = velocity == Vector2.ZERO

	if direction.x > 0:
		rpc("set_dir", 1)
	elif direction.x < 0:
		rpc("set_dir", -1)


func _on_dodge_roll_released() -> void:
	pressed_button(dodge_roll, Color.BLACK, Color(1.0, 1.0, 1.0, 0.471))

	if state_machine.get_current_node() == "dodge_roll":
		return

	velocity = Vector2.ZERO
	var tween: Tween = create_tween()
	var current_pos: Vector2 = point_direction.global_position
	var direction: Vector2 = (current_pos - manage_direction.global_position).normalized()
	animation_tree["parameters/conditions/is_dodge_roll"] = true
	tween.tween_property(self, "velocity", 4000*direction, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	await tween.finished
	velocity = Vector2.ZERO
	animation_tree["parameters/conditions/is_dodge_roll"] = false
