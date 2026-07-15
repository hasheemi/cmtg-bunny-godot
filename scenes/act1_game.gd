extends Control
## act1_game.gd
## Padanan Godot untuk src/components/acts/Act1.tsx.
##
## Logika (sama seperti versi React):
## 1. Item tersebar di layar pada posisi TETAP (statis, tidak acak ulang tiap reload).
##    Posisi diambil dari class CSS "item-pos-*" pada Acts.css, dikonversi ke
##    koordinat piksel untuk resolusi desain 1280x720.
## 2. Saat item diklik -> pindah ke inventory.
## 3. Saat slot inventory yang terisi diklik -> item kembali ke posisi semula (frame asal).
## 4. Tombol "Finish" -> lanjut ke consequence_act1.tscn.
##
## PERBEDAAN DENGAN VERSI REACT (sesuai permintaan):
## - Inventory diletakkan di KANAN BAWAH layar, bukan di tengah bawah.
##
## CATATAN UNTUK DESAINER:
## - Emoji di bawah ini hanyalah PLACEHOLDER.
## - Untuk mengganti emoji dengan sprite/texture asli, lihat PANDUAN_ASET.md
##   bagian "Mengganti Item".

const ITEM_DATA := [
	{"id": "carrot",   "emoji": "🥕", "pos": Vector2(64, 90)},    # top:5% left:5%
	{"id": "search",   "emoji": "🔍", "pos": Vector2(1075, 336)}, # top:40% right:8%
	{"id": "computer", "emoji": "💻", "pos": Vector2(384, 568)},  # bottom:10% left:30%
	{"id": "idea",     "emoji": "💡", "pos": Vector2(880, 316)},  # bottom:45% right:25%
]

const INVENTORY_SLOTS := 9
const ITEM_SIZE := Vector2(80, 80)
const SLOT_SIZE := Vector2(56, 56)

@onready var items_layer: Control = $ItemsLayer
@onready var inventory_grid: GridContainer = $InventoryPanel/Margin/InventoryGrid
@onready var finish_button: Button = $FinishButton

var inventory: Array = []                # Array item {id, emoji} yang sedang di inventory
var item_buttons: Dictionary = {}         # id -> Button (item di dunia)
var inventory_slot_buttons: Array = []    # Array Button (9 slot tetap)

func _ready() -> void:
	_spawn_world_items()
	_spawn_inventory_slots()
	finish_button.pressed.connect(_on_finish_pressed)

## Membuat tombol item di posisi tetap (statis) sesuai ITEM_DATA
func _spawn_world_items() -> void:
	for data in ITEM_DATA:
		var btn := Button.new()
		btn.name = "Item_%s" % data["id"]
		btn.text = data["emoji"]
		btn.position = data["pos"]
		btn.size = ITEM_SIZE
		btn.add_theme_font_size_override("font_size", 40)
		btn.flat = true
		btn.pressed.connect(_on_item_pressed.bind(data))
		items_layer.add_child(btn)
		item_buttons[data["id"]] = btn

## Membuat 9 slot inventory tetap (kosong di awal)
func _spawn_inventory_slots() -> void:
	for i in range(INVENTORY_SLOTS):
		var slot := Button.new()
		slot.custom_minimum_size = SLOT_SIZE
		slot.text = ""
		slot.disabled = true
		slot.add_theme_font_size_override("font_size", 24)
		slot.pressed.connect(_on_inventory_slot_pressed.bind(i))
		inventory_grid.add_child(slot)
		inventory_slot_buttons.append(slot)

## Item diklik di dunia -> masuk ke inventory
func _on_item_pressed(data: Dictionary) -> void:
	if inventory.size() >= INVENTORY_SLOTS:
		return
	inventory.append(data)
	item_buttons[data["id"]].visible = false
	_refresh_inventory_ui()

## Slot inventory diklik -> item kembali ke posisi semula (frame asal)
func _on_inventory_slot_pressed(index: int) -> void:
	if index >= inventory.size():
		return
	var data: Dictionary = inventory[index]
	inventory.remove_at(index)
	item_buttons[data["id"]].visible = true
	_refresh_inventory_ui()

## Render ulang tampilan 9 slot berdasarkan isi array "inventory"
func _refresh_inventory_ui() -> void:
	for i in range(INVENTORY_SLOTS):
		var slot: Button = inventory_slot_buttons[i]
		if i < inventory.size():
			slot.text = inventory[i]["emoji"]
			slot.disabled = false
		else:
			slot.text = ""
			slot.disabled = true

func _on_finish_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/consequence_act1.tscn")
