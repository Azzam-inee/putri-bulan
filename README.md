<p align="center">
  <img src="logo_readme.jpeg" alt="Putri Bulan" width="420">
</p>

# Putri Bulan

**Putri Bulan** adalah game 2D Action-Adventure bergaya *pixel art* yang dikembangkan menggunakan **Godot Engine 4.7.2** dengan bahasa **GDScript**. Ceritanya terinspirasi dari dunia serial novel *Bumi* & *Bulan* karya Tere Liye.

Ali dan Seli berpetualang mengejar Tamus yang telah menculik Raib (Putri Bulan) menggunakan portal energi gelap. Perjalanan mereka membawa dari **Kota Ilios** menuju **Perpustakaan Kota Tishri**, berpindah dari satu lokasi ke lokasi lain sambil mengalahkan makhluk yang terkena energi gelap — mulai dari kawanan **Lebah** di peternakan, **Gorila** di wilayahnya, hingga konfrontasi melawan **Tamus** dan misi membebaskan Raib dari kurungan.

---

## Fitur Utama & Alur Permainan

### Mekanik Gameplay

- **Eksplorasi level 2D** — level *side-scrolling* dengan platform, lantai, latar ilustrasi, dan portal (`PortalLevel`) untuk berpindah ke scene berikutnya.
- **Pertarungan & Skill Bar** — Ali dapat mendorong (`push`) dan menggunakan lima skill yang terbuka secara bertahap:
  1. **Tameng Transparan** (`tameng_transparan`) — perisai sementara yang menahan serangan.
  2. **Pukulan Berdentum** (`pukulan_berdentum`) — serangan gelombang kejut di depan Ali.
  3. **Teknik Kinetik** (`teknik_kinetik`) — menyerap energi lalu melompat lebih tinggi.
  4. **Petir Biru** (`petir_biru`) — sambaran petir berjangkauan ke depan.
  5. **Resonansi Matahari** (`resonansi_matahari`) — ultimate berdamage besar (satu-satunya yang mampu memecah segel `kurungan_raib`).
  - Ikon skill tampil di **SkillBar** dan meredup selama skill masih terkunci; skill terbuka lewat trigger cerita atau tombol uji `U`.
- **Sistem Nyawa (Hearts)** — Ali memiliki 100 HP yang ditampilkan sebagai 5 hati (20 HP per hati). Saat HP habis, panel **GAME OVER** muncul dengan tombol **TRY AGAIN** untuk mengulang scene.
- **Musuh & Boss**
  - **Lebah** — terbang berpatroli, mengejar saat Ali terdeteksi, dan menyengat saat dekat.
  - **Gorila** — mengejar dan menghantam dari jarak dekat; setelah dikalahkan membuka skill **Teknik Kinetik**.
  - **Tamus** — boss dengan 250 HP; menembakkan **Bola Energi** hijau, mempercepat serangan dan membuka portal saat HP ≤ 50%, lalu mundur ke portal saat kalah.
- **Dialog Interaktif** — `DialogueBox` menampilkan potret, nama, dan teks bergaya *typewriter*; permainan di-pause selama dialog. Dialog dipicu oleh trigger area (pembuka di Kota Ilios, peringatan kawanan lebah, peringatan Gorila) dan petunjuk Av yang bisa diulang lewat Seli dengan tombol `T`.
- **Seli sebagai NPC Pendamping** — mengikuti Ali (berjalan/berlari), bereaksi takut saat musuh masuk `DangerSensor`, dan menyampaikan petunjuk dari Av.
- **Cutscene Sinematik** — rangkaian cutscene dari prolog hingga konflik di Tishri dengan dukungan:
  - slide ilustrasi atau template cast pixel-art (fallback otomatis jika PNG belum ada),
  - narasi *typewriter*, bubble percakapan dengan *close-up* pembicara, efek portal/aura/ikatan/kapsul,
  - HUD pemutar: mode **Auto/Manual**, kecepatan **1x / 1.5x / 2x**, `Ctrl` atau klik kanan ditahan untuk **3x**, tombol **Lewati >>**, `Esc` untuk skip.

### Rangkaian Cutscene

`project.godot` menjadikan `Scenes/Cutscenes/prolog.tscn` sebagai *main scene*. Alur otomatisnya:

