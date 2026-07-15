# Panduan Migrasi Manual: ReactJS (Vite) → Godot Engine

Dokumen ini menjelaskan **metode/pola umum** yang dipakai untuk mengonversi
aplikasi `cmtg-bunny` (React) ke project Godot ini, supaya tim bisa melanjutkan
sendiri untuk bagian yang belum dikonversi (misal Act 2 drag-and-drop, Act 3
puzzle blok, Act 4).

Referensi kode asli: https://github.com/hasheemi/cmtg-bunny (folder `src/`)

---

## 1. Konsep Dasar: Pemetaan Istilah

| Konsep React                          | Padanan di Godot                                   |
|----------------------------------------|-------------------------------------------------------|
| Component (`.tsx`)                     | Scene (`.tscn`) + Script (`.gd`)                        |
| `react-router-dom` (`navigate('/x')`)  | `get_tree().change_scene_to_file("res://scenes/x.tscn")` |
| `useState`                             | Variabel biasa di GDScript (`var foo = ...`)             |
| `useEffect(() => {...}, [])`           | Fungsi `_ready()`                                          |
| `onClick={fn}`                         | `node.pressed.connect(fn)` (untuk `Button`) atau `gui_input` signal untuk node lain |
| CSS positioning (`top`, `left`, `%`)   | `position` / `offset_*` / `anchor_*` pada `Control` node    |
| CSS Flexbox (`display:flex`)           | `HBoxContainer` / `VBoxContainer`                          |
| CSS Grid                                | `GridContainer`                                            |
| Props / children antar component       | `@export var` di script, atau `get_node()` antar scene    |
| Drag & Drop (`onDragStart`, `onDrop`)  | `_get_drag_data()`, `_can_drop_data()`, `_drop_data()` pada `Control` |
| Touch events                            | `_gui_input(event)` dengan `InputEventScreenTouch` / `InputEventScreenDrag` |
| Emoji / ikon sementara                  | `Label`/`Button.text` (sementara) → ganti `TextureRect`/`TextureButton` saat aset final tersedia |

---

## 2. Langkah Kerja Standar per Halaman/Component

Untuk setiap file `.tsx` yang ingin dikonversi, ikuti urutan ini:

### Langkah 1 — Baca komponen React
Identifikasi:
- **State** apa saja (`useState`) → ini akan jadi variabel di `.gd`.
- **Event handler** apa saja (`onClick`, `onDrop`, dst) → ini akan jadi fungsi
  yang disambungkan lewat `signal`.
- **Elemen visual** apa saja dan bagaimana posisinya (lihat file `.css` yang
  di-import di baris atas component).
- **Navigasi**: apakah component ini memanggil `navigate(...)`? Itu artinya
  butuh transisi scene.

### Langkah 2 — Konversi posisi CSS ke koordinat piksel Godot
React/CSS memakai persentase relatif terhadap container (`top: 40%`,
`right: 8%`, dst). Godot lebih mudah dikerjakan dengan piksel absolut pada
resolusi desain tertentu (project ini pakai **1280x720**).

Rumus konversi:
```
x (dari left)   = persen_left  * lebar_layar
x (dari right)  = (1 - persen_right) * lebar_layar - lebar_elemen
y (dari top)    = persen_top   * tinggi_layar
y (dari bottom) = (1 - persen_bottom) * tinggi_layar - tinggi_elemen
```

Contoh nyata dari `Act1.tsx` (lihat `Acts.css`):
```
.item-pos-search { top: 40%; right: 8%; }
→ x = (1 - 0.08) * 1280 - 80  = 1097.6 ≈ dibulatkan 1075 (menyesuaikan lebar tombol 80px)
→ y = 0.40 * 720             = 288
```
*(Nilai akhir bisa disesuaikan lagi secara visual langsung di Godot editor.)*

### Langkah 3 — Buat scene baru (`.tscn`)
1. Klik kanan folder `scenes/` di FileSystem → **New Scene**.
2. Root node: **Control** (untuk UI/2D layar penuh).
3. Susun children node (Label, Button, TextureRect, Container, dst) mengikuti
   struktur visual dari komponen React.
4. Simpan sebagai `scenes/nama_scene.tscn`.

### Langkah 4 — Buat script (`.gd`) & sambungkan
1. Klik kanan root node scene → **Attach Script** → simpan sebagai
   `scenes/nama_scene.gd`.
