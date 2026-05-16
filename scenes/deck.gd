extends Node2D

const CARD_SCENE_PATH = 'res://scenes/card.tscn'
const CARD_DRAW_SPEED = 0.2

var player_deck = ['player_base', 'attack_1', 'attack_2', 'defend_1', 'special_1']
var card_database_reference

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player_deck.shuffle()
	$RichTextLabel.text = str(player_deck.size())
	card_database_reference = preload('res://scripts/card_database.gd')


# Called every frame. 'delta' is the elapsed time since the previous frame.
func draw_card():
	var card_drawn_name = player_deck[0]
	player_deck.erase(card_drawn_name)
	
	# if no cards left in the deck
	if player_deck.size() == 0:
		$Area2D/CollisionShape2D.disabled = true
		$Sprite2D.visible = false
		$RichTextLabel.visible = false
	
	$RichTextLabel.text = str(player_deck.size())
	var card_scene = preload(CARD_SCENE_PATH)
	var new_card = card_scene.instantiate()
	
	var new_card_lut = card_database_reference.CARDS[card_drawn_name]
	var new_card_type_name = card_database_reference.TYPES[new_card_lut[0]]
	
	var card_bg_path = str('res://assets/' + new_card_type_name + '_bg.png')
	var card_logo_path = str('res://assets/' + new_card_type_name + '_logo.png')
	new_card.get_node('card_image').texture = load(card_bg_path)
	new_card.get_node('type').texture = load(card_logo_path)
	new_card.get_node('rank').text = str(new_card_lut[1])
	$"../card_manager".add_child(new_card)
	new_card.name = 'card'
	
	$"../player_hand".add_card_to_hand(new_card, CARD_DRAW_SPEED)