| Urutan | Scene | Durasi | Isi | Lanjut ke |
|---|---|---|---|---|
| 1 | `Scenes/Cutscenes/prolog.tscn` | 52.65 s | Ruang tamu Ilo, diskusi Festival Bunga Matahari, portal Tamus muncul di teras | `konflik_penculikan.tscn` |
| 2 | `Scenes/Cutscenes/konflik_penculikan.tscn` | 30.6 s | Raib diikat energi hijau lalu diculik Tamus masuk portal; Ali & Seli mengejar | `konflik_bantuan_ilo.tscn` |
| 3 | `Scenes/Cutscenes/konflik_bantuan_ilo.tscn` | 50.0 s | Ali & Seli meminta bantuan Ilo, lalu berangkat ke garasi kapsul | `konflik_perjalanan_tishri.tscn` |
| 4 | `Scenes/Cutscenes/konflik_perjalanan_tishri.tscn` | 30.0 s | Naik kapsul terbang Ilo menuju Perpustakaan Tishri | `konflik_perpustakaan_tishri.tscn` |
| 5 | `Scenes/Cutscenes/konflik_perpustakaan_tishri.tscn` | 24.0 s | Memasuki perpustakaan dan diarahkan penjaga | `konflik_pertemuan_av.tscn` |
| 6 | `Scenes/Cutscenes/konflik_pertemuan_av.tscn` | 27.0 s | Pertemuan dengan Av di ruangannya | `konflik_peta_penyelamatan.tscn` |
| 7 | `Scenes/Cutscenes/konflik_peta_penyelamatan.tscn` | 48.3 s | Peta rute penyelamatan Kota Ilios → Peternakan Lebah → Wilayah Gorila → Lorong Tikus → Persembunyian Tamus, lalu perpisahan | `res://level_ilios.tscn` |

`Scenes/Cutscenes/transisi_map.tscn` (3.5 s) adalah transisi map yang belum di-instance di mana pun; skrip pemicunya tersedia di `Scenes/portal_transisi.gd`.

### Daftar Level & Scene Utama

| Scene | Peran |
|---|---|
| `Scenes/Cutscenes/prolog.tscn` | Main scene — awal permainan (cutscene) |
| `level_ilios.tscn` | Gameplay Kota Ilios: dialog pembuka, Seli bergabung, portal ke Peternakan Lebah |
| `level_lebah.tscn` | Peternakan Lebah: 3 lebah, trigger dialog/skill, portal ke Wilayah Gorila |
| `level_gorilla.tscn` | Wilayah Gorila: boss Gorila, trigger dialog, portal (tujuan belum diatur) |
| `Scenes/main.tscn` | Arena uji gameplay (Player, HUD, tanah, Gorila) untuk mencoba mekanik |
| `Scenes/hud.tscn` | HUD gameplay: Hearts, SkillBar, DialogueBox, GameOverPanel |
| `tamus.tscn` + `bola_energi.tscn` | Boss Tamus dan proyektil bola energi hijau (dijalankan standalone, belum di-instance di level) |
| `kurungan_raib.tscn` | Kurungan Raib yang hanya hancur oleh ultimate (standalone, belum di-instance di level) |

---

## Struktur Direktori Projek

