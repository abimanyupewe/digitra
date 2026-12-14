# Keputusan Teknis — Fase 0

Status: diputuskan untuk MVP, dapat ditinjau ulang bila implementasi membuktikan sebaliknya.
Tanggal: 2026-12-11

| ID | Keputusan | Nilai |
|---|---|---|
| RD-001 | Minimum Android | API 24 (Android 7.0). Verifikasi ulang sebelum rilis. |
| RD-002 | Definisi screen time | Jumlah interval foreground yang telah dinormalisasi, dipotong per hari lokal, tanpa overlap, dan tanpa aplikasi Digitra sendiri. |
| RD-003 | Definisi session | Satu interval foreground berurutan; event berjarak ≤ 30 detik digabung; event tanpa pasangan ditutup pada event berikutnya atau akhir jendela query; sesi dipotong di tengah malam untuk agregasi. |
| RD-004 | Retensi data | Tidak ada penghapusan otomatis pada MVP; data disimpan sampai pengguna menghapusnya. Evaluasi kapasitas setelah MVP. |
| RD-005 / DB-006 | Refresh | Manual dari UI dan saat aplikasi dibuka/resume. Tidak ada background service pada MVP. Pengambilan bersifat incremental sejak record terakhir dan dideduplikasi berdasarkan `(package_name, start_time, end_time)`. |
| DB-001 | Raw events | Tidak menyimpan `UsageEvents` mentah; hanya interval ternormalisasi di `usage_records`. |
| DB-002 | Summary | Summary harian dan mingguan disimpan di `usage_summaries`. Saat refresh, summary periode terdampak dihapus lalu dibuat ulang agar idempoten. |
| SDD-OD-002 | DTO Kotlin ↔ Dart | Map/JSON. Aplikasi: `packageName`, `appName`, `isSystemApp`. Event: `packageName`, `type` (`foreground`/`background`/`screenOff`/`screenOn`/`shutdown`), `timestampMillis`. Statistik: `packageName`, `totalTimeInForegroundMillis`, `firstTimeStampMillis`, `lastTimeStampMillis`, `lastTimeUsedMillis`. Waktu transport memakai epoch milliseconds. |
| SDD-OD-003 | Kontrak Dart ↔ Rust | Input: daftar record `(packageName, startMillis, endMillis)`; output: total durasi, daftar aplikasi terurut, summary harian/mingguan. Waktu memakai epoch milliseconds. |
| ADR-009 | State management | Riverpod (`flutter_riverpod`). |
| ADR-010 | Navigation | GoRouter. |
| ADR-007 | Database | Drift + `drift_flutter`. |
| ADR-004 | Rust bridge | Flutter Rust Bridge, backend default (non-native-assets). |
| DS-002 | Font | Inter dibundel sebagai asset, tanpa fetch runtime. |
| DS-003 | Chart | `fl_chart`. |
| UX-002 | Bottom navigation MVP | Home, History, Settings. Insights ditunda. |

## Catatan implementasi

- Timestamp database disimpan sebagai UTC `DateTime`; konversi ke waktu lokal hanya saat ditampilkan.
- Foreign key SQLite harus aktif pada setiap koneksi.
- Perhitungan berat (Rust) dan akses database berjalan asynchronous, tidak di UI thread.
- Summary harian/mingguan dan session adalah data turunan: setiap refresh analitik menghapus lalu menulis ulang `usage_summaries` dan `usage_sessions` agar idempoten.
- Session menggabungkan interval aplikasi yang sama dengan jeda ≤30 detik, lalu dipotong pada tengah malam lokal.
- MVP memakai satu offset UTC saat ini untuk seluruh histori; zona waktu dengan DST memerlukan offset per record.
- Dashboard memakai total ringkasan hari ini dan jendela 7 hari terakhir untuk tren serta ranking aplikasi; detail aplikasi ditunda.
- Semua keputusan di atas dicatat ulang di `dev/progres.md` saat fase terkait selesai.
