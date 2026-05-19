extends Node2D

const COLLISION_MASK_CARD = 1
const COLLISION_MASK_CARD_SLOT = 2

const DEFAULT_CARD_MOVE_SPEED = 0.1

var screen_size
var card_being_dragged
var is_hovering_on_card
var player_hand_reference
var enemy_hand_reference

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	player_hand_reference = $"../player_hand"
	enemy_hand_reference = $"../enemy_hand"
	
	$"../input_manager".connect('left_mouse_button_released', on_left_click_released)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if card_being_dragged:
		var mouse_pos = get_global_mouse_position()
		card_being_dragged.position = Vector2(clamp(mouse_pos.x, 0, screen_size.x), clamp(mouse_pos.y, 0, screen_size.y))
	else:
		_update_hover()

func _update_hover() -> void:
	var hovered_card = raycast_check_for_card()
	
	if hovered_card:
		if not is_hovering_on_card:
			is_hovering_on_card = true
		highlight_card(hovered_card, true)
		# reset all other cards
		for card in get_children():
			if card != hovered_card:
				highlight_card(card, false)
	else:
		if is_hovering_on_card:
			is_hovering_on_card = false
			# reset all cards
			for card in get_children():
				highlight_card(card, false)

# from the owner choose the right hand
func get_hand_for_card(card):
	if card.card_owner == 'player':
		return player_hand_reference
	return enemy_hand_reference


func connect_card_signal(card):
	pass

func on_left_click_released():
	if card_being_dragged:
		finish_drag()

func start_drag(card):
	card_being_dragged = card
	card.scale = Vector2(1, 1)

func finish_drag():
	card_being_dragged.scale = Vector2(1.05, 1.05)
	
	var card_slot_found = raycast_check_for_card_slot()
	
	if card_slot_found and card_slot_found.is_valid_for_card(card_being_dragged):
		get_hand_for_card(card_being_dragged).remove_card_from_hand(card_being_dragged)
		card_being_dragged.global_position = card_slot_found.global_position
		card_being_dragged.scale = Vector2(1, 1)
		card_being_dragged.z_index = 1
		
		card_slot_found.card_in_slot = true
		card_slot_found.card = card_being_dragged
		
		if card_being_dragged.card_slot:
			card_being_dragged.card_slot.card_in_slot = false
			card_being_dragged.card_slot.card = null
		card_being_dragged.card_slot = card_slot_found
		
		card_slot_found.owner_character.recompute_graph(self)
		
	elif card_being_dragged.card_slot:
		var old_character = card_being_dragged.card_slot.owner_character
		card_being_dragged.card_slot.card_in_slot = false
		card_being_dragged.card_slot.card = null
		card_being_dragged.card_slot = null
		get_hand_for_card(card_being_dragged).add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
		old_character.recompute_graph(self)
	else:
		get_hand_for_card(card_being_dragged).add_card_to_hand(card_being_dragged, DEFAULT_CARD_MOVE_SPEED)
	
	card_being_dragged = null
	

func on_hovered_over_card(card):
	if !is_hovering_on_card:
		is_hovering_on_card = true
		highlight_card(card, true)

func on_hovered_off_card(card):
	if !card_being_dragged:
		highlight_card(card, false)
		
		# check if hovered on one card and directly onto another one
		var new_card_hovered = raycast_check_for_card()
		if new_card_hovered:
			highlight_card(new_card_hovered, true)
		else:
			is_hovering_on_card = false
	

func highlight_card(card, hovered):
	if hovered:
		card.scale = Vector2(1.05, 1.05)
		card.z_index = 2
	else:
		card.scale = Vector2(1, 1)
		card.z_index = 1

func raycast_check_for_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD
	var result = space_state.intersect_point(parameters)
	
	if result.size() > 0:
		return get_card_with_highest_index(result)
	return null

func raycast_check_for_card_slot():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD_SLOT
	var result = space_state.intersect_point(parameters)
	
	if result.size() > 0:
		return result[0].collider.get_parent()
	return null
	
func get_card_with_highest_index(cards):
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index
	
	for i in range(1, cards.size()):
		var current_card = cards[i].collider.get_parent()
		if current_card.z_index > highest_z_index:
			highest_z_index = current_card.z_index
			highest_z_card = current_card
	
	return highest_z_card
