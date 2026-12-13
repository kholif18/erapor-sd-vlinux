-- ============================================================================
--  Demo sekolah untuk e-Rapor SD (OPSIONAL)
-- ============================================================================
--  Dump bawaan installer SD (dberaporkemd2025.sql) memang KOSONG:
--  tidak ada baris di tabel_sekolah. Akibatnya saat login aplikasi meng-set
--  session "ada_sekolah = 0" dan hanya menampilkan menu setup:
--    Dashboard, Profil, Web Service Dapodik, Ambil Data Dapodik,
--    Backup & Restore, Keluar.
--
--  Baris demo di bawah memakai sekolah_id yang dipakai aplikasi
--  (a7e11598-630d-4838-be68-78edf146f79e) supaya menu lengkap langsung muncul.
--
--  MENGHAPUS DATA DEMO (sebelum memakai data Dapodik asli):
--    DELETE FROM public.tabel_sekolah WHERE npsn = '20123456';
-- ============================================================================

INSERT INTO public.tabel_sekolah (
    sekolah_id, nama, npsn, nss, alamat, kd_pos, telepon, fax,
    kelurahan, kecamatan, kab_kota, propinsi, website, email,
    nm_kepsek, nip_kepsek, niy_kepsek, status_kepemilikan_id,
    kode_aktivasi, jenjang, bentuk_pendidikan_id
)
SELECT
    'a7e11598-630d-4838-be68-78edf146f79e'::uuid,
    'SD NEGERI 1 CONTOH', '20123456', '201234560001',
    'Jl. Contoh No. 1', '12345', '0211234567', NULL,
    'Contoh Kelurahan', 'Contoh Kecamatan', 'Contoh Kota', 'Contoh Propinsi',
    NULL, 'sdcontoh@example.com',
    'Kepala Sekolah', '198001012005011001', NULL, 1,
    NULL, 'SD', 5
WHERE NOT EXISTS (
    SELECT 1 FROM public.tabel_sekolah
    WHERE sekolah_id = 'a7e11598-630d-4838-be68-78edf146f79e'::uuid
);
