extends Node2D

const DEFAULT_CARD_MOVE_SPEED = 0.1

var card_in_slot = false
var card = null
var slot_type = null
var slot_rank = 0
var owner_character = null
var parents = []   # slots (or character) that satisfy this slot's prerequisite
var children = []  # slots that list this slot as a parent

func is_valid_for_card(card_to_check) -> bool:
	if card_in_slot:
		return false
	if card_to_check.card_type != slot_type:
		return false
	if card_to_check.card_rank != slot_rank:
		return false
	return _has_valid_prerequisite()

func _has_valid_prerequisite() -> bool:
	# rank 1 is always unlocked, character is the wildcard root
	if slot_rank == 1:
		return true
	
	# check all sibling slots on the same character
	for sibling in owner_character.get_children():
		if not sibling is Node2D or sibling == self:
			continue
		if not sibling.has_method('is_valid_for_card'):
			continue
		# lower rank, same type, filled
		if sibling.slot_rank == slot_rank - 1 and sibling.slot_type == slot_type and sibling.card_in_slot:
			return true
		# same rank, different type, filled
		if sibling.slot_rank == slot_rank and sibling.slot_type != slot_type and sibling.card_in_slot:
			return true
	
	return false

func compute_parents() -> Array:
	var result = []
	if slot_rank == 1:
		result.append(owner_character)
		return result
	for sibling in owner_character.get_children():
		if not sibling is Node2D or sibling == self:
			continue
		if not sibling.has_method('is_valid_for_card'):
			continue
		if sibling.slot_rank == slot_rank - 1 and sibling.slot_type == slot_type and sibling.card_in_slot:
			result.append(sibling)
		if sibling.slot_rank == slot_rank and sibling.slot_type != slot_type and sibling.card_in_slot:
			result.append(sibling)
	return result

func update_visual() -> void:
	if card_in_slot:
		return
	if _has_valid_prerequisite():
		get_node('card_slot_image').texture = load('res://assets/card_slot_' + slot_type + '.png')
	else:
		get_node('card_slot_image').texture = load('res://assets/card_slot.png')


func remove_card_and_cascade(card_manager) -> void:
	if not card_in_slot:
		return
	card_manager.get_hand_for_card(card).add_card_to_hand(card, DEFAULT_CARD_MOVE_SPEED)
	card.card_slot = null
	card = null
	card_in_slot = false
	update_visual()
