-- 1. Optimasi Query & Perbandingan EXPLAIN PLAN

-- SEBELUM OPTIMASI: Pencarian berdasarkan status dan tanggal tanpa index non-PK
EXPLAIN PLAN FOR
SELECT id_antrian, no_polisi, jam_slot FROM antrian_servis
WHERE tgl_servis = DATE '2026-12-09' AND status_antrian = 'BOOKED';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
-- Hasil sebelum optimasi: TABLE ACCESS FULL pada ANTRIAN_SERVIS

-- Pembuatan Composite Index yang relevan untuk filter jadwal & status
CREATE INDEX idx_antrian_tgl_status ON antrian_servis (tgl_servis, status_antrian);

-- SESUDAH OPTIMASI: Jalankan ulang EXPLAIN PLAN
EXPLAIN PLAN FOR
SELECT id_antrian, no_polisi, jam_slot FROM antrian_servis
WHERE tgl_servis = DATE '2026-12-09' AND status_antrian = 'BOOKED';

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
-- Hasil sesudah optimasi: INDEX RANGE SCAN pada IDX_ANTRIAN_TGL_STATUS (biaya I/O turun)

-- 2. Otomasi PL/SQL: TRIGGER, CURSOR, & EXCEPTION HANDLING

-- A. TRIGGER: Menegakkan aturan bisnis BR-02 (slot darurat khusus komplain) & BR-04 (wajib catatan jika selesai)
CREATE OR REPLACE TRIGGER trg_validasi_antrian_bengkel
BEFORE INSERT OR UPDATE ON antrian_servis
FOR EACH ROW
DECLARE
    v_tipe_bay bay_servis.tipe_bay%TYPE;
BEGIN
    SELECT tipe_bay INTO v_tipe_bay FROM bay_servis WHERE id_bay = :NEW.id_bay;

    -- Validasi BR-02: Bay DARURAT hanya untuk KOMPLAIN
    IF v_tipe_bay = 'DARURAT' AND :NEW.tipe_antrian <> 'KOMPLAIN' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Aturan Dilanggar: Bay DARURAT hanya boleh digunakan untuk antrian KOMPLAIN.');
    END IF;

    -- Validasi BR-04: Status SELESAI/DIAMBIL wajib memiliki catatan pekerjaan
    IF :NEW.status_antrian IN ('SELESAI', 'DIAMBIL') AND TRIM(:NEW.catatan_pekerjaan) IS NULL THEN
        RAISE_APPLICATION_ERROR(-20002, 'Aturan Dilanggar: Catatan pekerjaan wajib diisi sebelum status SELESAI/DIAMBIL.');
    END IF;
END;
/

-- B. STORED PROCEDURE dengan CURSOR & EXCEPTION HANDLING: Laporan rekap harian per tanggal
CREATE OR REPLACE PROCEDURE sp_cetak_rekap_harian (p_tgl IN DATE) IS
    CURSOR c_antrian IS
        SELECT a.id_antrian, a.jam_slot, a.tipe_antrian, k.no_polisi, a.status_antrian
        FROM antrian_servis a
        JOIN kendaraan k ON a.no_polisi = k.no_polisi
        WHERE a.tgl_servis = p_tgl
        ORDER BY a.jam_slot;
    v_jumlah NUMBER := 0;
    e_tidak_ada_data EXCEPTION;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== REKAP ANTRIAN BENGKEL TANGGAL: ' || TO_CHAR(p_tgl, 'DD-MON-YYYY') || ' ===');
    FOR rec IN c_antrian LOOP
        v_jumlah := v_jumlah + 1;
        DBMS_OUTPUT.PUT_LINE(v_jumlah || '. [' || rec.jam_slot || '] ' || rec.id_antrian ||
                             ' (' || rec.tipe_antrian || ') - ' || rec.no_polisi || ' -> ' || rec.status_antrian);
    END LOOP;

    IF v_jumlah = 0 THEN
        RAISE e_tidak_ada_data;
    END IF;
EXCEPTION
    WHEN e_tidak_ada_data THEN
        DBMS_OUTPUT.PUT_LINE('PERINGATAN: Tidak ditemukan jadwal antrian pada tanggal tersebut.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERROR SISTEM: ' || SQLERRM);
END;
/

-- Uji pemanggilan Procedure (Valid & Tidak Valid)
SET SERVEROUTPUT ON;
EXEC sp_cetak_rekap_harian(DATE '2026-12-09'); -- Valid
EXEC sp_cetak_rekap_harian(DATE '2026-12-25'); -- Memicu exception e_tidak_ada_data

-- 3 Pengujian Keamanan & Hak Akses (GRANT / REVOKE)

-- Contoh skenario kontrol akses (dijalankan oleh akun owner/admin skema)
-- 1. Memberikan hak baca saja (SELECT) ke peran/user kasir atau mekanik
GRANT SELECT ON vw_rekap_pendapatan_layanan TO PUBLIC;
GRANT SELECT, UPDATE (status_antrian, catatan_pekerjaan) ON antrian_servis TO PUBLIC;

-- 2. Mencabut hak akses yang tidak relevan
REVOKE UPDATE ON antrian_servis FROM PUBLIC;