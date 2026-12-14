-- Q1 (JOIN Multi-Tabel): Menampilkan jadwal operasional harian lengkap
SELECT a.tgl_servis, a.jam_slot, a.id_antrian, a.tipe_antrian,
       p.nama_pelanggan, k.no_polisi, k.merk_tipe,
       m.nama_mekanik, b.nama_bay, a.status_antrian
FROM antrian_servis a
JOIN kendaraan k  ON a.no_polisi = k.no_polisi
JOIN pelanggan p  ON k.id_pelanggan = p.id_pelanggan
JOIN mekanik m    ON a.id_mekanik = m.id_mekanik
JOIN bay_servis b ON a.id_bay = b.id_bay
ORDER BY a.tgl_servis, a.jam_slot, a.id_antrian;

-- Q2 (GROUP BY + HAVING): Rekap layanan berbayar dengan total omzet >= Rp 350.000
SELECT l.id_layanan, l.nama_layanan,
       COUNT(d.id_antrian) AS jumlah_transaksi,
       SUM(d.subtotal_biaya) AS total_pendapatan
FROM layanan l
JOIN detail_servis d ON l.id_layanan = d.id_layanan
GROUP BY l.id_layanan, l.nama_layanan
HAVING SUM(d.subtotal_biaya) >= 350000
ORDER BY total_pendapatan DESC;

-- Q3 (SELF-JOIN): Melacak rantai antrian komplain beserta antrian rujukan induknya
SELECT kp.id_antrian AS kode_komplain,
       kp.jam_slot AS jam_komplain,
       induk.id_antrian AS kode_rujukan_induk,
       induk.tipe_antrian AS tipe_induk,
       induk.catatan_pekerjaan AS riwayat_sebelumnya
FROM antrian_servis kp
JOIN antrian_servis induk ON kp.rujukan_antrian_id = induk.id_antrian
WHERE kp.tipe_antrian = 'KOMPLAIN';

-- Q4 (SUBQUERY): Mekanik dengan total durasi layanan di atas rata-rata semua mekanik
SELECT m.id_mekanik, m.nama_mekanik, SUM(l.estimasi_menit * d.qty) AS total_menit_kerja
FROM mekanik m
JOIN antrian_servis a ON m.id_mekanik = a.id_mekanik
JOIN detail_servis d  ON a.id_antrian = d.id_antrian
JOIN layanan l        ON d.id_layanan = l.id_layanan
GROUP BY m.id_mekanik, m.nama_mekanik
HAVING SUM(l.estimasi_menit * d.qty) > (
    SELECT AVG(total_per_mekanik)
    FROM (
        SELECT SUM(l2.estimasi_menit * d2.qty) AS total_per_mekanik
        FROM antrian_servis a2
        JOIN detail_servis d2 ON a2.id_antrian = d2.id_antrian
        JOIN layanan l2       ON d2.id_layanan = l2.id_layanan
        GROUP BY a2.id_mekanik
    )
);

-- Q5 (LEFT JOIN / NOT EXISTS): Kendaraan terdaftar yang belum pernah melakukan servis
SELECT k.no_polisi, k.merk_tipe, p.nama_pelanggan, p.no_hp
FROM kendaraan k
JOIN pelanggan p ON k.id_pelanggan = p.id_pelanggan
WHERE NOT EXISTS (
    SELECT 1 FROM antrian_servis a WHERE a.no_polisi = k.no_polisi
);