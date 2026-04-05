extends CharacterBody2D

@export var speed = 400
@onready var fire: GPUParticles2D = $fire
@onready var point_light_2d: PointLight2D = $PointLight2D

var dash_speed = 700
var can_dash: bool = true
var input_direction
var is_dashing: bool = false
var is_dead: bool = false
var can_move: bool = false

signal player_death

func _ready() -> void:
	pass

func player_start():
	print('player start')
	increase_light()
	is_dead = false
	show()

func get_input():
	if is_dead and not can_move: return
	input_direction = Input.get_vector("left", "right", "up", "down")
	velocity = input_direction * speed
	fire.process_material.direction = Vector3(-input_direction.x, -input_direction.y, 0)

func _physics_process(delta):
	if not is_dashing:
		get_input()
		fire.lifetime = 0.5
		
	if is_dead:
		hide()
		velocity = Vector2.ZERO
	
	if not is_dead:
		if Input.is_action_just_pressed("dash") and can_dash:
			dash()
			fire.lifetime = 1.3
	move_and_slide()

func _process(delta: float) -> void:
	if not is_dead:
		point_light_2d.scale -= Vector2(0.1,0.1)
	if point_light_2d.scale <= Vector2.ZERO:
		if not is_dead:
			is_dead = true
			player_death.emit()		

func dash():
	can_dash = false
	is_dashing = true
	$dashSFX.play()
	if input_direction == Vector2.ZERO:
		velocity = Vector2.RIGHT * dash_speed
	else:
		velocity = input_direction * dash_speed
	$dashCooldown.start()

func _on_dash_cooldown_timeout() -> void:
	is_dashing = false
	can_dash = true

func increase_light():
	var tween = get_tree().create_tween()
	tween.tween_property(point_light_2d, "scale", Vector2(20,20), 0.2)
	$gainLightSFX.play()
	
func player(): pass
func die():
	if not is_dead:
		is_dead = true
		$hitSFX.play()
		player_death.emit()
