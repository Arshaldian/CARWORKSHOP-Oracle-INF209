-- Seed Data PELANGGAN
INSERT INTO pelanggan VALUES ('PL-01', 'Budi Santoso', '081211110001', 'Bintaro Sektor 9');
INSERT INTO pelanggan VALUES ('PL-02', 'Siti Aminah',  '081211110002', 'Pondok Aren');
INSERT INTO pelanggan VALUES ('PL-03', 'Andi Pratama', '081211110003', 'BSD Serpong');
INSERT INTO pelanggan VALUES ('PL-04', 'Dewi Lestari', '081211110004', 'Ciputat');

-- Seed Data KENDARAAN
INSERT INTO kendaraan VALUES ('B 1234 ABC', 'PL-01', 'Suzuki Ertiga GL', 2013);
INSERT INTO kendaraan VALUES ('B 5678 DEF', 'PL-02', 'Toyota Avanza G',  2019);
INSERT INTO kendaraan VALUES ('B 9012 GHI', 'PL-03', 'Honda Civic RS',   2022);
INSERT INTO kendaraan VALUES ('B 3456 JKL', 'PL-04', 'Mitsubishi Xpander', 2021); -- Belum pernah servis

-- Seed Data MEKANIK
INSERT INTO mekanik VALUES ('M1', 'Dedi Kurniawan', 'Mesin & Tune Up', 'AKTIF');
INSERT INTO mekanik VALUES ('M2', 'Rian Hidayat',   'Kaki-Kaki & Rem', 'AKTIF');
INSERT INTO mekanik VALUES ('M3', 'Agus Salim',     'Kelistrikan & AC', 'AKTIF');

-- Seed Data BAY_SERVIS
INSERT INTO bay_servis VALUES ('S1', 'Bay Reguler 1', 'REGULER');
INSERT INTO bay_servis VALUES ('S2', 'Bay Reguler 2', 'REGULER');
INSERT INTO bay_servis VALUES ('D1', 'Bay Darurat Komplain', 'DARURAT');

-- Seed Data LAYANAN
INSERT INTO layanan VALUES ('L01', 'Ganti Oli & Filter',     350000, 45);
INSERT INTO layanan VALUES ('L02', 'Tune Up Injeksi',        550000, 90);
INSERT INTO layanan VALUES ('L03', 'Servis Rem 4 Roda',      400000, 60);
INSERT INTO layanan VALUES ('L04', 'Spooring & Balancing',   300000, 50);
INSERT INTO layanan VALUES ('L05', 'Penyetelan Ulang (QC)',  100000, 30);

-- Seed Data ANTRIAN_SERVIS
INSERT INTO antrian_servis VALUES ('BK-001', 'B 1234 ABC', 'M1', 'S1', NULL,     'REGULER',  DATE '2026-12-09', '08:00', 'SELESAI',    'Ganti oli mesin dan tune up selesai normal');
INSERT INTO antrian_servis VALUES ('BK-002', 'B 5678 DEF', 'M2', 'S2', NULL,     'REGULER',  DATE '2026-12-09', '09:00', 'DIKERJAKAN', 'Pengecekan kampas rem depan');
INSERT INTO antrian_servis VALUES ('BK-003', 'B 9012 GHI', 'M3', 'S1', NULL,     'REGULER',  DATE '2026-12-09', '09:00', 'CHECKIN',    NULL);
INSERT INTO antrian_servis VALUES ('KP-001', 'B 1234 ABC', 'M1', 'D1', 'BK-001', 'KOMPLAIN', DATE '2026-12-09', '10:30', 'BOOKED',     NULL);
INSERT INTO antrian_servis VALUES ('KP-002', 'B 1234 ABC', 'M1', 'D1', 'KP-001', 'KOMPLAIN', DATE '2026-12-09', '11:30', 'BOOKED',     NULL);

-- Seed Data DETAIL_SERVIS
INSERT INTO detail_servis VALUES ('BK-001', 'L01', 1, 350000);
INSERT INTO detail_servis VALUES ('BK-001', 'L02', 1, 550000);
INSERT INTO detail_servis VALUES ('BK-002', 'L03', 1, 400000);
INSERT INTO detail_servis VALUES ('BK-003', 'L04', 1, 300000);
INSERT INTO detail_servis VALUES ('KP-001', 'L05', 1, 0); -- Garansi komplain
INSERT INTO detail_servis VALUES ('KP-002', 'L05', 1, 0);
COMMIT;

-- Contoh DML UPDATE & DELETE
UPDATE antrian_servis
SET status_antrian = 'SELESAI', catatan_pekerjaan = 'Kampas rem depan diganti dan uji jalan aman'
WHERE id_antrian = 'BK-002';

DELETE FROM detail_servis WHERE id_antrian = 'KP-002' AND id_layanan = 'L05';
COMMIT;