```text
putri-bulan/
├── project.godot                 # Konfigurasi Godot: main scene, input map, dll.
├── icon.svg
├── README.md
├── logo_readme.jpeg              # Banner gambar di bagian atas README
├── AGENTS.md                     # Panduan arsitektur & konvensi untuk kontributor/AI agent
├── .gitignore                    # Mengabaikan .godot/, /android/, dan /Assets/
│
├── Assets/                       # ⚠️ TIDAK ada di GitHub — unduh dari Google Drive (lihat Instalasi)
│   ├── Backgrounds/              # Latar level & cutscene (*.jpg, *.png)
│   ├── Characters/               # Sprite & animasi karakter: player, seli, raib, ilo, ily, av,
│   │                             #   tamus, lebah, gorila_gelap, gorila_normal, tikus_penjaga, dll.
│   │   └── player/player.gd      # Skrip pemain (juga bagian dari Assets)
│   ├── Cutscenes/
│   │   ├── prolog/               # Ilustrasi cutscene prolog + README_ASSETS.txt
│   │   ├── konflik/              # Ilustrasi cutscene konflik (adegan 4+) + README_ASSETS.txt
│   │   └── transisi/             # Ilustrasi transisi map
│   └── Effect/skills/            # Efek & ikon skill: tameng_transparan, pukulan_berdentum,
│                                 #   teknik_kinetik, petir_biru, resonansi_matahari,
│                                 #   tamus_portal, tamus_energi_hijau, capsule, map, ikon
│
├── Scenes/
│   ├── main.tscn                 # Arena uji gameplay
│   ├── hud.tscn                  # HUD gameplay (Hearts, SkillBar, DialogueBox, Game Over)
│   ├── hearts.gd                 # Menampilkan 5 hati dari HP pemain
│   ├── skill_bar.gd              # Ikon skill & status terkunci/terbuka
│   ├── dialogue_box.gd           # Sistem dialog dengan potret & typewriter
│   ├── game_over_panel.gd        # Panel GAME OVER + tombol TRY AGAIN
│   ├── portal_transisi.gd        # Area2D pemicu cutscene transisi
│   └── Cutscenes/
│       ├── cutscene_player.tscn  # Master CanvasLayer cutscene (jangan taruh timeline di sini)
│       ├── cutscene_player.gd    # Script master: slide, teks, bubble, efek, skip, HUD
│       ├── prolog.tscn
│       ├── konflik_penculikan.tscn
│       ├── konflik_bantuan_ilo.tscn
│       ├── konflik_perjalanan_tishri.tscn
│       ├── konflik_perpustakaan_tishri.tscn
│       ├── konflik_pertemuan_av.tscn
│       ├── konflik_peta_penyelamatan.tscn
│       └── transisi_map.tscn
│
├── player.tscn                   # Pemain Ali (CharacterBody2D, group "player")
├── seli_npc.tscn / seli_npc.gd   # NPC Seli yang mengikuti pemain + petunjuk Av
├── lebah.tscn / lebah.gd         # Musuh Lebah
├── lebah_trigger.gd              # Trigger dialog & unlock skill di level lebah
├── gorilla.tscn / gorilla.gd     # Boss Gorila
├── gorilla_trigger.gd            # Trigger dialog Gorila
├── tamus.tscn / tamus.gd         # Boss Tamus
├── bola_energi.tscn / bola_energi.gd  # Proyektil bola energi Tamus
├── kurungan_raib.tscn / kurungan_raib.gd  # Kurungan Raib
├── portal_level.tscn / portal_level.gd    # Portal pindah scene antar-level
├── opening_trigger.gd            # Dialog pembuka di level_ilios
├── level_ilios.tscn              # Level Kota Ilios
├── level_lebah.tscn              # Level Peternakan Lebah
└── level_gorilla.tscn            # Level Wilayah Gorila
```

> **Catatan penamaan:** seluruh path di dalam projek merujuk ke `res://Assets/...` (dengan huruf **A** kapital dan akhiran **s**). Gunakan nama folder **`Assets`**, bukan `Asset`, dan letakkan langsung di root repository sejajar dengan `project.godot`.

---

## Prasyarat & Cara Instalasi (Wajib Baca)

### Prasyarat

- **Godot Engine 4.7.2 stable** (fitur projek: `4.7`, renderer Forward Plus). Versi 4.x lain tidak dijamin kompatibel.
- **Git** untuk meng-clone repository.
- Koneksi internet untuk mengunduh folder aset dari Google Drive.

### Langkah 1 — Clone Repository

```bash
git clone https://github.com/deikazen/putri-bulan.git
cd putri-bulan
```

### Langkah 2 — Unduh & Pasang Folder `Assets` (Penting)

> **⚠️ PERHATIAN:** Folder aset (`Assets/`) **tidak disertakan** di repository GitHub karena ukurannya sangat besar dan sudah masuk `.gitignore` (`/Assets/`). Tanpa folder ini projek akan gagal memuat gambar, animasi, suara/efek, dan script pemain.

Unduh seluruh isi folder dari tautan resmi Google Drive berikut:

**https://drive.google.com/drive/folders/12v2VcUaEQVCnln3ynqw3fHPEJIM87Qsk?usp=sharing**

Langkah pemasangan:

1. Buka tautan Google Drive di atas, lalu **unduh seluruh isi folder** (jika Google Drive mengunduhnya sebagai `.zip`, ekstrak terlebih dahulu).
2. Pastikan struktur di dalamnya berisi folder `Backgrounds`, `Characters`, `Cutscenes`, dan `Effect` (termasuk `Characters/player/player.gd`).
3. Letakkan folder tersebut di **root direktori projek** — satu level dengan `project.godot`, bukan di dalam `Scenes/`.
4. Beri nama folder persis **`Assets`** (perhatikan huruf kapital dan huruf `s`), karena semua referensi di kode dan `.tscn` menggunakan `res://Assets/...`. Jika hasil ekstrak bernama lain (misalnya `Asset` atau `Assets_sampe_prolog_beres`), **rename menjadi `Assets`**.

Struktur akhir yang benar:

```text
putri-bulan/
├── project.godot
├── Assets/
│   ├── Backgrounds/
│   ├── Characters/
│   │   └── player/
│   │       └── player.gd
│   ├── Cutscenes/
│   └── Effect/
├── Scenes/
└── ...
```

