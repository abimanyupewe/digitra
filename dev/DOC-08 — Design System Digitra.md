# DESIGN SYSTEM
## DIGITRA

| Informasi | Detail |
|---|---|
| Document ID | DOC-08 |
| Document Name | Design System |
| Product | Digitra |
| Version | 0.1 |
| Status | Draft |
| Created Date | 11 December 2026 |
| Platform | Android |
| Design Direction | Minimalist, Modern, Data-Focused |
| Related Documents | DOC-02 PRD, DOC-05 SDD |

---

# 1. Introduction

## 1.1 Purpose

Design System Digitra merupakan pedoman visual dan komponen antarmuka yang digunakan untuk menjaga konsistensi desain di seluruh aplikasi.

Dokumen ini menjadi acuan dalam proses UI/UX design dan implementasi antarmuka menggunakan Flutter.

## 1.2 Design Goals

1. Menciptakan antarmuka yang sederhana dan mudah dipahami.
2. Memprioritaskan informasi penggunaan smartphone.
3. Menampilkan data analytics dengan jelas.
4. Menjaga konsistensi antarhalaman.
5. Mendukung tampilan Light Mode dan Dark Mode.
6. Menghasilkan pengalaman penggunaan yang nyaman.

## 1.3 Design Principles

| Principle | Description |
|---|---|
| Clarity | Informasi harus mudah dibaca dan dipahami |
| Simplicity | Menghindari elemen visual yang tidak diperlukan |
| Consistency | Menggunakan aturan desain yang seragam |
| Data-Focused | Memprioritaskan informasi dan visualisasi data |
| Accessibility | Memperhatikan keterbacaan dan aksesibilitas |
| Functional | Setiap komponen memiliki tujuan yang jelas |

---

# 2. Visual Identity

## 2.1 Brand Direction

Digitra menggunakan identitas visual yang menggambarkan teknologi, produktivitas, dan kesadaran digital.

Karakter visual:

- Modern.
- Minimalis.
- Profesional.
- Tenang.
- Informatif.
- Tidak terlalu dekoratif.

## 2.2 Brand Personality

| Attribute | Description |
|---|---|
| Modern | Menggunakan pendekatan visual teknologi modern |
| Trustworthy | Menampilkan informasi secara jelas dan konsisten |
| Insightful | Membantu pengguna memahami data penggunaan |
| Minimalist | Menghindari elemen yang tidak relevan |
| Neutral | Tidak menghakimi kebiasaan digital pengguna |

---

# 3. Color System

Digitra menggunakan warna netral sebagai fondasi dengan warna aksen sebagai identitas visual.

## 3.1 Primary Colors

| Token | Hex | Usage |
|---|---|---|
| Primary | #635BFF | Primary button dan elemen utama |
| Primary Dark | #5148E5 | Hover atau pressed state |
| Primary Light | #EAE9FF | Background elemen aksen |
| Secondary | #20B8A5 | Elemen pendukung dan indikator positif |

## 3.2 Light Theme

| Token | Hex | Usage |
|---|---|---|
| Background | #F8F9FC | Background utama |
| Surface | #FFFFFF | Card dan container |
| Surface Secondary | #F1F2F7 | Background sekunder |
| Text Primary | #191A23 | Teks utama |
| Text Secondary | #737586 | Teks pendukung |
| Border | #E7E8EF | Garis pembatas |
| Divider | #ECECF1 | Pemisah konten |

## 3.3 Dark Theme

| Token | Hex | Usage |
|---|---|---|
| Background | #11121A | Background utama |
| Surface | #1B1C27 | Card dan container |
| Surface Secondary | #252634 | Background sekunder |
| Text Primary | #F5F5FA | Teks utama |
| Text Secondary | #A3A5B5 | Teks pendukung |
| Border | #303140 | Garis pembatas |
| Divider | #303140 | Pemisah konten |

## 3.4 Semantic Colors

| Token | Hex | Usage |
|---|---|---|
| Success | #20A779 | Status berhasil |
| Warning | #E5A13A | Peringatan |
| Error | #DC5555 | Kesalahan |
| Info | #4285E8 | Informasi |
| Neutral | #85889A | Informasi netral |

## 3.5 Color Usage Rules

1. Warna primary digunakan untuk tindakan utama.
2. Warna semantic digunakan sesuai maknanya.
3. Warna aksen tidak boleh mendominasi seluruh halaman.
4. Warna teks harus memiliki kontras yang cukup terhadap background.
5. Penggunaan warna pada chart harus konsisten antarperiode.
6. Informasi penting tidak boleh hanya dibedakan melalui warna.

---

# 4. Typography

## 4.1 Font Family

Font utama yang digunakan adalah **Inter**.

Alasan pemilihan:

- Memiliki tampilan modern.
- Mudah dibaca pada ukuran kecil maupun besar.
- Cocok untuk dashboard dan aplikasi berbasis data.
- Memiliki berbagai variasi weight.

## 4.2 Typography Scale

