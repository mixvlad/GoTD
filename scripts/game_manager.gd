extends Node

# Singleton для управления игровым состоянием

signal gold_changed(new_amount)
signal base_health_changed(new_health)
signal wave_started(wave_number)
signal wave_ended(wave_number)
signal game_over()
signal victory()

enum GameState { BUILD, COMBAT }

var gold: int = 200
var base_health: int = 100
var max_base_health: int = 100
var current_wave: int = 0
var game_state: GameState = GameState.BUILD

# Цены на башни
var tower_prices: Dictionary = {
	"archer": 50,
	"cannon": 100,
	"wizard": 150
}

func _ready():
	pass

func add_gold(amount: int):
	gold += amount
	gold_changed.emit(gold)

func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		gold_changed.emit(gold)
		return true
	return false

func damage_base(damage: int):
	base_health -= damage
	base_health = max(0, base_health)
	base_health_changed.emit(base_health)

	if base_health <= 0:
		game_over.emit()

func start_wave():
	if game_state == GameState.BUILD:
		current_wave += 1
		game_state = GameState.COMBAT
		wave_started.emit(current_wave)

func end_wave():
	if game_state == GameState.COMBAT:
		game_state = GameState.BUILD
		# Награда за завершение волны
		add_gold(50 + current_wave * 10)
		wave_ended.emit(current_wave)

func can_afford_tower(tower_type: String) -> bool:
	return gold >= tower_prices.get(tower_type, 999999)

func get_tower_price(tower_type: String) -> int:
	return tower_prices.get(tower_type, 0)
