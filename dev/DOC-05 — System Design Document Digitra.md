# SYSTEM DESIGN DOCUMENT (SDD)
## DIGITRA

| Informasi | Detail |
|---|---|
| Document ID | DOC-05 |
| Document Name | System Design Document |
| Product | Digitra |
| Version | 0.1 |
| Status | Draft |
| Created Date | 11 December 2026 |
| Related Documents | DOC-01 Product Business Document, DOC-02 PRD, DOC-03 Product Roadmap, DOC-04 SRS |

---

# 1. Introduction

## 1.1 Purpose

Dokumen System Design Document (SDD) menjelaskan rancangan teknis dan arsitektur sistem Digitra sebagai dasar implementasi aplikasi.

Dokumen ini mencakup:

- Arsitektur sistem.
- Pembagian tanggung jawab komponen.
- Struktur lapisan aplikasi.
- Integrasi Flutter, Kotlin, dan Rust.
- Alur pengumpulan dan pengolahan data.
- Rancangan komunikasi antarkomponen.
- Strategi penyimpanan data lokal.
- Penanganan kesalahan sistem.

## 1.2 Design Objectives

Perancangan sistem Digitra memiliki beberapa tujuan:

1. Memisahkan tanggung jawab setiap komponen sistem.
2. Menjaga business logic agar tidak bergantung pada framework UI.
3. Memanfaatkan Kotlin untuk mengakses kemampuan native Android.
4. Memanfaatkan Rust untuk proses perhitungan analytics.
5. Menggunakan SQLite sebagai penyimpanan lokal.
6. Menjaga privasi pengguna melalui pendekatan local-first.
7. Mempermudah pengujian dan pengembangan fitur berikutnya.

## 1.3 Design Principles

| Principle | Description |
|---|---|
| Clean Architecture | Memisahkan presentation, domain, dan infrastructure |
| Separation of Concerns | Setiap komponen memiliki tanggung jawab yang jelas |
| Local-First | Data diproses dan disimpan secara lokal |
| Modular Design | Komponen dapat dikembangkan secara terpisah |
| Testability | Business logic dapat diuji tanpa menjalankan seluruh aplikasi |
| Maintainability | Struktur kode mudah dipahami dan dikembangkan |

---

# 2. Technology Stack

Teknologi yang direncanakan untuk membangun Digitra:

| Layer | Technology | Responsibility |
|---|---|---|
| UI / Presentation | Flutter 3.50 | Antarmuka aplikasi |
| Programming Language | Dart 3.14 | Logika aplikasi dan presentation |
| State Management | Riverpod | Pengelolaan state |
| Navigation | GoRouter | Navigasi aplikasi |
| Native Android | Kotlin | Integrasi Android API |
| Analytics Engine | Rust | Perhitungan dan pengolahan analytics |
| Dart-Rust Bridge | Flutter Rust Bridge | Komunikasi Dart dan Rust |
| Local Database | SQLite | Penyimpanan lokal |
| Database Abstraction | Drift | Akses dan pengelolaan database |

Catatan: Versi teknologi dan pemilihan library perlu diverifikasi kembali ketika implementasi dimulai. Daftar ini merupakan stack yang direncanakan, bukan seluruhnya keputusan final.

---

# 3. System Architecture

## 3.1 Architecture Overview

Digitra menggunakan arsitektur modular dengan pendekatan Clean Architecture.

Sistem dibagi menjadi empat bagian utama:

1. Presentation Layer.
2. Application & Domain Layer.
3. Infrastructure Layer.
4. Native Integration & Analytics Core.

Setiap bagian memiliki tanggung jawab yang berbeda dan berkomunikasi melalui kontrak yang telah ditentukan.

## 3.2 High-Level Architecture

```text
                  DIGITRA APPLICATION
                           |
             +-------------+-------------+
             |                           |
       FLUTTER APP                  ANDROID OS
             |                           |
     +-------+-------+                   |
     |               |                   |
 Presentation   Application              |
     |               |                   |
     |           Domain Layer            |
     |               |                   |
     +---------------+                   |
             |                           |
      Infrastructure                     |
             |                           |
       +-----+------+                    |
       |            |                    |
    SQLite      Native Bridge            |
       |            |                    |
      Drift      Kotlin Module <----------+
                       |
                UsageStatsManager
                       |
                  UsageEvents

             ANALYTICS INTEGRATION
                       |
                Flutter Rust Bridge
                       |
                  Rust Core
                       |
                Analytics Engine
```

