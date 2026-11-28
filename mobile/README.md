# Monetra Mobile

Aplikasi Flutter untuk **Monetra Expense Tracker**.

Panduan instalasi, cara menjalankan, dan daftar endpoint API ada di [README utama](../README.md).

## Struktur `lib/`

```text
lib/
├── models/      # Model data (transaksi, kategori, budget, sesi)
├── providers/   # State Riverpod (auth, data transaksi, filter)
├── screens/     # Login, Register, Home, Add Transaction, Statistics
├── services/    # Klien API (Dio), interceptor JWT, penyimpanan sesi
├── theme/       # Tema Dynamic Sky (siang & malam)
└── widgets/     # Komponen UI yang dipakai ulang
```

## Menjalankan

```bash
flutter pub get
flutter run -d android   # Android Emulator
flutter run -d chrome    # Web
flutter test
```
