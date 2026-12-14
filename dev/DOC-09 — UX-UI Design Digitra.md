# UX/UI DESIGN DOCUMENT
## DIGITRA

| Informasi | Detail |
|---|---|
| Document ID | DOC-09 |
| Document Name | UX/UI Design |
| Product | Digitra |
| Version | 0.1 |
| Status | Draft |
| Created Date | 11 December 2026 |
| Platform | Android |
| Related Documents | DOC-02 PRD, DOC-04 SRS, DOC-05 SDD, DOC-08 Design System |

---

# 1. Introduction

## 1.1 Purpose

Dokumen UX/UI Design menjelaskan rancangan pengalaman pengguna dan antarmuka aplikasi Digitra.

Dokumen ini menjadi acuan dalam proses pembuatan wireframe, prototype, dan implementasi UI menggunakan Flutter.

## 1.2 Design Objectives

1. Membantu pengguna memahami penggunaan smartphone.
2. Menyajikan informasi secara ringkas dan terstruktur.
3. Mempermudah pengguna menemukan informasi penggunaan aplikasi.
4. Menyediakan navigasi yang sederhana.
5. Mengurangi kompleksitas ketika pengguna memberikan izin Usage Access.
6. Menjaga konsistensi antarmuka sesuai Design System Digitra.

## 1.3 Target Experience

Pengalaman yang ingin dicapai:

- Pengguna dapat memahami fungsi Digitra sejak pertama kali membuka aplikasi.
- Pengguna dapat memberikan izin yang diperlukan dengan panduan yang jelas.
- Pengguna dapat melihat ringkasan penggunaan dari dashboard.
- Pengguna dapat menemukan aplikasi dengan penggunaan tertinggi.
- Pengguna dapat melihat riwayat penggunaan berdasarkan periode.
- Pengguna dapat mengelola pengaturan dan data lokal.

---

# 2. UX Design Principles

| Principle | Description |
|---|---|
| Simple Onboarding | Proses awal tidak membebani pengguna |
| Information Hierarchy | Informasi utama lebih mudah ditemukan |
| Data Clarity | Statistik disajikan dengan konteks yang jelas |
| Predictable Navigation | Navigasi konsisten dan mudah dipahami |
| Meaningful Feedback | Setiap tindakan penting memberikan respons |
| Privacy Transparency | Pengguna memahami data yang diakses aplikasi |

---

# 3. Information Architecture

## 3.1 Application Structure

Struktur navigasi utama Digitra:

```text
Digitra
│
├── Onboarding
│   ├── Welcome
│   └── Usage Access Permission
│
├── Main Application
│   │
│   ├── Home
│   │   ├── Usage Overview
│   │   ├── Usage Trend
│   │   └── Top Applications
│   │
│   ├── History
│   │   ├── Daily History
│   │   ├── Weekly History
│   │   └── Monthly History
│   │
│   ├── Insights
│   │   ├── Usage Patterns
│   │   └── Usage Insights
│   │
│   └── Settings
│       ├── Appearance
│       ├── Permission Status
│       ├── Data Management
│       └── About Digitra
│
└── Application Detail
    ├── Usage Overview
    ├── Usage Duration
    └── Usage History
```

Catatan:
- Insights merupakan fitur pengembangan lanjutan dan dapat tidak ditampilkan pada MVP.
- Monthly History mengikuti prioritas implementasi fitur.
- Application Detail dapat diakses melalui daftar aplikasi pada dashboard.

## 3.2 Primary Navigation

Navigasi utama menggunakan Bottom Navigation.

| Navigation | Description | Priority |
|---|---|---|
| Home | Ringkasan penggunaan smartphone | Must Have |
| History | Riwayat penggunaan | Must Have |
| Insights | Analisis pola penggunaan | Could Have |
| Settings | Pengaturan aplikasi | Should Have |

Jika Insights belum tersedia pada MVP, navigasi dapat menggunakan tiga menu utama.

---

# 4. User Flow

## 4.1 First-Time User Flow

Tujuan: Membantu pengguna menyelesaikan proses awal dan memberikan akses yang dibutuhkan.

```text
        Open Digitra
             |
             v
       Welcome Screen
             |
             v
       Introduction
             |
             v
    Usage Access Explanation
             |
             v
     Open Android Settings
             |
             v
      Grant Usage Access
             |
             v
      Return to Digitra
             |
             v
      Check Permission
             |
        +----+----+
        |         |
      Granted   Denied
        |         |
        v         v
    Dashboard  Permission
               Guidance
```