| Token | Size | Weight | Usage |
|---|---:|---|---|
| Display Large | 32 px | Bold | Angka utama dashboard |
| Heading 1 | 28 px | SemiBold | Judul halaman |
| Heading 2 | 24 px | SemiBold | Judul bagian |
| Heading 3 | 20 px | SemiBold | Judul card |
| Title | 16 px | SemiBold | Judul komponen |
| Body Large | 16 px | Regular | Teks utama |
| Body Medium | 14 px | Regular | Teks umum |
| Body Small | 12 px | Regular | Informasi tambahan |
| Label | 12 px | Medium | Label dan kategori |
| Caption | 11 px | Regular | Keterangan tambahan |

Catatan: Ukuran di atas menggunakan logical pixels Flutter (dp), bukan resolusi fisik layar.

## 4.3 Typography Rules

1. Gunakan maksimal dua tingkat hierarki heading dalam satu bagian.
2. Angka statistik utama harus memiliki penekanan visual.
3. Gunakan warna secondary untuk teks pendukung.
4. Hindari penggunaan terlalu banyak variasi font weight.
5. Pastikan teks tetap terbaca ketika ukuran font sistem diperbesar.

---

# 5. Spacing System

Digitra menggunakan sistem spacing berbasis kelipatan 4.

| Token | Value | Usage |
|---|---:|---|
| Space 1 | 4 px | Jarak sangat kecil |
| Space 2 | 8 px | Jarak elemen berdekatan |
| Space 3 | 12 px | Jarak internal komponen |
| Space 4 | 16 px | Padding standar |
| Space 5 | 20 px | Jarak antarkomponen |
| Space 6 | 24 px | Jarak antarkelompok |
| Space 7 | 32 px | Jarak antarseksi |
| Space 8 | 40 px | Jarak besar |
| Space 9 | 48 px | Pemisah area utama |

## 5.1 Layout Guidelines

| Element | Recommended Spacing |
|---|---|
| Page Horizontal Padding | 20 px |
| Card Internal Padding | 16 px |
| Card Gap | 12 px |
| Section Gap | 24 px |
| Icon and Text Gap | 8 px |
| Button Internal Padding | 16 px |

Nilai dapat disesuaikan untuk layar yang lebih kecil atau kebutuhan layout tertentu.

---

# 6. Border Radius & Elevation

## 6.1 Border Radius

| Token | Value | Usage |
|---|---:|---|
| Radius Small | 8 px | Label dan elemen kecil |
| Radius Medium | 12 px | Input dan button |
| Radius Large | 16 px | Card |
| Radius Extra Large | 20 px | Container utama |
| Radius Full | 999 px | Badge dan pill |

## 6.2 Elevation

Digitra menggunakan pendekatan flat UI.

Aturan:

- Hindari shadow yang terlalu kuat.
- Gunakan warna surface untuk membedakan komponen.
- Gunakan border tipis jika diperlukan.
- Gunakan elevation hanya ketika memiliki fungsi hierarki visual.

---

# 7. Iconography

## 7.1 Icon Style

Ikon menggunakan gaya outline yang sederhana dan konsisten.

Karakteristik:

- Stroke konsisten.
- Bentuk mudah dikenali.
- Tidak menggunakan dekorasi berlebihan.
- Memiliki ukuran yang sesuai dengan fungsi.

## 7.2 Icon Sizes

| Size | Usage |
|---|---|
| 16 px | Ikon pendukung |
| 20 px | Ikon navigasi kecil |
| 24 px | Ikon standar |
| 32 px | Ikon pada empty state |
| 40 px | Ilustrasi atau status utama |

## 7.3 Icon Categories

| Category | Example |
|---|---|
| Navigation | Home, History, Settings |
| Application | App icon |
| Analytics | Chart, Clock, Trending |
| Actions | Refresh, Search, Delete |
| Status | Check, Warning, Info |

---

# 8. Component System

## 8.1 Buttons

Jenis button:

| Type | Usage |
|---|---|
| Primary Button | Tindakan utama |
| Secondary Button | Tindakan pendukung |
| Text Button | Tindakan sederhana |
| Icon Button | Tindakan berbasis ikon |
| Destructive Button | Tindakan penghapusan |

Ketentuan:

- Tinggi standar sekitar 48 px.
- Radius 12 px.
- Label singkat dan jelas.
- Memiliki disabled state.
- Memiliki feedback ketika ditekan.

## 8.2 Cards

Card digunakan untuk mengelompokkan informasi.

Jenis card:

- Summary Card.
- Application Usage Card.
- Analytics Card.
- Insight Card.
- Settings Card.

Ketentuan:

- Background menggunakan Surface.
- Padding standar 16 px.
- Radius 16 px.
- Border tipis jika diperlukan.
- Hindari shadow berlebihan.

## 8.3 Input Fields

Ketentuan:

- Tinggi standar sekitar 48 px.
- Radius 12 px.
- Menggunakan label yang jelas.
- Memiliki error state.
- Memiliki disabled state.

Input digunakan sesuai kebutuhan fitur, bukan sebagai elemen dekoratif.

