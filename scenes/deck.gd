extends Node2D

const CARD_SCENE_PATH = 'res://scenes/card.tscn'
const CARD_DRAW_SPEED = 0.2

var player_deck = ['hit', 'hit', 'bonk', 'deflect', 'yawn', 'shield']
var card_database_reference
var card_manager_reference

func _ready() -> void:
	player_deck.shuffle()
	$RichTextLabel.text = str(player_deck.size())
	card_database_reference = preload('res://scripts/card_database.gd')
	card_manager_reference = $"../card_manager"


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

	var new_card_info = card_database_reference.CARDS[card_drawn_name]
	var new_card_type = new_card_info[0]
	
	new_card.card_type = new_card_type
	new_card.card_rank = new_card_info[1]
	new_card.card_owner = 'player'
	
	var card_bg_path = str('res://assets/' + new_card.card_owner + '/' + new_card_type + '_bg.png')
	var card_logo_path = str('res://assets/' + new_card_type + '_logo.png')
	new_card.get_node('card_image').texture = load(card_bg_path)
	new_card.get_node('type').texture = load(card_logo_path)
	new_card.get_node('rank').text = str(new_card_info[1])
	new_card.get_node('name').text = str(card_drawn_name)
	$"../card_manager".add_child(new_card)
	new_card.name = 'card'
	
	card_manager_reference.get_hand_for_card(new_card).add_card_to_hand(new_card, CARD_DRAW_SPEED)
