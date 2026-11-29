# Product Requirements Document (PRD) — Aplikasi Mobile "Harianku"

| Informasi Dokumen | Detail |
| :--- | :--- |
| **Nama Produk** | Harianku — Personal Finance & Daily Expense Tracker |
| **Platform & Framework** | Mobile App (Android & iOS) berbasis **Flutter (Dart)** |
| **Backend & Database** | **Supabase** (PostgreSQL Cloud, Supabase Auth, Row Level Security) |
| **Manajemen Skema DB** | **Supabase CLI** (`supabase/migrations/`) langsung dari VS Code |
| **Integrasi AI** | **Hybrid Quick-Entry** (Local Dart Regex Parser + Google Gemini API) |
| **Referensi UI/UX** | `DESIGN.md` & prototipe layar pada folder `stitch_harianku_finance_tracker_ui/` |

---

## 1. Ringkasan Produk & Tujuan (Product Overview)

**Harianku** adalah aplikasi mobile pencatatan keuangan pribadi berbasis **Flutter** yang menggabungkan kecepatan input berbasis AI dengan sinkronisasi data *cloud* melalui **Supabase**. Pengguna dapat masuk menggunakan akun mereka sehingga seluruh riwayat transaksi, arus kas (*cashflow*), dan anggaran bulanan tetap tersinkronisasi aman meskipun berpindah perangkat (*device*).

### Tujuan Utama
1. **Cross-Device Sync & Keamanan Data:** Menggunakan **Supabase Auth** dan **Row Level Security (RLS)** agar data setiap pengguna terisolasi dengan aman dan otomatis dimuat saat login di perangkat baru.
2. **Hemat Kuota AI dengan Hybrid Quick-Entry:** Menggunakan *parser* lokal berbasis Regex di Dart untuk input kalimat sederhana (0 token/offline-ready) dan **Google Gemini API** untuk kalimat kompleks/multi-transaksi, sembari mempertahankan formulir input manual.
3. **Sinkronisasi Skema Database & Model Dart:** Mengelola struktur tabel PostgreSQL langsung dari folder proyek Flutter via **Supabase CLI** sehingga kolom database dan model Dart selalu konsisten.

---

## 2. Arsitektur Teknis & Tech Stack Flutter

* **Framework Mobile:** Flutter SDK (Dart) untuk target Android & iOS
* **Backend & Auth SDK:** `supabase_flutter` (Autentikasi, CRUD PostgREST, dan penyimpanan token sesi otomatis di perangkat mobile)
* **AI & Parsing:**
  * *Layer 1 (Lokal):* Custom Dart Regex & Keyword Parser (`LocalRegexParserService`)
  * *Layer 2 (Cloud AI):* Google Gemini API (`gemini-2.5-flash` / `gemini-2.5-flash-lite`) via `google_generative_ai` atau `http` dengan *Structured JSON Output*
* **Environment Variables:** `flutter_dotenv` (memuat `.env` yang didaftarkan di `pubspec.yaml` dan dikecualikan di `.gitignore`)
* **State Management:** `provider` atau `flutter_riverpod`
* **UI & Visualisasi:** `fl_chart` (grafik Cashflow), `intl` (format mata uang `Rp` dan lokalisasi tanggal `id_ID`)

### Struktur Folder Proyek Flutter & Supabase

