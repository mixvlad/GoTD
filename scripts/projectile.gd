extends Area2D

var target: Node2D = null
var damage: float = 10.0
var speed: float = 400.0
var tower_type: String = "base"
var lifetime: float = 5.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	collision_layer = 16  # Layer 5 - Projectile
	collision_mask = 2    # Layer 2 - Enemy
	body_entered.connect(_on_body_entered)

	# Устанавливаем цвет снаряда в зависимости от типа башни
	if sprite:
		match tower_type:
			"archer":
				sprite.modulate = Color(0.8, 0.6, 0.2)
			"cannon":
				sprite.modulate = Color(0.3, 0.3, 0.3)
			"wizard":
				sprite.modulate = Color(0.5, 0.2, 0.8)

func _process(delta):
	lifetime -= delta
	if lifetime <= 0:
		queue_free()
		return

	if not target or not is_instance_valid(target):
		queue_free()
		return

	# Движение к цели
	var direction = (target.global_position - global_position).normalized()
	global_position += direction * speed * delta

	# Поворот снаряда
	rotation = direction.angle()

	# Проверка достижения цели
	if global_position.distance_to(target.global_position) < 10:
		hit_target()

func hit_target():
	if target and is_instance_valid(target) and target.has_method("take_damage"):
		# Особая обработка для башни волшебника (AOE урон)
		if tower_type == "wizard":
			apply_aoe_damage()
		else:
			target.take_damage(damage)
	queue_free()

func apply_aoe_damage():
	var aoe_radius = 80.0
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsShapeQueryParameters2D.new()

	var shape = CircleShape2D.new()
	shape.radius = aoe_radius
	query.shape = shape
	query.transform = Transform2D(0, global_position)
	query.collision_mask = 2  # Layer 2 - Enemy

	var results = space_state.intersect_shape(query)
	for result in results:
		var enemy = result.collider
		if enemy.has_method("take_damage"):
			enemy.take_damage(damage)

func _on_body_entered(body: Node2D):
	if body == target:
		hit_target()
