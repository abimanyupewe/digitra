# PRODUCT ROADMAP
## DIGITRA

| Informasi | Detail |
|---|---|
| Document ID | DOC-03 |
| Document Name | Product Roadmap |
| Product | Digitra |
| Version | 0.1 |
| Status | Draft |
| Created Date | 11 December 2026 |
| Related Documents | DOC-01 Product Business Document, DOC-02 PRD |

---

# 1. Overview

Product Roadmap Digitra merupakan dokumen perencanaan pengembangan produk yang menggambarkan tahapan pengembangan dari konsep awal hingga kemungkinan pengembangan fitur lanjutan.

Roadmap ini digunakan sebagai panduan untuk menentukan prioritas pekerjaan, membagi pengembangan menjadi beberapa fase, dan menjaga agar pengembangan tetap sesuai dengan visi produk.

Roadmap bersifat fleksibel dan dapat berubah mengikuti hasil implementasi, pengujian, serta evaluasi kebutuhan pengguna.

# 2. Product Development Strategy

Pengembangan Digitra menggunakan pendekatan bertahap dengan prinsip:

1. **Core First** — Memprioritaskan fungsi utama aplikasi sebelum fitur tambahan.
2. **Local-First** — Mengutamakan pengolahan dan penyimpanan data secara lokal.
3. **Incremental Development** — Mengembangkan fitur secara bertahap.
4. **Data Accuracy** — Memastikan hasil analisis penggunaan aplikasi dapat diandalkan.
5. **User-Centered** — Mengutamakan kemudahan pengguna dalam memahami data penggunaan smartphone.

# 3. Development Phases

## Phase 01 — Foundation & Project Setup

**Tujuan:** Mempersiapkan fondasi teknis dan struktur awal proyek Digitra.

Cakupan pekerjaan:

- Menyiapkan repository dan struktur proyek.
- Menginisialisasi aplikasi Flutter.
- Menyiapkan integrasi Rust menggunakan Flutter Rust Bridge.
- Menyiapkan integrasi Android Native menggunakan Kotlin.
- Menyiapkan database lokal SQLite.
- Menentukan struktur arsitektur awal.
- Membuat konfigurasi dasar aplikasi.

**Deliverables:**
- Project repository.
- Flutter application skeleton.
- Rust core module.
- Kotlin Android integration.
- Local database initialization.

**Status:** Planned

## Phase 02 — Core Data Collection

**Tujuan:** Mengimplementasikan pengambilan data penggunaan aplikasi dari Android.

Cakupan pekerjaan:

- Membuat onboarding awal.
- Mengimplementasikan panduan Usage Access Permission.
- Mengintegrasikan Android UsageStatsManager.
- Mengambil informasi penggunaan aplikasi.
- Mengambil data aktivitas aplikasi melalui UsageEvents.
- Mengidentifikasi aplikasi yang terpasang.
- Menyediakan mekanisme pengambilan dan pembaruan data.

**Deliverables:**
- Permission onboarding.
- Android usage data integration.
- Application usage data.
- Basic data collection flow.

**Status:** Planned

## Phase 03 — Core Analytics Engine

**Tujuan:** Mengembangkan sistem pengolahan data penggunaan aplikasi.

Cakupan pekerjaan:

- Menentukan model data analytics.
- Menghitung durasi penggunaan aplikasi.
- Menghitung total penggunaan smartphone berdasarkan definisi metrik yang disepakati.
- Menghitung jumlah sesi penggunaan.
- Mengolah data berdasarkan periode waktu.
- Mengelompokkan data penggunaan per aplikasi.
- Mengimplementasikan perhitungan analytics menggunakan Rust.

**Deliverables:**
- Rust analytics module.
- Usage calculation.
- Application usage aggregation.
- Daily usage summary.
- Basic session calculation.

**Status:** Planned

## Phase 04 — Dashboard & Core UI

**Tujuan:** Menampilkan informasi penggunaan smartphone melalui antarmuka yang mudah dipahami.

Cakupan pekerjaan:

- Membuat dashboard utama.
- Menampilkan total screen time.
- Menampilkan daftar aplikasi berdasarkan durasi penggunaan.
- Membuat aplikasi usage ranking.
- Membuat halaman detail penggunaan aplikasi.
- Mengintegrasikan hasil analytics dengan Flutter UI.
- Membuat tampilan loading, empty state, dan error state.

**Deliverables:**
- Main dashboard.
- Application usage list.
- Application detail page.
- Basic analytics visualization.

**Status:** Planned

## Phase 05 — History & Trend Analytics

**Tujuan:** Memberikan kemampuan untuk melihat perkembangan penggunaan smartphone dari waktu ke waktu.

Cakupan pekerjaan:

- Menyimpan ringkasan penggunaan secara lokal.
- Menampilkan riwayat penggunaan harian.
- Menampilkan statistik mingguan.
- Menambahkan visualisasi tren penggunaan.
- Menambahkan perbandingan penggunaan antarperiode.
- Menambahkan pengaturan penghapusan data lokal.

