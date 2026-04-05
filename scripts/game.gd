extends Node2D

@onready var player: CharacterBody2D = $Player
@onready var game_over_text: RichTextLabel = $gameOverText
var fuel: PackedScene = preload("res://scenes/fuel.tscn")
var enemy: PackedScene = preload("res://scenes/enemy.tscn")

var game_over := false

var cameraShakeNoise : FastNoiseLite
@onready var camera_2d: Camera2D = $Camera2D

var score: int = 0
var high_score: int = 0

var game_started := true

func _ready() -> void:
	player.player_death.connect(_on_player_death)
	cameraShakeNoise = FastNoiseLite.new()
	game_over = true
	game_started = true
	player.is_dead = true
	$startText.show()
	$gameOverText.hide()
	
	$scoreResultsText.hide()

func _on_player_death():
	print('player died')
	game_over = true
	$enemySpawnTimer.stop()
	$scoreTimer.stop()
	
func _process(delta: float) -> void:
	$score.text = str(score)
	if game_started and Input.is_action_just_pressed("restart"):
		game_started = false
		start()
	if game_over:
		if game_started: return
		if Input.is_action_pressed("restart"):
			start()
		if game_over_text.visible == true: return
		game_over_text.visible = true
		$gameOverText/AnimationPlayer.play("play")
		$scoreResultsText/AnimationPlayer.play("play")

		$lightOutSFX.play()
		if score > high_score:
			high_score = score
		$scoreResultsText.text = "score: " + str(score) + "    high score: " + str(high_score)
		$scoreResultsText.show()
	else:
		game_over_text.visible = false
		$startText.hide()

func gain_fuel():
	var camera_tween = get_tree().create_tween()
	camera_tween.tween_method(start_camera_shake, 15.0, 1.0, 0.5)
	player.increase_light()
	spawn_fuel()

func spawn_fuel():
	var fuel_instance = fuel.instantiate()
	add_child(fuel_instance)
	fuel_instance.global_position = Vector2(randi_range(-400, 400), randi_range(-250,250))

func start():
	var all_fuel = get_tree().get_nodes_in_group("fuel")
	for fuel in all_fuel:
		fuel.queue_free()
	var all_enemy = get_tree().get_nodes_in_group("enemy")
	for enemy in all_enemy:
		enemy.queue_free()
	game_over = false
	player.global_position = Vector2.ZERO
	player.player_start()
	spawn_fuel()
	$enemySpawnTimer.start()
	$scoreResultsText.hide()
	score = 0
	$scoreTimer.start()

func start_camera_shake(intensity: float):
	var camera_offset = cameraShakeNoise.get_noise_1d(Time.get_ticks_msec()) * intensity
	camera_2d.offset.x = camera_offset
	camera_2d.offset.y = camera_offset


func _on_enemy_spawn_timer_timeout() -> void:
	var enemy_instance = enemy.instantiate()
	$Path2D/PathFollow2D.progress_ratio = randf()
	add_child(enemy_instance)
	enemy_instance.global_position = $Path2D/PathFollow2D/Marker2D.global_position


func _on_score_timer_timeout() -> void:
	score += 1
