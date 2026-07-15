extends Node

@onready var walk_hbox = $PanelWalk/ScrollContainer/HBoxContainer
@onready var go_button = $GO
@onready var panel_add = $PanelAdd

# Replace with the path to your actual Bunny node in the scene tree
@onready var bunny = $Bunny 

# --- 📌 TILE MAP ASSIGNMENTS ---
# Change these numbers to match whichever Tile your Shop A, Shop B, and Home ended up as:
const SHOP_A_TILE_NAME = "Tile_1"  # If Tile_1 is your start/top-left tile, we spawn here!
const SHOP_B_TILE_NAME = "Tile_12"
const HOME_TILE_NAME   = "Tile_30"

# Objective flags
var visited_shop_a: bool = false
var visited_shop_b: bool = false
var is_currently_at_home: bool = false

# Array to store the player's programmed sequence
var command_sequence: Array[String] = []

# Step size in pixels for the grid movement (adjust to match your tile sizes!)
const TILE_SIZE: float = 64.0 

# Store the global starting position of the bunny to reset on failure
var start_global_position: Vector2

func _ready():
	# 1. Wait one frame for the layout containers to calculate their proper screen positions
	await get_tree().process_frame
	
	# 2. Find your starting tile (Change SHOP_A_TILE_NAME to HOME_TILE_NAME if you start at home)
	var spawn_tile = get_node_or_null("Panel/" + SHOP_A_TILE_NAME)
	
	if bunny and spawn_tile:
		# Calculate the absolute screen center of the tile
		var tile_center = spawn_tile.global_position + (spawn_tile.size / 2.0)
		
		# Snap the bunny using global coordinates! 🎯
		bunny.global_position = tile_center
		
		# Save this absolute location for future resets
		start_global_position = bunny.global_position 
		print("Bunny snapped globally to starting tile center: ", start_global_position)
	else:
		if bunny: start_global_position = bunny.global_position
		
	# Connect your arrow button pressed signals
	$PanelAdd/ScrollContainer/HBoxContainer/Kanan.pressed.connect(_on_arrow_pressed.bind("right"))
	$PanelAdd/ScrollContainer/HBoxContainer/Kiri.pressed.connect(_on_arrow_pressed.bind("left"))
	$PanelAdd/ScrollContainer/HBoxContainer/Atas.pressed.connect(_on_arrow_pressed.bind("up"))
	$PanelAdd/ScrollContainer/HBoxContainer/Bawah.pressed.connect(_on_arrow_pressed.bind("down"))
	
	if has_node("GO"):
		$GO.pressed.connect(_on_go_button_pressed)
	
	setup_tile_triggers()

func _on_arrow_pressed(direction: String):
	command_sequence.append(direction)
	
	var new_icon = Label.new()
	match direction:
		"right": new_icon.text = ">"
		"left": new_icon.text = "<"
		"up": new_icon.text = "^"
		"down": new_icon.text = "v"
		
	new_icon.custom_minimum_size = Vector2(60, 60)
	new_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	new_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = Color("5b5b5b")
	style_box.set_corner_radius_all(4) 
	new_icon.add_theme_stylebox_override("normal", style_box)
	
	walk_hbox.add_child(new_icon)

func _on_go_button_pressed():
	if command_sequence.is_empty():
		return
		
	panel_add.visible = false
	go_button.disabled = true
	
	# Execute movements sequentially using global screen coordinates
	for command in command_sequence:
		var target_global_position = bunny.global_position
		
		match command:
			"right": target_global_position.x += TILE_SIZE
			"left": target_global_position.x -= TILE_SIZE
			"up": target_global_position.y -= TILE_SIZE
			"down": target_global_position.y += TILE_SIZE
			
		# Animate the movement smoothly using global_position
		var tween = create_tween()
		tween.tween_property(bunny, "global_position", target_global_position, 0.4)
		
		await tween.finished
		await get_tree().create_timer(0.05).timeout

	check_final_win_condition()

# --- Objective Detection Triggers ---

func _on_shop_a_entered(body):
	if body == bunny:
		visited_shop_a = true
		print("Reached Shop A!")

func _on_shop_b_entered(body):
	if body == bunny:
		if visited_shop_a:
			visited_shop_b = true
			print("Reached Shop B after Shop A!")
		else:
			print("Visited Shop B too early! Must visit Shop A first.")

func _on_home_entered(body):
	if body == bunny:
		is_currently_at_home = true

func _on_home_exited(body):
	if body == bunny:
		is_currently_at_home = false

# --- Win / Loss Evaluator ---

func check_final_win_condition():
	if visited_shop_a and visited_shop_b and is_currently_at_home:
		print("VICTORY! You programmed the perfect loop!")
	else:
		print("Failed the logic route! Resetting puzzle...")
		await get_tree().create_timer(1.2).timeout
		reset_level()

func reset_level():
	command_sequence.clear()
	visited_shop_a = false
	visited_shop_b = false
	
	# Safely teleport back using absolute screen coordinates
	bunny.global_position = start_global_position
	
	for child in walk_hbox.get_children():
		child.queue_free()
		
	panel_add.visible = true
	go_button.disabled = false

func setup_tile_triggers():
	var shop_a_area = get_node_or_null("Panel/" + SHOP_A_TILE_NAME + "/Area2D")
	if shop_a_area: shop_a_area.body_entered.connect(_on_shop_a_entered)
		
	var shop_b_area = get_node_or_null("Panel/" + SHOP_B_TILE_NAME + "/Area2D")
	if shop_b_area: shop_b_area.body_entered.connect(_on_shop_b_entered)
		
	var home_area = get_node_or_null("Panel/" + HOME_TILE_NAME + "/Area2D")
	if home_area:
		home_area.body_entered.connect(_on_home_entered)
		home_area.body_exited.connect(_on_home_exited)
