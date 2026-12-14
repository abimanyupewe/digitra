# SOFTWARE REQUIREMENTS SPECIFICATION (SRS)
## DIGITRA

| Informasi | Detail |
|---|---|
| Document ID | DOC-04 |
| Document Name | Software Requirements Specification |
| Product | Digitra |
| Version | 0.1 |
| Status | Draft |
| Created Date | 11 December 2026 |
| Related Documents | DOC-01 Product Business Document, DOC-02 PRD, DOC-03 Product Roadmap |

---

# 1. Introduction

## 1.1 Purpose

Dokumen Software Requirements Specification (SRS) menjelaskan kebutuhan perangkat lunak Digitra secara lebih terstruktur dan teknis.

Dokumen ini menjadi acuan dalam proses perancangan arsitektur, implementasi, dan pengujian sistem. Setiap kebutuhan yang tercantum di dalamnya diharapkan dapat diterjemahkan menjadi fungsi sistem yang dapat diimplementasikan dan diverifikasi.

## 1.2 Scope

Digitra merupakan aplikasi Android untuk membantu pengguna memahami pola penggunaan smartphone melalui pengumpulan, pengolahan, dan penyajian data penggunaan aplikasi.

Sistem menggunakan Android Usage Access sebagai sumber data utama, kemudian mengolah data tersebut untuk menghasilkan informasi seperti:

- Total durasi penggunaan smartphone.
- Durasi penggunaan setiap aplikasi.
- Peringkat aplikasi berdasarkan durasi penggunaan.
- Jumlah dan durasi sesi penggunaan.
- Statistik penggunaan harian dan mingguan.
- Riwayat penggunaan aplikasi.

Pengolahan dan penyimpanan data dilakukan secara lokal di perangkat pengguna secara default.

## 1.3 Definitions

| Term | Definition |
|---|---|
| Usage Access | Izin khusus Android untuk mengakses statistik penggunaan aplikasi |
| UsageStatsManager | Android API untuk memperoleh statistik penggunaan aplikasi |
| UsageEvents | Android API yang menyediakan catatan peristiwa penggunaan aplikasi |
| Screen Time | Metrik durasi penggunaan perangkat yang definisinya perlu ditetapkan |
| App Usage | Durasi penggunaan suatu aplikasi |
| Usage Session | Satu periode aktivitas penggunaan aplikasi berdasarkan aturan tertentu |
| Analytics | Proses pengolahan data penggunaan menjadi informasi statistik |
| Local-First | Pendekatan yang mengutamakan pemrosesan dan penyimpanan data di perangkat |
| MVP | Minimum Viable Product, versi awal produk dengan fitur inti |

---

# 2. Overall System Description

## 2.1 Product Perspective

Digitra merupakan aplikasi mobile Android yang terdiri dari beberapa komponen utama:

1. Flutter Application — Menangani antarmuka dan interaksi pengguna.
2. Android Native Integration — Mengakses fitur dan API Android untuk memperoleh data penggunaan aplikasi.
3. Rust Analytics Core — Menangani proses perhitungan dan pengolahan data analytics.
4. Local Database — Menyimpan data dan ringkasan penggunaan secara lokal.

Komunikasi antarkomponen dilakukan melalui mekanisme integrasi yang sesuai dengan tanggung jawab masing-masing komponen.

## 2.2 User Characteristics

Pengguna utama sistem adalah individu yang menggunakan smartphone Android dan ingin memahami kebiasaan penggunaan perangkatnya.

Sistem dirancang agar dapat digunakan tanpa memerlukan pengetahuan teknis mengenai Android Usage Access atau proses pengolahan data.

## 2.3 Operating Environment

| Component | Specification |
|---|---|
| Platform | Android |
| Application Framework | Flutter |
| Programming Language - UI | Dart |
| Native Integration | Kotlin |
| Analytics Core | Rust |
| Local Database | SQLite |
| Dart-Rust Integration | Flutter Rust Bridge |
| Data Source | Android UsageStatsManager dan UsageEvents |

Versi minimum Android dan versi minimum komponen pendukung masih perlu ditentukan.

## 2.4 Design and Implementation Constraints

Sistem memiliki batasan sebagai berikut:

1. Pengambilan data penggunaan aplikasi bergantung pada izin Usage Access.
2. Pengguna harus memberikan izin melalui pengaturan khusus Android.
3. Ketersediaan dan kelengkapan data dapat berbeda berdasarkan versi Android dan implementasi perangkat.
4. Sistem tidak boleh mengasumsikan bahwa seluruh aktivitas penggunaan selalu terekam secara lengkap.
5. Data penggunaan tidak dikirim ke server secara default.
6. Pengolahan analytics harus mempertimbangkan efisiensi penggunaan memori dan CPU.
7. Integrasi Flutter, Kotlin, dan Rust harus memiliki batas tanggung jawab yang jelas.

---

# 3. Functional Requirements

Bagian ini menjelaskan fungsi yang harus disediakan oleh sistem Digitra.

## 3.1 Onboarding & Permission

| ID | Requirement | Priority |
|---|---|---|
| SRS-FR-001 | Sistem harus menampilkan informasi awal mengenai fungsi Digitra. | Must Have |
| SRS-FR-002 | Sistem harus menjelaskan alasan kebutuhan akses Usage Access kepada pengguna. | Must Have |
| SRS-FR-003 | Sistem harus menyediakan tindakan untuk membuka halaman pengaturan Usage Access Android. | Must Have |
| SRS-FR-004 | Sistem harus memeriksa status Usage Access ketika aplikasi membutuhkan data penggunaan. | Must Have |
| SRS-FR-005 | Sistem harus memberikan informasi apabila izin Usage Access belum diberikan. | Must Have |

## 3.2 Data Collection

| ID | Requirement | Priority |
|---|---|---|
| SRS-FR-006 | Sistem harus mengambil statistik penggunaan aplikasi melalui UsageStatsManager. | Must Have |
| SRS-FR-007 | Sistem harus mengambil informasi peristiwa penggunaan aplikasi melalui UsageEvents apabila tersedia. | Must Have |
| SRS-FR-008 | Sistem harus mengidentifikasi aplikasi berdasarkan package name. | Must Have |
| SRS-FR-009 | Sistem harus memperoleh informasi aplikasi yang diperlukan untuk ditampilkan kepada pengguna. | Must Have |
| SRS-FR-010 | Sistem harus menyediakan mekanisme pembaruan data penggunaan. | Must Have |
| SRS-FR-011 | Sistem harus menangani kondisi ketika data penggunaan tidak tersedia atau tidak lengkap. | Must Have |

## 3.3 Usage Analytics

| ID | Requirement | Priority |
|---|---|---|
| SRS-FR-012 | Sistem harus menghitung durasi penggunaan aplikasi berdasarkan data yang tersedia. | Must Have |
| SRS-FR-013 | Sistem harus menghitung total penggunaan perangkat berdasarkan definisi metrik yang ditetapkan. | Must Have |
| SRS-FR-014 | Sistem harus mengelompokkan data penggunaan berdasarkan aplikasi. | Must Have |
| SRS-FR-015 | Sistem harus mengurutkan aplikasi berdasarkan durasi penggunaan. | Must Have |
| SRS-FR-016 | Sistem harus mengelompokkan ringkasan penggunaan berdasarkan hari. | Must Have |
| SRS-FR-017 | Sistem harus menyediakan agregasi data penggunaan mingguan. | Must Have |
| SRS-FR-018 | Sistem harus menghitung jumlah dan durasi sesi penggunaan berdasarkan aturan sesi yang ditetapkan. | Should Have |
| SRS-FR-019 | Sistem harus menyediakan agregasi data penggunaan bulanan. | Should Have |
| SRS-FR-020 | Sistem dapat menyediakan analisis pola penggunaan berdasarkan waktu. | Could Have |

## 3.4 Dashboard

