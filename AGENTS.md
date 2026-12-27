# AGENTS.md

Godot 4.7.2 2D game, GDScript only. No build step, no tests, no CI, no addons.
`project.godot` `run/main_scene` = `res://Scenes/Cutscenes/prolog.tscn` (cutscene). Gameplay scene = `Scenes/main.tscn`.

## Verify changes

Engine binary on this machine (use the `_console.exe` so `print()`/errors show):

```powershell
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --check-only --script res://Scenes/Cutscenes/cutscene_player.gd
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . res://Scenes/Cutscenes/konflik_penculikan.tscn --quit-after 200
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --headless --path . --quit    # prolog, 1 frame, no errors
& 'D:\Godot\Godot_v4.7.2-stable_win64_console.exe' --path .                      # play for real, needs a display
```

The scene variant catches runtime-only errors (missing animations, bad node paths) that `--check-only` cannot. That is the whole test strategy. In the editor use **F6** to preview a cutscene, not F5 (F5 = prolog).

## Architecture

- `player.tscn` + `Assets/Characters/player/player.gd`: player node group is `player`; five skills are gated by `unlocked_skills` (press `U` to unlock the next one for testing).
- Attack damage travels as hitbox metadata: `punch_hitbox.set_meta("damage", 25)` in player `_ready()`. Receivers (`gorilla.gd`, `kurungan_raib.gd`) ignore damage from anything not in group `player_attack`.
- `gorilla.tscn` turns from dark to purified at 0 HP and unlocks `pukulan_berdentum`. `kurungan_raib.tscn` and `bola_energi.tscn` are **not** instanced in `main.tscn`; run them standalone.
- UI scripts (`Scenes/hearts.gd`, `skill_bar.gd`, `game_over_panel.gd`) get the player via hardcoded `get_node("../../Player")`, so they must stay exactly two levels below `Main`.
- In `main.tscn` the Gorilla instance is parented under `CanvasLayer/SkillBar` (outside the ground node, unaffected by any camera).

## Cutscene pipeline

Two folders, both at root: `Assets/Cutscenes/<tahap>/` (final illustration PNGs, listed in each `README_ASSETS.txt`) and `Scenes/Cutscenes/` (scenes + master script).

| File | Fungsi |
|---|---|
| `Scenes/Cutscenes/cutscene_player.tscn` | Master `CanvasLayer`. **Jangan taruh timeline di sini.** |
| `Scenes/Cutscenes/cutscene_player.gd` | Script master: slide, teks, efek cast, skip, pindah scene. |
| `Scenes/Cutscenes/prolog.tscn` | 47.25 s, 3 adegan. `next_scene_path` → `konflik_penculikan.tscn`. |
| `Scenes/Cutscenes/konflik_penculikan.tscn` | 30.6 s, adegan 4 (Raib diculik). `next_scene_path` → `konflik_bantuan_ilo.tscn`. |
| `Scenes/Cutscenes/konflik_bantuan_ilo.tscn` | 33.6 s, adegan 5 (minta bantuan Ilo). `next_scene_path` → `konflik_perjalanan_tishri.tscn`. |
| `Scenes/Cutscenes/konflik_perjalanan_tishri.tscn` | 22 s, adegan 6 (kapsul terbang ke Perpustakaan Tishri). `next_scene_path` → `konflik_perpustakaan_tishri.tscn`. |
| `Scenes/Cutscenes/konflik_perpustakaan_tishri.tscn` | 24 s, adegan 7 (memasuki perpustakaan, diarahkan penjaga). `next_scene_path` → `konflik_pertemuan_av.tscn`. |
| `Scenes/Cutscenes/konflik_pertemuan_av.tscn` | 27 s, adegan 8 (pertemuan dengan Av di ruangannya). `next_scene_path` → `konflik_peta_penyelamatan.tscn`. |
| `Scenes/Cutscenes/konflik_peta_penyelamatan.tscn` | 48.3 s, adegan 9 (pengantar sebelum peta, close-up peta dengan rute Kota Ilios → Peternakan Lebah → Wilayah Gorila → Lorong Tikus Bawah Tanah → Persembunyian Tamus, respons setelah peta + perpisahan dengan Ily). `next_scene_path` → `res://level_ilios.tscn` (gameplay Kota Ilios). |
| `Scenes/Cutscenes/transisi_map.tscn` | 3.5 s transisi map, **tidak** di-instance di mana pun. |
| `Scenes/portal_transisi.gd` | Skrip `Area2D` pemicu transisi; pasang di scene gameplay. |

