# e-Rapor SD 2025.1 — Bundle Linux (Docker)

Port **Linux** dari installer resmi Windows
`Instaler_eRaporSD 2025 1 X64 Rilis.exe` (Inno Setup → CodeIgniter 4 + PHP 8.2 + PostgreSQL).

Aplikasi web asli (source ter-encode **ionCube**) dijalankan **apa adanya** di dalam container,
dengan **PostgreSQL 14** sebagai basis data — **tanpa Wine, tanpa Windows**.
Cukup clone → `./run.sh` → buka `http://localhost:8535`.

> Struktur bundle ini mengikuti pola bundle Linux e-Rapor SMP di `/home/seira/Projects/eRapor-web/`
> (Docker + Apache + PHP 8.2 + ionCube + PostgreSQL), disesuaikan untuk paket **e-Rapor SD**.

---

## Daftar Isi

- [Cara Menjalankan](#-cara-menjalankan)
- [Login](#-login)
- [Hubungkan dengan Ravaa eRapor Helper](#-hubungkan-dengan-ravaa-erapor-helper)
- [Arsitektur & Stack](#-arsitektur--stack)
- [Struktur Repository](#-struktur-repository)
- [Pemecahan Masalah](#️-pemecahan-masalah)
- [Catatan Teknis](#-catatan-teknis)
- [Lisensi & Atribusi](#-lisensi--atribusi)

---

## 🚀 Cara Menjalankan

### Prasyarat

- **Docker** + **Docker Compose V2** (`docker compose version`)
- Port **8535** (web) dan **55577** (PostgreSQL) tidak dipakai aplikasi lain

### Langkah

```bash
cd /home/seira/Projects/eRapor-SD-vLinux
./run.sh
```

Lalu buka **http://localhost:8535**

> ⏱️ **Import database pertama kali** (dump ~7,3 MB) berjalan otomatis di latar belakang
> dan membutuhkan waktu **10–30 detik**. Bila halaman masih kosong/error koneksi DB, tunggu sebentar lalu muat ulang.

Atau secara manual:

```bash
docker compose up -d --build
# wajib: beri izin tulis ke folder upload/cache/pdf (Apache memakai user www-data)
find writable public -type d -exec chmod 777 {} +
```

### Menghentikan / Mematikan

```bash
docker compose down        # berhenti (data tetap tersimpan di volume)
docker compose down -v     # berhenti + HAPUS database (reset total)
docker compose logs -f     # pantau log
```

---

## 🔑 Login

Kredensial default dari paket installer (seed database):

| Field    | Nilai           |
|----------|-----------------|
| Username | `administrator` |
| Password | `administrator` |

> Catatan: paket SD ini hanya menyertakan akun `administrator` pada dump bawaan.
> Akun guru/siswa dibuat/diimpor melalui menu aplikasi setelah login.

Pilih sekolah & semester yang tersedia pada layar login, lalu **Masuk**.

---

## 🔌 Hubungkan dengan Ravaa eRapor Helper

[Ravaa eRapor Helper](https://github.com/kholif18/Ravaa-eRapor-Helper) adalah aplikasi
pendamping untuk mengelola data e-Rapor.

Helper **memakai database yang sama** dengan bundle ini — tidak ada impor/ekspor data.
Yang perlu diisi hanya **satu variabel** di file `.env` milik helper.

### Nilai `.env` helper

| Variabel | Nilai yang harus diisi |
|----------|------------------------|
| `ERAPOR_DSN` | `host=erapor-sd-db port=55577 user=postgres password='rsp_2025*dev_rebornrapor#' dbname=db_neweraporsd` |

Arti tiap bagian:

| Bagian | Keterangan |
|--------|------------|
| `host=erapor-sd-db` | Nama **container** PostgreSQL bundle ini → container-to-container.<br>Ganti `host=127.0.0.1` bila helper dijalankan **di atas host** (bukan container). |
| `port=55577` | Port PostgreSQL (juga sudah dipublikasikan ke host). |
| `user` / `password` | Sama dengan `database.default.username` / `.password` di `.env` bundle ini (= `POSTGRES_USER` / `POSTGRES_PASSWORD`). |
| `dbname` | `db_neweraporsd` — sama dengan `database.default.database` (= `POSTGRES_DB`). |

### Asal nilai — satu sumber (`.env`)

| Di `.env` e-Rapor SD | Dipakai helper sebagai |
|---|---|
| `database.default.database` **=** `POSTGRES_DB` | `dbname=db_neweraporsd` |
| `database.default.username` **=** `POSTGRES_USER` | `user=postgres` |
| `database.default.password` **=** `POSTGRES_PASSWORD` | `password='…'` |
| `database.default.port` | `port=55577` |
| *(nama container, lihat `docker-compose.yml`)* | `host=erapor-sd-db` |

> ⚠️ `host=` **bukan nama database**. `host=erapor-sd-db` adalah nama *container*
> PostgreSQL; nama database ditulis di `dbname=`.

### Langkah

1. Jalankan bundle ini dulu — selesai bila `http://localhost:8535` bisa dibuka:
   ```bash
   ./run.sh
   ```
2. Pastikan helper bergabung ke jaringan Docker yang sama (`erapor-sd`) bila berjalan sebagai container.
   Contoh di `docker-compose.yml` helper:
   ```yaml
   networks:
     erapor-sd:
       external: true
       name: erapor-sd
   ```
3. Isi `ERAPOR_DSN` helper dengan nilai di atas, lalu jalankan helper.

### Instance SD siap pakai (`helper/`)

Folder [`helper/`](helper/) berisi konfigurasi helper **khusus SD** yang berjalan
berdampingan dengan helper SMP:

```bash
cd helper
docker compose up -d
```

- Akses: **http://localhost:8778** (helper SMP tetap di `8777`)
- Container: `ravaa-erapor-sd-helper`
- Jaringan: `erapor-sd` (sama dengan bundle ini)
- DSN: `erapor-sd-db:55577/db_neweraporsd` — lihat `helper/.env`

Cakupan yang dipakai untuk SD (sesuai kebutuhan sekolah):

| Fitur | Keterangan |
|---|---|
| **Tambah guru lokal** | Guru yang tidak terdaftar di Dapodik; status *Pending (Lokal)* sampai diaktifkan |
| **Guru pengampu mapel** | Ubah guru pada tiap baris pembelajaran |
| **Wali kelas** | Ubah guru wali untuk tiap rombel |

Perubahan langsung masuk ke database e-Rapor SD (tanpa impor/ekspor).
Setelah menambah guru lokal, aktifkan gurunya lewat helper, lalu **logout–login**
di e-Rapor SD agar daftar guru/mapel ter-refresh.

---

## 🧱 Arsitektur & Stack

| Komponen | Detail |
|---|---|
| Aplikasi | e-Rapor SD **2025.1** (CodeIgniter 4, source ter-encode ionCube) |
| Runtime | PHP **8.2** + Apache (`mod_rewrite`) |
| Loader | ionCube Loader for Linux x86-64 (PHP 8.2) |
| Database | PostgreSQL **14-alpine** |
| Port web | `8535` (sama seperti default installer Windows) |
| Port DB | `55577` (sama seperti default installer Windows) |
| OS target | Linux x86-64 (Docker) |

**Topologi container** (mengikuti pola bundle SMP):
- `erapor-sd-db` — PostgreSQL 14, listen di port `55577`.
- `erapor-sd-web` — PHP 8.2 Apache, listen di port `8535`, **`network_mode: service:db`** sehingga `localhost:55577` dari web container menunjuk ke PostgreSQL (kompatibel dengan pola koneksi aplikasi).
- Keduanya didefinisikan di `docker-compose.yml`; nilai DB diambil dari `.env`.

---

## 📁 Struktur Repository

```text
.
├── app/                  # Source aplikasi CodeIgniter 4 (ter-encode ionCube, asli installer)
├── public/               # Document root Apache (index.php, assets, upload, pdf)
├── vendor/               # Dependency PHP (asli installer)
├── writable/             # Cache/log/session/uploads runtime
├── db-init/
│   ├── dberaporkemd2025.sql   # Dump PostgreSQL awal (di-import otomatis saat volume DB pertama dibuat)
│   └── 02-demo-sekolah.sql    # Seed sekolah demo (opsional, membuka menu lengkap)
├── helper/               # Ravaa eRapor Helper instance SD (port 8778)
│   ├── docker-compose.yml
│   └── .env              # DSN ke erapor-sd-db / db_neweraporsd
├── docker-compose.yml    # Definisi service db + web
├── Dockerfile            # Image PHP 8.2-apache + ekstensi + ionCube
├── .env                  # Konfigurasi runtime (satu sumber nilai DB/port)
├── run.sh                # Skrip start cepat
├── version.json          # Metadata versi aplikasi
└── Instaler_eRaporSD 2025 1 X64 Rilis.exe  # Installer Windows asli (referensi/sumber ekstraksi)
```

---

## 🩺 Pemecahan Masalah

### Menu hanya berupa Dashboard, Profil, Web Service Dapodik, Ambil Data Dapodik, Backup & Restore

Ini **bukan** karena file aplikasi kurang ter-ekstrak. Semua modul (Data Referensi,
Kokurikuler, Status Penilaian, Perkembangan Nilai, Cetak Nilai, dll.) memang ada di source.

Penyebabnya: aplikasi mengecek data sekolah saat login dan menyimpan flag session
`sesrsd26_ada_sekolah`. Jika `tabel_sekolah` kosong (dump installer SD memang kosong),
flag = `0` dan menu utama disembunyikan.

Solusi:
1. Tarik data dari Dapodik lewat menu **Web Service Dapodik** → **Ambil Data Dapodik**, atau
2. Untuk demo cepat, bundle ini menyediakan `db-init/02-demo-sekolah.sql`
   (sekolah `SD NEGERI 1 CONTOH`, NPSN `20123456`). Setelah data sekolah ada,
   **logout lalu login lagi** agar flag `ada_sekolah` dihitung ulang.

Hapus data demo sebelum memakai data asli:
```sql
DELETE FROM public.tabel_sekolah WHERE npsn = '20123456';
```

### Halaman kosong / error koneksi database sesaat setelah start
Import SQL awal belum selesai. Tunggu 10–30 detik lalu refresh:
```bash
docker compose logs -f db
```
Tunggu sampai PostgreSQL siap menerima koneksi.

### Port 8535 / 55577 sudah dipakai
Ubah mapping port di `docker-compose.yml` dan sesuaikan `app.baseURL` / `database.default.port` di `.env`.
Jika port DB diubah, pastikan ketiganya konsisten: mapping port, command postgres `-p`, dan `.env`.

### Permission denied saat upload/generate PDF
```bash
find writable public -type d -exec chmod 777 {} +
```

### Reset total (ulang dari database awal)
```bash
docker compose down -v
docker compose up -d --build
```
> Ini menghapus semua data yang sudah diinput.

### Melihat log aplikasi
```bash
docker compose logs -f web
docker compose logs -f db
```

---

## 📝 Catatan Teknis

- Source PHP aplikasi **ter-encode ionCube** (asli dari vendor/installer), sehingga tidak bisa diedit langsung. Porting ini hanya membungkus runtime agar berjalan native di Linux.
- `app/Config/Database.php` juga ter-encode; konfigurasi koneksi diambil dari `.env` (dan/atau konstanta runtime bawaan aplikasi). Nilai `.env` pada bundle ini sudah diselaraskan dengan port/DB Docker.
- `docker-compose.yml` memakai `network_mode: service:db` untuk web container agar aplikasi yang mengarah ke `localhost:55577` tetap valid tanpa ubah kode.
- Dump `db-init/dberaporkemd2025.sql` hanya diimpor otomatis ketika volume PostgreSQL **masih kosong** (perilaku standar image `postgres`).
- Default port Windows installer dipertahankan: **web 8535, DB 55577**.

### Perbedaan dengan bundle e-Rapor SMP (`eRapor-web`)

| Aspek | e-Rapor SMP (referensi) | e-Rapor SD (bundle ini) |
|---|---|---|
| Jenjang | SMP | SD |
| Versi paket | 2025.2 | 2025.1 |
| Port web / DB | 8534 / 55575 | 8535 / 55577 |
| Nama DB default | `dbraporkemdikbud25` | `db_neweraporsd` |
| Container | `erapor-db`, `erapor-web` | `erapor-sd-db`, `erapor-sd-web` |
| Network | `erapor` | `erapor-sd` |
| Installer sumber | `Instaler e-Rapor SMP Versi 2025.2 X64.exe` | `Instaler_eRaporSD 2025 1 X64 Rilis.exe` |

---

## ⚖️ Lisensi & Atribusi

- **Bundle/skrip Docker Linux** dalam repo ini: untuk memudahkan menjalankan aplikasi di Linux.
- **Aplikasi e-Rapor SD** adalah milik/publikasi resmi pemegang haknya (Kemendikdasmen/pengembang aplikasi e-Rapor). Source aplikasi dalam paket bersifat ter-encode dan tunduk pada lisensi/ketentuan distribusi aslinya.
- Gunakan sesuai ketentuan resmi aplikasi e-Rapor.
