# Coding Bunny — Godot Engine Project

Hasil konversi storyboard interaktif **Coding Bunny** dari ReactJS + Vite ke **Godot Engine 4.x**.

- Sumber asli (ReactJS): https://github.com/hasheemi/cmtg-bunny
- Live demo asli: https://cmtg-bunny.vercel.app/

## Cara Membuka Project

1. Install [Godot Engine 4.3+](https://godotengine.org/download) (versi Standard, bukan .NET, karena project ini pakai GDScript).
2. Buka Godot → **Import** → pilih folder `project/` (folder yang berisi `project.godot`).
3. Tekan **F5** atau tombol Play di kanan atas untuk menjalankan.
4. Scene yang jalan pertama kali: `scenes/start_screen.tscn`.

## Struktur Project

```
project/
├── scenes/
│   ├── start_screen.tscn / .gd        # Scene 1: Halaman awal
│   ├── storyboard_select.tscn / .gd   # Scene 2: Pilihan storyboard
│   ├── act1_game.tscn / .gd           # Scene 3: Act 1 - pilih barang
│   ├── consequence_act1.tscn / .gd    # Scene 4: Placeholder komik konsekuensi
│   ├── prolog_act2.tscn / .gd         # Scene 5: Placeholder komik prolog Act 2
├── assets/
│   ├── backgrounds/   # taruh background final di sini
│   ├── items/          # taruh texture item final di sini
│   ├── comics/         # taruh gambar komik final di sini
│   └── fonts/           # taruh font final di sini
└── project.godot
```

Lihat **`PANDUAN_ASET.md`** untuk cara mengganti placeholder dengan aset final,
dan **`PANDUAN_MIGRASI_MANUAL.md`** untuk cara mem-port ulang bagian React lain secara manual.

## Alur Scene (Flow)

```
start_screen  ──(Start)──►  storyboard_select
                                   │
                        (klik buku "Coding Bunny")
                                   ▼
                              act1_game  ──(Finish)──►  consequence_act1
                                                                 │
                                                            (Next)
                                                                 ▼
                                                          prolog_act2
```

- Buku **"Coming Soon"** di `storyboard_select` sengaja **disabled** dan tampilan redup
  (`modulate` alpha 0.4), sama seperti class `.disabled` di CSS React.

## Pemetaan Scene React → Godot

| React (asli)                              | Godot (hasil konversi)     | Keterangan |
|--------------------------------------------|-----------------------------|------------|
| `src/pages/Home.tsx`                       | `start_screen.tscn`         | 1:1 |
| `src/pages/Bookshelf.tsx`                  | `storyboard_select.tscn`    | 1:1 |
| `src/components/acts/Act1.tsx`             | `act1_game.tscn`             | Logika sama; posisi item diambil dari class CSS `item-pos-*` di `Acts.css` lalu dikonversi ke koordinat piksel. Inventory sengaja dipindah ke **kanan bawah** sesuai permintaan (React aslinya di tengah bawah). |
| Bagian "konsekuensi" di `Comic.tsx`/Act2   | `consequence_act1.tscn`      | Dibuat sebagai **placeholder komik statis** (bukan drag-and-drop interaktif seperti `Act2.tsx` di React), karena aset komik final masih menunggu tim desainer. |
| Awal `Act2.tsx` (prolog)                   | `prolog_act2.tscn`           | Placeholder komik, tombol "Next" dinonaktifkan karena scene lanjutan belum dalam cakupan. |

## Item di Act 1 (sesuai kode asli `Act1.tsx`)

| id       | emoji placeholder | posisi CSS asli        |
|----------|--------------------|--------------------------|
| carrot   | 🥕                 | top: 5%, left: 5%        |
| search   | 🔍                 | top: 40%, right: 8%      |
| computer | 💻                 | bottom: 10%, left: 30%   |
| idea     | 💡                 | bottom: 45%, right: 25%  |

Emoji ini hanya **placeholder text** di dalam `Button`. Untuk mengganti dengan sprite
asli, ikuti `PANDUAN_ASET.md`.

## Catatan Cakupan (Scope)

Repository React aslinya sebenarnya punya 4 "Act" di dalam halaman `Comic.tsx`
(Act1 = pilih barang, Act2 = drag-and-drop koleksi item ke kanvas, Act3 = puzzle
pemrograman blok/grid, Act4 = konten lanjutan). Konversi di project ini **fokus
pada 5 scene sesuai permintaan awal** (start → bookshelf → Act1 game → placeholder
komik konsekuensi → placeholder prolog Act2). Act3 (puzzle blok) dan Act4 dari
React **belum dikonversi** karena kompleksitasnya besar (state machine command
block, grid 8x8, animasi eksekusi langkah) dan berada di luar cakupan yang diminta.
Jika nanti dibutuhkan, `prolog_act2.gd` sudah diberi komentar contoh cara
menyambungkan ke scene Act 2 baru.

## Teknologi

- Godot Engine 4.3+ (GDScript, tidak pakai C#)
- Resolusi desain: 1280x720, `stretch mode: canvas_items`, `aspect: keep`
