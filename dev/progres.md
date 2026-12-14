# Progres Pengerjaan Digitra

## Aturan pencatatan

- Setiap sesi pengerjaan wajib menambah satu baris log sebelum sesi berakhir.
- Format tanggal: `YYYY-MM-DD` (contoh: `2026-12-11`).
- Status: `Selesai`, `Sedang`, `Terblokir`, `Batal`.
- Satu baris = satu unit pekerjaan yang bisa diverifikasi, bukan seluruh fase.
- Jika pekerjaan mengubah rencana atau gate, sebutkan file/dokumen yang diperbarui.
- Jangan menghapus baris lama; koreksi dengan baris baru.

## Log progres

| Tanggal | Fase | Pekerjaan | Hasil / verifikasi | Status | Catatan |
|---|---|---|---|---|---|
| 2026-12-11 | Perencanaan | Membaca 9 dokumen `dev/` dan menyusun rencana Fase 0–6 | `/home/clara/.opencode/plan/digitra-implementation-phases.md` dibuat | Selesai | Rencana disetujui |
| 2026-12-11 | Perencanaan | Membuat template `progres.md` | File ini dibuat | Selesai | — |
| 2026-12-11 | Perencanaan | Memindahkan `progres.md` ke root repo dan mewajibkan pencatatan di `AGENTS.md` | File aktif di root; aturan tercatat | Selesai | — |
| 2026-12-11 | Fase 0 | Menetapkan keputusan teknis MVP (min Android 24, definisi screen time/session, refresh, retensi, DTO, library) | `dev/DECISIONS.md` dibuat | Selesai | Dapat ditinjau ulang |
| 2026-12-11 | Fase 0 | Menambah dependency dan verifikasi resolusi: Drift, Riverpod, GoRouter, fl_chart | `pubspec.lock` ter-resolve | Selesai | — |
| 2026-12-11 | Fase 0 | Spike Kotlin MethodChannel `checkUsagePermission` dan `openUsageSettings` | `MainActivity.kt`, `lib/platform/usage_permission_channel.dart`, 2 test lulus | Selesai | Runtime device belum diuji |
| 2026-12-11 | Fase 0 | Spike Drift: tabel `applications`, codegen, insert/read | `lib/data/database/app_database.dart`, test lulus | Selesai | Tabel lain menyusul di Fase 1 |
| 2026-12-11 | Fase 0 | Spike Flutter Rust Bridge: crate `digitra_core`, codegen, panggilan `greet` | `rust/`, `lib/src/rust/`, `flutter_rust_bridge.yaml` | Selesai | Runtime device belum diuji |
| 2026-12-11 | Fase 0 | Verifikasi gate: `flutter analyze`, `flutter test` (4 test), `cargo test`, `flutter build apk --debug` | Semua lulus; APK debug ter-build | Selesai | Build pertama ~8 menit |
| 2026-12-12 | Dokumentasi | Memindahkan `progres.md` ke `dev/` dan memperbarui `AGENTS.md` sesuai kondisi repo | `dev/progres.md`, `AGENTS.md` | Selesai | — |
| 2026-12-12 | Fase 0 | Menambahkan tombol cek dan buka Usage Access pada layar spike agar runtime bisa diverifikasi | `lib/main.dart`; analyze bersih, 4 test lulus, APK debug ter-build ulang | Selesai | Menunggu device Android |
| 2026-12-14 | Verifikasi | Memastikan `flutter_rust_bridge` tersedia di pub.dev dan mengecek state management aktual | FRB 2.13.0 (pub.dev); `flutter_riverpod` terpasang tetapi belum dipakai | Selesai | UI masih memakai `setState` |
| 2026-12-14 | Verifikasi | Meninjau struktur folder integrasi Rust–Flutter | Struktur sesuai default FRB 2.13: `rust/`, `rust_builder/`, `lib/src/rust/` | Selesai | Belum ada `presentation/` dan `domain/` |
| 2026-12-14 | Fase 1 | Menyusun struktur `presentation/`, `domain/`, `data/` dan app shell GoRouter + Riverpod | `lib/app.dart`, `lib/presentation/**`, `lib/domain/**` | Selesai | 3 tab: Home, History, Settings |
| 2026-12-14 | Fase 1 | Menerapkan design token dan theme light/dark + font Inter | `app_tokens.dart`, `app_theme.dart`, `assets/fonts/Inter-Variable.ttf` | Selesai | Token dari DOC-08 |
| 2026-12-14 | Fase 1 | Melengkapi 5 tabel Drift, index, FK cascade, migration v2 | `app_database.dart`; codegen berhasil | Selesai | Tabel lama `applications` dipertahankan |
| 2026-12-14 | Fase 1 | Verifikasi: `flutter analyze` bersih dan seluruh test lulus | 5 test lulus | Selesai | Build APK tidak dijalankan sesuai permintaan user |
| 2026-12-14 | Fase 2 | Layar Welcome dan Usage Access, state permission (not granted/revoked/unable), cek ulang saat resume, gate router berbasis onboarding + permission | `lib/presentation/onboarding/**`, `lib/presentation/router/app_router.dart`, `lib/app.dart`; widget test onboarding lulus | Selesai | Alur diuji dengan fake datasource |
| 2026-12-14 | Fase 2 | API Kotlin `getInstalledApps`, `getUsageEvents`, `getUsageStats` + izin `PACKAGE_USAGE_STATS`/`QUERY_ALL_PACKAGES` | `MainActivity.kt`, `AndroidManifest.xml`, `lib/data/datasources/android_usage_datasource.dart` | Sedang | Kompilasi/verifikasi runtime device belum dijalankan |
| 2026-12-14 | Fase 2 | Normalisasi event foreground/background menjadi interval, deduplikasi DB, simpan `applications` + `usage_records`, window 7 hari lalu incremental | `usage_event_normalizer.dart`, `usage_repository_impl.dart`; test normalizer + repository lulus | Selesai | Event tanpa pasangan ditutup di akhir window query |
| 2026-12-14 | Fase 2 | Refresh manual di Home dengan status loading/sukses/gagal, bedakan data kosong dari error, fake datasource via `--dart-define=DIGITRA_FAKE_USAGE=true` | `home_page.dart`, `app_providers.dart`, `fake_usage_data_source.dart`; widget test refresh lulus | Selesai | — |
| 2026-12-14 | Fase 2 | Verifikasi: `flutter analyze` bersih dan seluruh test lulus | 13 test lulus | Selesai | Build APK tidak dijalankan sesuai permintaan user |
| 2026-12-14 | Fase 2 | Menambah test parsing datasource dan window-end normalizer | Total 15 test lulus | Selesai | Koreksi jumlah test setelah verifikasi awal |
| 2026-12-14 | Fase 2 | Menampilkan status Usage Access di Settings dan aksi buka pengaturan | `settings_page.dart`; widget test memeriksa label `Granted` | Selesai | — |
| 2026-12-14 | Fase 2 | Menambah test permission dicabut saat aplikasi resume | Total 16 test lulus; layar Usage Access tampil dengan status revoked | Selesai | Simulasi lifecycle di widget test |
| 2026-12-14 | Fase 2 | Menghapus wrapper spike `lib/platform/usage_permission_channel.dart` dan test lama; `AndroidUsageDataSource` menjadi satu-satunya kontrak kanal | Test datasource baru lulus | Selesai | Menghindari duplikasi kontrak |
| 2026-12-14 | Fase 3 | Analytics core Rust: total union, ranking aplikasi, daily/weekly, session, validasi overlap/invalid/cross-midnight | `rust/src/api/analytics.rs`; 8 unit test Rust lulus | Selesai | Offset waktu tetap, DST belum ditangani |
| 2026-12-14 | Fase 3 | Generate binding FRB untuk tipe analytics dan tambah kontrak/implementasi repository di Dart | `lib/src/rust/api/analytics.dart`, `analytics_repository_impl.dart`, entity `AnalyticsResult`/`SessionSummary` | Selesai | Codegen FRB 2.13 berhasil |
| 2026-12-14 | Fase 3 | Persist summary harian/mingguan dan session secara idempoten; pipeline refresh koleksi → analytics | `usage_summaries`/`usage_sessions` dihapus lalu ditulis ulang tiap refresh; test repository lulus | Selesai | Data turunan, aman dibangun ulang |
| 2026-12-14 | Fase 3 | Verifikasi gate: analyze bersih, test Dart dan Rust lulus | `flutter analyze` bersih; 17 test Dart + 8 test Rust lulus | Sedang | Build APK dan verifikasi device belum dijalankan |
| 2026-12-14 | Fase 4 | Dashboard Home: total hari ini, tren 7 hari, top aplikasi, waktu update terakhir, format durasi, state loading/empty/error/refresh | `home_page.dart`, `dashboard_repository_impl.dart`, `usage_trend_chart.dart`, `app_usage_tile.dart`; widget test dashboard lulus | Selesai | Chart memakai label hari, sumbu, dan semantic summary |
| 2026-12-14 | Fase 4 | Daftar aplikasi: ranking durasi, indikator penggunaan, pencarian, sort durasi/nama, route `/home/apps` | `apps_page.dart`, route Home; widget test pencarian lulus | Selesai | Application Detail ditunda |
| 2026-12-14 | Fase 4 | Test repository dashboard dan state UI: loading, empty, error + retry, refresh | `dashboard_repository_test.dart`, `widget_test.dart`; 23 test Dart lulus | Selesai | Data uji memakai Drift in-memory |
| 2026-12-14 | Fase 4 | Verifikasi gate: analyze bersih dan seluruh test lulus | `flutter analyze` bersih; 23 test Dart + 8 test Rust lulus | Sedang | Build APK dan verifikasi device belum dijalankan |
| 2026-12-14 | Dokumentasi | Memeriksa permintaan panduan kontributor dan memastikan `AGENTS.md` sudah ada; file yang ada dipertahankan sesuai instruksi | `AGENTS.md` diperiksa; tidak ada file yang ditimpa dan build tidak dijalankan | Selesai | Konten panduan baru tidak dibuat karena file sudah ada |
| 2026-12-14 | Fase 5 | Audit deliverable riwayat & data lokal terhadap implementasi aktif | Riwayat harian/mingguan, grafik tren, ringkasan lokal, dan penghapusan data dengan konfirmasi sudah tersedia; test khusus history belum ditemukan | Selesai | Perbandingan periode melalui pilihan Daily/Weekly; belum ada akses riwayat per tanggal |
| 2026-12-14 | Fase 6 | Memulai stabilisasi MVP: pemeriksaan status dan cakupan pengujian | Roadmap Fase 6 ditinjau; belum dijalankan build APK atau verifikasi perangkat | Sedang | Lanjutkan dengan analyze, test Dart/Rust, dan perbaikan temuan |

