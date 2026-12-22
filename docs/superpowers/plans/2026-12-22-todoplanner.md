# TodoPlanner Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Aplikasi Flutter Android todo + planner offline dengan pengingat di status bar (Fase 0–5 di roadmap).

**Architecture:** Satu app Flutter, `setState` saja. `task.dart` = model + logika murni (teruji), `db.dart` = sqflite statis, `notifications.dart` = penjadwalan lokal. Tiga tab (Hari Ini / Kalender / Semua) masing-masing memuat `Db.all()` lalu memfilter di memori.

**Tech Stack:** Flutter (Dart), sqflite, flutter_local_notifications, timezone, flutter_timezone, table_calendar, intl. Dev: sqflite_common_ffi (test DB).

**Spec:** [CLAUDE.md](../../../CLAUDE.md), [docs/roadmap.md](../../roadmap.md)

## Global Constraints

- Target Android saja. Jangan aktifkan iOS/web/desktop (`flutter create --platforms android`).
- Semua teks UI Bahasa Indonesia. Tanggal via `intl` locale `id_ID`, jam 24 jam.
- State hanya `setState`. Tanpa Riverpod/Bloc/Provider, tanpa layer repository/service.
- Skema tabel `tasks` persis seperti di CLAUDE.md. `id` task = ID notifikasi.
- Prioritas: 0 rendah (hijau), 1 sedang (kuning), 2 tinggi (merah). Pilihan pengingat (menit): null, 0, 10, 30, 60, 1440.
- Kategori default: `Kerja`, `Kuliah`, `Pribadi` (boleh kosong).
- Git lokal saja: commit per task di branch `feat/todoplanner`, jangan push. Pesan commit diakhiri `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Verifikasi tiap task: `flutter analyze` tanpa error, `flutter test` hijau.

## Review Focus

1. Tugas tanpa tanggal: muncul di Semua, tidak di Hari Ini/Kalender, tanpa notifikasi, tidak crash. (Test di Task 2)
2. Waktu pengingat sudah lewat saat disimpan: tidak dijadwalkan, tidak crash. (Test di Task 6)
3. Edit jam tugas: notifikasi lama dibatalkan, tidak dobel. (Task 6: `sync` selalu cancel dulu)
4. Judul kosong / spasi saja: form menolak simpan. (Task 3, validator)
5. Batas hari 23:59 / 00:00 dan zona waktu lokal: tugas masuk hari yang benar. (Test di Task 2)

---

### Task 1: Fase 0 — Scaffold project

**Files:**
- Create (via CLI): project Flutter di root `d:\laragon\www\TodoPlanner`
- Modify: `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `android/app/build.gradle(.kts)`, `lib/main.dart`
- Test: `test/widget_test.dart` (ganti isi default)

**Interfaces:**
- Produces: `lib/main.dart` dengan `void main()` dan `class TodoApp extends StatelessWidget`; `HomeShell` (StatefulWidget) dengan `BottomNavigationBar` 3 item: `Hari Ini`, `Kalender`, `Semua`, body sementara `Center(Text(<nama tab>))`.

- [ ] **Step 1:** `flutter create --org com.todoplanner --project-name todoplanner --platforms android .` (jangan timpa `CLAUDE.md` / `docs/`).
- [ ] **Step 2:** `flutter pub add sqflite path flutter_local_notifications timezone flutter_timezone table_calendar intl` dan `flutter pub add --dev sqflite_common_ffi`.
- [ ] **Step 3:** AndroidManifest: izin `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`; receiver `ScheduledNotificationReceiver` dan `ScheduledNotificationBootReceiver` (action BOOT_COMPLETED, MY_PACKAGE_REPLACED, QUICKBOOT_POWERON) sesuai README flutter_local_notifications versi terpasang. Label app: `TodoPlanner`.
- [ ] **Step 4:** Gradle: aktifkan `isCoreLibraryDesugaringEnabled = true` + dependency `coreLibraryDesugaring` versi sesuai README plugin; naikkan `minSdk`/`compileSdk` jika plugin mensyaratkan.
- [ ] **Step 5:** Tulis test `HomeShell menampilkan 3 tab`: pump `TodoApp`, expect `find.text('Hari Ini')`, `find.text('Kalender')`, `find.text('Semua')` masing-masing `findsWidgets`. Implement `main.dart`. Inisialisasi `initializeDateFormatting('id_ID')` di `main()`.
- [ ] **Step 6:** Run `flutter analyze` (0 error), `flutter test` (PASS), `flutter build apk --debug` (BUILD SUCCESSFUL).