| ID | Requirement | Priority |
|---|---|---|
| SRS-FR-021 | Sistem harus menampilkan ringkasan total penggunaan perangkat pada dashboard. | Must Have |
| SRS-FR-022 | Sistem harus menampilkan daftar aplikasi beserta durasi penggunaannya. | Must Have |
| SRS-FR-023 | Sistem harus menampilkan peringkat aplikasi berdasarkan durasi penggunaan. | Must Have |
| SRS-FR-024 | Sistem harus menyediakan navigasi menuju detail penggunaan aplikasi. | Should Have |
| SRS-FR-025 | Sistem harus menampilkan kondisi kosong apabila belum terdapat data penggunaan. | Must Have |
| SRS-FR-026 | Sistem harus menampilkan informasi kesalahan apabila proses pengambilan data gagal. | Must Have |
| SRS-FR-027 | Sistem harus menyediakan tindakan untuk memperbarui data penggunaan. | Should Have |

## 3.5 Application Detail

| ID | Requirement | Priority |
|---|---|---|
| SRS-FR-028 | Sistem harus menampilkan nama aplikasi pada halaman detail. | Should Have |
| SRS-FR-029 | Sistem harus menampilkan total durasi penggunaan aplikasi. | Should Have |
| SRS-FR-030 | Sistem dapat menampilkan informasi jumlah sesi penggunaan aplikasi. | Should Have |
| SRS-FR-031 | Sistem dapat menampilkan riwayat penggunaan aplikasi berdasarkan periode. | Should Have |

## 3.6 History & Local Data

| ID | Requirement | Priority |
|---|---|---|
| SRS-FR-032 | Sistem harus menyimpan ringkasan penggunaan secara lokal. | Must Have |
| SRS-FR-033 | Sistem harus menyediakan akses terhadap riwayat penggunaan. | Must Have |
| SRS-FR-034 | Sistem harus menyediakan mekanisme untuk menghapus data penggunaan yang tersimpan secara lokal. | Must Have |
| SRS-FR-035 | Sistem harus memperbarui ringkasan penggunaan sesuai mekanisme pembaruan data. | Must Have |

## 3.7 Settings

| ID | Requirement | Priority |
|---|---|---|
| SRS-FR-036 | Sistem harus menyediakan halaman pengaturan aplikasi. | Should Have |
| SRS-FR-037 | Sistem harus menampilkan status akses Usage Access. | Should Have |
| SRS-FR-038 | Sistem dapat menyediakan pengaturan tema aplikasi. | Could Have |

---

# 4. Non-Functional Requirements

## 4.1 Performance

| ID | Requirement |
|---|---|
| SRS-NFR-001 | Sistem harus menjaga agar proses pengolahan analytics tidak menghambat responsivitas antarmuka. |
| SRS-NFR-002 | Sistem harus menghindari pengambilan dan pengolahan data secara berulang apabila tidak diperlukan. |
| SRS-NFR-003 | Sistem harus menggunakan sumber daya perangkat secara efisien. |

## 4.2 Privacy & Security

| ID | Requirement |
|---|---|
| SRS-NFR-004 | Sistem harus memproses dan menyimpan data penggunaan secara lokal sebagai perilaku default. |
| SRS-NFR-005 | Sistem tidak boleh mengirimkan data penggunaan ke server tanpa mekanisme dan persetujuan yang sesuai. |
| SRS-NFR-006 | Sistem harus memberikan informasi yang jelas mengenai akses data penggunaan kepada pengguna. |
| SRS-NFR-007 | Sistem harus menyediakan mekanisme penghapusan data penggunaan yang tersimpan secara lokal. |

## 4.3 Reliability

| ID | Requirement |
|---|---|
| SRS-NFR-008 | Sistem harus menangani kondisi izin tidak tersedia tanpa menyebabkan aplikasi berhenti secara tidak normal. |
| SRS-NFR-009 | Sistem harus menangani data kosong, tidak lengkap, atau tidak valid. |
| SRS-NFR-010 | Sistem harus menjaga konsistensi data ketika menyimpan dan membaca ringkasan penggunaan. |

## 4.4 Maintainability

| ID | Requirement |
|---|---|
| SRS-NFR-011 | Sistem harus memisahkan tanggung jawab presentation, business logic, native integration, dan persistence. |
| SRS-NFR-012 | Modul analytics harus dapat dikembangkan dan diuji secara terpisah dari antarmuka. |
| SRS-NFR-013 | Integrasi antara Dart, Kotlin, dan Rust harus memiliki kontrak komunikasi yang jelas. |

## 4.5 Compatibility

