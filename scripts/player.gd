extends CharacterBody2D

@export var speed: float = 300.0
@export var build_range: float = 100.0

var selected_tower_type: String = ""
var can_build: bool = false

@onready var build_preview: Sprite2D = $BuildPreview
@onready var build_range_indicator: Node2D = $BuildRangeIndicator

func _ready():
	build_preview.visible = false
	if build_range_indicator:
		build_range_indicator.visible = false
		# Создаем круг для индикатора радиуса
		var circle_line = build_range_indicator.get_node_or_null("Circle")
		if circle_line:
			var points = PackedVector2Array()
			var num_points = 64
			for i in range(num_points + 1):
				var angle = (i / float(num_points)) * TAU
				var point = Vector2(cos(angle), sin(angle)) * build_range
				points.append(point)
			circle_line.points = points

func _physics_process(delta):
	# Управление движением
	var input_vector = Vector2.ZERO

	if Input.is_action_pressed("move_right"):
		input_vector.x += 1
	if Input.is_action_pressed("move_left"):
		input_vector.x -= 1
	if Input.is_action_pressed("move_down"):
		input_vector.y += 1
	if Input.is_action_pressed("move_up"):
		input_vector.y -= 1

	input_vector = input_vector.normalized()
	velocity = input_vector * speed
	move_and_slide()

func _input(event):
	# Выбор башни для постройки
	if event.is_action_pressed("build_tower_1"):
		select_tower("archer")
	elif event.is_action_pressed("build_tower_2"):
		select_tower("cannon")
	elif event.is_action_pressed("build_tower_3"):
		select_tower("wizard")
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_tower_type != "" and can_build:
			build_tower()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		cancel_build()

func select_tower(tower_type: String):
	if GameManager.game_state == GameManager.GameState.BUILD:
		if GameManager.can_afford_tower(tower_type):
			selected_tower_type = tower_type
			build_preview.visible = true
			if build_range_indicator:
				build_range_indicator.visible = true
			update_build_preview()
		else:
			print("Недостаточно золота!")

func cancel_build():
	selected_tower_type = ""
	build_preview.visible = false
	if build_range_indicator:
		build_range_indicator.visible = false

func update_build_preview():
	if selected_tower_type == "":
		return

	var mouse_pos = get_global_mouse_position()
	var distance = global_position.distance_to(mouse_pos)

	# Проверка, можно ли строить в этой позиции
	can_build = distance <= build_range and check_build_position(mouse_pos)

	# Обновление цвета превью
	if can_build:
		build_preview.modulate = Color(0, 1, 0, 0.7)
	else:
		build_preview.modulate = Color(1, 0, 0, 0.7)

func check_build_position(pos: Vector2) -> bool:
	# Проверка, нет ли других башен поблизости
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = pos
	query.collision_mask = 4  # Layer 3 - Tower

	var result = space_state.intersect_point(query, 1)
	return result.is_empty()

func build_tower():
	if selected_tower_type == "" or not can_build:
		return

	var price = GameManager.get_tower_price(selected_tower_type)
	if GameManager.spend_gold(price):
		var mouse_pos = get_global_mouse_position()

		# Загрузка и создание башни
		var tower_scene = load("res://scenes/towers/" + selected_tower_type + "_tower.tscn")
		if tower_scene:
			var tower = tower_scene.instantiate()
			tower.global_position = mouse_pos
			get_tree().root.get_node("Main").add_child(tower)
			print("Башня построена: ", selected_tower_type)

	# Отмена режима строительства после постройки
	cancel_build()

func _process(delta):
	if selected_tower_type != "":
		update_build_preview()
		if build_preview:
			build_preview.global_position = get_global_mouse_position()
