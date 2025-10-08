extends CanvasLayer

@onready var gold_label: Label = $MarginContainer/VBoxContainer/TopBar/GoldLabel
@onready var health_label: Label = $MarginContainer/VBoxContainer/TopBar/HealthLabel
@onready var wave_label: Label = $MarginContainer/VBoxContainer/TopBar/WaveLabel
@onready var tower_menu: HBoxContainer = $MarginContainer/VBoxContainer/BottomBar/TowerMenu
@onready var wave_button: Button = $MarginContainer/VBoxContainer/BottomBar/WaveButton
@onready var game_state_label: Label = $MarginContainer/VBoxContainer/TopBar/GameStateLabel

func _ready():
	GameManager.gold_changed.connect(_on_gold_changed)
	GameManager.base_health_changed.connect(_on_base_health_changed)
	GameManager.wave_started.connect(_on_wave_started)
	GameManager.wave_ended.connect(_on_wave_ended)
	GameManager.game_over.connect(_on_game_over)

	# Инициализация UI
	update_gold(GameManager.gold)
	update_health(GameManager.base_health)
	update_wave(0)
	update_game_state()

	# Подключение кнопки волны
	if wave_button:
		wave_button.pressed.connect(_on_wave_button_pressed)

func _on_gold_changed(new_gold: int):
	update_gold(new_gold)

func _on_base_health_changed(new_health: int):
	update_health(new_health)

func _on_wave_started(wave_number: int):
	update_wave(wave_number)
	update_game_state()
	if wave_button:
		wave_button.disabled = true
		wave_button.text = "Волна в процессе..."

func _on_wave_ended(wave_number: int):
	update_game_state()
	if wave_button:
		wave_button.disabled = false
		wave_button.text = "Начать волну (Пробел)"

func _on_wave_button_pressed():
	if GameManager.game_state == GameManager.GameState.BUILD:
		GameManager.start_wave()

func _on_game_over():
	if game_state_label:
		game_state_label.text = "ИГРА ОКОНЧЕНА!"
		game_state_label.modulate = Color(1, 0, 0)

func update_gold(amount: int):
	if gold_label:
		gold_label.text = "Золото: " + str(amount)

func update_health(health: int):
	if health_label:
		health_label.text = "Здоровье базы: " + str(health) + "/" + str(GameManager.max_base_health)

func update_wave(wave: int):
	if wave_label:
		wave_label.text = "Волна: " + str(wave)

func update_game_state():
	if game_state_label:
		if GameManager.game_state == GameManager.GameState.BUILD:
			game_state_label.text = "СТРОИТЕЛЬСТВО"
			game_state_label.modulate = Color(0.2, 1, 0.2)
		else:
			game_state_label.text = "БОЙ!"
			game_state_label.modulate = Color(1, 0.2, 0.2)

func _input(event):
	if event.is_action_pressed("start_wave"):
		if GameManager.game_state == GameManager.GameState.BUILD:
			GameManager.start_wave()