| ID | Requirement |
|---|---|
| SRS-NFR-014 | Sistem harus berjalan pada versi Android yang ditetapkan sebagai minimum platform. |
| SRS-NFR-015 | Sistem harus mempertimbangkan perbedaan perilaku API penggunaan aplikasi antarversi Android. |
| SRS-NFR-016 | Sistem harus menangani perbedaan informasi aplikasi yang tersedia pada perangkat Android. |

## 4.6 Usability

| ID | Requirement |
|---|---|
| SRS-NFR-017 | Sistem harus menyajikan informasi penggunaan dengan bahasa yang mudah dipahami. |
| SRS-NFR-018 | Sistem harus memberikan feedback terhadap proses pengambilan dan pembaruan data. |
| SRS-NFR-019 | Sistem harus menyediakan navigasi yang konsisten antarhalaman. |

---

# 5. External Interface Requirements

## 5.1 User Interface

Sistem harus menyediakan antarmuka yang mencakup:

- Onboarding.
- Permission guidance.
- Dashboard.
- Application usage list.
- Application detail.
- Usage history.
- Settings.

Antarmuka dikembangkan menggunakan Flutter.

## 5.2 Android Native Interface

Komponen Android Native bertanggung jawab untuk:

- Memeriksa status Usage Access.
- Membuka pengaturan Usage Access.
- Mengambil data dari UsageStatsManager.
- Mengambil data dari UsageEvents.
- Menyediakan informasi aplikasi yang dibutuhkan oleh sistem.

Implementasi native menggunakan Kotlin.

## 5.3 Dart-Rust Interface

Komponen Dart-Rust digunakan untuk menghubungkan aplikasi Flutter dengan modul analytics yang ditulis menggunakan Rust.

Tanggung jawab utama Rust meliputi:

- Perhitungan durasi penggunaan.
- Pengelompokan data.
- Agregasi statistik.
- Perhitungan sesi penggunaan.
- Pengolahan data analytics lainnya.

Komunikasi dilakukan menggunakan Flutter Rust Bridge.

## 5.4 Database Interface

Sistem menggunakan SQLite sebagai penyimpanan lokal.

Database bertanggung jawab menyimpan data yang diperlukan untuk:

- Ringkasan penggunaan.
- Riwayat penggunaan.
- Informasi pendukung analytics.
- Pengaturan lokal apabila diperlukan.

Detail struktur tabel akan dijelaskan dalam DOC-06 Database Design.

---

# 6. Data Requirements

## 6.1 Data Sources

| Data | Source | Usage |
|---|---|---|
| Package Name | Android Package Manager | Identifikasi aplikasi |
| Application Name | Android Package Manager | Informasi aplikasi |
| Application Icon | Android Package Manager | Tampilan aplikasi |
| Usage Duration | UsageStatsManager | Statistik durasi penggunaan |
| Last Time Used | UsageStatsManager | Informasi penggunaan terakhir |
| Usage Events | UsageEvents | Analisis aktivitas penggunaan |
| Usage Session | Derived Data | Hasil perhitungan analytics |
| Usage Summary | Derived Data | Ringkasan penggunaan |

## 6.2 Data Processing

Secara umum, proses pengolahan data terdiri dari:

1. Mengambil data penggunaan dari Android.
2. Memvalidasi data yang diperoleh.
3. Menormalisasi data sesuai kebutuhan analytics.
4. Mengolah data menggunakan modul analytics.
5. Menghasilkan ringkasan penggunaan.
6. Menyimpan hasil yang diperlukan ke database lokal.
7. Menampilkan hasil melalui antarmuka Flutter.

## 6.3 Data Validation

Sistem perlu mempertimbangkan kondisi berikut:

- Data penggunaan kosong.
- Data penggunaan tidak lengkap.
- Event yang tidak memiliki pasangan event terkait.
- Interval penggunaan yang melewati pergantian hari.
- Data duplikat.
- Perbedaan waktu dan zona waktu perangkat.
- Perbedaan perilaku API Android.

---

# 7. System Constraints & Business Rules

## 7.1 System Constraints

