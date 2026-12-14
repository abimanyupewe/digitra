# DATABASE DESIGN DOCUMENT
## DIGITRA

| Informasi | Detail |
|---|---|
| Document ID | DOC-06 |
| Document Name | Database Design |
| Product | Digitra |
| Version | 0.1 |
| Status | Draft |
| Created Date | 11 December 2026 |
| Database Engine | SQLite |
| Database Abstraction | Drift |
| Related Documents | DOC-02 PRD, DOC-04 SRS, DOC-05 SDD |

---

# 1. Introduction

## 1.1 Purpose

Dokumen Database Design menjelaskan rancangan struktur penyimpanan data lokal pada aplikasi Digitra.

Dokumen ini digunakan sebagai acuan implementasi database, termasuk definisi tabel, atribut, relasi, dan aturan pengelolaan data.

## 1.2 Database Objectives

Database Digitra dirancang untuk:

1. Menyimpan informasi aplikasi yang digunakan.
2. Menyimpan data penggunaan aplikasi.
3. Menyimpan ringkasan penggunaan berdasarkan periode.
4. Menyimpan hasil perhitungan sesi penggunaan.
5. Menyediakan data untuk dashboard dan riwayat penggunaan.
6. Mendukung penghapusan data penggunaan oleh pengguna.

## 1.3 Database Principles

| Principle | Description |
|---|---|
| Local Storage | Data disimpan di perangkat pengguna |
| Data Integrity | Menjaga konsistensi dan validitas data |
| Normalization | Menghindari duplikasi data yang tidak diperlukan |
| Simplicity | Struktur disesuaikan dengan kebutuhan MVP |
| Scalability | Memungkinkan penambahan fitur di masa depan |
| Privacy | Data penggunaan tidak dikirim ke server secara default |

---

# 2. Database Overview

## 2.1 Database Technology

| Component | Technology |
|---|---|
| Database Engine | SQLite |
| Database Abstraction | Drift |
| Query Language | SQL |
| Database Location | Application Private Storage |
| Data Processing | Dart and Rust |

## 2.2 Entity Overview

Database awal Digitra terdiri dari lima entitas utama:

| Entity | Table Name | Description |
|---|---|---|
| Application | applications | Informasi aplikasi Android |
| Usage Record | usage_records | Data penggunaan aplikasi berdasarkan periode |
| Usage Summary | usage_summaries | Ringkasan penggunaan |
| Usage Session | usage_sessions | Hasil perhitungan sesi penggunaan |
| App Settings | app_settings | Pengaturan aplikasi |

---

# 3. Entity Relationship Diagram

```text
+------------------+
|   applications   |
+------------------+
| PK id            |
|    package_name  |
|    app_name      |
|    updated_at    |
+------------------+
         |
         | 1
         |
         | N
+------------------+
|   usage_records  |
+------------------+
| PK id            |
| FK application_id|
|    start_time    |
|    end_time      |
|    duration      |
|    recorded_at   |
+------------------+

         |
         | 1
         |
         | N
+------------------+
|   usage_sessions |
+------------------+
| PK id            |
| FK application_id|
|    start_time    |
|    end_time      |
|    duration      |
|    created_at    |
+------------------+


+------------------+
|  usage_summaries |
+------------------+
| PK id            |
|    period_type   |
|    period_start  |
|    period_end    |
|    total_duration|
|    created_at    |
+------------------+


+------------------+
|   app_settings   |
+------------------+
| PK id            |
|    setting_key   |
|    setting_value |
|    updated_at    |
+------------------+
```

Catatan:
- Satu aplikasi dapat memiliki banyak usage records.
- Satu aplikasi dapat memiliki banyak usage sessions.
- Usage summary menyimpan hasil agregasi berdasarkan periode.
- App settings menyimpan konfigurasi lokal aplikasi.

Relasi dan kolom dapat disesuaikan ketika proses implementasi dimulai.

---

# 4. Table Specifications

## 4.1 Applications

**Table Name:** `applications`

Tabel ini menyimpan informasi aplikasi Android yang diperlukan untuk menampilkan data penggunaan.

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Identitas internal aplikasi |
| package_name | TEXT | NOT NULL, UNIQUE | Package name Android |
| app_name | TEXT | NOT NULL | Nama aplikasi |
| is_system_app | INTEGER | NOT NULL DEFAULT 0 | Penanda aplikasi sistem |
| created_at | TEXT | NOT NULL | Waktu data dibuat |
| updated_at | TEXT | NOT NULL | Waktu data diperbarui |

**Example Data:**

| id | package_name | app_name | is_system_app |
|---|---|---|---|
| 1 | com.example.browser | Browser | 0 |
| 2 | com.example.music | Music | 0 |
| 3 | com.example.settings | Settings | 1 |

Catatan: Data contoh hanya ilustrasi, bukan daftar package name aplikasi yang sebenarnya.