```text
harianku_app/
├── .env                              # Kredensial SUPABASE_URL, SUPABASE_ANON_KEY, GEMINI_API_KEY
├── pubspec.yaml                      # Registrasi dependencies & asset .env
├── supabase/
│   └── migrations/
│       └── 20261129000000_init_harianku_schema.sql  # Single source of truth skema DB
└── lib/
    ├── main.dart                     # Init dotenv, Supabase, dan AuthGate
    ├── core/
    │   ├── constants/                # Warna, tipografi, kategori default (sesuai DESIGN.md)
    │   └── utils/                    # Currency formatter (Rp) & Date formatter
    ├── models/                       # ProfileModel, TransactionModel, BudgetModel
    ├── services/
    │   ├── supabase_service.dart     # Operasi Auth & CRUD ke tabel Supabase
    │   ├── local_regex_parser.dart   # Parser kalimat sederhana (tanpa token AI)
    │   └── gemini_ai_service.dart    # Parser kalimat kompleks via Gemini API
    ├── providers/
    │   ├── auth_provider.dart        # State sesi user & profil
    │   └── finance_provider.dart     # State transaksi, saldo, cashflow, dan budget
    ├── screens/
    │   ├── auth/                     # Layar Login & Register
    │   ├── beranda/                  # Dashboard utama (beranda_harianku)
    │   ├── riwayat/                  # Riwayat transaksi (riwayat_transaksi_harianku)
    │   ├── catat_transaksi/          # Form input manual (catat_transaksi_harianku)
    │   ├── cashflow/                 # Analisis grafik (cashflow_harianku)
    │   └── budget/                   # Pengaturan budget (budget_saya_harianku)
    └── widgets/                      # Bottom nav bar, AI Quick-Entry sheet, summary cards
```

---

## 3. Skema Database Supabase & Migrasi via VS Code

Seluruh tabel dibuat menggunakan file migrasi SQL di folder `supabase/migrations/` dan diterapkan ke Supabase Cloud menggunakan perintah `supabase db push` dari terminal VS Code.

### 3.1. File Migrasi Awal (`init_harianku_schema.sql`)

```sql
-- 1. Tabel Profil Pengguna (untuk sapaan nama di Dashboard lintas perangkat)
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. Tabel Transaksi (Pemasukan & Pengeluaran)
CREATE TABLE public.transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  amount BIGINT NOT NULL CHECK (amount > 0),
  type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
  category TEXT NOT NULL,
  note TEXT,
  input_source TEXT NOT NULL DEFAULT 'manual' CHECK (input_source IN ('manual', 'regex', 'ai')),
  transaction_date TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_transactions_user_date
ON public.transactions (user_id, transaction_date DESC);

-- 3. Tabel Total Budget Bulanan
CREATE TABLE public.budgets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  month INT NOT NULL CHECK (month BETWEEN 1 AND 12),
  year INT NOT NULL CHECK (year >= 2024),
  total_limit BIGINT NOT NULL DEFAULT 0 CHECK (total_limit >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, month, year)
);

-- 4. Aktifkan Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.budgets ENABLE ROW LEVEL SECURITY;

-- 5. Kebijakan Keamanan (Policy) berbasis auth.uid()
CREATE POLICY "User mengelola profilnya sendiri"
ON public.profiles FOR ALL
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

CREATE POLICY "User mengelola transaksinya sendiri"
ON public.transactions FOR ALL
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "User mengelola budgetnya sendiri"
ON public.budgets FOR ALL
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);
```

> **Catatan Kalkulasi Budget:** Total anggaran terpakai dihitung secara dinamis dari agregasi transaksi bertipe `'expense'` pada bulan dan tahun berjalan, sehingga nilai sisa anggaran selalu akurat saat pengguna menambah, mengubah, atau menghapus transaksi.

---

## 4. Spesifikasi Fungsional & User Stories

### 4.1. Modul 0: Autentikasi & Sinkronisasi Lintas Perangkat (`AuthGate`)
* **Login & Register:** Pengguna masuk atau mendaftar menggunakan **Email & Password** (dengan opsi pengisian *Nama Lengkap* saat registrasi yang disimpan ke tabel `profiles`).
* **Persistent Session:** `supabase_flutter` otomatis menyimpan sesi login di penyimpanan aman perangkat mobile, sehingga pengguna tidak perlu login ulang setiap membuka aplikasi.
* **Cross-Device Restore:** Saat pengguna login di perangkat baru, `FinanceProvider` otomatis menarik seluruh data `transactions` dan `budgets` milik `user_id` tersebut dari Supabase.
* **Logout:** Tersedia tombol keluar akun di area profil/pengaturan untuk mengakhiri sesi di perangkat.