Alur: `prolog` → `konflik_penculikan` → `konflik_bantuan_ilo` → `konflik_perjalanan_tishri` → `konflik_perpustakaan_tishri` → `konflik_pertemuan_av` → `konflik_peta_penyelamatan` → `level_ilios.tscn` (gameplay Kota Ilios). Tiap scene memakai `cutscene_player.tscn` dan hanya menimpa `next_scene_path` + `libraries` milik `AnimationPlayer` (index node `AnimationPlayer` = **8**; menambah node root menggeser index ini).

Node di master: `Background`, `SlideImage`, `CastTemplate` (`PortalEffect`, `AuraEffect`, `CharIlo`, `CharAli`, `CharRaib`, `CharSeli`, `CharTamus`, `CharIly`, `CharAv`, `BindEffect`), `InsetImage`, `EffectOverlay`, `FlashOverlay`, `DialogueBox/MarginContainer/VBoxContainer/NarrativeText|SkipHint`, `Bubble/Margin/HBox/SpeakerIcon|VBox/Nama|Teks`, `FadeOverlay`, `AnimationPlayer`.

### Method publik `cutscene_player.gd`

Export: `next_scene_path: String` (`@export_file("*.tscn")`), `anim_name = "play_cutscene"`, `bisa_di_skip = true`. Cutscene auto-play (mode Auto default; Manual diatur lewat HUD).

| Method | Parameter | Guna |
|---|---|---|
| `set_slide` | `image_path: String, fallback_chars: Array[String] = [], show_portal = false, pose = "idle"` | PNG ada → `SlideImage`; belum ada → `CastTemplate`. Selalu reset scale/modulate/Bind/Flash + kill tween adegan dulu. |
| `slide_track` | `image_path: String, chars: Array = [], show_portal = false, pose = "idle"` | Pembungkus untuk Call Method Track (lihat gotcha). |
| `tampilkan_teks` | `teks: String, durasi_ketik = 1.8` | Tween `visible_ratio` RichTextLabel. |
| `ikat_raib_energi_hijau` | `aktif: bool` | Raib pose `hurt`/`idle` + tint hijau + `BindEffect` menempel. |
| `tarik_raib_ke_portal` | `durasi_tarik = 0.6, durasi_masuk = 0.8` | Raib+Bind meluncur ke Tamus, lalu Raib/Bind/Tamus/Aura mengecil + memudar. |
| `kejar_dan_tutup_portal` | `durasi_kejar = 0.9, durasi_tutup = 0.4` | Ali & Seli pose `run` maju, lalu portal menyusut + `FlashOverlay` (220/255 → 0). |
| `bicara` | `nama: String, teks: String, durasi_ketik = 1.2` | Bubble percakapan di atas kepala pembicara + close-up `1.35x` saat `CastTemplate` aktif; saat `SlideImage` full-screen, bubble muncul di tengah atas dan menampilkan `SpeakerIcon` karakter jika `nama` terdaftar. |
| `tutup_bicara` | — | Sembunyikan bubble + `SpeakerIcon` dan kembalikan skala karakter; otomatis dipanggil `set_slide()`. |

Tiga helper efek itu hanya jalan saat `CastTemplate` aktif. `pose` yang dikenal: `idle`, `walk`, `run`, `combat`, `hurt`; pose yang filenya tidak ada otomatis di-scan/di-fallback ke `idle` (contoh: `ilo` tak punya `push`). Tiket input: klik kiri/`ui_accept` menuntaskan ketikan atau melanjutkan mode Manual; `Esc`/`ui_cancel` atau tombol HUD `Lewati >>` langsung skip ke `next_scene_path`; animasi habis tetap auto-advance.

UX pemutar diwarisi semua cutscene: HUD programatik `CutsceneHUD` di pojok kanan atas (`Mode: Auto/Manual`, `Kecepatan: 1x/1.5x/2x`, `Lewati >>`) dibuat di `_ready()` — jangan dijadikan node root `.tscn`. Mode & kecepatan disimpan di static var `_pref_manual`/`_pref_kecepatan`; tahan `Ctrl` atau klik kanan = `3x` sementara. Mode Auto tidak pernah mem-pause `AnimationPlayer` (teks berjalan paralel, `animation_finished` langsung menuntaskan teks lalu pindah scene); hanya Manual yang mem-pause dan menunggu klik. `SkipHint` mengikuti state.

## Mapping aset terverifikasi

Karakter (`<folder>/<prefix>_<frame>.png`; constant `KARAKTER` di `cutscene_player.gd`):

