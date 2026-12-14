# ARCHITECTURE DECISION RECORDS (ADR)
## DIGITRA

| Informasi | Detail |
|---|---|
| Document ID | DOC-07 |
| Document Name | Architecture Decision Records |
| Product | Digitra |
| Version | 0.1 |
| Status | Draft |
| Created Date | 11 December 2026 |
| Related Documents | DOC-04 SRS, DOC-05 SDD, DOC-06 Database Design |

---

# 1. Introduction

## 1.1 Purpose

Dokumen Architecture Decision Records (ADR) digunakan untuk mencatat keputusan arsitektur dan teknis yang memiliki pengaruh terhadap struktur, teknologi, serta arah pengembangan Digitra.

Setiap keputusan mencakup:

- Context: Latar belakang keputusan.
- Decision: Keputusan yang diambil.
- Alternatives: Alternatif yang dipertimbangkan.
- Consequences: Dampak dan konsekuensi keputusan.
- Status: Kondisi keputusan saat ini.

## 1.2 ADR Objectives

1. Mendokumentasikan alasan di balik keputusan teknis.
2. Menghindari pengulangan diskusi mengenai keputusan yang sama.
3. Mempermudah evaluasi perubahan arsitektur.
4. Menjaga konsistensi implementasi.
5. Memberikan konteks bagi pengembang yang terlibat dalam proyek.

## 1.3 ADR Status

| Status | Description |
|---|---|
| Proposed | Keputusan masih berupa usulan |
| Accepted | Keputusan telah disetujui |
| Deprecated | Keputusan tidak lagi direkomendasikan |
| Superseded | Keputusan telah digantikan oleh keputusan baru |

---

# 2. ADR Index

Daftar keputusan arsitektur Digitra:

| ADR ID | Decision | Status |
|---|---|---|
| ADR-001 | Flutter as Mobile Application Framework | Accepted |
| ADR-002 | Kotlin for Android Native Integration | Accepted |
| ADR-003 | Rust for Analytics Core | Proposed |
| ADR-004 | Flutter Rust Bridge for Dart-Rust Integration | Proposed |
| ADR-005 | SQLite for Local Data Storage | Accepted |
| ADR-006 | Clean Architecture as Application Architecture | Accepted |
| ADR-007 | Drift as Database Abstraction | Proposed |
| ADR-008 | Local-First Data Processing | Accepted |
| ADR-009 | Riverpod for State Management | Proposed |
| ADR-010 | GoRouter for Application Navigation | Proposed |

Catatan: Status Accepted menunjukkan keputusan awal proyek yang dipilih untuk menjadi acuan desain. Status ini tidak berarti seluruh teknologi telah selesai diimplementasikan atau diuji.

---

# 3. Architecture Decisions

## ADR-001 — Flutter as Mobile Application Framework

**Status:** Accepted

### Context

Digitra membutuhkan framework untuk membangun aplikasi Android dengan antarmuka yang responsif, konsisten, dan mudah dikembangkan.

Selain itu, proyek ini direncanakan menggunakan Dart sebagai bahasa utama pada sisi aplikasi.

### Decision

Menggunakan Flutter sebagai framework utama pengembangan aplikasi Digitra.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| Flutter | Mendukung pengembangan UI menggunakan Dart dan integrasi native |
| Native Android | Memberikan akses langsung ke ekosistem Android |
| React Native | Alternatif framework cross-platform berbasis JavaScript/TypeScript |

### Consequences

**Positive:**
- Pengembangan UI menggunakan satu codebase.
- Mendukung integrasi dengan Android Native.
- Memiliki ekosistem package yang luas.
- Mendukung pengembangan lintas platform di masa depan.

**Negative:**
- Membutuhkan mekanisme integrasi ketika mengakses API Android tertentu.
- Menambahkan kompleksitas ketika menghubungkan Dart dengan Rust.

---

## ADR-002 — Kotlin for Android Native Integration

**Status:** Accepted

### Context

Digitra membutuhkan akses ke Android UsageStatsManager dan UsageEvents untuk memperoleh data penggunaan aplikasi.

API tersebut merupakan bagian dari ekosistem Android dan perlu diakses melalui integrasi native.

### Decision

Menggunakan Kotlin untuk menangani integrasi Android Native.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| Kotlin | Bahasa native Android dengan dukungan Android SDK |
| Java | Alternatif bahasa native Android |
| Dart Platform Channels | Digunakan sebagai mekanisme komunikasi, bukan pengganti implementasi native |

### Consequences

**Positive:**
- Akses langsung terhadap Android SDK.
- Memudahkan implementasi fitur khusus Android.
- Memisahkan native integration dari UI Flutter.

**Negative:**
- Membutuhkan pemeliharaan kode Dart dan Kotlin.
- Membutuhkan mekanisme komunikasi antarkomponen.

---

## ADR-003 — Rust for Analytics Core