## Progres per fase

| Fase | Status | Gate terakhir | Catatan |
|---|---|---|---|
| Fase 0 — Keputusan & Spike | Sedang | 3/3 spike ter-build; runtime device tertunda | Keputusan tercatat; verifikasi di perangkat Android belum dilakukan |
| Fase 1 — Fondasi & Shell | Selesai | Analyze bersih; 5 test lulus | Build APK diserahkan ke user |
| Fase 2 — Onboarding & Data | Sedang | Analyze bersih; 16 test lulus; data device nyata belum diverifikasi | Build APK diserahkan ke user |
| Fase 3 — Analytics Rust | Sedang | Analyze bersih; 17 test Dart + 8 test Rust lulus; device belum diverifikasi | Build APK diserahkan ke user |
| Fase 4 — Dashboard & List | Sedang | Analyze bersih; 23 test Dart + 8 test Rust lulus; device belum diverifikasi | Detail aplikasi ditunda; build APK diserahkan ke user |
| Fase 5 — Riwayat & Data | Sedang | Audit implementasi selesai; belum ada test khusus history | Deliverable inti sudah tersedia; riwayat per tanggal tidak tampak tersedia |
| Fase 6 — Stabilisasi MVP | Sedang | Audit cakupan awal selesai | Analyze, test, build APK, dan device verification belum dijalankan pada sesi ini |