| Nama | Folder | idle | walk | run | combat | hurt |
|---|---|---|---|---|---|---|
| `ali` (player) | `Assets/Characters/player` | `idle_0` | `walk_2` | `run_2` | `push_0` | `hurt_0` |
| `ilo` | `Assets/Characters/ilo` | `idle_0` | `walk_2` | — | `idle_0` (fallback) | `hurt_0` |
| `raib` | `Assets/Characters/raib` | `idle_0` | `walk_2` | `run_2` | `push_0` | `hurt_0` |
| `seli` | `Assets/Characters/seli` | `idle_0` | `walk_2` | `run_2` | `push_0` | `hurt_0` |
| `ily` | `Assets/Characters/ily` | `idle_0` | `walk_2` | `run_2` | `push_0` | `hurt_0` |
| `penjaga` | `Assets/Characters/tikus_penjaga` | `idle_0` | `walk_2` | — | — | `hurt_0` |
| `tamus` | `Assets/Characters/tamus` | `idle_0` | `walk_2` | `run_2` | `cast_0` | `hurt_0` |
| `av` | `Assets/Characters/av` | `idle_0` | `walk_2` | — | — | `hurt_0` |

Efek (`constant EFEK`): portal `Assets/Effect/skills/tamus_portal/loop_0.png` (96x128), aura `.../tamus_energi_hijau/bola_loop_0.png` (40x32), ikatan `.../tamus_energi_hijau/ikatan_0.png` (64x112), placeholder peta `.../resonansi_matahari/kumpul_5.png` (192x192, matahari). Map full-screen Adegan 9: `Assets/Effect/skills/map/map.jpeg`. `kurungan_0..5` (112x128) belum dipakai. Ikon skill 32x32 di `Assets/Effect/skills/ikon/`.

## Aturan teknis

- **Viewport 1152x648** (default engine). `project.godot` tidak menyimpannya — editor menghapus setting yang sama dengan default, jadi jangan andalkan baris `window/size/*`. Konstanta tata letak cutscene mengikuti: tengah `(576, 324)`, dasar karakter `y = 500`, `DialogueBox` 140 px, slot karakter 210 px, skala sprite 2.0.
- **Jangan tulis `uid://` palsu** di `.tscn`. Scene baru boleh tanpa `uid` dan di-`ext_resource` lewat `path` saja; `uid` = string yang benar-benar digenerate Godot (`.gd.uid` / header scene).
- **Deteksi player** = `body.is_in_group("player")` (root `player.tscn` `CharacterBody2D` punya group `player`), bukan cek nama node.
- Call Method Track mengirim argumen sebagai `Array` tanpa tipe, sedangkan `set_slide` minta `Array[String]` → track **wajib** memanggil `slide_track`. Pemanggilan method track juga tertunda satu frame (saat tes manual perlu `await process_frame` setelah `advance()`).
- Selalu reset efek di awal adegan lewat `set_slide()`; helper efek memakai satu `Tween` (`_tween_adegan`) yang otomatis di-kill saat slide berganti. Jangan biarkan tween helper hidup melewati ganti adegan.
- Scene bersifat UID-based (`uid://`, node `unique_id`). Editor akan menulis ulang `.tscn`/`project.godot` saat disimpan (index node, format `libraries/`, `unique_id`) — itu noise normal, bukan kerusakan.

## Conventions

- Domain names are Indonesian (`tameng_transparan`, `petir_biru`, `kurungan`); functions/variables are English. Comments and `print()` text are Indonesian.
- A skill key must agree in four places: `unlocked_skills` in `player.gd`, `skill_icons` in `Scenes/skill_bar.gd`, the `Assets/Effect/skills/<key>/` folder, and its `skill_<x>` input action in `project.godot`.
- Animation names are case-sensitive and follow the sprite frame prefixes (`walk_0..5` → `"walk"`). Check the `SpriteFrames` in the `.tscn` before calling `play()`: `CageSprite` has `"Kurungan"`/`"Hancur"` while `kurungan_raib.gd` plays lowercase, so that scene already errors at runtime.

## Gotchas

- Input action is `Move_up` with a capital M; the other movement actions are lowercase (`move_down`, `move_left`, `move_right`).
- `Assets/` ada di `.gitignore`, jadi sprite, `player.gd`, dan `Assets/Cutscenes/README_ASSETS.txt` **tidak** ikut commit biasa — perlu `git add -f Assets` (atau hapus baris `Assets` di `.gitignore`).
- Cutscene selalu fallback ke `CastTemplate` selama PNG ilustrasi belum ada; menaruh PNG dengan nama yang terdaftar di `README_ASSETS.txt` langsung mengubah tampilan tanpa edit scene.