Diagram tersebut menunjukkan pembagian tanggung jawab secara konseptual. Implementasi komunikasi aktual antara komponen akan mengikuti kebutuhan masing-masing modul.

## 3.3 Component Responsibilities

### A. Flutter Application

Flutter menjadi fondasi aplikasi yang menangani antarmuka dan interaksi pengguna.

Tanggung jawab:

- Menampilkan dashboard.
- Menampilkan statistik penggunaan.
- Menampilkan daftar aplikasi.
- Menampilkan detail aplikasi.
- Mengelola navigasi.
- Mengelola state UI.
- Menangani interaksi pengguna.
- Menghubungkan presentation dengan application layer.

### B. Kotlin Native Module

Kotlin bertanggung jawab terhadap integrasi dengan sistem operasi Android.

Tanggung jawab:

- Memeriksa status Usage Access.
- Membuka halaman pengaturan Usage Access.
- Mengakses UsageStatsManager.
- Mengakses UsageEvents.
- Mengambil informasi aplikasi melalui Android Package Manager.
- Mengubah data native menjadi format yang dapat digunakan aplikasi Flutter.

Kotlin tidak bertanggung jawab terhadap perhitungan analytics utama.

### C. Rust Core

Rust digunakan sebagai modul pemrosesan analytics.

Tanggung jawab:

- Memvalidasi input data analytics.
- Menghitung durasi penggunaan.
- Mengelompokkan data berdasarkan aplikasi.
- Menghitung statistik penggunaan.
- Mengagregasi data berdasarkan periode.
- Menghitung sesi penggunaan berdasarkan aturan yang ditetapkan.

Rust tidak menangani antarmuka, navigasi, atau akses langsung terhadap Android API.

### D. Local Database

SQLite menjadi penyimpanan data lokal.

Tanggung jawab:

- Menyimpan ringkasan penggunaan.
- Menyimpan riwayat penggunaan.
- Menyediakan data untuk kebutuhan dashboard.
- Mendukung pembacaan dan penghapusan data.

Drift digunakan sebagai lapisan abstraksi database pada sisi Dart.

---

# 4. Clean Architecture Design

## 4.1 Presentation Layer

Presentation Layer merupakan lapisan yang berhubungan langsung dengan pengguna.

Komponen:

- Pages.
- Widgets.
- Providers.
- UI State.
- Navigation.

Contoh fitur:

```text
presentation/
├── dashboard/
│   ├── pages/
│   ├── widgets/
│   └── providers/
├── applications/
│   ├── pages/
│   ├── widgets/
│   └── providers/
├── history/
│   ├── pages/
│   ├── widgets/
│   └── providers/
└── settings/
    ├── pages/
    └── providers/
```

## 4.2 Domain Layer

Domain Layer berisi aturan bisnis dan abstraksi yang tidak bergantung pada Flutter atau teknologi database.

Komponen:

- Entities.
- Repository Contracts.
- Use Cases.
- Domain Services.

Contoh:

```text
domain/
├── entities/
│   ├── app_usage.dart
│   ├── usage_session.dart
│   └── usage_summary.dart
├── repositories/
│   ├── usage_repository.dart
│   └── settings_repository.dart
└── usecases/
    ├── get_usage_summary.dart
    ├── get_app_usage.dart
    ├── get_usage_history.dart
    └── refresh_usage_data.dart
```

## 4.3 Data Layer

Data Layer bertanggung jawab menghubungkan domain dengan sumber data.

Komponen:

- Repository Implementations.
- Data Sources.
- Data Models.
- Database Access.
- Native Bridge Adapter.

Contoh:

```text
data/
├── models/
│   ├── app_usage_model.dart
│   └── usage_summary_model.dart
├── repositories/
│   └── usage_repository_impl.dart
└── datasources/
    ├── local/
    │   └── usage_local_datasource.dart
    └── native/
        └── android_usage_datasource.dart
```

## 4.4 Analytics Core

Analytics Core merupakan modul Rust yang dipisahkan dari struktur utama Flutter.

Contoh struktur:

```text
crates/
└── digitra_core/
    └── src/
        ├── lib.rs
        ├── models/
        ├── analytics/
        ├── aggregation/
        └── validation/
```

Modul ini berisi fungsi pengolahan data yang dapat diuji secara terpisah.

## 4.5 Dependency Direction

Aturan dependency yang digunakan:

1. Presentation bergantung pada Application atau Domain melalui kontrak yang jelas.
2. Domain tidak bergantung pada Flutter, Kotlin, SQLite, maupun Rust.
3. Data Layer mengimplementasikan kontrak repository dari Domain.
4. Native Integration hanya bertanggung jawab menyediakan data Android.
5. Rust Core menerima input data dan menghasilkan hasil analytics.
6. Database diakses melalui repository dan datasource.

