extends CharacterBody2D

var speed: int
var direction: Vector2
var can_die: bool = false

func _on_player_detect_area_body_entered(body: Node2D) -> void:
	if body.has_method('player'):
		body.die()

func get_random_dir():
	var angle = randf() * TAU
	var random_direction = Vector2(cos(angle), sin(angle))
	return random_direction

func get_random_speed():
	var random_speed = randi() % 250 + 400
	return random_speed

func _ready() -> void:
	speed = get_random_speed()
	direction = get_random_dir()
	var tween = create_tween().set_loops()
	tween.tween_property(self, "scale", Vector2.ONE * 1.1, 0.1)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)


func _on_death_timer_timeout() -> void:
	queue_free()

func _physics_process(delta: float) -> void:
	velocity = speed * direction
	move_and_slide()
