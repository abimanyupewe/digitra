# PRODUCT REQUIREMENTS DOCUMENT (PRD)
# DIGITRA
### Digital Usage Analytics Application

| Informasi | Detail |
|---|---|
| Product Name | Digitra |
| Document Type | Product Requirements Document |
| Document ID | DOC-02 |
| Version | 0.1 |
| Status | Draft |
| Platform | Android |
| Primary Framework | Flutter 3.50 |
| Core Processing | Rust |
| Native Integration | Kotlin |
| Database | SQLite |
| Reference Document | Product Business Document v0.1 |
| Last Updated | 11 December 2026 |

---

# 1. INTRODUCTION

## 1.1 Purpose

Dokumen ini mendefinisikan kebutuhan produk Digitra, termasuk fitur, perilaku aplikasi, kebutuhan pengguna, prioritas pengembangan, dan kriteria penerimaan.

PRD menjadi acuan bagi proses desain UI/UX, pengembangan sistem, dan pengujian produk.

## 1.2 Product Overview

Digitra merupakan aplikasi Digital Usage Analytics yang memungkinkan pengguna memahami kebiasaan penggunaan smartphone melalui informasi durasi penggunaan perangkat dan aplikasi.

Aplikasi mengumpulkan statistik penggunaan melalui Android UsageStats API, memproses data untuk menghasilkan informasi analitik, dan menyajikannya melalui antarmuka yang mudah dipahami.

## 1.3 Product Objectives

1. Menampilkan total waktu penggunaan smartphone.
2. Menampilkan durasi penggunaan masing-masing aplikasi.
3. Mengidentifikasi aplikasi dengan penggunaan tertinggi.
4. Menyediakan analisis sesi penggunaan aplikasi.
5. Menampilkan tren penggunaan berdasarkan periode.
6. Memberikan insight berdasarkan data aktual.
7. Menyimpan histori penggunaan secara lokal.
8. Menyediakan pengalaman penggunaan yang sederhana dan informatif.

---

# 2. PRODUCT SCOPE

## 2.1 In Scope

Versi awal Digitra mencakup:

- Onboarding.
- Usage Access permission.
- Dashboard.
- Screen Time Analytics.
- App Usage Analytics.
- Usage Sessions.
- Usage Trends.
- Usage Patterns.
- Digital Insights.
- Usage History.
- Settings.
- Local Data Storage.

## 2.2 Out of Scope

Fitur berikut belum termasuk dalam MVP:

- User account dan authentication.
- Cloud synchronization.
- Multi-device synchronization.
- Social features.
- Remote monitoring.
- Parental monitoring.
- AI chatbot.
- Website dashboard.
- Subscription dan payment.
- iOS implementation.

---

# 3. USER & ACTORS

## 3.1 Primary Actor

**Application User**

Pengguna yang menggunakan Digitra untuk memahami aktivitas penggunaan smartphone miliknya sendiri.

Pengguna dapat:

- Melihat statistik penggunaan.
- Melihat detail aplikasi.
- Menganalisis histori penggunaan.
- Melihat insight.
- Mengatur preferensi aplikasi.
- Mengelola data lokal.

## 3.2 System Actor

**Android Operating System**

Menyediakan data penggunaan aplikasi melalui UsageStatsManager dan UsageEvents sesuai izin serta batasan sistem operasi.

---

# 4. USER STORIES

| ID | User Story | Priority |
|---|---|---|
| US-001 | Sebagai pengguna, saya ingin melihat total penggunaan smartphone hari ini agar memahami waktu yang saya habiskan. | Must Have |
| US-002 | Sebagai pengguna, saya ingin melihat durasi setiap aplikasi agar mengetahui aplikasi yang paling banyak digunakan. | Must Have |
| US-003 | Sebagai pengguna, saya ingin melihat aplikasi berdasarkan peringkat penggunaan. | Must Have |
| US-004 | Sebagai pengguna, saya ingin melihat statistik penggunaan harian. | Must Have |
| US-005 | Sebagai pengguna, saya ingin melihat histori penggunaan sebelumnya. | Must Have |
| US-006 | Sebagai pengguna, saya ingin membandingkan penggunaan antarhari. | Should Have |
| US-007 | Sebagai pengguna, saya ingin mengetahui jumlah sesi penggunaan aplikasi. | Should Have |
| US-008 | Sebagai pengguna, saya ingin mengetahui rata-rata durasi setiap sesi. | Should Have |
| US-009 | Sebagai pengguna, saya ingin melihat pola penggunaan berdasarkan waktu. | Could Have |
| US-010 | Sebagai pengguna, saya ingin mendapatkan insight berdasarkan kebiasaan penggunaan. | Could Have |
| US-011 | Sebagai pengguna, saya ingin menghapus histori penggunaan lokal. | Must Have |
| US-012 | Sebagai pengguna, saya ingin mengetahui status permission Usage Access. | Must Have |
| US-013 | Sebagai pengguna, saya ingin melihat statistik penggunaan mingguan. | Must Have |
| US-014 | Sebagai pengguna, saya ingin melihat statistik penggunaan bulanan. | Should Have |

