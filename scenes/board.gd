extends Node2D


const CARD_WIDTH = 200
const CHARACTER_Y_POSITION = 700
const CARD_SLOT_SCENE_PATH = 'res://scenes/card_slot.tscn'
const CARD_SCENE_PATH = 'res://scenes/card.tscn'

var character_deck = ['player_base']
var card_database_reference

var center_screen_x

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	card_database_reference = preload('res://scripts/card_database.gd')
	
	center_screen_x = get_viewport().size.x / 2
	
	var card_slot = preload(CARD_SLOT_SCENE_PATH)
	var card_scene = preload(CARD_SCENE_PATH)
	
	for i in range(len(character_deck)):
		var new_character_slot = card_slot.instantiate()
		
		var new_position = Vector2(calculate_character_position(i), CHARACTER_Y_POSITION)
		new_position = Vector2(500, 500)
		
		new_character_slot.position = new_position
		var slot_image_path = 'res://assets/card_slot.png'
		new_character_slot.get_node('card_slot_image').texture = load(slot_image_path)
		
		var new_card = card_scene.instantiate()
		
		new_card.position = new_position
		new_card.card_type = 'character'
		
		var new_card_info = card_database_reference.CARDS[character_deck[i]]
	
		var card_bg_path = str('res://assets/' + new_card_info[0] + '_bg.png')
		var card_logo_path = str('res://assets/' + new_card_info[0] + '_logo.png')
		new_card.get_node('card_image').texture = load(card_bg_path)
		new_card.get_node('type').texture = load(card_logo_path)
		new_card.get_node('rank').text = str(new_card_info[1])
		$"../card_manager".add_child(new_card)
		new_card.name = 'card'



func calculate_character_position(index):
	var total_width = (character_deck.size()-1) * CARD_WIDTH
	var x_offset = center_screen_x + index * CARD_WIDTH - total_width / 2
	return x_offset



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
