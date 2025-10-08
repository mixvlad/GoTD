extends StaticBody2D
class_name TowerBase

@export var tower_range: float = 200.0
@export var attack_damage: float = 10.0
@export var attack_speed: float = 1.0  # Атак в секунду
@export var projectile_speed: float = 400.0
@export var tower_type: String = "base"

var attack_timer: float = 0.0
var current_target: Node2D = null
var enemies_in_range: Array = []

@onready var range_area: Area2D = $RangeArea
@onready var range_collision: CollisionShape2D = $RangeArea/CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var turret: Node2D = $Turret

func _ready():
	# Устанавливаем радиус области поражения
	if range_collision:
		var shape = CircleShape2D.new()
		shape.radius = tower_range
		range_collision.shape = shape

	if range_area:
		range_area.body_entered.connect(_on_enemy_entered_range)
		range_area.body_exited.connect(_on_enemy_exited_range)

	# Устанавливаем collision layer для башни
	collision_layer = 4  # Layer 3 - Tower
	collision_mask = 0

func _process(delta):
	attack_timer += delta

	# Выбор цели
	if current_target == null or not is_instance_valid(current_target) or current_target not in enemies_in_range:
		find_new_target()

	# Поворот к цели
	if current_target and is_instance_valid(current_target):
		var direction = (current_target.global_position - global_position).normalized()
		if turret:
			turret.rotation = direction.angle()

		# Атака
		if attack_timer >= 1.0 / attack_speed:
			attack_timer = 0.0
			shoot_at_target()

func find_new_target():
	current_target = null
	# Очистка недействительных врагов
	enemies_in_range = enemies_in_range.filter(func(enemy): return is_instance_valid(enemy))

	if enemies_in_range.is_empty():
		return

	# Выбор ближайшего врага
	var closest_distance = INF
	for enemy in enemies_in_range:
		if is_instance_valid(enemy):
			var distance = global_position.distance_to(enemy.global_position)
			if distance < closest_distance:
				closest_distance = distance
				current_target = enemy

func shoot_at_target():
	if not current_target or not is_instance_valid(current_target):
		return

	# Анимация отдачи
	play_attack_animation()

	# Создание снаряда
	var projectile_scene = load("res://scenes/projectile.tscn")
	if projectile_scene:
		var projectile = projectile_scene.instantiate()
		projectile.global_position = global_position
		projectile.target = current_target
		projectile.damage = attack_damage
		projectile.speed = projectile_speed
		projectile.tower_type = tower_type
		get_tree().root.add_child(projectile)

func play_attack_animation():
	# Анимация отдачи турели
	if turret:
		var original_pos = turret.position
		var tween = create_tween()

		match tower_type:
			"archer":
				# Небольшая анимация натяжения лука
				var arrow = turret.get_node_or_null("Arrow")
				if arrow:
					arrow.visible = true
					tween.tween_property(arrow, "position:x", 12, 0.1)
					tween.tween_property(arrow, "modulate:a", 0, 0.1)
					tween.tween_callback(func():
						if is_instance_valid(arrow):
							arrow.visible = false
							arrow.position.x = 12
							arrow.modulate.a = 1
					)
			"cannon":
				# Отдача пушки
				tween.tween_property(turret, "position:x", original_pos.x - 8, 0.1)
				tween.tween_property(turret, "position:x", original_pos.x, 0.2).set_ease(Tween.EASE_OUT)
			"wizard":
				# Пульсация магического шара
				var orb = turret.get_node_or_null("MagicOrb")
				if orb:
					tween.tween_property(orb, "scale", Vector2(1.3, 1.3), 0.1)
					tween.tween_property(orb, "scale", Vector2(1, 1), 0.2).set_ease(Tween.EASE_OUT)

func _on_enemy_entered_range(body: Node2D):
	if body.is_in_group("enemy"):
		if body not in enemies_in_range:
			enemies_in_range.append(body)

func _on_enemy_exited_range(body: Node2D):
	if body in enemies_in_range:
		enemies_in_range.erase(body)
	if body == current_target:
		current_target = null