**Status:** Proposed

### Context

Digitra membutuhkan modul khusus untuk mengolah data penggunaan aplikasi menjadi informasi analytics.

Perhitungan yang direncanakan meliputi durasi penggunaan, agregasi berdasarkan periode, dan perhitungan sesi.

Rust dipertimbangkan sebagai teknologi untuk memisahkan analytics engine dari aplikasi Flutter.

### Decision

Menggunakan Rust sebagai bahasa pemrograman untuk mengembangkan Analytics Core.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| Rust | Mendukung pengembangan native library dengan pengelolaan memori yang aman |
| Dart | Memungkinkan analytics berada langsung di dalam aplikasi Flutter |
| Kotlin | Dapat menangani perhitungan sekaligus integrasi Android |

### Consequences

**Positive:**
- Analytics engine dapat dikembangkan secara terpisah.
- Business logic analytics tidak terikat pada framework UI.
- Mendukung pengujian fungsi secara terisolasi.
- Memiliki performa yang baik untuk pemrosesan data.

**Negative:**
- Menambah kompleksitas integrasi.
- Membutuhkan pemeliharaan kode Dart dan Rust.
- Memerlukan perhatian khusus pada serialisasi dan komunikasi data.

### Notes

Penggunaan Rust tidak otomatis membuat seluruh aplikasi lebih cepat. Performa perlu diukur berdasarkan kebutuhan dan karakteristik data aktual.

---

## ADR-004 — Flutter Rust Bridge for Dart-Rust Integration

**Status:** Proposed

### Context

Digitra menggunakan Flutter untuk presentation dan Rust untuk analytics.

Keduanya membutuhkan mekanisme komunikasi agar fungsi Rust dapat dipanggil dari Dart.

### Decision

Menggunakan Flutter Rust Bridge sebagai mekanisme integrasi awal antara Dart dan Rust.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| Flutter Rust Bridge | Menyediakan integrasi Dart dan Rust |
| Manual FFI | Memberikan kontrol lebih langsung tetapi membutuhkan pengelolaan binding |
| Pure Dart | Tidak memerlukan integrasi lintas bahasa |

### Consequences

**Positive:**
- Mempermudah pemanggilan fungsi Rust dari Dart.
- Mendukung komunikasi data antarkomponen.
- Mengurangi kebutuhan menulis binding secara manual.

**Negative:**
- Menambah proses konfigurasi dan code generation.
- Membutuhkan perhatian terhadap kompatibilitas tipe data.
- Perubahan interface Rust dapat memerlukan regenerasi binding.

---

## ADR-005 — SQLite for Local Data Storage

**Status:** Accepted

### Context

Digitra merupakan aplikasi local-first yang mengutamakan penyimpanan data penggunaan pada perangkat pengguna.

Sistem membutuhkan database yang dapat digunakan tanpa backend atau koneksi internet.

### Decision

Menggunakan SQLite sebagai database utama untuk MVP.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| SQLite | Database relasional lokal |
| Hive | Penyimpanan lokal berbasis key-value |
| Isar | Database lokal berbasis object |
| PostgreSQL | Database server-side yang membutuhkan layanan backend |

### Consequences

**Positive:**
- Tidak membutuhkan server database.
- Mendukung relasi dan query SQL.
- Cocok untuk penyimpanan lokal.
- Data berada di penyimpanan privat aplikasi.

**Negative:**
- Membutuhkan pengelolaan schema dan migration.
- Perlu optimasi query ketika jumlah data meningkat.

---

## ADR-006 — Clean Architecture as Application Architecture

**Status:** Accepted

### Context

Digitra menggunakan beberapa teknologi dengan tanggung jawab berbeda, yaitu Flutter, Kotlin, Rust, dan SQLite.

Tanpa pemisahan arsitektur, business logic berisiko tercampur dengan UI, integrasi native, dan akses database.

### Decision

Menggunakan pendekatan Clean Architecture dengan pemisahan:

- Presentation Layer.
- Domain Layer.
- Data Layer.
- Infrastructure dan Native Integration.
- Analytics Core.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| Clean Architecture | Pemisahan tanggung jawab dan dependency |
| Feature-Based Layering | Pengorganisasian berdasarkan fitur |
| Traditional MVC | Struktur yang lebih sederhana |

### Consequences

**Positive:**
- Business logic lebih terisolasi.
- Mempermudah pengujian.
- Memudahkan penggantian implementasi data source.
- Mendukung pengembangan modular.

**Negative:**
- Struktur proyek menjadi lebih kompleks.
- Membutuhkan disiplin dalam menjaga dependency antar-layer.
- Dapat menghasilkan abstraksi berlebihan jika diterapkan pada fungsi sederhana.

---

## ADR-007 — Drift as Database Abstraction

**Status:** Proposed

### Context

Digitra menggunakan SQLite dan membutuhkan mekanisme pengelolaan database dari Dart.

