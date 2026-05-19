extends Node2D

enum Phase {ENEMY_SETUP, PLAYER_TURN, END_TURN}


const CARD_SCENE_PATH = 'res://scenes/card.tscn'
const CARD_DRAW_SPEED = 0.2

var current_phase = Phase.ENEMY_SETUP
var card_database_reference
var encounter_data_reference
var battlefield_reference
var card_manager_reference
var enemy_hand_reference
var end_turn_button_reference

func _ready() -> void:
	card_database_reference = preload('res://scripts/card_database.gd')
	encounter_data_reference = preload('res://scripts/enemy_data.gd')
	battlefield_reference = $"../battlefield"
	card_manager_reference = $"../card_manager"
	enemy_hand_reference = $"../enemy_hand"
	end_turn_button_reference = $"../CanvasLayer/turn_button"
	end_turn_button_reference.connect('pressed', end_turn)
	enemy_hand_reference.connect('hand_changed', _update_end_turn_button)

func start_enemy_setup() -> void:
	current_phase = Phase.ENEMY_SETUP
	_place_encounter_cards('bob')
	start_player_turn()

func _place_encounter_cards(encounter_key: String) -> void:
	var encounter = encounter_data_reference.ENCOUNTERS[encounter_key]
	
	for card_data in encounter['cards']:
		var card_name = card_data[0]
		var target_char_name = card_data[1]
		var target_rank = card_data[2]
		var target_type = card_data[3]
		
		# validate against card_database
		var db_entry = card_database_reference.CARDS[card_name]
		var db_type = db_entry[0]
		var db_rank = db_entry[1]
		
		if db_type != target_type or db_rank != target_rank:
			push_error('Encounter mismatch for card: ' + card_name + 
					   ' expected type=' + target_type + ' rank=' + str(target_rank) +
					   ' but database has type=' + db_type + ' rank=' + str(db_rank))
			continue
		
		# find target character on battlefield
		var target_character = _find_character(target_char_name)
		if not target_character:
			push_error('Character not found on battlefield: ' + target_char_name)
			continue
		
		# find the target slot
		var target_slot = _find_slot(target_character, target_rank, target_type)
		if not target_slot:
			push_error('Slot not found for: ' + target_char_name + ' rank=' + str(target_rank) + ' type=' + target_type)
			continue
		
		# instantiate and place the card
		var card_scene = preload(CARD_SCENE_PATH)
		var new_card = card_scene.instantiate()
		new_card.card_type = db_type
		new_card.card_rank = db_rank
		new_card.card_owner = 'enemy'
		
		var card_bg_path = 'res://assets/enemy/' + db_type + '_bg.png'
		new_card.get_node('card_image').texture = load(card_bg_path)
		new_card.get_node('rank').text = str(db_rank)
		new_card.get_node('name').text = str(card_name)
		
		card_manager_reference.add_child(new_card)
		new_card.name = card_name
		
		target_slot.card_in_slot = true
		target_slot.card = new_card
		new_card.card_slot = target_slot
		new_card.global_position = target_slot.global_position
		new_card.z_index = 1
		
		target_character.recompute_graph(card_manager_reference)

func _find_character(char_name: String) -> Node:
	for child in battlefield_reference.get_children():
		if child.character_name == char_name:
			return child
	return null

func _find_slot(character: Node, rank: int, type: String) -> Node:
	for slot in character.get_children():
		if slot.has_method('is_valid_for_card') and slot.slot_rank == rank and slot.slot_type == type:
			return slot
	return null

func start_player_turn() -> void:
	current_phase = Phase.PLAYER_TURN
	_update_end_turn_button()

func _update_end_turn_button() -> void:
	var enemy_cards_present = enemy_hand_reference.enemy_hand.size() > 0
	end_turn_button_reference.disabled = enemy_cards_present
	if enemy_cards_present:
		end_turn_button_reference.get_node('turn_button_text').text = 'cannot\nend turn'
	else:
		end_turn_button_reference.get_node('turn_button_text').text = 'end turn'
	

func end_turn() -> void:
	current_phase = Phase.END_TURN
	_cleanup_enemy_cards()
	_discard_player_cards()
	# damage calculation will go here
	start_enemy_setup()

func _cleanup_enemy_cards() -> void:
	for card in card_manager_reference.get_children():
		if card.card_owner == 'enemy':
			if card.card_slot:
				card.card_slot.card_in_slot = false
				card.card_slot.card = null
				card.card_slot.owner_character.recompute_graph(card_manager_reference)
			card.queue_free()
	# clear enemy hand
	for card in enemy_hand_reference.enemy_hand.duplicate():
		enemy_hand_reference.remove_card_from_hand(card)
		card.queue_free()

func _discard_player_cards() -> void:
	for card in card_manager_reference.get_children():
		if card.card_owner == 'player' and card.card_slot:
			card.card_slot.card_in_slot = false
			card.card_slot.card = null
			card.card_slot = null
			card.queue_free()
			# in the future: add to discard pile instead of queue_free
