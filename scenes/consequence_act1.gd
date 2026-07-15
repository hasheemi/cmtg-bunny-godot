extends Control
## consequence_act1.gd
## Scene placeholder komik untuk konsekuensi pilihan barang di Act 1.
## Menunggu aset komik final dari tim desainer (lihat PANDUAN_ASET.md).
## Tombol "Next" melanjutkan ke prolog_act2.tscn.

@onready var next_button: Button = $NextButton

func _ready() -> void:
	next_button.pressed.connect(_on_next_pressed)

func _on_next_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/prolog_act2.tscn")
