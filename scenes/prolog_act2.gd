extends Control
## prolog_act2.gd
## Scene placeholder komik untuk prolog Act 2.
## Tombol "Next" sengaja dinonaktifkan karena scene lanjutan (Act 2 gameplay)
## belum termasuk dalam cakupan konversi ini.
##
## Jika suatu saat Act 2 (dan seterusnya) ingin dilanjutkan, aktifkan
## kembali tombol ini di prolog_act2.tscn lalu hubungkan sinyal "pressed"
## ke change_scene_to_file() menuju scene Act 2 yang baru, contoh:
##
##     next_button.pressed.connect(func():
##         get_tree().change_scene_to_file("res://scenes/act2_game.tscn")
##     )

func _ready() -> void:
	pass