## 4.2 Usage Records

**Table Name:** `usage_records`

Tabel ini menyimpan data penggunaan aplikasi dalam bentuk interval waktu yang telah dinormalisasi.

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Identitas record |
| application_id | INTEGER | NOT NULL, FOREIGN KEY | Referensi aplikasi |
| start_time | TEXT | NOT NULL | Waktu mulai interval |
| end_time | TEXT | NOT NULL | Waktu akhir interval |
| duration_seconds | INTEGER | NOT NULL | Durasi penggunaan dalam detik |
| recorded_at | TEXT | NOT NULL | Waktu data dicatat |

Foreign Key:

`application_id` REFERENCES `applications(id)`

Contoh:

| id | application_id | start_time | end_time | duration_seconds |
|---|---|---|---|---|
| 1 | 1 | 2026-12-11T08:00:00Z | 2026-12-11T08:20:00Z | 1200 |
| 2 | 2 | 2026-12-11T09:00:00Z | 2026-12-11T09:15:00Z | 900 |

Catatan desain:
- Timestamp menggunakan format ISO 8601 dengan zona waktu yang jelas.
- Durasi disimpan dalam satuan detik.
- Interval harus dinormalisasi agar tidak menghasilkan penghitungan ganda.
- Record penggunaan merupakan data hasil normalisasi, bukan salinan mentah seluruh event Android.

## 4.3 Usage Summaries

**Table Name:** `usage_summaries`

Tabel ini menyimpan ringkasan penggunaan berdasarkan periode tertentu.

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Identitas summary |
| period_type | TEXT | NOT NULL | Jenis periode |
| period_start | TEXT | NOT NULL | Awal periode |
| period_end | TEXT | NOT NULL | Akhir periode |
| total_duration_seconds | INTEGER | NOT NULL DEFAULT 0 | Total durasi penggunaan |
| generated_at | TEXT | NOT NULL | Waktu summary dibuat |

Nilai `period_type` yang direncanakan:

- `daily`
- `weekly`
- `monthly`

Contoh:

| id | period_type | period_start | period_end | total_duration_seconds |
|---|---|---|---|---|
| 1 | daily | 2026-12-11T00:00:00+07:00 | 2026-12-12T00:00:00+07:00 | 7200 |
| 2 | weekly | 2026-12-07T00:00:00+07:00 | 2026-12-14T00:00:00+07:00 | 36000 |

Catatan desain:

Summary merupakan hasil agregasi dari data penggunaan. Strategi pembaruan dan penghitungan ulang summary perlu ditentukan agar data tidak terakumulasi ganda.

## 4.4 Usage Sessions

**Table Name:** `usage_sessions`

Tabel ini menyimpan hasil perhitungan sesi penggunaan aplikasi.

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Identitas sesi |
| application_id | INTEGER | NOT NULL, FOREIGN KEY | Referensi aplikasi |
| start_time | TEXT | NOT NULL | Waktu mulai sesi |
| end_time | TEXT | NOT NULL | Waktu akhir sesi |
| duration_seconds | INTEGER | NOT NULL | Durasi sesi dalam detik |
| created_at | TEXT | NOT NULL | Waktu data dibuat |

Foreign Key:

`application_id` REFERENCES `applications(id)`

Catatan desain:

Definisi satu sesi penggunaan belum ditetapkan. Aturan penggabungan event, penanganan event yang tidak berpasangan, dan interval yang melewati pergantian hari harus ditentukan sebelum tabel ini diimplementasikan.

## 4.5 App Settings

**Table Name:** `app_settings`

Tabel ini menyimpan konfigurasi aplikasi secara lokal.

| Column | Data Type | Constraint | Description |
|---|---|---|---|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | Identitas pengaturan |
| setting_key | TEXT | NOT NULL, UNIQUE | Nama pengaturan |
| setting_value | TEXT | NOT NULL | Nilai pengaturan |
| updated_at | TEXT | NOT NULL | Waktu pembaruan |

Contoh data:

| id | setting_key | setting_value |
|---|---|---|
| 1 | theme_mode | system |
| 2 | onboarding_completed | true |

Pengaturan tambahan dapat ditambahkan sesuai kebutuhan aplikasi.

---

# 5. Data Types & Conventions

## 5.1 Data Type Convention

| Data | SQLite Type | Convention |
|---|---|---|
| Primary Key | INTEGER | Auto Increment |
| Foreign Key | INTEGER | Mengacu pada primary key tabel terkait |
| Text | TEXT | UTF-8 |
| Timestamp | TEXT | ISO 8601 |
| Duration | INTEGER | Detik |
| Boolean | INTEGER | 0 = false, 1 = true |

## 5.2 Naming Convention

Aturan penamaan database:

