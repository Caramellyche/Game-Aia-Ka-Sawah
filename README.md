<h1 align="center">
  <img src="assets/items32/jernih.png" width="32" alt="">
  Aia ka Sawah · Satu Ember Terakhir
</h1>

<p align="center">
  <strong>Besok pagi, Uni berangkat merantau. Sore ini, dua petak sawah masih kering.</strong><br>
  Air yang tersisa cuma satu ember. Bagaimana kamu membagi enam gayung untuk tiga nampan bibit?
</p>

![Nagari dalam pixel art: rumah gadang di tengah kampung, petak sawah di selatan, dan saluran air di timur](assets/preview/Nagari.png)

## Tentang permainan

**Aia ka Sawah: Satu Ember Terakhir** adalah petualangan naratif 2D bergaya pixel art tentang keluarga, kehidupan bersawah, dan gotong royong di sebuah nagari Minangkabau. Pemain berperan sebagai Adik, yang menghabiskan hari terakhir bersama Uni sebelum kakaknya merantau ke Padang.

Longsor menutup saluran air. Bibit Mak mulai mengering, sementara tiga nampan bibit milik warga juga menunggu air. Pemain membantu keluarga memperbaiki titian, membagi persediaan enam gayung, dan membuka kembali aliran air. Pilihan Adik menentukan cara ia mengungkapkan perasaannya; kegiatan sampingan menambah momen bersama keluarga dan warga.

- **5 bab cerita**, **24 misi utama**, dan **5 misi sampingan**.
- Dialog bahasa Minangkabau disertai terjemahan bahasa Indonesia.
- **Dua epilog** berdasarkan surat yang diselipkan ke tas Uni atau kabar yang ingin Adik sampaikan saat menelepon.
- Pilihan di persimpangan mengubah dialog perpisahan: Uni menyampaikan rasa bangga atau memeluk Adik.
- Rangkiang di samping Rumah Gadang dapat diperiksa untuk mengetahui fungsinya menyimpan padi.

| <img src="assets/portraits/Adik/normal.png" width="76" alt="Potret Adik"> | <img src="assets/portraits/Uni/senang.png" width="76" alt="Potret Uni tersenyum"> | <img src="assets/portraits/Mak/normal.png" width="76" alt="Potret Mak"> |
| :--- | :--- | :--- |
| **Adik** · Tokoh yang dimainkan. Ia mengangkat ember bersama Uni dan memilih jawaban di persimpangan. | **Uni** · Kakak Adik yang akan mulai bekerja di sebuah kedai di Padang. Ia mendampingi Adik di pematang dan berjalan sendiri menuju bak air. | **Mak** · Ibu Adik dan Uni. Ia memberi contoh ikatan titian bambu dan memimpin pekerjaan menggali parit di hulu. |

## Fitur permainan

### Menyusuri nagari

Jelajahi kampung dengan gerak delapan arah, berinteraksi dengan keluarga, dan ikuti jejak tujuan. Catatan menampilkan bab aktif serta kemajuan misi sampingan. Suasana kampung berubah mengikuti waktu dan kemajuan cerita.

### Membagi enam gayung

Periksa jumlah baris kering di setiap nampan sebelum membagi air. Nampan Nur membutuhkan satu gayung, Jamil tiga, dan Sari dua. Pembagian yang benar adalah **1–3–2**. Selama ember belum habis, pemain dapat mengambil kembali air untuk memperbaiki pembagian.

![Teka-teki pembagian air untuk tiga nampan bibit](assets/preview/Enam_Gayung.png)

### Memperbaiki jalan air

- **Parit keluarga:** putar keping pada denah sampai aliran tersambung.
- **Titian bambu:** pilih batang dengan panjang yang sesuai, lalu ikuti contoh lilitan Mak.
- **Parit di hulu:** gali petak yang saling bersebelahan, lewati tiga patok secara berurutan, dan hindari batu.
- **Peneduh bibit:** letakkan daun pisang ketika air belum sampai, lalu angkat kembali setelah aliran pulih.

![Adik dan Uni mengangkat satu ember bersama di depan Rumah Gadang](assets/preview/Satu_Ember.png)

### Misi sampingan

Temukan Belang dan antar kembali ke Pak Jamil, sangga pagar, petik mangga untuk bekal Uni, periksa foto keluarga, dan tulis surat untuk Uni. Menyelesaikan kelima misi membuka ilustrasi kenangan keluarga pada akhir permainan.

### Pamitan

