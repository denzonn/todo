# Roadmap TodoPlanner

Aplikasi todo + planner Android untuk dipakai sendiri. Data di HP, bisa offline, pengingat muncul di status bar.

## Fase 0: Persiapan
- [ ] `flutter create` project (package `com.todoplanner.app`, platform android)
- [ ] Tambah dependency: sqflite, path, flutter_local_notifications, timezone, flutter_timezone, table_calendar, intl
- [ ] Setup AndroidManifest (izin notifikasi, exact alarm, boot) + desugaring
- [ ] `flutter run` jalan di HP

## Fase 1: Data & Todo dasar
- [ ] Model `Task` + database sqflite (CRUD)
- [ ] Form tambah/edit tugas: judul, catatan, tanggal & jam, prioritas, kategori, pengingat
- [ ] Centang selesai, hapus (geser / tekan lama)

## Fase 2: Layar Hari Ini & Semua
- [ ] Bottom nav: Hari Ini / Kalender / Semua
- [ ] **Hari Ini**: bagian "Terlambat" + "Hari ini", urut jam lalu prioritas
- [ ] **Semua**: daftar semua tugas, filter kategori & status (belum/selesai)
- [ ] Warna prioritas (merah/kuning/hijau) dan label kategori

## Fase 3: Kalender
- [ ] Tampilan bulan/minggu dengan penanda tanggal yang ada tugas
- [ ] Tap tanggal → daftar tugas hari itu
- [ ] Tombol tambah dari kalender langsung terisi tanggal yang dipilih

## Fase 4: Notifikasi
- [ ] Minta izin notifikasi saat pertama buka
- [ ] Jadwalkan pengingat sesuai `due_at - remind_before_min`
- [ ] Batalkan/jadwal ulang saat tugas diedit, selesai, atau dihapus
- [ ] Tetap muncul setelah HP restart
- [ ] Tap notifikasi → buka aplikasi
- [ ] Petunjuk sekali tampil: kecualikan dari penghemat baterai (Xiaomi/Oppo/Vivo)

## Fase 5: Rilis pribadi
- [ ] `flutter build apk --release`
- [ ] Install APK ke HP, pakai beberapa hari, catat yang kurang

## Nanti (kalau ternyata dibutuhkan)
- Tugas berulang (harian/mingguan/bulanan)
- Subtask / checklist dalam tugas
- Mode gelap
- Statistik produktivitas
- Backup/ekspor data ke file
- Widget home screen

## Bukan tujuan
- Login, sinkronisasi, server
- iOS / web
- Rilis ke Play Store
