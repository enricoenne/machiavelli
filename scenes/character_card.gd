extends Node2D

const SLOT_SCENE_PATH = 'res://scenes/card_slot.tscn'
const SLOT_SIZE = 200
const SLOT_GAP = 5

var character_name = null
var grid_config = null  # {ranks: int, types: [String]}

var card_owner = null  # 'player' or 'enemy'

var hp = 10             # placeholder, we'll hook this to database later

func setup(char_name: String, config: Dictionary, owner: String) -> void:
	character_name = char_name
	card_owner = owner
	grid_config = config
	var texture_path_bg = str('res://assets/' + card_owner + '/character_bg.png')
	var texture_path_character = str('res://assets/' + character_name + '.png')
	
	$card_image.texture = load(texture_path_bg)
	$character.texture = load(texture_path_character)
	$name.text = char_name
	
	_spawn_slots()

func _spawn_slots() -> void:
	var types = grid_config['types']
	var ranks = grid_config['ranks']
	var slot_scene = preload(SLOT_SCENE_PATH)
	
	var total_width = types.size() * (SLOT_SIZE + SLOT_GAP) - SLOT_GAP
	var x_start = (SLOT_SIZE - total_width) / 2  # center grid over character card
	
	for r in range(1, ranks + 1):
		for t in range(types.size()):
			var slot = slot_scene.instantiate()
			slot.slot_type = types[t]
			slot.slot_rank = r
			slot.owner_character = self
			slot.position = Vector2(
				x_start + t * (SLOT_SIZE + SLOT_GAP),
				-r * (SLOT_SIZE + SLOT_GAP)
			)
			slot.z_index = -2
			var slot_bg_path = 'res://assets/card_slot_' + types[t] + '.png'
			slot.get_node('card_slot_image').texture = load(slot_bg_path)
			slot.get_node('rank').text = str(r)
			add_child(slot)
	
	for slot in get_children():
		if slot.has_method('update_visual'):
			slot.update_visual()

func recompute_graph(card_manager) -> void:
	# clear all connections
	for slot in get_children():
		if slot.has_method('compute_parents'):
			slot.parents = []
			slot.children = []
	
	# recompute parents and wire children
	for slot in get_children():
		if not slot.has_method('compute_parents'):
			continue
		slot.parents = slot.compute_parents()
		for parent in slot.parents:
			if parent.has_method('compute_parents') and not slot in parent.children:
				parent.children.append(slot)
	
	# cascade any filled slot not connected to root
	for slot in get_children():
		if slot.has_method('compute_parents') and slot.card_in_slot and not is_connected_to_root(slot):
			slot.remove_card_and_cascade(card_manager)
	
	# update visuals
	for slot in get_children():
		if slot.has_method('update_visual'):
			slot.update_visual()

func is_connected_to_root(slot) -> bool:
	var visited = []
	return _can_reach_root(slot, visited)

func _can_reach_root(slot, visited) -> bool:
	if slot == self:  # reached the character root
		return true
	if slot in visited:  # avoid cycles
		return false
	visited.append(slot)
	for parent in slot.parents:
		if _can_reach_root(parent, visited):
			return true
	return false
