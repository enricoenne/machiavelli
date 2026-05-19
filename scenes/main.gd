extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$battlefield.start({'jim': 'player', 'bob': 'enemy'})
	$game_manager.start_enemy_setup()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