Ketika Uni berangkat, Mak dan Adik melepasnya bersama. Mak menyampaikan pepatah Minangkabau dan berpesan agar Uni menjaga diri. Adik dapat memeluk Uni sesuai pilihannya di persimpangan. Bus melaju lurus ke kiri; Mak kemudian kembali ke hulu untuk bekerja bersama warga.

## Instalasi dan cara menjalankan

### Persyaratan

- Windows atau sistem operasi yang dapat menjalankan Godot.
- **Godot Engine 4.8**.
- Koneksi internet hanya diperlukan untuk mengunduh repositori; permainan tidak memerlukan layanan AI daring saat dijalankan.

### Mengambil dan membuka proyek

Klon repositori branch `main`:

```bash
git clone --branch main --single-branch https://github.com/Caramellyche/Game-Aia-Ka-Sawah.git
cd Game-Aia-Ka-Sawah
```

Atau unduh ZIP dari [branch `main`](https://github.com/Caramellyche/Game-Aia-Ka-Sawah/archive/refs/heads/main.zip), lalu ekstrak.

1. Buka Godot 4.8.
2. Pilih **Import** dan buka `project.godot` di folder proyek.
3. Tunggu Godot mengimpor aset.
4. Tekan **F6** untuk menjalankan adegan utama yang sedang dibuka, atau **F5** untuk menjalankan proyek.
5. Di layar judul, tekan **Enter**, **Spasi**, atau **E**.

Tidak perlu memasang paket Python atau layanan eksternal untuk menjalankan game. Python dan Pillow hanya dipakai sebagai alat bantu pengolahan aset selama pengembangan.

## Kontrol

| Tindakan | Tombol |
| --- | --- |
| Berjalan | `W` `A` `S` `D` |
| Berlari | Tahan `Shift` sambil bergerak |
| Berinteraksi | `E` |
| Melanjutkan atau mempercepat dialog | `E`, `Spasi`, atau `Enter` |
| Memilih jawaban di persimpangan | `1` atau `2` |
| Membuka atau menutup catatan | `Q` |
| Membuka atau menutup tas | `Tab` |
| Menampilkan atau menyembunyikan jejak tujuan | `M` |
| Membuka atau menutup jeda dan audio | `Esc` |
| Senyapkan atau aktifkan suara | `V` |

**Denah saluran:** gunakan tombol panah atau `W` `A` `S` `D` untuk memilih keping, lalu tekan `E` atau `Spasi` untuk memutarnya.

**Pembagian air:** `A` / `D` memilih nampan; `W` / `Panah atas` / `E` menambah satu gayung; `S` / `Panah bawah` mengambil kembali satu gayung.

**Titian bambu:** `A` / `D` memilih batang atau bentuk lilitan; `E` / `Spasi` memasang bambu atau mengikat tali.

**Parit di hulu:** gunakan tombol panah atau `W` `A` `S` `D` untuk memilih petak; `E` / `Spasi` menggali; `Backspace` membatalkan langkah terakhir. Tekan `Esc` untuk menutup papan sebelum selesai.

**Pengaturan audio:** buka panel dengan `Esc`; pilih bus Musik, Efek, atau Karakter dengan `W` / `S`, lalu ubah volumenya dengan `A` / `D`.

## Teknologi dan tools

| Teknologi atau alat | Kegunaan |
| --- | --- |
| Godot Engine 4.8 | Mesin permainan dan runtime 2D |
| GDScript | Logika permainan, dialog, misi, dan antarmuka |
| `AStarGrid2D` | Pencarian rute Uni pada kisi peta |
| JSON | Data peta dan sel yang menjadi penghalang |
| Teks UTF-8 | Dialog dwibahasa dan petunjuk |
| Python dan Pillow | Pengolahan serta penyusunan aset pixel art |
| Git dan GitHub | Version control dan repositori proyek |
| Pixelify Sans | Tipografi pixel pada antarmuka |
| PNG, WAV, OGG Vorbis | Format gambar, suara, dan musik |

### Struktur proyek

```text
assets/       Grafis, karakter, potret, musik, dan efek suara
data/         Cerita dwibahasa dan data dunia
scenes/       Adegan utama Godot
scripts/      Logika game, AI, teka-teki, HUD, audio, dan sinematik
tests/        Skrip uji otomatis Godot
project.godot Konfigurasi proyek
```

## Implementasi kecerdasan buatan

AI yang berjalan **di dalam permainan** mengatur gerak Uni sebagai pendamping Adik. Implementasinya menggunakan GDScript dengan **Finite State Machine (FSM)** dan **A* Pathfinding**.

### Finite State Machine Uni

| State | Perilaku |
| --- | --- |
| `WAIT` | Uni menunggu saat tidak ada rute yang perlu ditempuh. |
| `FOLLOW` | Uni menghitung dan mengikuti posisi Adik. Pembaruan tujuan dilakukan berkala agar geraknya tidak bergetar. |
| `TO_GATE` | Uni berjalan mandiri menuju bak cadangan, meskipun posisi Adik berubah. |

### Pencarian dan pembaruan rute

`scripts/trails.gd` menyimpan kisi dunia, jalan yang dapat dilalui, dan penghalang. `scripts/companion_ai.gd` menggunakan `AStarGrid2D` untuk mencari rute empat arah dan menggerakkan Uni melalui titik-titiknya.

1. Saat mengikuti Adik, Uni memperbarui tujuan setiap 0,1 detik dan menyisakan jarak agar tidak bertumpuk dengannya.
2. Saat menuju bak, Uni berada pada state `TO_GATE`; perpindahan Adik tidak mengganti tujuannya.
3. Bila tikungan tertutup ranting, Uni menunggu 3,5 detik agar pemain dapat melihat jalur memutar. Setelah ranting diangkat, perubahan penghalang memungkinkan rute dihitung ulang.
4. Adik hanya dapat mengambil air setelah Uni tiba di bak.
5. Saat keduanya membawa ember, gerak mereka diselaraskan langsung agar tetap berjalan berdampingan di pematang.

## AI sebagai alat bantu pengembangan

Selama pengembangan, AI generatif digunakan sebagai alat bantu tim untuk kode, narasi, pengolahan atau pembuatan aset, dan pengujian. AI generatif **bukan** layanan yang dipanggil oleh game ketika pemain sedang bermain. Gerak Uni di dalam game ditentukan oleh FSM dan algoritma pencarian jalur yang dijelaskan di atas. Aset akhir disiapkan atau diolah dalam proyek; sumber dan lisensi yang diketahui dicatat secara terpisah.

## Pengujian

Sebelum menjalankan tes dari salinan proyek yang baru diunduh, impor aset sekali:

```bash
godot --headless --import
```

Ganti `godot` dengan path executable Godot 4.8 bila belum ditambahkan ke `PATH`. Jalankan skrip dari direktori proyek:

```bash
godot --headless --script tests/movement.gd --quit-after 600
godot --headless --script tests/playthrough.gd --quit-after 600
godot --headless --script tests/kampung.gd --quit-after 600
godot --headless --script tests/gotong.gd --quit-after 600
godot --headless --script tests/kenangan.gd --quit-after 600
godot --headless --script tests/audio.gd --quit-after 600
godot --headless --script tests/pacing.gd --quit-after 600
```

Pengujian terakhir pada **20 Desember 2026** menjalankan ketujuh skrip dengan Godot 4.8. Semuanya melaporkan nol kegagalan. `playthrough.gd` menguji delapan kombinasi alur cerita, mencakup kedua pilihan persimpangan, keberadaan surat, dan jumlah misi sampingan yang berbeda.

| Skrip | Cakupan |
| --- | --- |
| `movement.gd` | Arah, kecepatan, dan animasi gerak |
| `playthrough.gd` | Tujuan utama, jalur Uni, pilihan dialog, dan kedua epilog |
| `kampung.gd` | Lingkungan, teka-teki, rangkiang, dan pamitan |
| `gotong.gd` | Warga serta kerja bersama di hulu |
| `kenangan.gd` | Pilihan, misi sampingan, dan konsekuensi cerita |
| `audio.gd` | Musik, volume, suara, dan pergantian adegan |
| `pacing.gd` | Simulasi durasi permainan pada kecepatan baca berbeda |

## Kredit dan referensi

- Kode, narasi, musik, efek suara, dan aset visual disiapkan atau diolah oleh tim dengan bantuan AI generatif.
- Font **Pixelify Sans** digunakan sesuai lisensi SIL Open Font License 1.1; salinan lisensi disertakan di [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt).
- Proyek dibuat dengan Godot Engine. [Informasi lisensi Godot](https://godotengine.org/license/).
- Repositori: [github.com/Caramellyche/Game-Aia-Ka-Sawah](https://github.com/Caramellyche/Game-Aia-Ka-Sawah).

<p align="center">
  <img src="assets/items32/surat.png" width="32" alt="Surat untuk Uni"><br>
  <em>Kalau masih ada yang ingin kamu bilang ke Uni, coba tengok meja di sebelah kanan.</em>
</p>