---

# 5. FUNCTIONAL REQUIREMENTS

## 5.1 Onboarding & Permission

### FR-001 — Initial Onboarding

Sistem harus menampilkan pengenalan singkat Digitra kepada pengguna.

Informasi:
- Fungsi aplikasi.
- Informasi data yang dikumpulkan.
- Tujuan penggunaan permission.
- Penjelasan pemrosesan lokal.

Acceptance Criteria:

- Pengguna dapat memahami fungsi utama aplikasi.
- Pengguna mendapatkan informasi sebelum diarahkan ke pengaturan permission.
- Onboarding tidak mengklaim dapat mengakses data yang belum diizinkan.

### FR-002 — Usage Access Permission

Sistem harus memeriksa status Usage Access permission.

Acceptance Criteria:

- Sistem dapat mengetahui apakah Usage Access tersedia.
- Jika belum diberikan, sistem menampilkan instruksi.
- Pengguna dapat membuka halaman pengaturan Android.
- Setelah kembali, status permission diperiksa kembali.
- Jika permission dicabut, sistem menampilkan status yang sesuai.

### FR-003 — Permission State Handling

Sistem harus menangani kondisi:

- Permission granted.
- Permission denied atau belum diberikan.
- Permission revoked.
- Data access unavailable.

Sistem tidak boleh menampilkan data seolah-olah berhasil dikumpulkan ketika akses tidak tersedia.

---

## 5.2 Dashboard

### FR-004 — Overview Dashboard

Sistem harus menampilkan ringkasan penggunaan smartphone.

Komponen:
- Total screen time.
- Perbandingan penggunaan dengan periode sebelumnya.
- Top applications.
- Usage chart.
- Ringkasan penggunaan.

Acceptance Criteria:

- Dashboard menampilkan data berdasarkan periode yang dipilih.
- Durasi ditampilkan dalam format yang mudah dibaca.
- Data kosong memiliki empty state.
- Data yang belum diperbarui memiliki informasi waktu pembaruan.
- Pengguna dapat membuka detail analitik.

### FR-005 — Data Refresh

Sistem harus menyediakan mekanisme pembaruan statistik penggunaan.

Acceptance Criteria:

- Pengguna dapat memperbarui data secara manual.
- Sistem menampilkan status proses pembaruan.
- Sistem menangani kegagalan pengumpulan data.
- Sistem tidak membuat duplikasi histori akibat refresh berulang.

---

## 5.3 Screen Time Analytics

### FR-006 — Total Screen Time

Sistem harus menghitung total durasi penggunaan smartphone pada periode tertentu.

Periode:
- Today.
- Yesterday.
- Last 7 Days.
- Last 30 Days.

Acceptance Criteria:

- Durasi ditampilkan dalam jam dan menit.
- Penghitungan mengikuti periode lokal perangkat.
- Penggunaan yang melewati tengah malam ditangani dengan benar.
- Sistem tidak menghitung interval waktu yang sama lebih dari sekali.
- Data yang tidak lengkap ditandai sesuai kondisi.

### FR-007 — Screen Time Comparison

Sistem menyediakan perbandingan durasi penggunaan antarperiode.

Contoh:
- Hari ini vs kemarin.
- Minggu ini vs minggu sebelumnya.
- Bulan ini vs bulan sebelumnya.

Acceptance Criteria:

- Sistem menampilkan perubahan durasi.
- Perubahan dapat bernilai meningkat, menurun, atau tetap.
- Jika data pembanding tidak tersedia, sistem menampilkan informasi yang sesuai.

---

## 5.4 App Usage Analytics

### FR-008 — Application Usage List

Sistem harus menampilkan daftar aplikasi berdasarkan durasi penggunaan.

Informasi:
- Application icon.
- Application name.
- Package name sebagai identifier internal.
- Usage duration.
- Ranking.