### Task 2: Fase 1 — Model, logika murni, database

**Files:**
- Create: `lib/task.dart`, `lib/db.dart`
- Test: `test/task_test.dart`, `test/db_test.dart`

**Interfaces:**
- Produces (`lib/task.dart`):
  - `class Task { int? id; String title; String? note; DateTime? dueAt; int priority; String? category; int? remindBeforeMin; bool done; DateTime createdAt; }` — konstruktor bernama, `priority` default 1, `done` default false, `createdAt` default `DateTime.now()`.
  - `Map<String, Object?> toMap()` (kolom snake_case persis skema, DateTime → epoch ms, bool → 0/1, `id` hanya jika non-null), `factory Task.fromMap(Map<String, Object?> m)`, `Task copyWith({...semua field})`.
  - `const kCategories = ['Kerja', 'Kuliah', 'Pribadi'];`
  - `const kReminderOptions = <int?>[null, 0, 10, 30, 60, 1440];` + `String reminderLabel(int? min)` → `'Tanpa pengingat'`, `'Tepat waktu'`, `'10 menit sebelum'`, `'30 menit sebelum'`, `'1 jam sebelum'`, `'1 hari sebelum'`.
  - `DateTime? reminderTime(Task t)` → `dueAt - remindBeforeMin menit`, null jika salah satu null.
  - `bool isSameDay(DateTime a, DateTime b)`.
  - `({List<Task> overdue, List<Task> today}) splitToday(List<Task> tasks, DateTime now)` — overdue: `!done && dueAt != null && dueAt < awal hari now`; today: `dueAt` di tanggal yang sama dengan `now` (selesai maupun belum).
  - `List<Task> sortTasks(List<Task> tasks)` — belum selesai dulu, lalu `dueAt` naik (null paling akhir), lalu `priority` turun. Return list baru.
- Produces (`lib/db.dart`): `class Db { static Future<void> init({String? path}); static Future<int> insert(Task t); static Future<void> update(Task t); static Future<void> delete(int id); static Future<List<Task>> all(); }` — DB versi 1, nama file `todoplanner.db`; `path` dipakai test (`inMemoryDatabasePath`). `// ponytail: all() + filter di memori, tambah query per tanggal kalau data ribuan.`

- [ ] **Step 1:** Tulis `test/task_test.dart`:
  - `toMap/fromMap round-trip` (semua field terisi, dan versi dengan dueAt/note/category/remindBeforeMin null) → field sama.
  - `reminderTime`: due 2026-12-22 14:00, remind 30 → 13:30; remind null → null; due null → null.
  - `splitToday` dengan now = 2026-12-22 10:00: task due 2026-12-21 23:59 belum selesai → overdue; due 2026-12-21 23:59 selesai → tidak di mana pun; due 2026-12-22 00:00 → today; due 2026-12-22 23:59 → today; due 2026-12-23 00:00 → tidak di mana pun; dueAt null → tidak di mana pun.
  - `sortTasks`: [selesai p2 08:00, belum p0 09:00, belum p2 09:00, belum tanpa tanggal] → urutan [belum p2 09:00, belum p0 09:00, belum tanpa tanggal, selesai].
- [ ] **Step 2:** Run `flutter test test/task_test.dart` → FAIL (belum ada).
- [ ] **Step 3:** Implement `lib/task.dart`.
- [ ] **Step 4:** Tulis `test/db_test.dart` dengan `sqfliteFfiInit(); databaseFactory = databaseFactoryFfi;` lalu `Db.init(path: inMemoryDatabasePath)`: insert → all berisi 1 dengan id; update judul → terbaca; delete → kosong. Jika sqlite3 tidak bisa dimuat di Windows, laporkan sebagai DONE_WITH_CONCERNS dan beri `skip:` dengan alasan, jangan memalsukan hasil.
- [ ] **Step 5:** Implement `lib/db.dart`. Run `flutter test` → PASS, `flutter analyze` → 0 error.

