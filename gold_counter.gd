extends HBoxContainer

@onready var player: CharacterBody2D = $"../../Player/Player"
@onready var gold_label = $Label

func _process(_delta: float) -> void:
	if player:
		gold_label.text = str(player.gold)