### 4.2. Modul 1: Dashboard / Beranda (`beranda_harianku`)
* **Header Sapaan & Saldo Bersih:** Menampilkan nama pengguna dari `profiles` serta Saldo Bersih keseluruhan:
  $$\text{Saldo Bersih} = \sum \text{Pemasukan} - \sum \text{Pengeluaran}$$
* **Kartu Ringkasan Bulan Berjalan:** Menampilkan total Pemasukan (Emerald Green `#10B981`) dan total Pengeluaran (Coral Red `#EF4444`).
* **AI Quick-Entry Shortcut Bar:** Bilah input cepat di halaman Beranda (*"Ceritakan transaksimu hari ini..."*) untuk membuka *Modal Bottom Sheet* pencatatan cerdas.
* **Kartu Ringkasan Total Budget:** Menampilkan progres pemakaian anggaran bulan berjalan beserta pintasan menuju layar Budget.
* **Transaksi Terbaru:** Menampilkan 5 transaksi terakhir dari Supabase dengan label sumber input (`manual`, `regex`, atau `ai`) dan tombol *"Lihat Semua"* ke layar Riwayat.

### 4.3. Modul 2: Hybrid Quick-Entry (Local Regex + Gemini AI)
Dirancang untuk mempercepat pencatatan sekaligus menghemat kuota token Gemini API:
1. **Input Pengguna:** Pengguna mengetik kalimat di *Bottom Sheet* (misal: *"kopi kenangan 25rb"* atau kalimat majemuk *"beli makan siang 35rb, isi bensin 50rb, dan dapet transferan freelance 500rb"*).
2. **Tahap 1 — Local Regex Parser (Dart):**
   * Sistem terlebih dahulu memeriksa apakah kalimat mengikuti pola sederhana satu transaksi (`<kata kunci/judul> + <nominal rb/k/jt>`).
   * Jika cocok dengan tingkat keyakinan tinggi, sistem langsung menghasilkan objek transaksi dengan `input_source = 'regex'` **tanpa memanggil API Gemini** (0 token & tetap jalan saat sinyal seluler lemah).
3. **Tahap 2 — Fallback ke Google Gemini API:**
   * Jika kalimat mengandung lebih dari satu transaksi, bahasa percakapan panjang, atau tidak dikenali Regex, aplikasi mengirim teks ke **Gemini API** dengan *Structured JSON Output* (`input_source = 'ai'`).
   * Tombol kirim dikunci (`isLoading = true`) selama proses API berlangsung untuk mencegah klik ganda dan menjaga batas *Requests Per Minute* (RPM).
4. **Tahap 3 — Kartu Pratinjau & Simpan ke Supabase:**
   * Menampilkan daftar transaksi hasil ekstraksi agar pengguna bisa memverifikasi judul, nominal, tipe, dan kategori sebelum menekan **Simpan Semua** ke tabel `transactions` Supabase.

### 4.4. Modul 3: Pencatatan Transaksi Manual (`catat_transaksi_harianku`)
Tetap tersedia penuh melalui tombol tengah **FAB (`+`)** pada *Bottom Navigation Bar*:
* *Segmented Toggle* untuk memilih **Pengeluaran** (`expense`) atau **Pemasukan** (`income`).
* Input nominal besar berformat Rupiah (`Rp`), grid pemilih kategori (4 kolom), pemilih tanggal (*Date Picker*), dan catatan opsional.
* Menyimpan data ke Supabase dengan `input_source = 'manual'`.

### 4.5. Modul 4: Riwayat Transaksi (`riwayat_transaksi_harianku`)
* Pengelompokan transaksi secara kronologis (*Hari Ini*, *Kemarin*, dan tanggal lengkap).
* *Search Bar* untuk pencarian judul/catatan serta *Filter Chips* berdasarkan tipe (`Semua`, `Pemasukan`, `Pengeluaran`), kategori, dan bulan.
* Dukungan **Edit** dan **Hapus** transaksi yang langsung memperbarui data di Supabase serta merefresh saldo dan progres budget.