Sistem membutuhkan query, mapping data, serta pengelolaan migration.

### Decision

Mempertimbangkan Drift sebagai database abstraction layer.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| Drift | SQLite abstraction dengan dukungan query dan code generation |
| sqflite | Akses SQLite melalui package Flutter |
| Raw SQLite | Pengelolaan query secara langsung |

### Consequences

**Positive:**
- Query dapat dikelola secara terstruktur.
- Mendukung reactive query.
- Memiliki dukungan migration.
- Mengurangi kebutuhan menulis mapping secara manual.

**Negative:**
- Menambah dependency dan proses code generation.
- Membutuhkan pemahaman terhadap API Drift.

---

## ADR-008 — Local-First Data Processing

**Status:** Accepted

### Context

Digitra mengolah data penggunaan smartphone yang bersifat pribadi.

Pengiriman data penggunaan ke server tidak diperlukan untuk kebutuhan inti MVP.

### Decision

Menerapkan pendekatan local-first dengan pemrosesan dan penyimpanan data di perangkat pengguna secara default.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| Local-First | Data diproses dan disimpan di perangkat |
| Cloud-First | Data dikirim dan diproses melalui server |
| Hybrid | Pemrosesan lokal dan sinkronisasi cloud |

### Consequences

**Positive:**
- Mengurangi ketergantungan terhadap koneksi internet.
- Memberikan kontrol data lebih besar kepada pengguna.
- Tidak membutuhkan backend untuk kebutuhan utama MVP.
- Mengurangi kebutuhan transfer data penggunaan.

**Negative:**
- Data terikat pada perangkat.
- Backup dan sinkronisasi lintas perangkat tidak tersedia secara default.
- Pengelolaan kapasitas penyimpanan lokal perlu diperhatikan.

---

## ADR-009 — Riverpod for State Management

**Status:** Proposed

### Context

Digitra membutuhkan pengelolaan state untuk dashboard, data penggunaan aplikasi, riwayat, dan pengaturan.

### Decision

Mempertimbangkan Riverpod sebagai state management utama.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| Riverpod | Dependency injection dan state management |
| Bloc | State management berbasis event dan state |
| Provider | State management dengan pendekatan sederhana |
| GetX | State management dan dependency management |

### Consequences

**Positive:**
- Mendukung pemisahan state dari UI.
- Memudahkan dependency injection.
- Mendukung asynchronous state.
- Mempermudah pengujian provider.

**Negative:**
- Membutuhkan pemahaman pola Riverpod.
- Menambah konsep yang perlu dipelajari dalam proyek.

---

## ADR-010 — GoRouter for Application Navigation

**Status:** Proposed

### Context

Digitra memiliki beberapa halaman utama seperti dashboard, detail aplikasi, history, dan settings.

Diperlukan sistem navigasi yang terstruktur dan mudah dikembangkan.

### Decision

Mempertimbangkan GoRouter sebagai solusi navigasi aplikasi.

### Alternatives Considered

| Alternative | Consideration |
|---|---|
| GoRouter | Routing deklaratif untuk Flutter |
| Navigator API | Navigasi bawaan Flutter |
| AutoRoute | Routing dengan code generation |

### Consequences

**Positive:**
- Mendukung deklarasi route.
- Memudahkan pengelolaan navigasi.
- Memiliki dukungan deep linking.

**Negative:**
- Menambah dependency.
- Membutuhkan konfigurasi route yang terstruktur.

---

# 4. Decision Review Guidelines

Keputusan dalam dokumen ADR perlu dievaluasi apabila:

1. Teknologi yang dipilih tidak lagi memenuhi kebutuhan sistem.
2. Ditemukan alternatif yang lebih sesuai.
3. Terjadi perubahan besar pada arsitektur.
4. Hasil pengujian menunjukkan masalah performa atau maintainability.
5. Ada kebutuhan platform baru.

Keputusan yang telah digantikan tidak boleh dihapus begitu saja. Statusnya diubah menjadi Superseded dan diarahkan ke ADR pengganti.

# 5. ADR Template

Template berikut digunakan ketika menambahkan keputusan baru.

## ADR-XXX — [Decision Title]

**Status:** Proposed

### Context

Jelaskan latar belakang dan masalah yang membutuhkan keputusan.

### Decision

Jelaskan keputusan yang dipilih.

### Alternatives Considered

Tuliskan alternatif yang dipertimbangkan beserta alasannya.

### Consequences

Jelaskan dampak positif dan negatif dari keputusan tersebut.

### References

Cantumkan dokumentasi atau sumber pendukung apabila tersedia.

---

# 6. Document Control

| Version | Date | Description |
|---|---|---|
| 0.1 | 11 December 2026 | Initial ADR documentation |

**Document Status:** Draft

**Next Review:** Ketika implementasi awal teknologi dan integrasi mulai dilakukan.