- Nama tabel menggunakan `snake_case`.
- Nama kolom menggunakan `snake_case`.
- Primary key menggunakan `id`.
- Foreign key menggunakan format `[table]_id`.
- Timestamp menggunakan akhiran `_at`.
- Durasi menggunakan akhiran `_seconds`.

## 5.3 Timestamp Convention

Timestamp disimpan menggunakan ISO 8601 dengan zona waktu yang jelas.

Contoh:

`2026-12-11T08:30:00+07:00`

Untuk perhitungan interval, implementasi harus menggunakan representasi waktu yang konsisten. Konversi ke waktu lokal dilakukan saat menampilkan data kepada pengguna.

---

# 6. Indexing Strategy

Index digunakan untuk mempercepat pencarian dan pengelompokan data.

Index yang direncanakan:

| Table | Index | Purpose |
|---|---|---|
| applications | package_name | Pencarian aplikasi |
| usage_records | application_id | Filter penggunaan per aplikasi |
| usage_records | start_time | Filter berdasarkan waktu |
| usage_summaries | period_type, period_start | Pencarian ringkasan berdasarkan periode |
| usage_sessions | application_id | Pencarian sesi per aplikasi |
| usage_sessions | start_time | Filter sesi berdasarkan waktu |

Index tambahan dapat dibuat setelah pola query aktual diketahui.

---

# 7. Data Integrity Rules

Aturan integritas data:

1. Setiap aplikasi harus memiliki package name yang unik.
2. Setiap usage record harus mengacu pada aplikasi yang terdaftar.
3. Setiap usage session harus mengacu pada aplikasi yang terdaftar.
4. Durasi penggunaan tidak boleh bernilai negatif.
5. Waktu akhir interval tidak boleh lebih awal daripada waktu mulai.
6. Ringkasan penggunaan harus dihitung dari data yang telah divalidasi.
7. Penghapusan data harus mempertimbangkan relasi antartabel.

Foreign key perlu diaktifkan pada koneksi SQLite agar integritas relasi dapat dijaga.

---

# 8. Data Retention & Deletion

Digitra menyediakan mekanisme pengelolaan data lokal.

Ketentuan awal:

- Data penggunaan disimpan di penyimpanan privat aplikasi.
- Pengguna dapat menghapus riwayat penggunaan.
- Penghapusan riwayat harus mempertimbangkan summary dan session yang berkaitan.
- Informasi aplikasi dapat dipertahankan atau dihapus sesuai kebijakan yang ditetapkan.
- Kebijakan retensi otomatis belum ditentukan.

Detail kebijakan retensi akan diputuskan setelah kebutuhan penggunaan dan kapasitas penyimpanan dievaluasi.

---

# 9. Database Operations

Operasi database utama yang dibutuhkan:

| Operation | Description |
|---|---|
| Insert Application | Menambahkan informasi aplikasi |
| Update Application | Memperbarui informasi aplikasi |
| Get Applications | Mengambil daftar aplikasi |
| Insert Usage Record | Menyimpan data penggunaan |
| Get Usage Records | Mengambil data penggunaan |
| Insert Usage Summary | Menyimpan ringkasan penggunaan |
| Get Usage Summary | Mengambil ringkasan berdasarkan periode |
| Insert Usage Session | Menyimpan hasil perhitungan sesi |
| Get Usage Sessions | Mengambil data sesi |
| Update App Settings | Memperbarui pengaturan |
| Delete Usage Data | Menghapus data penggunaan |

---

# 10. Database Migration Strategy

Digitra menggunakan mekanisme migration untuk mengelola perubahan struktur database.

Ketentuan:

1. Setiap perubahan struktur database harus memiliki versi migration.
2. Migration harus dapat dijalankan secara berurutan.
3. Perubahan tabel harus mempertimbangkan data pengguna yang sudah tersimpan.
4. Migration perlu diuji sebelum digunakan pada aplikasi.
5. Perubahan struktur yang tidak kompatibel harus memiliki strategi penanganan khusus.

Implementasi migration dapat dikelola melalui fitur migration pada Drift.

---

# 11. Open Database Decisions

| ID | Decision | Status |
|---|---|---|
| DB-001 | Strategi penyimpanan raw usage events | Open |
| DB-002 | Apakah summary disimpan atau dihitung saat diminta | Open |
| DB-003 | Definisi final usage session | Open |
| DB-004 | Kebijakan retensi data | Open |
| DB-005 | Strategi penghapusan data terkait | Open |
| DB-006 | Strategi refresh dan deduplikasi data | Open |
| DB-007 | Kebutuhan penyimpanan data per aplikasi dan per hari | Open |

---

# 12. Document Control

| Version | Date | Description |
|---|---|---|
| 0.1 | 11 December 2026 | Initial database design draft |

**Document Status:** Draft

**Next Review:** Setelah kebutuhan analytics dan strategi penyimpanan data ditetapkan.