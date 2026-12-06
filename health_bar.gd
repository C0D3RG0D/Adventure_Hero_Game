extends TextureProgressBar

@onready var player: CharacterBody2D = $"../../Player/Player"

# Скорость плавности (чем больше число, тем быстрее догоняет)
var smooth_speed = 30.0

func _ready() -> void:
	if player:
		max_value = player.health
		value = player.health

func _process(delta: float) -> void:
	if player:
		# Плавно двигаем полоску от текущего значения к здоровью игрока
		value = lerp(value, float(player.health), smooth_speed * delta)
