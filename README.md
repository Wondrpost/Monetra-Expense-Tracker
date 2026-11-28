# Monetra (v1.0.0)

**Monetra** adalah aplikasi mobile pencatat keuangan pribadi (*expense tracker*) berbasis arsitektur *3-tier* dengan antarmuka **Dynamic Sky** (tema Langit Siang & Malam). Aplikasi ini dirancang untuk membantu pengguna mencatat pemasukan dan pengeluaran harian, memantau batas *budget* bulanan, serta melihat ringkasan statistik keuangan dengan isolasi data per akun pengguna.

> **Status Rilis:** `Version 1.0.0` (MVP Release)

---

## Tampilan Aplikasi

| Langit Malam | Langit Siang |
| :---: | :---: |
| <img src="docs/screenshots/home-night.png" width="280" alt="Home Screen dengan tema Langit Malam"> | <img src="docs/screenshots/home-day.png" width="280" alt="Home Screen dengan tema Langit Siang"> |

*Home Screen: kartu saldo, budget bulanan, pencarian dan filter, serta riwayat transaksi. Tombol bulan/matahari di kanan atas mengganti tema.*

---

## Fitur Utama (v1.0)

- **Autentikasi & Isolasi Akun:** Registrasi dan login pengguna berbasis JWT (*JSON Web Token*) dengan *hashing password* (`bcrypt`), memastikan setiap akun hanya dapat mengakses data transaksi dan *budget* miliknya sendiri.
- **Pencatatan Transaksi & Filter:** Tambah dan hapus transaksi, cari riwayat berdasarkan catatan, serta filter cepat Semua / Pemasukan / Pengeluaran.
- **Monitoring Budget Bulanan:** Pengaturan batas pengeluaran bulanan lengkap dengan *progress bar* yang berubah warna (hijau → kuning → merah) saat pengeluaran mendekati atau melewati batas.
- **Visualisasi Statistik:** Grafik pengeluaran per hari dalam seminggu, filter periode (Minggu / Bulan / Semua), dan daftar *Top Spending* per kategori.
- **Dynamic Day/Night Sky Theme:** Pergantian tema visual langit siang dan langit malam yang responsif di seluruh layar aplikasi.
- **One-Click Demo Data:** Fitur pengisian data contoh otomatis untuk mempermudah pengujian dan demonstrasi aplikasi.

---

## Tech Stack

| Layer | Teknologi | Keterangan |
| :--- | :--- | :--- |
| **Mobile Frontend** | Flutter (Dart) | Antarmuka aplikasi Android & Web dengan `CustomPainter` |
| **State Management** | Flutter Riverpod | Pengelolaan *state* reaktif untuk autentikasi, tema, dan data transaksi |
| **HTTP & Storage** | Dio, Shared Preferences | Komunikasi REST API dengan *interceptor* token JWT & penyimpanan sesi lokal |
| **Visualisasi & Format** | FL Chart, Intl | Grafik statistik pengeluaran dan pemformatan mata uang Rupiah (`Rp`) |
| **Backend API** | Python, FastAPI, Uvicorn | Layanan REST API lengkap dengan dokumentasi interaktif (`/docs`) |
| **ORM & Validasi** | SQLAlchemy, Pydantic | Pemetaan relasional database (*Code-First*) dan validasi skema JSON |
| **Keamanan** | PyJWT, Passlib (`bcrypt`) | Pembuatan token autentikasi dan *hashing password* |
| **Database & Infra** | PostgreSQL, Docker | Penyimpanan data relasional persisten di dalam container terisolasi |

---

## Struktur Direktori

```text
monetra/
├── backend/                # REST API FastAPI, model SQLAlchemy, skema Pydantic, & router
├── mobile/                 # Aplikasi Flutter (screens, providers, services, widgets)
└── docker-compose.yml      # Konfigurasi container database PostgreSQL
```

---

## Menjalankan Secara Lokal

### Prasyarat

- Docker Desktop
- Python 3.11+
- Flutter SDK 3.x, beserta Android Emulator atau Google Chrome

### 1. Konfigurasi Environment

```bash
cp .env.example .env        # Windows: copy .env.example .env
```

Isi `JWT_SECRET_KEY` di `.env` (wajib, minimal 32 karakter). API menolak berjalan tanpa nilai ini. Buat nilai acak dengan:

```bash
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

Ganti juga `change_me` pada `POSTGRES_PASSWORD` dan `DATABASE_URL` dengan password yang sama.

### 2. Database

```bash
docker compose up -d
```

### 3. Backend

```bash
cd backend
python -m venv .venv
.venv\Scripts\activate          # Windows
# source .venv/bin/activate     # macOS/Linux
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Tabel dibuat otomatis dan kategori dasar diisi saat startup. Dokumentasi API: http://localhost:8000/docs

### 4. Mobile

```bash
cd mobile
flutter pub get
flutter run -d android          # Android Emulator -> http://10.0.2.2:8000
flutter run -d chrome           # Web/Chrome       -> http://localhost:8000
```

Base URL dipilih otomatis sesuai platform (`lib/services/api_config.dart`). Saat pertama dibuka, aplikasi menampilkan halaman login. Daftarkan akun, lalu tekan **Isi Data Demo** untuk mengisi contoh transaksi.

---

## API Endpoints

🔒 = memerlukan header `Authorization: Bearer <access_token>`. Data dibatasi per pengguna; transaksi milik akun lain menghasilkan `404`.

| Method | Path | Keterangan |
| :--- | :--- | :--- |
| GET | `/health` | Health check |
| POST | `/auth/register` | Registrasi (`name`, `email`, `password` min. 8 karakter). `400` jika email sudah terdaftar |
| POST | `/auth/login` | Login (`email`, `password`). `401` jika salah |
| GET | `/auth/me` 🔒 | Profil pengguna yang sedang login |
| GET | `/categories` | Daftar kategori (berlaku untuk semua pengguna) |
| POST | `/transactions` 🔒 | Tambah transaksi |
| GET | `/transactions` 🔒 | Daftar transaksi. Query opsional: `search` (catatan, ILIKE), `type` (`INCOME`/`EXPENSE`), `month` (`YYYY-MM`) |
| DELETE | `/transactions/{id}` 🔒 | Hapus transaksi |
| GET | `/transactions/summary` 🔒 | Ringkasan pemasukan, pengeluaran, dan saldo |
| GET | `/budget` 🔒 | Pemakaian budget bulan berjalan (default Rp 3.000.000) |
| PUT | `/budget` 🔒 | Ubah batas budget bulanan |
| POST | `/seed-demo` 🔒 | Isi 10 contoh transaksi jika akun belum punya transaksi |

Register dan login mengembalikan `access_token` beserta data `user` (`id`, `name`, `email`). Untuk mencoba endpoint 🔒 di Swagger (`/docs`), jalankan `/auth/login`, salin `access_token`, klik **Authorize**, lalu tempel token tersebut.

---

## Pengujian

```bash
cd mobile
flutter test
```

Tes widget dan unit mencakup pengarahan awal ke Login/Home, validasi form, login dan registrasi, logout, *interceptor* JWT (header `Bearer` dan logout otomatis saat `401`), serta dialog edit budget. Tes tidak memerlukan backend yang berjalan.
