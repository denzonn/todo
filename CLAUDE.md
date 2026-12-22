# TodoPlanner

Aplikasi todo + planner Android untuk pemakaian pribadi (satu pengguna, satu HP).
Offline, tanpa login, tanpa server. Rencana fitur dan progres: [docs/roadmap.md](docs/roadmap.md).

## Stack

- Flutter (Dart), target **Android saja** (bukan iOS/web)
- `sqflite`: penyimpanan lokal
- `flutter_local_notifications` + `timezone`: pengingat terjadwal di status bar
- `table_calendar`: tampilan kalender
- State: `setState` biasa. Jangan tambah Riverpod/Bloc/Provider kecuali benar-benar perlu.

Toolchain sudah terpasang di laptop: Flutter di `C:\src\flutter`, Android SDK di `%LOCALAPPDATA%\Android\Sdk`, JDK 17.

## Perintah

```sh
flutter pub get
flutter run                 # jalankan di HP via USB (adb)
flutter analyze
flutter test
flutter build apk --release # hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Struktur (rencana)

```
lib/
  main.dart           # app + bottom nav (Hari Ini / Kalender / Semua)
  task.dart           # model Task + toMap/fromMap
  db.dart             # sqflite: buka DB, CRUD
  notifications.dart  # init, jadwalkan, batalkan pengingat
  screens/
    today.dart
    calendar.dart
    all.dart
    task_form.dart    # tambah/edit
```

Tetap sedikit file. Jangan bikin layer repository/service/interface kalau hanya satu implementasi.

## Model data

Tabel `tasks`:

| kolom | tipe | catatan |
|---|---|---|
| id | INTEGER PK | juga dipakai sebagai ID notifikasi |
| title | TEXT NOT NULL | |
| note | TEXT | opsional |
| due_at | INTEGER | epoch ms, nullable (tugas tanpa tanggal) |
| priority | INTEGER | 0 rendah, 1 sedang, 2 tinggi |
| category | TEXT | mis. Kerja, Kuliah, Pribadi |
| remind_before_min | INTEGER | null = tanpa pengingat; 0, 10, 30, 60, 1440 |
| done | INTEGER | 0/1 |
| created_at | INTEGER | epoch ms |

Perubahan skema harus lewat `onUpgrade` dengan menaikkan versi DB. Jangan hapus data pengguna.

## Aturan notifikasi

- Simpan/edit tugas: batalkan notifikasi lama (`id`), lalu jadwalkan ulang jika `due_at` dan `remind_before_min` ada dan waktunya masih di masa depan.
- Tugas dicentang selesai atau dihapus: batalkan notifikasi.
- Pakai jadwal exact (`AndroidScheduleMode.exactAllowWhileIdle`) dan zona waktu lokal (`timezone` + `flutter_timezone`).
- AndroidManifest butuh: `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, plus receiver dari `flutter_local_notifications` agar jadwal bertahan setelah reboot.
- `flutter_local_notifications` butuh core library desugaring di `android/app/build.gradle(.kts)`.
- HP Xiaomi/Oppo/Vivo bisa menahan notifikasi karena penghemat baterai. Tampilkan petunjuk sekali di app.

## Konvensi

- Semua teks UI dalam Bahasa Indonesia.
- Format tanggal/jam lokal Indonesia (`intl`, locale `id_ID`, 24 jam).
- Pengguna berkomunikasi dalam Bahasa Indonesia. Balas dalam Bahasa Indonesia.
- Setiap logika non-trivial (mis. hitung waktu pengingat, filter "terlambat/hari ini") punya satu test kecil di `test/`.
