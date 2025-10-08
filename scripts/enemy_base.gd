extends CharacterBody2D
class_name EnemyBase

@export var max_health: float = 50.0
@export var move_speed: float = 100.0
@export var damage: float = 10.0
@export var gold_reward: int = 10

var current_health: float
var target_position: Vector2
var has_reached_base: bool = false

@onready var health_bar: ProgressBar = $HealthBar
@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	current_health = max_health
	add_to_group("enemy")

	# Устанавливаем collision layer для врага
	collision_layer = 2  # Layer 2 - Enemy
	collision_mask = 1   # Layer 1 - Player

	update_health_bar()

	# Получаем позицию базы
	var base = get_tree().get_first_node_in_group("base")
	if base:
		target_position = base.global_position

func _physics_process(delta):
	if has_reached_base:
		return

	# Движение к базе
	var direction = (target_position - global_position).normalized()
	velocity = direction * move_speed
	move_and_slide()

	# Поворот спрайта
	if sprite:
		sprite.flip_h = direction.x < 0

	# Проверка достижения базы
	if global_position.distance_to(target_position) < 30:
		reach_base()

func take_damage(amount: float):
	current_health -= amount
	update_health_bar()

	# Эффект получения урона
	if sprite:
		sprite.modulate = Color(1, 0.5, 0.5)
		await get_tree().create_timer(0.1).timeout
		if is_instance_valid(sprite):
			sprite.modulate = Color(1, 1, 1)

	if current_health <= 0:
		die()

func die():
	# Выдача золота игроку
	GameManager.add_gold(gold_reward)

	# Эффект смерти (можно добавить частицы)
	queue_free()

func reach_base():
	if has_reached_base:
		return

	has_reached_base = true
	GameManager.damage_base(damage)
	queue_free()

func update_health_bar():
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