Jika nama folder atau posisinya salah, Godot akan melaporkan error *missing resources / broken dependencies* dan banyak scene gagal dibuka.

### Langkah 3 — Membuka & Menjalankan Projek di Godot

1. Buka **Godot Project Manager**, klik **Import**, lalu pilih file `project.godot` di folder `putri-bulan`.
2. Klik **Import & Edit** dan tunggu proses *re-import* seluruh resource selesai. Pastikan panel **Output** bersih dari error *missing resources*.
3. Tekan **F5** (atau tombol **Play**) untuk menjalankan game dari awal. Karena *main scene* adalah `prolog.tscn`, permainan dimulai dari cutscene prolog lalu otomatis berlanjut ke cutscene konflik hingga masuk ke `level_ilios.tscn`.
4. Ingin langsung mencoba gameplay tanpa cutscene? Buka `level_ilios.tscn` (atau `Scenes/main.tscn` untuk arena uji) di editor lalu tekan **F6** (*Run Current Scene*).
5. Jika sebelumnya projek sudah terbuka saat folder `Assets` dipasang, tutup lalu buka ulang projek agar Godot memindai dan mengimpor aset.

---

## Kontrol Permainan (Controls)

Pemetaan diambil dari bagian `[input]` pada `project.godot` dan skrip `player.gd` / `seli_npc.gd` / `cutscene_player.gd`.

| Aksi | Tombol | Input Action / Sumber |
|---|---|---|
| Bergerak kiri / kanan / atas / bawah | `A` / `D` / `W` / `S` | `move_left`, `move_right`, `Move_up`, `move_down` |
| Berlari | `Shift` | `run` |
| Lompat | `Spasi` | `jump` |
| Dorongan dasar | `E` | `push` |
| Tameng Transparan (Skill 1) | `1` | `skill_shield` |
| Pukulan Berdentum (Skill 2) | `2` | `skill_punch` |
| Teknik Kinetik (Skill 3) — serap lalu lompat | `3`, lalu `Spasi` | `skill_kinetic`, `jump` |
| Petir Biru (Skill 4) | `4` | `skill_lightning` |
| Resonansi Matahari (Ultimate, Skill 5) | `5` | `skill_ultimate` |
| Buka skill berikutnya (mode uji) | `U` | `unlock_test` |
| Simulasi terkena serangan/animasi hurt (uji) | `H` | `hurt` |
| Lanjut / percepat teks dialog & cutscene | `Spasi`, `Enter`, atau klik kiri | `ui_accept` / `DialogueBox` / `CutscenePlayer` |
| Minta Seli mengulang petunjuk Av | `T` | `seli_npc.gd` |
| Lewati cutscene | `Esc` atau tombol `Lewati >>` | `ui_cancel` / HUD cutscene |
| Percepat cutscene sementara (3x) | Tahan `Ctrl` atau klik kanan | `cutscene_player.gd` |
| Ganti mode Auto/Manual & kecepatan cutscene | Tombol HUD kanan atas | `Mode: Auto/Manual`, `Kecepatan: 1x/1.5x/2x` |
| Ulangi setelah Game Over | Klik tombol `TRY AGAIN` | `game_over_panel.gd` |

> Skill 1–5 awalnya terkunci; buka lewat trigger cerita atau tekan `U` berulang kali untuk membuka skill berikutnya saat pengujian. Serangan Ali memakai skill 2, 4, dan 5; **Bola Energi** hijau adalah proyektil milik Tamus.

---

## Catatan Pengembangan

- Baca **`AGENTS.md`** sebelum melanjutkan pengembangan — berisi arsitektur, alur cutscene, pemetaan aset terverifikasi, konvensi penamaan, aturan teknis, dan daftar *gotchas* (misalnya action `Move_up` berhuruf kapital, track cutscene wajib memanggil `slide_track`, node UI harus tetap dua level di bawah `Main`, dan larangan menulis `uid://` palsu).
- Tidak ada build step, test suite, CI, maupun addon; verifikasi dilakukan dengan Godot headless (`--check-only` dan menjalankan scene dengan `--quit-after`) lalu bermain langsung. Gunakan **F6** untuk preview cutscene, bukan F5 (F5 selalu menjalankan `prolog.tscn`).
- Jika menambah/mengubah aset di `Assets/`, ingat bahwa folder tersebut di-ignore Git; koordinasikan pembagiannya di luar repository (misalnya lewat Google Drive) atau gunakan `git add -f Assets` hanya bila memang disengaja.