UX Requirements:

- Jelaskan manfaat Usage Access sebelum meminta pengguna membuka pengaturan.
- Berikan instruksi yang mudah diikuti.
- Jangan menganggap pengguna sudah memberikan izin.
- Periksa ulang status izin ketika pengguna kembali ke aplikasi.
- Sediakan opsi untuk mencoba kembali.

## 4.2 Dashboard Flow

```text
        Open Digitra
             |
             v
          Home
             |
             v
      Load Usage Data
             |
             v
       Display Summary
             |
       +-----+------+
       |            |
   Select App    Select Period
       |            |
       v            v
  App Detail    Usage History
```

UX Requirements:

- Tampilkan informasi utama di bagian atas.
- Berikan akses cepat ke daftar aplikasi.
- Gunakan visualisasi untuk membantu memahami tren.
- Pastikan setiap statistik memiliki label dan periode yang jelas.

## 4.3 Application Detail Flow

```text
        Home Screen
             |
             v
      Application List
             |
             v
       Select Application
             |
             v
      Application Detail
             |
       +-----+------+
       |            |
   Usage Stats   Usage History
```

UX Requirements:

- Tampilkan nama dan ikon aplikasi.
- Tampilkan total durasi penggunaan.
- Tampilkan periode data.
- Sediakan visualisasi apabila data tersedia.

## 4.4 History Flow

```text
       Bottom Navigation
               |
               v
             History
               |
               v
        Select Time Period
               |
       +-------+-------+
       |       |       |
      Daily  Weekly  Monthly
       |       |       |
       +-------+-------+
               |
               v
        Usage Statistics
```

---

# 5. Screen Specifications

## 5.1 Welcome Screen

**Purpose:** Memperkenalkan Digitra kepada pengguna baru.

Komponen:

| Component | Description |
|---|---|
| Brand Logo | Identitas Digitra |
| Headline | Pesan utama produk |
| Description | Penjelasan singkat manfaat |
| Illustration | Visual pendukung |
| Get Started Button | Memulai onboarding |

Konten utama:

**Headline:**
Understand Your Digital Habits.

**Description:**
Gain a clearer understanding of how you use your smartphone through simple usage analytics.

**Primary Action:** Get Started

---

## 5.2 Usage Access Screen

**Purpose:** Menjelaskan kebutuhan akses data penggunaan aplikasi.

Komponen:

| Component | Description |
|---|---|
| Icon | Ilustrasi penggunaan aplikasi |
| Title | Usage Access Required |
| Description | Alasan izin dibutuhkan |
| Permission Status | Status izin saat ini |
| Primary Button | Open Settings |
| Secondary Action | Try Again |

Konten utama:

**Title:**
Allow Usage Access

**Description:**
Digitra needs Usage Access to read application usage statistics and generate your usage summary.

**Privacy Information:**
Your usage data is processed and stored locally on your device by default.

Catatan:
Jangan menjanjikan bahwa semua aktivitas perangkat dapat direkam secara lengkap. Jelaskan bahwa data yang tersedia bergantung pada kemampuan dan batasan Android.

---

## 5.3 Home Dashboard

**Purpose:** Menampilkan gambaran umum penggunaan smartphone.

Struktur komponen:

```text
+----------------------------------+
| Digitra                   Avatar |
+----------------------------------+
|                                  |
| Good morning                     |
| Understand your digital habits   |
|                                  |
+----------------------------------+
|                                  |
| TODAY'S SCREEN TIME              |
|                                  |
|          4h 25m                  |
|                                  |
|       Usage Overview             |
|                                  |
+----------------------------------+
|                                  |
| Usage Trend                      |
|                                  |
|       [Bar Chart]                |
|                                  |
+----------------------------------+
|                                  |
| Most Used Applications           |
|                                  |
| App 1                  2h 10m     |
| App 2                  1h 15m     |
| App 3                  0h 45m     |
|                                  |
|       See All                    |
|                                  |
+----------------------------------+
| Home | History | Settings        |
+----------------------------------+
```

Komponen:

| Component | Description | Priority |
|---|---|---|
| Header | Identitas dan informasi halaman | Must Have |
| Usage Summary | Total penggunaan perangkat | Must Have |
| Usage Trend | Grafik penggunaan | Must Have |
| Top Applications | Daftar aplikasi paling banyak digunakan | Must Have |
| See All | Navigasi ke daftar aplikasi | Should Have |
| Bottom Navigation | Navigasi utama | Must Have |