Tujuannya adalah menjaga agar perubahan teknologi pada satu lapisan tidak menyebabkan perubahan besar pada lapisan lainnya.

---

# 5. Data Flow Design

## 5.1 Usage Data Collection Flow

Alur pengambilan data penggunaan:

```text
User
 |
 v
Flutter UI
 |
 v
Usage Repository
 |
 v
Android Usage Data Source
 |
 v
Kotlin Native Module
 |
 v
Android UsageStatsManager
 |
 v
Raw Usage Data
 |
 v
Flutter Data Layer
```

Penjelasan:

1. Pengguna membuka dashboard atau meminta pembaruan data.
2. Application Layer menjalankan use case pengambilan data.
3. Repository memanggil Android data source.
4. Kotlin mengakses API Android.
5. Data penggunaan dikembalikan ke Flutter.
6. Data divalidasi sebelum digunakan lebih lanjut.

## 5.2 Analytics Processing Flow

```text
Raw Usage Data
      |
      v
Data Validation
      |
      v
Data Normalization
      |
      v
Flutter Rust Bridge
      |
      v
Rust Analytics Engine
      |
      v
Analytics Result
      |
      v
Repository
      |
      +-----------> SQLite
      |
      +-----------> Flutter UI
```

Penjelasan:

1. Data penggunaan diterima dari Android.
2. Data diperiksa dan dinormalisasi.
3. Data dikirim ke Rust melalui Flutter Rust Bridge.
4. Rust menjalankan proses perhitungan.
5. Hasil analytics dikembalikan ke Dart.
6. Repository menentukan penyimpanan hasil dan penyediaan data kepada UI.

## 5.3 Dashboard Data Flow

```text
User Opens Dashboard
        |
        v
Dashboard Provider
        |
        v
Get Usage Summary Use Case
        |
        v
Usage Repository
        |
        v
Local Database
        |
        v
Usage Summary
        |
        v
Dashboard UI
```

Dashboard dapat menampilkan data terakhir yang tersedia dari database lokal. Pembaruan data dari Android dapat dilakukan melalui mekanisme refresh yang ditentukan.

---

# 6. Integration Design

## 6.1 Flutter and Kotlin Integration

Flutter berkomunikasi dengan Kotlin melalui platform integration yang disediakan Flutter.

Pilihan awal:

- MethodChannel untuk pemanggilan fungsi native.
- EventChannel apabila nantinya diperlukan komunikasi berbasis stream.

Fungsi yang direncanakan:

| Function | Description |
|---|---|
| checkUsagePermission() | Memeriksa status Usage Access |
| openUsageSettings() | Membuka pengaturan Usage Access |
| getUsageStats() | Mengambil statistik penggunaan |
| getUsageEvents() | Mengambil event penggunaan |
| getInstalledApps() | Mengambil informasi aplikasi |

Kontrak komunikasi dan struktur DTO perlu ditetapkan sebelum implementasi.

## 6.2 Flutter and Rust Integration

Flutter Rust Bridge digunakan untuk menghubungkan Dart dengan fungsi yang disediakan Rust.

Contoh fungsi konseptual:

```rust
fn calculate_usage_summary(
    usage_records: Vec<UsageRecord>,
) -> UsageSummary
```

```rust
fn aggregate_daily_usage(
    usage_records: Vec<UsageRecord>,
) -> Vec<DailyUsageSummary>
```

```rust
fn calculate_app_usage(
    usage_records: Vec<UsageRecord>,
) -> Vec<AppUsageSummary>
```

Fungsi di atas merupakan rancangan antarmuka konseptual. Struktur tipe data dan error handling akan ditentukan saat implementasi.

## 6.3 Integration Responsibilities

| Integration | Responsibility |
|---|---|
| Flutter - Kotlin | Mengakses kemampuan native Android |
| Flutter - Rust | Menjalankan proses analytics |
| Flutter - SQLite | Membaca dan menyimpan data lokal |
| Kotlin - Android OS | Mengakses API penggunaan aplikasi |

Rust tidak perlu dijalankan sebagai proses terpisah. Modul Rust dikompilasi menjadi native library dan diintegrasikan ke aplikasi.

---

# 7. Database Design Overview

Database menggunakan SQLite dengan Drift sebagai abstraksi akses data.

Entitas awal yang direncanakan:

