-- Bersihkan objek lama jika dijalankan ulang
DROP VIEW vw_antrian_reguler_aktif;
DROP VIEW vw_jadwal_harian_bengkel;
DROP VIEW vw_rekap_pendapatan_layanan;
DROP TABLE detail_servis CASCADE CONSTRAINTS;
DROP TABLE antrian_servis CASCADE CONSTRAINTS;
DROP TABLE layanan CASCADE CONSTRAINTS;
DROP TABLE bay_servis CASCADE CONSTRAINTS;
DROP TABLE mekanik CASCADE CONSTRAINTS;
DROP TABLE kendaraan CASCADE CONSTRAINTS;
DROP TABLE pelanggan CASCADE CONSTRAINTS;

-- 1. Tabel PELANGGAN
CREATE TABLE pelanggan (
    id_pelanggan   VARCHAR2(10)  CONSTRAINT pk_pelanggan PRIMARY KEY,
    nama_pelanggan VARCHAR2(100) CONSTRAINT nn_pelanggan_nama NOT NULL,
    no_hp          VARCHAR2(15)  CONSTRAINT nn_pelanggan_hp NOT NULL,
    alamat         VARCHAR2(200),
    CONSTRAINT uq_pelanggan_hp UNIQUE (no_hp)
);

-- 2. Tabel KENDARAAN
CREATE TABLE kendaraan (
    no_polisi    VARCHAR2(12) CONSTRAINT pk_kendaraan PRIMARY KEY,
    id_pelanggan VARCHAR2(10) CONSTRAINT nn_kendaraan_pel NOT NULL,
    merk_tipe    VARCHAR2(60) CONSTRAINT nn_kendaraan_merk NOT NULL,
    tahun_buat   NUMBER(4)    CONSTRAINT chk_kendaraan_tahun CHECK (tahun_buat >= 1990),
    CONSTRAINT fk_kendaraan_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan(id_pelanggan)
);

-- 3. Tabel MEKANIK
CREATE TABLE mekanik (
    id_mekanik   VARCHAR2(10)  CONSTRAINT pk_mekanik PRIMARY KEY,
    nama_mekanik VARCHAR2(100) CONSTRAINT nn_mekanik_nama NOT NULL,
    spesialisasi VARCHAR2(50)  NOT NULL,
    status_aktif VARCHAR2(10)  DEFAULT 'AKTIF'
        CONSTRAINT chk_mekanik_status CHECK (status_aktif IN ('AKTIF', 'NONAKTIF'))
);

-- 4. Tabel BAY_SERVIS
CREATE TABLE bay_servis (
    id_bay   VARCHAR2(10) CONSTRAINT pk_bay PRIMARY KEY,
    nama_bay VARCHAR2(50) CONSTRAINT nn_bay_nama NOT NULL,
    tipe_bay VARCHAR2(15) CONSTRAINT chk_bay_tipe CHECK (tipe_bay IN ('REGULER', 'DARURAT'))
);

-- 5. Tabel LAYANAN
CREATE TABLE layanan (
    id_layanan     VARCHAR2(10)  CONSTRAINT pk_layanan PRIMARY KEY,
    nama_layanan   VARCHAR2(100) CONSTRAINT nn_layanan_nama NOT NULL,
    tarif_standar  NUMBER(12,2)  CONSTRAINT chk_layanan_tarif CHECK (tarif_standar > 0),
    estimasi_menit NUMBER(4)     CONSTRAINT chk_layanan_durasi CHECK (estimasi_menit > 0)
);

-- 6. Tabel ANTRIAN_SERVIS
CREATE TABLE antrian_servis (
    id_antrian         VARCHAR2(10) CONSTRAINT pk_antrian PRIMARY KEY,
    no_polisi          VARCHAR2(12) CONSTRAINT nn_antrian_nopol NOT NULL,
    id_mekanik         VARCHAR2(10) CONSTRAINT nn_antrian_mekanik NOT NULL,
    id_bay             VARCHAR2(10) CONSTRAINT nn_antrian_bay NOT NULL,
    rujukan_antrian_id VARCHAR2(10),
    tipe_antrian       VARCHAR2(15) CONSTRAINT chk_antrian_tipe CHECK (tipe_antrian IN ('REGULER', 'KOMPLAIN')),
    tgl_servis         DATE         CONSTRAINT nn_antrian_tgl NOT NULL,
    jam_slot           VARCHAR2(5)  CONSTRAINT nn_antrian_jam NOT NULL,
    status_antrian     VARCHAR2(15) DEFAULT 'BOOKED'
        CONSTRAINT chk_antrian_status CHECK (status_antrian IN ('BOOKED','CHECKIN','DIKERJAKAN','QC','SELESAI','DIAMBIL')),
    catatan_pekerjaan  VARCHAR2(255),
    CONSTRAINT fk_antrian_kendaraan FOREIGN KEY (no_polisi) REFERENCES kendaraan(no_polisi),
    CONSTRAINT fk_antrian_mekanik   FOREIGN KEY (id_mekanik) REFERENCES mekanik(id_mekanik),
    CONSTRAINT fk_antrian_bay       FOREIGN KEY (id_bay) REFERENCES bay_servis(id_bay),
    CONSTRAINT fk_antrian_rujukan   FOREIGN KEY (rujukan_antrian_id) REFERENCES antrian_servis(id_antrian),
    CONSTRAINT chk_antrian_self_ref CHECK (rujukan_antrian_id IS NULL OR rujukan_antrian_id <> id_antrian),
    CONSTRAINT uq_bay_jadwal        UNIQUE (id_bay, tgl_servis, jam_slot)
);

-- 7. Tabel DETAIL_SERVIS
CREATE TABLE detail_servis (
    id_antrian     VARCHAR2(10),
    id_layanan     VARCHAR2(10),
    qty            NUMBER(3)    DEFAULT 1 CONSTRAINT chk_detail_qty CHECK (qty >= 1),
    subtotal_biaya NUMBER(12,2) CONSTRAINT chk_detail_sub CHECK (subtotal_biaya >= 0),
    CONSTRAINT pk_detail_servis PRIMARY KEY (id_antrian, id_layanan),
    CONSTRAINT fk_detail_antrian FOREIGN KEY (id_antrian) REFERENCES antrian_servis(id_antrian) ON DELETE CASCADE,
    CONSTRAINT fk_detail_layanan FOREIGN KEY (id_layanan) REFERENCES layanan(id_layanan)
);