Acceptance Criteria:

- Daftar diurutkan berdasarkan durasi penggunaan tertinggi.
- Setiap aplikasi memiliki identitas yang konsisten.
- Aplikasi dengan data tidak tersedia tidak diberi durasi fiktif.
- Pengguna dapat membuka detail aplikasi.

### FR-009 — Application Detail

Sistem harus menyediakan halaman detail penggunaan setiap aplikasi.

Informasi:
- Nama aplikasi.
- Ikon aplikasi.
- Total penggunaan.
- Penggunaan berdasarkan tanggal.
- Jumlah sesi jika tersedia.
- Rata-rata durasi sesi jika tersedia.
- Histori penggunaan.

Acceptance Criteria:

- Detail aplikasi sesuai dengan package name.
- Pengguna dapat mengganti periode analisis.
- Data ditampilkan sesuai periode yang dipilih.
- Kondisi tidak ada data memiliki empty state.

### FR-010 — Application Ranking

Sistem harus menampilkan peringkat aplikasi berdasarkan total durasi penggunaan.

Acceptance Criteria:

- Ranking berdasarkan durasi penggunaan.
- Urutan diperbarui setelah data diperbarui.
- Pengguna dapat melihat aplikasi dengan penggunaan tertinggi.

---

## 5.5 Usage Sessions

### FR-011 — Session Calculation

Sistem harus dapat mengidentifikasi sesi penggunaan aplikasi berdasarkan event Android.

Satu sesi secara konseptual merupakan interval ketika aplikasi berada dalam kondisi foreground.

Acceptance Criteria:

- Sesi dihitung berdasarkan event yang tersedia.
- Event yang tidak berpasangan ditangani secara aman.
- Sesi yang melewati tengah malam dipisahkan berdasarkan tanggal untuk kebutuhan agregasi.
- Interval yang tumpang tindih tidak dihitung ganda.
- Hasil perhitungan dapat diuji secara independen.

Catatan: definisi final sesi harus divalidasi melalui prototype Android karena event yang tersedia dapat berbeda berdasarkan versi Android dan jenis aktivitas aplikasi.

### FR-012 — Session Statistics

Sistem harus menyediakan statistik sesi.

Informasi:
- Total sessions.
- Average session duration.
- Longest session.
- Session distribution.

Acceptance Criteria:

- Statistik dihitung dari sesi yang valid.
- Data tidak lengkap ditangani secara eksplisit.
- Pengguna dapat melihat statistik berdasarkan periode.

---

## 5.6 Usage Trends

### FR-013 — Daily Usage Trend

Sistem harus menampilkan tren penggunaan harian.

Acceptance Criteria:

- Grafik menunjukkan total penggunaan per hari.
- Pengguna dapat melihat detail nilai.
- Periode analisis dapat dipilih.
- Hari tanpa data dibedakan dari penggunaan nol.

### FR-014 — Weekly Usage Trend

Sistem harus menampilkan tren penggunaan mingguan.

Acceptance Criteria:

- Penggunaan dikelompokkan berdasarkan hari.
- Pengguna dapat membandingkan penggunaan antarhari.
- Data mengikuti zona waktu perangkat.

### FR-015 — Monthly Usage Trend

Sistem harus menampilkan tren penggunaan bulanan.

Acceptance Criteria:

- Penggunaan dikelompokkan berdasarkan tanggal atau minggu sesuai desain.
- Total penggunaan dapat dibandingkan antarbulan.
- Periode berjalan tidak dianggap sebagai periode lengkap.

---

## 5.7 Usage Patterns

### FR-016 — Time-Based Usage Analysis

Sistem dapat mengelompokkan penggunaan berdasarkan waktu.

Kelompok awal:
- Morning.
- Afternoon.
- Evening.
- Night.

Acceptance Criteria:

- Penggunaan dikelompokkan berdasarkan waktu lokal.
- Batas waktu setiap kelompok ditetapkan secara konsisten.
- Sesi yang melewati batas kelompok ditangani berdasarkan interval waktunya.

---

## 5.8 Digital Insights

### FR-017 — Insight Generation

Sistem dapat menghasilkan ringkasan berdasarkan data analisis.

Contoh:
- Aplikasi dengan durasi penggunaan tertinggi.
- Peningkatan penggunaan dibandingkan periode sebelumnya.
- Waktu penggunaan tertinggi.
- Perubahan distribusi penggunaan aplikasi.

Acceptance Criteria:

