# AGENTS.md

Flutter app for **Digitra**, an Android screen-time/usage analytics app. The product docs in `dev/` are written in Indonesian.

## Commands

```bash
flutter pub get
flutter analyze                 # analyzer excludes android/ and web/
flutter test                    # all tests
flutter test test/widget_test.dart
flutter test --plain-name "app shell switches between tabs"
flutter run -d <device-id>
flutter build apk               # Android is the target platform

# Codegen (after changing Drift tables or Rust API)
dart run build_runner build
flutter_rust_bridge_codegen generate
cargo test --manifest-path rust/Cargo.toml
```

Dart 3.14 / Flutter 3.50 (stable) are required; `pubspec.yaml` pins `sdk: ^3.14.2`.

## Critical: the Material import

This project uses the standalone `material_ui` package, not `package:flutter/material.dart`:

```dart
import 'package:material_ui/material_ui.dart';
```

The code also uses Dart 3.14 dot-shorthands intentionally (`.fromSeed(...)`, `.center`, `mainAxisAlignment: .center`). Keep that style; don't "fix" it to the long form.

## Current state

- Phase 0–4 implementation is complete; APK build/runtime verification is left to the user. No Android device is connected here.
- App entry: `lib/main.dart` initializes Rust then wraps `DigitraApp` in `ProviderScope`. `lib/app.dart` owns `MaterialApp.router`; routes are in `lib/presentation/router/app_router.dart`.
- Shell: GoRouter `StatefulShellRoute.indexedStack` with Home, History, Settings tabs (`lib/presentation/shell/app_shell.dart`). Insights is deferred.
- Layers: `presentation/` (feature pages, shell, router, theme, providers), `domain/` (entities + repository contracts), `data/` (Drift database, Android datasource, repositories, normalizer).
- Onboarding gate: Welcome → Usage Access; `appRouterProvider` redirects based on persisted `onboarding_completed` and permission state. Permission is rechecked on app resume in `DigitraApp`.
- Data collection: Home “Refresh Data” calls `UsageRepository.collectUsage`; Kotlin events are normalized to closed intervals, persisted to `usage_records`, and deduped by the unique interval index. Initial window is 7 days, then incremental since the last interval.
- Analytics: after collection, `AnalyticsRepositoryImpl` sends records to Rust `analyze_usage` (`rust/src/api/analytics.rs`) and rebuilds `usage_summaries` + `usage_sessions`. Rust computes totals, app ranking, daily/weekly buckets, and sessions; derived tables are deleted and rewritten each run.
- Dashboard: `DashboardRepositoryImpl` reads today/last-7-days summaries for the screen-time card and trend chart, and aggregates `usage_records` for the app ranking. Home refreshes collection → analytics → dashboard. The apps page (`/home/apps`) supports search and duration/name sorting; app detail is deferred.
- Fake data for UI/emulator: run with `--dart-define=DIGITRA_FAKE_USAGE=true` (permission granted, sample events).
- Theme tokens: `lib/presentation/theme/app_tokens.dart`; ThemeData: `app_theme.dart`. Inter is bundled at `assets/fonts/Inter-Variable.ttf` and declared in `pubspec.yaml`.
- Drift now has all five tables (`applications`, `usage_records`, `usage_summaries`, `usage_sessions`, `app_settings`), indexes, FK cascade, and schema v2 migration.
- Installed and chosen: `flutter_riverpod`, `go_router`, `drift` + `drift_flutter`, `fl_chart`, Flutter Rust Bridge 2.13.
- Do not edit generated files: `lib/src/rust/**`, `lib/data/database/app_database.g.dart`, `rust/src/frb_generated.rs`, `rust_builder/**`.
- Rust crate: `rust/` (`digitra_core`); analytics API: `rust/src/api/analytics.rs`; generated bindings: `lib/src/rust/`; build wrapper: `rust_builder/`. Regenerate with `flutter_rust_bridge_codegen generate`.
- Kotlin usage channel: `MainActivity.kt` exposes `com.example.digitra/usage` with `checkUsagePermission`, `openUsageSettings`, `getInstalledApps`, `getUsageEvents`, and `getUsageStats`; Dart datasource: `lib/data/datasources/android_usage_datasource.dart`. Manifest declares `PACKAGE_USAGE_STATS` and `QUERY_ALL_PACKAGES`.
- Android application ID / namespace: `com.example.digitra`; `minSdk` is pinned to 24.

## Architecture source of truth

The `dev/` docs are drafts (v0.1) but define the intended design:

- `dev/DOC-05 — System Design Document Digitra.md` — Clean Architecture layers (`presentation/`, `domain/`, `data/`), Kotlin native bridge, Rust analytics core, dependency direction. **Read this before adding new folders or cross-layer imports.**
- `dev/DOC-06 — Database Design Digitra.md` — SQLite schema: `applications`, `usage_records`, `usage_summaries`, `usage_sessions`, `app_settings`.
- `dev/DOC-08 — Design System Digitra.md` — tokens: primary `#635BFF`, Inter font, 4px spacing grid, light/dark themes.
- `dev/DOC-04 — Software Requirements Specification (SRS) Digitra.md`, `dev/DOC-09 — UX-UI Design Digitra.md` — requirements, navigation (`Home`/`History`/`Insights`/`Settings`), onboarding flow.

Constraints that shape implementation: local-first (no backend, no data sent off-device by default), Android-only, usage data comes from `UsageStatsManager` behind the Usage Access permission.

## Progress log (mandatory)

Every work session must append to `dev/progres.md` before finishing: one row per verifiable piece of work, with date `YYYY-MM-DD`, phase, result/verification, and status (`Selesai`, `Sedang`, `Terblokir`, `Batal`). Never delete old rows; correct with a new row. Keep the per-phase status table in sync.

## Conventions

- Codegen is configured (Drift + Flutter Rust Bridge). Run the codegen commands above after changing tables/Rust API; never hand-edit generated files.
- No CI or formatter config. `flutter analyze` is the only lint gate; run it before finishing.
- Doc filenames in `dev/` contain em dashes and spaces; quote paths in shell commands.
