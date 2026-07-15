extends Control
## start_screen.gd
## Padanan Godot untuk src/pages/Home.tsx pada versi ReactJS.
## Menampilkan judul "Coding Bunny" dan tombol "Start" yang mengarah ke
## halaman pemilihan storyboard (setara navigate('/bookshelf')).

@onready var start_button: Button = $CenterContainer/Panel/Margin/VBoxContainer/StartButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/storyboard_select.tscn")