### 4.6. Modul 5: Cashflow & Analisis (`cashflow_harianku`)
* Segmented filter rentang waktu: **Harian**, **Mingguan**, dan **Bulanan**.
* Visualisasi grafik perbandingan Pemasukan vs Pengeluaran menggunakan `fl_chart`.
* Rincian peringkat kategori pengeluaran terbesar lengkap dengan nominal, persentase, dan *progress bar*.

### 4.7. Modul 6: Manajemen Total Budget (`budget_saya_harianku`)
* Pengaturan batas maksimal anggaran bulanan (`total_limit`) yang disimpan ke tabel `budgets` menggunakan operasi `upsert` (`onConflict: 'user_id,month,year'`).
* Perhitungan otomatis sisa anggaran dan persentase pemakaian bulan berjalan.
* Indikator warna dinamis sesuai `DESIGN.md`:
  * **Aman (Hijau `#10B981`):** Pemakaian $< 75\%$
  * **Waspada (Amber `#F59E0B`):** Pemakaian $75\% - 95\%$
  * **Kritis / Over Budget (Merah `#EF4444`):** Pemakaian $> 95\%$

---

## 5. Kontrak Keamanan & Integrasi API di Flutter

1. **Konfigurasi `.env` pada Mobile App:**
   * File `.env` berisi `SUPABASE_URL`, `SUPABASE_ANON_KEY`, dan `GEMINI_API_KEY`.
   * Wajib ditambahkan ke `.gitignore` agar kredensial tidak bocor ke repository.
   * Wajib didaftarkan pada bagian `assets:` di `pubspec.yaml` (`- .env`) agar dapat dibaca oleh `flutter_dotenv` saat aplikasi dijalankan di Android/iOS.
2. **Skema JSON Output Gemini API:**
   ```json
   {
     "transactions": [
       {
         "title": "Nasi Padang",
         "amount": 30000,
         "type": "expense",
         "category": "Makanan & Minuman",
         "transaction_date": "2026-11-29T12:30:00Z",
         "note": "Makan siang"
       }
     ]
   }
   ```
3. **Penanganan Koneksi Mobile:**
   * Tampilkan indikator pemuatan (*loading spinner / shimmer*) saat mengambil data awal dari Supabase.
   * Jika perangkat sedang *offline* saat pengguna mencoba fitur AI kompleks atau simpan data, tampilkan *Snackbar* informatif yang ramah pengguna.

---

## 6. Panduan Eksekusi Bertahap untuk AI Agent di VS Code

1. **Setup Proyek Flutter & Dependensi:** Tambahkan `supabase_flutter`, `flutter_dotenv`, `provider` (atau `flutter_riverpod`), `fl_chart`, `intl`, dan `google_generative_ai` ke `pubspec.yaml`, serta daftarkan `.env` pada `assets:`.
2. **Migrasi Database Supabase:** Buat file migrasi baru dengan `supabase migration new init_harianku_schema`, isi dengan skema SQL pada Bagian 3, lalu jalankan `supabase db push` dari terminal VS Code.
3. **Implementasi Tema & Model Dart:** Terapkan palet warna dan tipografi dari `DESIGN.md`, lalu buat model Dart (`ProfileModel`, `TransactionModel`, `BudgetModel`) yang kolom `fromJson`/`toJson`-nya sinkron persis dengan file migrasi SQL.
4. **Bangun Layanan Hybrid Parser & Supabase Service:** Implementasikan `LocalRegexParserService`, `GeminiAiService`, dan `SupabaseService`.
5. **Bangun Autentikasi & State Management:** Implementasikan `AuthGate`, layar Login/Register, serta `FinanceProvider`.
6. **Implementasi 5 Layar Utama:** Bangun layar Beranda (lengkap dengan *Hybrid AI Quick-Entry Bottom Sheet*), Riwayat, Catat Transaksi Manual, Cashflow, dan Budget Saya sesuai desain UI.