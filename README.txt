# CARWORKSHOP — Sistem Basis Data Relasional Antrian Bengkel (INF209)

Sistem basis data relasional terpusat untuk mengelola operasional pendaftaran servis reguler, alokasi ruang kerja (*bay*), penugasan mekanik, pencatatan riwayat pekerjaan, serta pelacakan antrian komplain berjenjang pada bengkel otomotif menggunakan **Oracle Database 26ai**.

---

## Identitas Kelompok
* **Mata Kuliah:** INF209 — Basis Data (Semester Genap 2025/2026)
* **Program Studi:** Informatika, Fakultas Teknologi dan Desain, Universitas Pembangunan Jaya
* **Dosen Pengampu:** Riny Nurhajati, S.T., M.T.I.

| No | Nama Lengkap | NIM | Peran & Kontribusi Utama |
| :---: | :--- | :---: | :--- |
| 1 | **Raka Maelandy** | `2025071006` | Perancangan ERD Konseptual/Logikal & Normalisasi 3NF, Implementasi Skema DDL 7 Tabel, Otomasi PL/SQL (*Trigger*, *Cursor*, *Exception*), dan Pengujian Skenario Negatif. |
| 2 | **Arsha Aldian Siapudan Siregar** | `2025071010` | Penyusunan *Seed Data* Sintetis & DML, Pembuatan 5 *Query* Analitik Bisnis, Kendali Transaksi (`SAVEPOINT`/`ROLLBACK`) & Manajemen `VIEW`, serta Optimasi `EXPLAIN PLAN`. |

---

## Arsitektur Basis Data (7 Tabel Ternormalisasi 3NF)
1. **`PELANGGAN`** (`id_pelanggan` PK, `nama_pelanggan`, `no_hp` UK, `alamat`)
2. **`KENDARAAN`** (`no_polisi` PK, `id_pelanggan` FK, `merk_tipe`, `tahun_buat`)
3. **`MEKANIK`** (`id_mekanik` PK, `nama_mekanik`, `spesialisasi`, `status_aktif`)
4. **`BAY_SERVIS`** (`id_bay` PK, `nama_bay`, `tipe_bay`)
5. **`LAYANAN`** (`id_layanan` PK, `nama_layanan`, `tarif_standar`, `estimasi_menit`)
6. **`ANTRIAN_SERVIS`** (`id_antrian` PK, `no_polisi` FK, `id_mekanik` FK, `id_bay` FK, `rujukan_antrian_id` Self-FK, `tipe_antrian`, `tgl_servis`, `jam_slot`, `status_antrian`, `catatan_pekerjaan`)
7. **`DETAIL_SERVIS`** (`id_antrian` PK/FK, `id_layanan` PK/FK, `qty`, `subtotal_biaya`)

---

## Prasyarat Lingkungan & Dependensi
* **DBMS:** Oracle Database 26ai Free / Oracle Live SQL / Oracle SQL Developer.
* **Dependensi Eksternal:** Tidak ada (menggunakan SQL standar Oracle dan PL/SQL bawaan).
* **Konfigurasi Wajib Sebelum Eksekusi PL/SQL:**
  ```sql
  SET SERVEROUTPUT ON;