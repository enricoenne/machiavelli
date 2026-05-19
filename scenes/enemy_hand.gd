extends Node2D

const CARD_HEIGHT = 200
const HAND_X_POSITION = 1820  # adjust to your screen width
const DEFAULT_CARD_MOVE_SPEED = 0.1

var enemy_hand = []
var center_screen_y

signal hand_changed

func _ready() -> void:
	center_screen_y = get_viewport().size.y / 2

func add_card_to_hand(card, speed):
	if card not in enemy_hand:
		enemy_hand.insert(0, card)
		update_hand_positions(speed)
		emit_signal('hand_changed')
	else:
		animate_card_to_position(card, card.hand_position, speed)

func update_hand_positions(speed):
	for i in range(enemy_hand.size()):
		var new_position = Vector2(HAND_X_POSITION, calculate_card_position(i))
		var card = enemy_hand[i]
		card.hand_position = new_position
		animate_card_to_position(card, new_position, speed)

func calculate_card_position(index):
	var total_height = (enemy_hand.size() - 1) * CARD_HEIGHT
	var y_offset = center_screen_y + index * CARD_HEIGHT - total_height / 2
	return y_offset

func animate_card_to_position(card, new_position, speed):
	var tween = get_tree().create_tween()
	tween.tween_property(card, 'position', new_position, speed)

func remove_card_from_hand(card):
	if card in enemy_hand:
		enemy_hand.erase(card)
		update_hand_positions(DEFAULT_CARD_MOVE_SPEED)
		emit_signal('hand_changed')