| Entity | Responsibility |
|---|---|
| Application | Menyimpan informasi aplikasi |
| Usage Record | Menyimpan data penggunaan yang diperlukan |
| Usage Summary | Menyimpan ringkasan penggunaan |
| Usage Session | Menyimpan hasil perhitungan sesi penggunaan |
| App Settings | Menyimpan pengaturan aplikasi |

Hubungan dan struktur tabel secara detail akan dibahas dalam DOC-06 Database Design.

---

# 8. Error Handling Design

Sistem harus menangani kesalahan dari setiap komponen.

| Error Scenario | Handling |
|---|---|
| Usage Access belum diberikan | Tampilkan informasi dan arahkan pengguna ke pengaturan |
| Data penggunaan kosong | Tampilkan empty state |
| Android API gagal | Tampilkan pesan kesalahan dan sediakan opsi mencoba kembali |
| Data tidak valid | Tolak atau abaikan data sesuai aturan validasi |
| Rust processing gagal | Kembalikan error terstruktur ke Dart |
| Database gagal diakses | Tampilkan error dan hindari perubahan data yang tidak konsisten |
| Bridge communication gagal | Tangani exception dan catat informasi diagnostik yang tidak mengandung data sensitif |

Error dari native module dan Rust Core harus dikonversi menjadi format yang dapat ditangani oleh Application Layer.

---

# 9. Privacy & Security Design

Digitra menerapkan pendekatan local-first.

Prinsip implementasi:

1. Data penggunaan diproses secara lokal.
2. Database disimpan di penyimpanan privat aplikasi.
3. Tidak ada pengiriman data penggunaan ke server secara default.
4. Akses Usage Access hanya digunakan untuk fungsi yang dijelaskan kepada pengguna.
5. Pengguna dapat menghapus data penggunaan yang tersimpan.
6. Informasi sensitif tidak boleh dimasukkan ke dalam log diagnostik.
7. Jika sinkronisasi cloud ditambahkan di masa depan, diperlukan desain keamanan dan persetujuan pengguna yang sesuai.

---

# 10. Deployment Architecture

Digitra dikembangkan sebagai aplikasi Android dengan komponen native yang dibundel bersama aplikasi.

```text
                 DIGITRA APK
                     |
          +----------+----------+
          |          |          |
        Flutter    Kotlin     Rust
          |          |          |
        Dart       Android    Native
        Runtime      API      Library
          |                     |
          +----------+----------+
                     |
                 SQLite
              Local Storage
```

Komponen yang disertakan:

- Flutter application.
- Dart runtime code.
- Kotlin native integration.
- Rust compiled library.
- SQLite database.

Tidak diperlukan server backend untuk kebutuhan utama MVP.

---

# 11. Architectural Decisions

Keputusan awal arsitektur:

| ID | Decision | Rationale | Status |
|---|---|---|---|
| ADR-001 | Menggunakan Flutter | Pengembangan UI Android menggunakan satu codebase | Proposed |
| ADR-002 | Menggunakan Kotlin untuk native integration | Mengakses Android API secara native | Proposed |
| ADR-003 | Menggunakan Rust untuk analytics | Memisahkan modul perhitungan dari UI | Proposed |
| ADR-004 | Menggunakan Flutter Rust Bridge | Menghubungkan Dart dengan Rust | Proposed |
| ADR-005 | Menggunakan SQLite | Mendukung penyimpanan lokal | Proposed |
| ADR-006 | Menggunakan Clean Architecture | Menjaga pemisahan tanggung jawab | Proposed |
| ADR-007 | Menggunakan Drift | Mengelola akses SQLite dari Dart | Proposed |

Keputusan yang sudah diuji dan ditetapkan nantinya dapat dipindahkan ke dokumen ADR tersendiri.

---

# 12. Open Technical Decisions

| ID | Decision | Status |
|---|---|---|
| SDD-OD-001 | Minimum Android version | Open |
| SDD-OD-002 | Detail struktur DTO antara Kotlin dan Dart | Open |
| SDD-OD-003 | Detail kontrak data antara Dart dan Rust | Open |
| SDD-OD-004 | Strategi sinkronisasi database dan analytics | Open |
| SDD-OD-005 | Strategi refresh dan caching data | Open |
| SDD-OD-006 | Strategi pengujian integrasi native | Open |
| SDD-OD-007 | Kebutuhan background processing | Open |

---

# 13. Document Control

| Version | Date | Description |
|---|---|---|
| 0.1 | 11 December 2026 | Initial system design draft |

**Document Status:** Draft

**Next Review:** Setelah rancangan database dan kontrak integrasi mulai ditentukan.