### Task 3: Fase 1+2 — Form tugas, TaskTile, layar Semua

**Files:**
- Create: `lib/screens/task_form.dart`, `lib/screens/all.dart`, `lib/widgets.dart`
- Modify: `lib/main.dart` (tab Semua → `AllScreen`), `lib/db.dart` main: panggil `Db.init()` sebelum `runApp`
- Test: `test/task_form_test.dart`

**Interfaces:**
- Consumes: Task 2 semuanya.
- Produces:
  - `class TaskFormScreen extends StatefulWidget { const TaskFormScreen({super.key, this.task, this.initialDate}); }` — `Navigator.pop(context, true)` jika tersimpan/terhapus. Field: Judul (wajib, trim tidak kosong → `'Judul wajib diisi'`), Catatan, tanggal (`showDatePicker`) + jam (`showTimePicker`, opsional, default 09:00 jika hanya tanggal), tombol hapus tanggal, Prioritas (SegmentedButton Rendah/Sedang/Tinggi), Kategori (Dropdown dari `kCategories` + kosong), Pengingat (Dropdown `kReminderOptions`, nonaktif jika tanpa tanggal). AppBar: `Tugas Baru` / `Edit Tugas`; tombol hapus di mode edit dengan konfirmasi.
  - `lib/widgets.dart`: `Color priorityColor(int p)`; `class TaskTile extends StatelessWidget { const TaskTile({super.key, required this.task, required this.onChanged}); }` — checkbox toggle done (`Db.update`), judul dicoret jika selesai, subtitle tanggal/jam `id_ID` + chip kategori, garis/titik warna prioritas, tap → buka `TaskFormScreen(task:)`, `Dismissible` geser → `Db.delete` + SnackBar. Panggil `onChanged()` setelah setiap perubahan.
  - `class AllScreen extends StatefulWidget` — muat `Db.all()`, `sortTasks`, filter chip kategori (Semua + `kCategories`) dan toggle `Tampilkan selesai`; empty state `'Belum ada tugas'`.
  - FAB `+` di `HomeShell` membuka `TaskFormScreen()` lalu reload tab aktif (cara: ganti `Key` body).

- [ ] **Step 1:** Tulis test `form menolak judul kosong`: pump `MaterialApp(home: TaskFormScreen())`, tap tombol `Simpan` → `find.text('Judul wajib diisi')` findsOneWidget.
- [ ] **Step 2:** Run → FAIL. Implement. Run `flutter test` + `flutter analyze` → PASS / 0 error.

### Task 4: Fase 2 — Layar Hari Ini

**Files:**
- Create: `lib/screens/today.dart`
- Modify: `lib/main.dart` (tab Hari Ini → `TodayScreen`)

**Interfaces:**
- Consumes: `splitToday`, `sortTasks`, `TaskTile`, `Db.all`.
- Produces: `class TodayScreen extends StatefulWidget` — header tanggal hari ini (`EEEE, d MMMM` id_ID), seksi `Terlambat (n)` (merah, disembunyikan jika 0) dan `Hari ini (n)`, empty state `'Tidak ada tugas hari ini 🎉'`.

- [ ] **Step 1:** Implement (logika sudah teruji di Task 2). Run `flutter test` + `flutter analyze` → PASS / 0 error.

### Task 5: Fase 3 — Kalender

**Files:**
- Create: `lib/screens/calendar.dart`
- Modify: `lib/main.dart` (tab Kalender → `CalendarScreen`)