- Setiap insight memiliki dasar perhitungan.
- Insight tidak dihasilkan jika data tidak mencukupi.
- Insight dapat ditelusuri ke periode analisis.
- Insight tidak memberikan klaim yang tidak didukung data.

---

## 5.9 Usage History

### FR-018 — Historical Usage

Sistem harus menyimpan histori penggunaan secara lokal.

Acceptance Criteria:

- Histori dapat dibuka berdasarkan tanggal.
- Pengguna dapat melihat ringkasan penggunaan sebelumnya.
- Data histori tidak terduplikasi.
- Data dapat diperbarui jika hasil pengumpulan terbaru tersedia.

### FR-019 — Local Data Deletion

Sistem harus menyediakan fasilitas penghapusan histori lokal.

Acceptance Criteria:

- Pengguna mendapatkan konfirmasi sebelum penghapusan.
- Penghapusan dilakukan sesuai ruang lingkup yang dipilih.
- Data yang sudah dihapus tidak muncul kembali dari cache aplikasi.
- Penghapusan tidak memengaruhi pengaturan yang tidak terkait.

---

## 5.10 Settings

### FR-020 — Application Settings

Sistem menyediakan pengaturan aplikasi.

Fitur awal:
- Theme preference.
- Usage Access status.
- Data refresh.
- Clear usage history.
- About Digitra.

Acceptance Criteria:

- Pengaturan dapat diakses melalui navigasi utama.
- Status permission dapat diperiksa.
- Perubahan pengaturan diterapkan sesuai fungsinya.

---

# 6. NON-FUNCTIONAL REQUIREMENTS

## NFR-001 — Performance

- Dashboard harus menampilkan hasil dari database lokal tanpa melakukan penghitungan berat di UI thread.
- Proses analitik yang membutuhkan waktu harus berjalan secara asynchronous.
- Pemrosesan Rust tidak boleh menyebabkan UI mengalami blocking.
- Pengumpulan data harus mempertimbangkan konsumsi baterai.

## NFR-002 — Privacy

- Data penggunaan disimpan secara lokal secara default.
- Tidak ada pengiriman data penggunaan ke server secara default.
- Permission harus dijelaskan kepada pengguna.
- Pengumpulan data harus berhenti ketika akses tidak tersedia.
- Pengguna dapat menghapus histori penggunaan.

## NFR-003 — Reliability

- Kegagalan pengumpulan data tidak boleh menyebabkan aplikasi crash.
- Data yang tidak lengkap harus ditangani.
- Perhitungan durasi harus konsisten.
- Operasi database harus menjaga integritas data.

## NFR-004 — Maintainability

- Modul memiliki tanggung jawab yang jelas.
- Flutter, Rust, dan Kotlin memiliki batas integrasi yang terdefinisi.
- Business logic dapat diuji secara independen.
- Perubahan pada satu modul tidak boleh menimbulkan ketergantungan yang tidak perlu.

## NFR-005 — Compatibility

- Target awal adalah perangkat Android.
- Versi minimum Android akan ditetapkan setelah validasi dependency dan API.
- Perbedaan perilaku UsageStats pada versi Android harus diperhitungkan.

## NFR-006 — Usability

- Informasi durasi mudah dipahami.
- Navigasi konsisten.
- Empty state dan error state tersedia.
- Grafik memiliki label dan informasi yang jelas.
- Permission onboarding tidak membingungkan.

---

# 7. DATA REQUIREMENTS

Informasi utama yang dibutuhkan Digitra:

| Data | Sumber |
|---|---|
| Package Name | Android Package Manager |
| Application Name | Android Package Manager |
| Application Icon | Android Package Manager |
| Usage Duration | UsageStatsManager |
| Last Time Used | UsageStatsManager |
| Foreground Events | UsageEvents |
| Session Duration | Hasil pengolahan event |
| Daily Summary | Rust Analytics |
| Weekly Summary | Rust Analytics |
| Monthly Summary | Rust Analytics |

Ketentuan:

- Package name menjadi identifier aplikasi.
- Data mentah dibedakan dari hasil agregasi.
- Waktu harus disimpan dengan informasi yang cukup untuk menangani zona waktu.
- Data yang tidak tersedia tidak boleh diganti dengan nilai asumsi.
- Perhitungan dapat dilakukan ulang dari sumber data yang tersedia.

---

# 8. USER FLOW

## 8.1 First-Time User

