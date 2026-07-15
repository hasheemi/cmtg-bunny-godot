# Panduan Mengganti Aset (Background & Item)

Dokumen ini untuk tim **desainer** yang akan mengganti placeholder (warna
solid/emoji) dengan aset final. Tidak perlu menulis kode — cukup ikuti
langkah-langkah di Godot Editor.

---

## 1. Persiapan File

Sebelum mulai, siapkan file dengan ketentuan berikut:

| Jenis aset   | Format          | Ukuran disarankan          | Folder tujuan            |
|--------------|-----------------|------------------------------|---------------------------|
| Background   | PNG / JPG       | 1280x720 (atau kelipatannya, rasio 16:9) | `assets/backgrounds/` |
| Item/barang  | PNG (latar transparan) | 128x128 atau 256x256 px | `assets/items/`       |
| Komik/ilustrasi | PNG / JPG    | bebas, rasio ± 4:3 lebih disarankan | `assets/comics/`  |
| Font         | TTF / OTF       | -                             | `assets/fonts/`           |

Salin file ke folder yang sesuai. Godot otomatis meng-import file begitu
project dibuka/file ditambahkan (muncul file `.import` pendamping — ini normal,
tidak perlu dihapus).

---

## 2. Mengganti Background

Setiap scene punya node bernama **`Background`** (tipe `ColorRect`, warna
solid) yang jadi placeholder. Cara mengganti:

1. Buka scene yang ingin diubah, contoh `scenes/start_screen.tscn`.
2. Di panel **Scene** (kiri atas), klik kanan node **`Background`** → **Delete Node**.
3. Klik kanan node root (`StartScreen`) → **Add Child Node** → cari **`TextureRect`** → **Create**.
4. Ganti nama node baru itu menjadi `Background` (klik 2x pada nama node).
5. **Geser node `Background` ke posisi paling atas** dalam urutan children (drag di
   panel Scene), supaya berada di paling belakang secara visual.
6. Di panel **Inspector** (kanan):
   - **Texture** → klik dropdown → **Quick Load** → pilih file dari `assets/backgrounds/`.
   - **Layout** → klik ikon anchor (kotak biru di toolbar viewport) → pilih **Full Rect**
     supaya background otomatis memenuhi layar.
   - **Expand Mode** → pilih `Ignore Size` atau `Fit Width And Height` supaya gambar
     menyesuaikan ukuran layar tanpa distorsi berlebihan (`Stretch Mode` → `Keep Aspect Covered`
     biasanya hasil paling rapi).
7. Simpan scene (**Ctrl+S**).

Ulangi langkah yang sama untuk scene lain: `storyboard_select.tscn`,
`act1_game.tscn`, `consequence_act1.tscn`, `prolog_act2.tscn`.

---

## 3. Mengganti Item (Act 1 — barang yang bisa diklik)

Item di `act1_game.tscn` **dibuat otomatis lewat kode** (`act1_game.gd`), bukan
digambar manual di scene, supaya lebih mudah diubah. Yang perlu diganti hanya
bagian `ITEM_DATA` di file `scenes/act1_game.gd`:

```gdscript
const ITEM_DATA := [
    {"id": "carrot",   "emoji": "🥕", "pos": Vector2(64, 90)},
    {"id": "search",   "emoji": "🔍", "pos": Vector2(1075, 336)},
    {"id": "computer", "emoji": "💻", "pos": Vector2(384, 568)},
    {"id": "idea",     "emoji": "💡", "pos": Vector2(880, 316)},
]
```

Untuk desainer yang belum familiar dengan kode, dua opsi:

**Opsi A — paling mudah, minta bantuan programmer:**
Kirim file gambar item ke folder `assets/items/` dengan nama sesuai `id`
(contoh: `carrot.png`, `search.png`, dst). Programmer akan mengubah kode
`_spawn_world_items()` agar memakai `TextureButton` dengan gambar tersebut,
bukan lagi teks emoji.

**Opsi B — desainer langsung mengedit (perlu sedikit familiar dengan Godot):**
1. Simpan file gambar ke `assets/items/`, contoh `assets/items/carrot.png`.
2. Buka `scenes/act1_game.gd`.
3. Cari fungsi `_spawn_world_items()`, ganti bagian pembuatan `Button` teks
   menjadi `TextureButton` dengan gambar, contoh:

   ```gdscript
   var btn := TextureButton.new()
   btn.texture_normal = load("res://assets/items/%s.png" % data["id"])
   btn.position = data["pos"]
   btn.size = ITEM_SIZE
   btn.pressed.connect(_on_item_pressed.bind(data))
   items_layer.add_child(btn)
   item_buttons[data["id"]] = btn
   ```
4. Simpan file, jalankan ulang (F5) untuk melihat hasilnya.

Posisi item (`pos`) bisa disesuaikan bebas — cukup ubah angka `Vector2(x, y)`,
di mana `x` dan `y` dalam satuan piksel terhadap layar 1280x720.

---

## 4. Mengganti Komik Placeholder (Consequence & Prolog)

1. Buka `scenes/consequence_act1.tscn` (atau `prolog_act2.tscn`).
2. Hapus node **`ComicLabel`** (teks placeholder) di dalam `ComicPanel`.
3. Tambahkan **`TextureRect`** baru di dalam `ComicPanel`, set **Texture** ke
   file dari `assets/comics/`, set anchor **Full Rect**.
4. Simpan scene.

Jika komik terdiri dari beberapa panel/halaman, beri tahu programmer — struktur
scene bisa diperluas menjadi beberapa `TextureRect` dengan tombol
navigasi antar panel (mirip carousel), mengikuti pola yang sudah ada di
`Comic.tsx` pada versi React (`turnPage`).

---

## 5. Font Kustom (Opsional)

1. Simpan file font ke `assets/fonts/`.
2. Di Godot: **Project → Project Settings → GUI → Theme → Custom Font**, pilih
   file font, atau buat `Theme` resource (`.tres`) untuk konsistensi di semua scene.
3. Terapkan Theme tersebut ke node root tiap scene lewat properti **Theme** di Inspector.

---

## Tips Umum

- Setelah mengganti aset apa pun, selalu **Ctrl+S** untuk menyimpan scene sebelum
  menjalankan ulang project.
- Jangan mengubah nama node yang dipakai script (`Background`, `ItemsLayer`,
  `InventoryPanel`, dst) kecuali sekalian menyesuaikan path di file `.gd` terkait
  (`$NamaNode`).
- Jika ragu, kerjakan di scene duplikat dulu (klik kanan scene di FileSystem →
  Duplicate) supaya versi asli tetap aman sebagai cadangan.