Catatan:
Angka pada wireframe hanya contoh visual, bukan hasil pengukuran aktual.

---

## 5.4 Application Usage List

**Purpose:** Menampilkan daftar aplikasi berdasarkan durasi penggunaan.

Struktur:

```text
+----------------------------------+
| < Back       Applications       |
+----------------------------------+
|                                  |
| Search Applications              |
|                                  |
| Sort: Most Used                  |
|                                  |
+----------------------------------+
|                                  |
| [Icon] Application A             |
|        2h 10m                    |
|        --------------------      |
|                                  |
| [Icon] Application B             |
|        1h 15m                    |
|        -------------             |
|                                  |
| [Icon] Application C             |
|        45m                       |
|        --------                  |
|                                  |
+----------------------------------+
```

Komponen:

- Application Icon.
- Application Name.
- Usage Duration.
- Usage Indicator.
- Sorting Option.
- Search Field.

Interaksi:

- Pengguna dapat memilih aplikasi.
- Pengguna dapat mengurutkan daftar berdasarkan durasi.
- Pengguna dapat mencari aplikasi berdasarkan nama.

Search dapat menjadi fitur tambahan apabila belum diperlukan untuk MVP.

---

## 5.5 Application Detail

**Purpose:** Menampilkan informasi penggunaan aplikasi secara lebih spesifik.

Struktur:

```text
+----------------------------------+
| < Back       App Details         |
+----------------------------------+
|                                  |
|           [App Icon]             |
|          App Name                |
|                                  |
|          2h 10m                  |
|       Total Usage                |
|                                  |
+----------------------------------+
|                                  |
| Usage Trend                      |
|                                  |
|         [Line Chart]             |
|                                  |
+----------------------------------+
|                                  |
| Usage Statistics                 |
|                                  |
| Total Duration       2h 10m      |
| Sessions             12          |
|                                  |
+----------------------------------+
```

Komponen:

- Application Identity.
- Total Usage.
- Usage Trend.
- Usage Statistics.
- Session Information.

Informasi sesi hanya ditampilkan apabila perhitungan sesi telah tersedia dan tervalidasi.

---

## 5.6 History Screen

**Purpose:** Memungkinkan pengguna melihat riwayat penggunaan berdasarkan periode.

Struktur:

```text
+----------------------------------+
| History                          |
+----------------------------------+
|                                  |
| [Daily] [Weekly] [Monthly]       |
|                                  |
+----------------------------------+
|                                  |
| Usage Summary                    |
|                                  |
|          4h 25m                  |
|                                  |
|       [Usage Chart]              |
|                                  |
+----------------------------------+
|                                  |
| Application Breakdown            |
|                                  |
| App 1                  2h 10m    |
| App 2                  1h 15m    |
| App 3                  1h 00m    |
|                                  |
+----------------------------------+
| Home | History | Settings        |
+----------------------------------+
```

Komponen:

- Period Selector.
- Usage Summary.
- Usage Chart.
- Application Breakdown.

Periode yang belum didukung tidak boleh ditampilkan sebagai pilihan aktif.

---

## 5.7 Insights Screen

**Purpose:** Menyajikan informasi tambahan berdasarkan pola penggunaan.

Fitur yang direncanakan:

- Aplikasi paling sering digunakan.
- Perubahan durasi penggunaan.
- Waktu penggunaan dengan aktivitas tertinggi.
- Perbandingan penggunaan antarperiode.

Contoh konten:

**Your Usage Pattern**

Your smartphone usage was higher on weekdays compared with the previous period.

Catatan:
Contoh tersebut hanya ilustrasi. Insight harus dihasilkan berdasarkan data yang cukup dan aturan analisis yang dapat dijelaskan.

Prioritas: Could Have.

---

## 5.8 Settings Screen

**Purpose:** Menyediakan pengaturan dan pengelolaan aplikasi.

Struktur:

```text
+----------------------------------+
| Settings                         |
+----------------------------------+
|                                  |
| Appearance                       |
| Theme Mode                  >    |
|                                  |
+----------------------------------+
|                                  |
| Permissions                      |
| Usage Access                >    |
|                                  |
+----------------------------------+
|                                  |
| Data Management                  |
| Delete Usage Data           >   |
|                                  |
+----------------------------------+
|                                  |
| About                            |
| App Version                      |
| Privacy Information              |
|                                  |
+----------------------------------+
```

Komponen:

- Appearance.
- Permission Status.
- Data Management.
- About Digitra.

Tindakan penghapusan data harus disertai konfirmasi agar tidak terjadi penghapusan yang tidak disengaja.

