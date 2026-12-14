-- Keadaan SEBELUM transaksi: cek status BK-003
SELECT id_antrian, status_antrian, catatan_pekerjaan FROM antrian_servis WHERE id_antrian = 'BK-003';

-- Mulai transaksi terstruktur
UPDATE antrian_servis SET status_antrian = 'DIKERJAKAN' WHERE id_antrian = 'BK-003';
SAVEPOINT sp_mulai_kerja;

-- Simulasi kesalahan input (salah ubah mekanik semua antrian)
UPDATE antrian_servis SET id_mekanik = 'M2';

-- Cek keadaan saat error terjadi (semua mekanik berubah jadi M2)
SELECT id_antrian, id_mekanik, status_antrian FROM antrian_servis;

-- Pulihkan ke SAVEPOINT sebelum kesalahan terjadi
ROLLBACK TO sp_mulai_kerja;
COMMIT;

-- Bukti SESUDAH pemulihan: BK-003 tetap DIKERJAKAN, mekanik antrian lain kembali normal
SELECT id_antrian, id_mekanik, status_antrian FROM antrian_servis;

-- 1. Updatable VIEW dengan WITH CHECK OPTION (khusus antrian REGULER)
CREATE OR REPLACE VIEW vw_antrian_reguler_aktif AS
SELECT id_antrian, no_polisi, id_mekanik, id_bay, tipe_antrian, tgl_servis, jam_slot, status_antrian, catatan_pekerjaan
FROM antrian_servis
WHERE tipe_antrian = 'REGULER'
WITH CHECK OPTION;

-- Uji UPDATE valid melalui VIEW (Berhasil)
UPDATE vw_antrian_reguler_aktif SET status_antrian = 'QC' WHERE id_antrian = 'BK-003';

-- Uji UPDATE melanggar WITH CHECK OPTION (Akan ditolak ORA-01402 karena mengubah tipe menjadi KOMPLAIN)
-- UPDATE vw_antrian_reguler_aktif SET tipe_antrian = 'KOMPLAIN' WHERE id_antrian = 'BK-003';

-- 2. Join & Aggregate VIEW dengan WITH READ ONLY (Laporan pendapatan bengkel)
CREATE OR REPLACE VIEW vw_rekap_pendapatan_layanan AS
SELECT l.nama_layanan, COUNT(d.id_antrian) AS total_unit, NVL(SUM(d.subtotal_biaya), 0) AS omzet
FROM layanan l
LEFT JOIN detail_servis d ON l.id_layanan = d.id_layanan
GROUP BY l.nama_layanan
WITH READ ONLY;

-- Uji DML pada READ ONLY View (Ditolak ORA-42399)
-- DELETE FROM vw_rekap_pendapatan_layanan;

-- 3. DROP VIEW contoh (untuk uji pembersihan view sementara)
CREATE VIEW vw_temp_cek AS SELECT id_antrian FROM antrian_servis;
DROP VIEW vw_temp_cek;