```text
Open Digitra
     |
     v
Onboarding
     |
     v
Privacy Explanation
     |
     v
Check Usage Access
     |
     v
Permission Available?
     |
  +--+--+
  |     |
 No    Yes
  |     |
  v     v
Open   Collect
Settings Usage Data
  |     |
  v     v
Grant  Process
Access Data
  |     |
  +-----+
     |
     v
Dashboard
```

## 8.2 View Application Usage

```text
Dashboard
    |
    v
App Usage
    |
    v
Select Application
    |
    v
Application Detail
    |
    v
Select Period
    |
    v
View Analytics
```

## 8.3 Refresh Usage Data

```text
Dashboard
    |
    v
Refresh Data
    |
    v
Check Permission
    |
    v
Collect Usage Data
    |
    v
Process Analytics
    |
    v
Update Local Database
    |
    v
Refresh Dashboard
```

---

# 9. MVP PRIORITIZATION

Prioritas pengembangan menggunakan tiga kategori.

| Priority | Arti |
|---|---|
| Must Have | Harus tersedia untuk MVP |
| Should Have | Penting, tetapi dapat menyusul |
| Could Have | Fitur tambahan jika waktu memungkinkan |

## Must Have

- Onboarding.
- Usage Access.
- Total Screen Time.
- App Usage List.
- App Usage Ranking.
- Daily Analytics.
- Weekly Analytics.
- Local History.
- Local Data Deletion.
- Rust Analytics Integration.

## Should Have

- Application Detail.
- Usage Sessions.
- Monthly Analytics.
- Usage Comparison.
- Data Refresh.
- Theme Settings.

## Could Have

- Usage Patterns.
- Digital Insights.
- Advanced Historical Comparison.
- Export Analytics.

---

# 10. ACCEPTANCE CRITERIA MVP

MVP Digitra dianggap memenuhi kebutuhan produk awal apabila:

1. Pengguna dapat memberikan Usage Access.
2. Sistem dapat membaca statistik penggunaan aplikasi Android.
3. Sistem dapat menampilkan total penggunaan smartphone.
4. Sistem dapat menampilkan durasi penggunaan setiap aplikasi.
5. Pengguna dapat melihat peringkat aplikasi.
6. Pengguna dapat melihat analitik harian dan mingguan.
7. Data dapat disimpan dan dibaca kembali dari database lokal.
8. Rust dapat menjalankan pemrosesan analytics.
9. Flutter dapat menerima dan menampilkan hasil dari Rust.
10. Sistem menangani permission yang dicabut.
11. Sistem tidak menghasilkan durasi penggunaan ganda.
12. Pengguna dapat menghapus histori lokal.
13. Tidak ada data penggunaan yang dikirim ke server secara default.

---

# 11. PRODUCT CONSTRAINTS

Batasan yang perlu diperhatikan:

- Android membatasi akses statistik penggunaan berdasarkan permission.
- Data yang tersedia bergantung pada versi Android.
- Pengumpulan data tidak selalu dapat berjalan secara real-time.
- Beberapa event penggunaan dapat tidak tersedia atau tidak lengkap.
- Durasi screen time perlu didefinisikan secara konsisten.
- Integrasi Rust membutuhkan native library untuk target platform.
- Integrasi Kotlin membutuhkan penyesuaian terhadap Android API.

---

# 12. OPEN QUESTIONS

Keputusan berikut belum ditetapkan secara final:

| ID | Pertanyaan | Status |
|---|---|---|
| OQ-001 | Berapa minimum Android version yang didukung? | TBD |
| OQ-002 | Bagaimana batas waktu sesi penggunaan didefinisikan? | TBD |
| OQ-003 | Seberapa sering data penggunaan diperbarui? | TBD |
| OQ-004 | Berapa lama histori lokal dipertahankan? | TBD |
| OQ-005 | Apakah kategori aplikasi ditentukan manual atau otomatis? | TBD |
| OQ-006 | Apakah Digitra akan menyediakan export data? | TBD |
| OQ-007 | Apakah dukungan iOS akan dikembangkan? | TBD |

Keputusan akan dibuat ketika diperlukan dalam proses desain dan implementasi.

---

# 13. DOCUMENT CONTROL

| Informasi | Detail |
|---|---|
| Document | Product Requirements Document |
| Document ID | DOC-02 |
| Product | Digitra |
| Version | 0.1 |
| Status | Draft |
| Reference | Product Business Document v0.1 |
| Owner | Product Developer |
| Review | Setiap perubahan requirement signifikan |

Dokumen ini menjadi acuan penyusunan Software Requirements Specification (SRS).