extends Node2D

@onready var wave_manager = $WaveManager
@onready var spawn_points = $Level/SpawnPoints

func _ready():
	# Настраиваем точки спавна для WaveManager
	if wave_manager and spawn_points:
		for child in spawn_points.get_children():
			if child is Marker2D:
				wave_manager.spawn_points.append(child)

	print("Игра готова! Нажмите Пробел для начала волны")
	print("Управление: WASD - движение, 1/2/3 - выбор башни, ЛКМ - построить")
