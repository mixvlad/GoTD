extends Node

signal wave_complete()

@export var spawn_points: Array[Marker2D] = []
@export var enemy_scenes: Dictionary = {
	"basic": preload("res://scenes/enemies/basic_enemy.tscn"),
	"fast": preload("res://scenes/enemies/fast_enemy.tscn"),
	"tank": preload("res://scenes/enemies/tank_enemy.tscn")
}

var current_wave: int = 0
var enemies_to_spawn: int = 0
var enemies_spawned: int = 0
var enemies_alive: int = 0
var spawn_timer: float = 0.0
var spawn_interval: float = 1.0
var is_wave_active: bool = false

func _ready():
	GameManager.wave_started.connect(_on_wave_started)

func _process(delta):
	if not is_wave_active:
		return

	spawn_timer += delta

	# Спавн врагов
	if enemies_spawned < enemies_to_spawn and spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_enemy()

	# Проверка завершения волны
	if enemies_spawned >= enemies_to_spawn and enemies_alive <= 0:
		end_wave()

func _on_wave_started(wave_number: int):
	current_wave = wave_number
	is_wave_active = true
	enemies_spawned = 0
	enemies_alive = 0
	spawn_timer = 0.0

	# Настройка волны
	configure_wave()

func configure_wave():
	# Количество врагов увеличивается с каждой волной
	enemies_to_spawn = 5 + current_wave * 3

	# Интервал между спавном уменьшается
	spawn_interval = max(0.3, 1.5 - current_wave * 0.1)

	print("Волна ", current_wave, " началась! Врагов: ", enemies_to_spawn)

func spawn_enemy():
	if spawn_points.is_empty():
		print("Нет точек спавна!")
		return

	# Выбор случайной точки спавна
	var spawn_point = spawn_points[randi() % spawn_points.size()]

	# Выбор типа врага в зависимости от волны
	var enemy_type = get_enemy_type_for_wave()
	var enemy_scene = enemy_scenes.get(enemy_type)

	if enemy_scene:
		var enemy = enemy_scene.instantiate()
		enemy.global_position = spawn_point.global_position
		get_tree().root.get_node("Main").call_deferred("add_child", enemy)

		# Подключаемся к сигналу удаления врага
		enemy.tree_exited.connect(_on_enemy_died)

		enemies_spawned += 1
		enemies_alive += 1

func get_enemy_type_for_wave() -> String:
	# Первые волны - только базовые враги
	if current_wave <= 2:
		return "basic"

	# Дальше добавляем разнообразие
	var rand = randf()
	if current_wave <= 5:
		if rand < 0.7:
			return "basic"
		else:
			return "fast"
	else:
		if rand < 0.5:
			return "basic"
		elif rand < 0.8:
			return "fast"
		else:
			return "tank"

func _on_enemy_died():
	enemies_alive -= 1

func end_wave():
	is_wave_active = false
	GameManager.end_wave()
	wave_complete.emit()
	print("Волна ", current_wave, " завершена!")

func start_next_wave():
	if not is_wave_active:
		GameManager.start_wave()