2. Pindahkan logika `useState` → jadi variabel top-level di script.
3. Pindahkan logika `useEffect(() => {...}, [])` → ke dalam `_ready()`.
4. Sambungkan setiap tombol/interaksi ke fungsi lewat `.connect()` di `_ready()`,
   contoh:
   ```gdscript
   @onready var my_button: Button = $PathKeNode/MyButton

   func _ready() -> void:
       my_button.pressed.connect(_on_my_button_pressed)

   func _on_my_button_pressed() -> void:
       # logika yang sama seperti onClick di React
       pass
   ```
5. Untuk navigasi antar scene (setara `navigate('/path')`):
   ```gdscript
   get_tree().change_scene_to_file("res://scenes/nama_scene_tujuan.tscn")
   ```

### Langkah 5 — Uji coba
Jalankan scene tersebut secara langsung (**F6** di Godot, "Run Current Scene")
untuk tes cepat tanpa harus lewat `start_screen.tscn` setiap kali.

---

## 3. Contoh Kasus: Drag-and-Drop (untuk Act 2 di React)

`Act2.tsx` di React memakai HTML5 Drag & Drop API + Touch events untuk
memindahkan item dari inventory ke kanvas. Padanan di Godot memakai method
bawaan `Control`:

```gdscript
# Pada node item yang bisa di-drag (misal di dalam InventorySlot.gd)
func _get_drag_data(_at_position: Vector2) -> Variant:
    var preview := TextureRect.new()
    preview.texture = texture
    set_drag_preview(preview)
    return {"item_id": item_id}

# Pada node kanvas/area tujuan drop (misal CanvasArea.gd)
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
    return typeof(data) == TYPE_DICTIONARY and data.has("item_id")

func _drop_data(at_position: Vector2, data: Variant) -> void:
    place_item(data["item_id"], at_position)
```

Ini otomatis berfungsi untuk mouse maupun sentuhan (touch) di Godot 4, tanpa
perlu menulis handler terpisah seperti di React (`onTouchStart`,
`onTouchMove`, `onTouchEnd`).

---

## 4. Contoh Kasus: Halaman Bertahap / Multi-Act (`Comic.tsx`)

`Comic.tsx` di React menyimpan array component Act dan `currentPage` (index)
untuk membuka halaman berikutnya/sebelumnya dengan animasi flip. Padanan
paling sederhana di Godot:

- Setiap Act = 1 scene terpisah (`.tscn`) — **pendekatan yang dipakai di
  project ini** (lebih mudah dikelola per tim/desainer).
- Navigasi antar Act = `change_scene_to_file()` biasa (seperti tombol
  "Next"/"Finish" di scene ini).
- Jika butuh animasi transisi halaman (flip/slide) seperti di React, bisa
  ditambahkan lewat `AnimationPlayer` pada node transisi sebelum memanggil
  `change_scene_to_file()`.

---

## 5. Checklist Sebelum Menganggap Konversi Satu Halaman "Selesai"

- [ ] Semua tombol/interaksi di versi React sudah ada padanannya di Godot.
- [ ] Semua state (`useState`) yang memengaruhi tampilan sudah direfleksikan
      lewat variabel + fungsi refresh UI di GDScript.
- [ ] Navigasi ke/dari scene lain sudah benar (`change_scene_to_file`).
- [ ] Posisi elemen visual sudah mendekati versi React (boleh disesuaikan
      manual di editor, tidak harus pas persis).
- [ ] Placeholder aset (warna solid/emoji) sudah diberi komentar `PLACEHOLDER`
      di `.tscn`/`.gd` supaya mudah ditemukan tim desainer.
- [ ] Scene sudah dites jalan dari awal (`start_screen.tscn`) sampai ke scene
      tersebut, bukan hanya lewat "Run Current Scene".

---

## 6. Bagian yang Belum Dikonversi (Untuk Referensi Lanjutan)

Jika tim ingin melanjutkan konversi bagian lain dari React yang belum masuk
cakupan 5 scene saat ini:

- **`Act2.tsx`** (React) — drag & drop koleksi item ke kanvas bebas.
- **`Act3.tsx`** (React) — puzzle pemrograman blok (grid 8x8, command block
  `move/enter/loop`, eksekusi langkah dengan animasi & log). Ini bagian paling
  kompleks, disarankan dikerjakan terakhir dan didiskusikan dulu desain
  gameplay-nya di Godot (kemungkinan besar butuh `TileMap` + state machine
  terpisah).
- **`Act4.tsx`** (React) — belum ditinjau detail dalam konversi ini.

Semua langkah di atas (Langkah 1–5) tetap berlaku sebagai metode kerja untuk
ketiga bagian tersebut.
