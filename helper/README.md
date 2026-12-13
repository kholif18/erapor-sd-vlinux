# Ravaa eRapor Helper — instance e-Rapor SD

Konfigurasi helper untuk **e-Rapor SD** (database `db_neweraporsd`).
Berjalan berdampingan dengan helper SMP (`ravaa-erapor-helper`, port `8777`).

| Item | Nilai |
|---|---|
| URL | http://localhost:8778 |
| Container | `ravaa-erapor-sd-helper` |
| Image | `ravaa-erapor-helper:2.20` |
| Jaringan | `erapor-sd` (external, dibuat bundle SD) |
| Database | `host=erapor-sd-db port=55577 dbname=db_neweraporsd` |

## Fungsi yang dipakai

Helper ini **bukan** injector/sinkronisasi penuh. Untuk SD hanya dipakai untuk:

1. **Tambah guru lokal** — guru yang tidak terdaftar di Dapodik.
2. **Ubah guru pengampu mapel** — pada daftar pembelajaran.
3. **Ubah wali kelas** — pada daftar rombel/kelas.

Data siswa, kelas, dan mapel tetap berasal dari **Ambil Data Dapodik** di aplikasi
e-Rapor SD.

## Menjalankan

```bash
# 1. Pastikan bundle SD sudah jalan (jaringan erapor-sd ada)
cd ..
./run.sh

# 2. Jalankan helper SD
cd helper
docker compose up -d
```

Buka **http://localhost:8778**, login dengan akun e-Rapor SD
(`administrator` / `administrator`).

## Prasyarat image

`docker-compose.yml` memakai image `ravaa-erapor-helper:2.20`. Bila image belum
ada, Compose otomatis build dari repo helper di GitHub (butuh koneksi internet):

```bash
docker compose up -d --build
```

Untuk memakai checkout lokal (lebih cepat/offline):

```bash
HELPER_SRC=../../Ravaa-eRapor-Helper docker compose up -d --build
```

## Catatan

- UI helper masih memakai branding SMP dan dropdown "Diterima di Kelas" VII–IX.
  Bagian itu **tidak dipakai** untuk alur guru lokal/mapel/wali kelas di SD.
- Setelah menambah guru lokal, aktifkan lewat tombol status di helper, lalu
  logout–login di e-Rapor SD.
