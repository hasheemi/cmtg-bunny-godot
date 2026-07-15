extends Control
## storyboard_select.gd
## Padanan Godot untuk src/pages/Bookshelf.tsx.
## Buku "Coding Bunny" dapat diklik menuju Act 1 (act1_game.tscn).
## Buku "Coming Soon" sengaja disabled dan dibuat redup.

@onready var back_button: Button = $BackButton
@onready var book_bunny: Button = $VBoxContainer/HBoxContainer/BookBunny
@onready var book_soon: Button = $VBoxContainer/HBoxContainer/BookSoon

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	book_bunny.pressed.connect(_on_book_bunny_pressed)
	# Tampilan redup untuk buku yang belum tersedia (setara class "disabled" di CSS React)
	book_soon.modulate = Color(1, 1, 1, 0.4)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/start_screen.tscn")

func _on_book_bunny_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/act1_game.tscn")