---

# 6. UI States

Setiap halaman yang menggunakan data harus memiliki beberapa kondisi antarmuka.

## 6.1 Loading State

Ditampilkan ketika:

- Mengambil data penggunaan.
- Menghitung analytics.
- Membaca riwayat dari database.

## 6.2 Empty State

Ditampilkan ketika:

- Belum ada data penggunaan.
- Belum terdapat riwayat.
- Tidak ada aplikasi yang sesuai dengan pencarian.

Contoh:

**No Usage Data Yet**

Usage information will appear here when data becomes available.

## 6.3 Error State

Ditampilkan ketika:

- Pengambilan data gagal.
- Terjadi kesalahan database.
- Proses analytics gagal.

Komponen:

- Error Icon.
- Error Message.
- Retry Button.

## 6.4 Permission State

Kondisi yang harus ditangani:

| State | UI Behavior |
|---|---|
| Not Granted | Menampilkan panduan izin |
| Granted | Mengizinkan proses pengambilan data |
| Permission Revoked | Menampilkan kembali panduan izin |
| Unable to Verify | Menampilkan informasi dan opsi mencoba kembali |

---

# 7. Interaction Design

## 7.1 General Interaction

| Interaction | Expected Behavior |
|---|---|
| Tap Button | Menjalankan tindakan |
| Tap Application | Membuka detail aplikasi |
| Pull to Refresh | Memperbarui data jika didukung |
| Select Period | Mengubah periode statistik |
| Tap Navigation | Berpindah halaman |
| Delete Data | Meminta konfirmasi sebelum menghapus |

## 7.2 Feedback

Setiap tindakan harus memberikan feedback yang sesuai.

Contoh:

- Loading indicator ketika memperbarui data.
- Snackbar untuk konfirmasi tindakan.
- Dialog untuk tindakan destruktif.
- Error message untuk kegagalan.
- Empty state untuk data yang belum tersedia.

---

# 8. Responsive Layout

Digitra dirancang untuk perangkat Android dengan berbagai ukuran layar.

Ketentuan:

1. Menggunakan layout adaptif.
2. Menghindari ukuran komponen yang bergantung pada satu resolusi.
3. Memastikan konten dapat di-scroll ketika layar tidak mencukupi.
4. Menyesuaikan ukuran chart dengan ruang yang tersedia.
5. Menjaga keterbacaan pada layar kecil.
6. Memperhatikan system status bar dan navigation bar.

---

# 9. Accessibility

Ketentuan aksesibilitas:

- Ikon interaktif harus memiliki semantic label.
- Teks harus memiliki kontras yang memadai.
- Ukuran area sentuh harus nyaman.
- Informasi chart perlu memiliki alternatif tekstual.
- Layout harus mendukung peningkatan ukuran font.
- Informasi penting tidak hanya disampaikan melalui warna.

---

# 10. UX/UI Design Deliverables

Output yang diharapkan dari proses desain:

| Deliverable | Description |
|---|---|
| User Flow | Diagram alur penggunaan |
| Information Architecture | Struktur halaman dan navigasi |
| Low-Fidelity Wireframe | Struktur dasar setiap halaman |
| High-Fidelity UI | Desain visual final |
| Interactive Prototype | Simulasi interaksi pengguna |
| Design Components | Komponen visual berdasarkan Design System |
| Design Handoff | Spesifikasi untuk implementasi Flutter |

---

# 11. Screen Priority

Prioritas desain berdasarkan cakupan MVP:

| Screen | Priority |
|---|---|
| Welcome | Must Have |
| Usage Access | Must Have |
| Home Dashboard | Must Have |
| Application Usage List | Must Have |
| Application Detail | Should Have |
| History | Must Have |
| Settings | Should Have |
| Insights | Could Have |

---

# 12. Open UX/UI Decisions

| ID | Decision | Status |
|---|---|---|
| UX-001 | Final dashboard layout | Open |
| UX-002 | Final bottom navigation structure | Open |
| UX-003 | Application detail information | Open |
| UX-004 | Final chart type and interaction | Open |
| UX-005 | Empty state illustration style | Open |
| UX-006 | Final onboarding flow | Open |
| UX-007 | Final icon and illustration library | Open |

---

# 13. Document Control

| Version | Date | Description |
|---|---|---|
| 0.1 | 11 December 2026 | Initial UX/UI design draft |

**Document Status:** Draft

**Next Review:** Setelah wireframe dan prototype awal selesai dibuat.