**Interfaces:**
- Consumes: `isSameDay` (task.dart), `sortTasks`, `TaskTile`, `TaskFormScreen(initialDate:)`.
- Produces: `class CalendarScreen extends StatefulWidget` — `TableCalendar` locale `id_ID`, format bulan/minggu bisa diganti, `eventLoader` = task dengan `dueAt` di hari itu (penanda titik), hari terpilih default hari ini, daftar `TaskTile` hari terpilih di bawahnya. FAB global di `HomeShell` saat tab Kalender aktif membuka `TaskFormScreen(initialDate: hariTerpilih)` — cara termudah: `CalendarScreen` punya FAB sendiri dan `HomeShell` tidak menampilkan FAB global di tab ini.

- [ ] **Step 1:** Implement. Pastikan `TableCalendar` memakai `isSameDay` milik table_calendar atau milik kita tanpa konflik import (`hide`).
- [ ] **Step 2:** Run `flutter test` + `flutter analyze` → PASS / 0 error.

### Task 6: Fase 4 — Notifikasi

**Files:**
- Create: `lib/notifications.dart`
- Modify: `lib/db.dart` (hook), `lib/main.dart` (init + izin + petunjuk baterai)
- Test: `test/notifications_test.dart`

**Interfaces:**
- Consumes: `reminderTime`.
- Produces:
  - `DateTime? scheduleAt(Task t, DateTime now)` — pure: null jika `t.id == null || t.done || reminderTime(t) == null || !reminderTime(t)!.isAfter(now)`, selain itu `reminderTime(t)`.
  - `class Notif { static Future<void> init(); static Future<void> requestPermissions(); static Future<void> sync(Task t); static Future<void> cancel(int id); }` — `init` set `tz` lokal via `flutter_timezone`, channel `pengingat` / `Pengingat Tugas` importance high. Jika `init` belum dipanggil (mis. di test), `sync`/`cancel` no-op. `sync` = `cancel(t.id)` lalu `zonedSchedule` bila `scheduleAt(...) != null`, mode `AndroidScheduleMode.exactAllowWhileIdle`; judul notif = judul tugas, isi = `'Jatuh tempo <HH:mm>'` (+ catatan jika ada).
  - Hook di `Db`: setelah `insert` (dengan id baru), `update` → `Notif.sync`; `delete` → `Notif.cancel`. Ini satu-satunya tempat pemanggilan.
  - `main.dart`: `Notif.init()` sebelum `runApp`; setelah frame pertama `Notif.requestPermissions()` (notifikasi + exact alarm). Petunjuk baterai: dialog sekali (flag di tabel `meta` sederhana atau `SharedPreferences` — pakai file flag kecil via `path_provider`? Pilih: tambah tabel tidak perlu; gunakan `sqflite` `PRAGMA user_version` tidak cocok → **pakai `shared_preferences`** (`flutter pub add shared_preferences`)), teks: `'Agar pengingat tidak telat, matikan penghemat baterai untuk TodoPlanner (Setelan → Aplikasi → TodoPlanner → Baterai → Tanpa batasan).'`
  - Tap notifikasi cukup membuka app (default perilaku); tanpa navigasi khusus.

- [ ] **Step 1:** Tulis test `scheduleAt`: now 2026-12-22 10:00; due 14:00 remind 30 id 1 → 13:30; due 10:10 remind 30 → null (sudah lewat); done → null; id null → null; remind null → null.
- [ ] **Step 2:** Run → FAIL. Implement. Run `flutter test` (termasuk db_test tetap hijau karena Notif no-op) + `flutter analyze` → PASS / 0 error, `flutter build apk --debug` sukses.

### Task 7: Fase 5 — Build rilis + roadmap

**Files:**
- Modify: `docs/roadmap.md` (centang item yang selesai), `android/app/build.gradle(.kts)` jika perlu
- Output: `build/app/outputs/flutter-apk/app-release.apk`

- [ ] **Step 1:** `flutter build apk --release` (pakai debug signing bawaan template — cukup untuk pemakaian pribadi). Expected: file APK ada.
- [ ] **Step 2:** `adb devices`; jika ada HP terhubung, `adb install -r build/app/outputs/flutter-apk/app-release.apk`. Jika tidak ada, lewati dan laporkan.
- [ ] **Step 3:** Centang roadmap Fase 0–5 sesuai yang benar-benar selesai; item "Install APK ke HP, pakai beberapa hari" tetap terbuka kecuali terinstal.
