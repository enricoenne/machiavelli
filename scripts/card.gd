extends Node2D

signal hovered
signal hovered_off

var card_slot = null

var hand_position

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# all cards need to be child of card_manager, or this will thorw an error
	get_parent().connect_card_signal(self)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass




func _on_area_2d_mouse_entered() -> void:
	emit_signal('hovered', self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal('hovered_off', self)