1. Sistem bergantung pada akses khusus Usage Access.
2. Sistem tidak dapat menjamin seluruh aktivitas penggunaan selalu tersedia.
3. Sistem harus menyesuaikan implementasi dengan batasan API Android.
4. Sistem beroperasi tanpa backend sebagai kebutuhan awal MVP.
5. Penyimpanan utama dilakukan menggunakan database lokal.

## 7.2 Business Rules

| ID | Rule | Description |
|---|---|---|
| BR-001 | Permission Required | Data penggunaan hanya dapat diakses apabila izin yang diperlukan tersedia. |
| BR-002 | Local Processing | Data penggunaan diproses secara lokal sebagai perilaku default. |
| BR-003 | Usage Aggregation | Data penggunaan harus dikelompokkan berdasarkan periode yang dipilih. |
| BR-004 | Application Ranking | Peringkat aplikasi ditentukan berdasarkan durasi penggunaan. |
| BR-005 | Data Availability | Sistem harus membedakan data kosong dengan kegagalan pengambilan data. |
| BR-006 | Data Deletion | Pengguna harus dapat menghapus data penggunaan yang disimpan secara lokal. |

---

# 8. Requirement Traceability

Bagian ini menghubungkan kebutuhan dalam SRS dengan kebutuhan produk pada PRD.

| PRD Requirement | SRS Requirement | Description |
|---|---|---|
| FR-001 – FR-005 | SRS-FR-001 – SRS-FR-005 | Onboarding dan permission |
| FR-006 – FR-008 | SRS-FR-006 – SRS-FR-011 | Data collection |
| FR-009 – FR-012 | SRS-FR-012 – SRS-FR-020 | Usage analytics |
| FR-013 – FR-015 | SRS-FR-021 – SRS-FR-031 | Dashboard dan detail aplikasi |
| FR-016 – FR-018 | SRS-FR-032 – SRS-FR-035 | History dan local data |
| FR-019 – FR-020 | SRS-FR-036 – SRS-FR-038 | Settings dan pengaturan tambahan |

Catatan: Pemetaan ini merupakan hubungan tingkat fitur. Pemetaan satu per satu dapat disempurnakan ketika kebutuhan PRD dan implementasi semakin matang.

---

# 9. Acceptance Criteria

Sistem dapat dianggap memenuhi kebutuhan awal apabila:

1. Pengguna dapat menyelesaikan onboarding.
2. Sistem dapat memeriksa dan mengenali status Usage Access.
3. Sistem dapat mengambil data penggunaan aplikasi ketika izin tersedia.
4. Sistem dapat menampilkan daftar aplikasi dan durasi penggunaannya.
5. Sistem dapat menghitung ringkasan penggunaan berdasarkan periode yang ditentukan.
6. Sistem dapat menampilkan statistik harian dan mingguan.
7. Sistem dapat menyimpan ringkasan penggunaan secara lokal.
8. Pengguna dapat menghapus data yang tersimpan.
9. Sistem dapat menangani kondisi data kosong dan kegagalan pengambilan data.
10. Integrasi Flutter, Kotlin, dan Rust dapat berjalan sesuai tanggung jawab masing-masing.

Kriteria ini akan menjadi dasar evaluasi MVP dan dapat diperinci menjadi test case pada tahap pengujian.

---

# 10. Open Requirements

Beberapa kebutuhan belum dapat ditentukan secara final dan memerlukan keputusan lebih lanjut.

| ID | Requirement | Status |
|---|---|---|
| SRS-OR-001 | Minimum Android version | Open |
| SRS-OR-002 | Definisi dan metode perhitungan screen time | Open |
| SRS-OR-003 | Definisi dan aturan perhitungan usage session | Open |
| SRS-OR-004 | Frekuensi pembaruan data penggunaan | Open |
| SRS-OR-005 | Kebijakan retensi riwayat penggunaan | Open |
| SRS-OR-006 | Strategi klasifikasi aplikasi | Open |
| SRS-OR-007 | Format ekspor data | Future |
| SRS-OR-008 | Dukungan platform iOS | Future Evaluation |

---

# 11. Document Control

| Version | Date | Description |
|---|---|---|
| 0.1 | 11 December 2026 | Initial SRS draft |

**Document Status:** Draft

**Next Review:** Setelah rancangan arsitektur sistem dan database mulai ditentukan.