## 8.4 Badges

Badge digunakan untuk informasi singkat seperti:

- Status.
- Kategori.
- Periode.
- Indikator perubahan.

Gunakan ukuran dan warna yang tidak mendominasi konten utama.

## 8.5 Charts

Visualisasi data merupakan komponen penting Digitra.

Jenis visualisasi yang direncanakan:

| Chart | Usage |
|---|---|
| Bar Chart | Perbandingan penggunaan harian |
| Line Chart | Tren penggunaan |
| Donut Chart | Distribusi penggunaan aplikasi |
| Progress Indicator | Persentase penggunaan |
| Comparison Chart | Perbandingan antarperiode |

Aturan chart:

1. Setiap chart harus memiliki judul atau konteks.
2. Sumbu dan satuan harus jelas.
3. Gunakan warna secara konsisten.
4. Sediakan label atau informasi tambahan untuk membantu interpretasi.
5. Jangan menyampaikan informasi hanya melalui warna.
6. Hindari visualisasi yang terlalu padat.

---

# 9. Navigation System

Navigasi utama Digitra direncanakan menggunakan bottom navigation.

Menu utama:

| Menu | Description |
|---|---|
| Home | Dashboard penggunaan |
| History | Riwayat penggunaan |
| Insights | Analisis pola penggunaan |
| Settings | Pengaturan aplikasi |

Catatan:

Menu Insights dapat disesuaikan dengan prioritas MVP. Apabila belum tersedia, navigasi dapat menggunakan tiga menu utama terlebih dahulu.

---

# 10. Theme System

Digitra mendukung dua tema utama.

## 10.1 Light Mode

Karakteristik:

- Background terang.
- Surface putih.
- Teks gelap.
- Warna aksen digunakan secara terukur.

## 10.2 Dark Mode

Karakteristik:

- Background gelap.
- Surface dengan perbedaan tingkat kecerahan.
- Teks terang.
- Warna aksen tetap konsisten.

## 10.3 Theme Behavior

Pilihan tema:

- Light.
- Dark.
- System Default.

System Default mengikuti pengaturan tema perangkat Android.

---

# 11. Interaction & Feedback

Setiap interaksi penting harus memberikan feedback yang sesuai.

| State | Behavior |
|---|---|
| Loading | Menampilkan indikator proses |
| Success | Memberikan konfirmasi |
| Error | Menampilkan informasi kesalahan |
| Empty | Menampilkan empty state |
| Disabled | Menunjukkan bahwa tindakan tidak tersedia |
| Refreshing | Menunjukkan proses pembaruan data |

Contoh kondisi:

- Pengguna belum memberikan Usage Access.
- Data penggunaan belum tersedia.
- Proses pembaruan sedang berlangsung.
- Pengambilan data gagal.
- Riwayat penggunaan masih kosong.

---

# 12. Accessibility Guidelines

1. Gunakan kontras warna yang memadai.
2. Jangan menggunakan warna sebagai satu-satunya pembeda informasi.
3. Gunakan ukuran teks yang nyaman dibaca.
4. Sediakan label semantik untuk ikon interaktif.
5. Pastikan area sentuh cukup besar.
6. Perhatikan dukungan ukuran font sistem.
7. Pastikan chart tetap dapat dipahami melalui informasi tekstual.

---

# 13. Design Tokens

Design token merupakan nilai desain yang digunakan secara konsisten dalam implementasi.

Contoh pengelompokan:

```text
design_tokens/
├── colors.dart
├── typography.dart
├── spacing.dart
├── radius.dart
└── theme.dart
```

Token utama:

| Category | Token |
|---|---|
| Color | Primary, Background, Surface, Text |
| Typography | Display, Heading, Body, Label |
| Spacing | Space 1 – Space 9 |
| Radius | Small, Medium, Large, Full |
| Theme | Light Theme, Dark Theme |

Nilai token menjadi acuan bersama antara desain dan implementasi Flutter.

---

# 14. Design System Governance

Design System dapat diperbarui apabila:

- Terdapat kebutuhan komponen baru.
- Ada perubahan identitas visual.
- Ditemukan masalah konsistensi desain.
- Hasil evaluasi usability menunjukkan kebutuhan perubahan.
- Terdapat kebutuhan aksesibilitas tambahan.

Setiap perubahan perlu diterapkan secara konsisten pada halaman terkait.

---

# 15. Open Design Decisions

| ID | Decision | Status |
|---|---|---|
| DS-001 | Final brand logo | Open |
| DS-002 | Final typography font asset | Open |
| DS-003 | Final chart color palette | Open |
| DS-004 | Bottom navigation structure | Open |
| DS-005 | Final icon library | Open |
| DS-006 | Final component library | Open |
| DS-007 | Final spacing after UI prototyping | Open |

---

# 16. Document Control

| Version | Date | Description |
|---|---|---|
| 0.1 | 11 December 2026 | Initial design system draft |

**Document Status:** Draft

**Next Review:** Setelah pembuatan wireframe dan prototype UI/UX Digitra.