**Deliverables:**
- Usage history.
- Daily analytics.
- Weekly analytics.
- Usage trend visualization.
- Local data management.

**Status:** Planned

## Phase 06 — MVP Stabilization

**Tujuan:** Memastikan seluruh fitur utama berjalan dengan baik sebelum MVP dinyatakan siap.

Cakupan pekerjaan:

- Menguji alur pengambilan data.
- Memvalidasi perhitungan analytics.
- Menguji integrasi Flutter, Rust, dan Kotlin.
- Menguji penyimpanan dan pembacaan database.
- Menguji berbagai kondisi permission.
- Mengoptimalkan performa aplikasi.
- Memperbaiki bug yang ditemukan.
- Melakukan evaluasi pengalaman pengguna.

**Deliverables:**
- MVP candidate.
- Validated analytics.
- Stable application flow.
- Bug fixes and performance improvements.

**Status:** Planned

# 4. Post-MVP Development

Setelah MVP selesai, pengembangan dapat dilanjutkan dengan fitur tambahan berdasarkan kebutuhan dan hasil evaluasi.

| Feature | Description | Priority |
|---|---|---|
| Monthly Analytics | Statistik penggunaan bulanan | Medium |
| Usage Insights | Insight berdasarkan pola penggunaan | Medium |
| Time-Based Patterns | Analisis penggunaan berdasarkan waktu | Medium |
| Advanced Comparison | Perbandingan penggunaan antarperiode | Medium |
| Data Export | Ekspor laporan penggunaan | Low |
| Custom Categories | Kategori aplikasi yang dapat disesuaikan | Low |
| Advanced Visualization | Visualisasi analytics tambahan | Low |
| iOS Support | Evaluasi pengembangan untuk platform iOS | Future |

# 5. Milestone Summary

| Milestone | Description | Expected Result |
|---|---|---|
| M1 | Project Foundation | Struktur proyek siap dikembangkan |
| M2 | Data Collection | Data penggunaan Android berhasil diperoleh |
| M3 | Analytics Engine | Data penggunaan berhasil diolah |
| M4 | Core Dashboard | Informasi penggunaan ditampilkan |
| M5 | Usage History | Riwayat dan tren penggunaan tersedia |
| M6 | MVP Stabilization | Fitur utama siap dievaluasi sebagai MVP |

# 6. MVP Scope

Target utama MVP Digitra adalah menghasilkan aplikasi Android yang mampu:

1. Meminta dan mengelola akses Usage Access.
2. Mengambil data penggunaan aplikasi dari Android.
3. Menampilkan total penggunaan smartphone.
4. Menampilkan durasi penggunaan setiap aplikasi.
5. Menampilkan peringkat aplikasi berdasarkan penggunaan.
6. Menyajikan statistik harian dan mingguan.
7. Menyimpan data analisis secara lokal.
8. Menghapus data penggunaan yang tersimpan.
9. Mengolah perhitungan analytics menggunakan Rust.

Fitur tambahan seperti advanced insights, export, dan dukungan iOS tidak menjadi persyaratan penyelesaian MVP.

# 7. Dependencies & Considerations

Beberapa hal yang perlu diperhatikan selama pengembangan:

| Area | Consideration |
|---|---|
| Android Permission | Pengguna harus memberikan Usage Access secara manual |
| Data Availability | Ketersediaan data bergantung pada API dan versi Android |
| Analytics | Definisi screen time dan session harus ditetapkan |
| Rust Integration | Komunikasi antara Dart dan Rust perlu diuji |
| Local Database | Strategi penyimpanan dan retensi data perlu ditentukan |
| Performance | Pengolahan data tidak boleh mengganggu responsivitas UI |
| Privacy | Data penggunaan tetap berada di perangkat secara default |

# 8. Roadmap Management

Roadmap ini bukan jadwal pengerjaan yang mengikat. Setiap fase dapat mengalami perubahan berdasarkan:

- Hasil implementasi teknis.
- Kompleksitas integrasi Android Native.
- Hasil pengujian akurasi analytics.
- Evaluasi performa aplikasi.
- Perubahan kebutuhan produk.

Setiap perubahan besar pada arah pengembangan perlu diperbarui dalam dokumen ini.

# 9. Open Decisions

Beberapa keputusan masih perlu ditentukan selama proses pengembangan:

| ID | Decision | Status |
|---|---|---|
| RD-001 | Minimum Android version | Open |
| RD-002 | Definisi final screen time | Open |
| RD-003 | Definisi usage session | Open |
| RD-004 | Kebijakan retensi data lokal | Open |
| RD-005 | Strategi refresh data | Open |
| RD-006 | Kriteria MVP completion | Open |
| RD-007 | Dukungan iOS | Future Evaluation |

# 10. Document Control

| Version | Date | Description |
|---|---|---|
| 0.1 | 11 December 2026 | Initial product roadmap draft |

**Document Status:** Draft

**Next Review:** Setelah implementasi fondasi proyek dan pengumpulan data awal.