extends Node2D

const CHARACTER_CARD_SCENE_PATH = 'res://scenes/character_card.tscn'
const CARD_SIZE = 200
const CHAR_GAP = 5

var card_database_reference
var characters_to_spawn = []  # set by main before _ready()
var center_screen_x

func _ready() -> void:
	card_database_reference = preload('res://scripts/card_database.gd')
	center_screen_x = get_viewport().size.x / 2

func start(characters: Dictionary) -> void:
	characters_to_spawn = characters
	_spawn_characters()

func _spawn_characters() -> void:
	var character_scene = preload(CHARACTER_CARD_SCENE_PATH)
	var keys = characters_to_spawn.keys()
	
	for i in range(keys.size()):
		var char_name = keys[i]
		var char_owner = characters_to_spawn[char_name]
		var char_data = card_database_reference.CARDS[char_name]
		var char_config = char_data[2]
		var num_types = len(char_config['types'])
		var char_width = num_types * (CARD_SIZE + CHAR_GAP)
		
		var character = character_scene.instantiate()
		character.position = Vector2(500 + i * char_width, 750)
		add_child(character)
		character.setup(char_name, char_config, char_owner)
