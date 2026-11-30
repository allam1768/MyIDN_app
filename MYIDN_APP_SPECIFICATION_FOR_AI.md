# 📱 MyIDN Mobile — Comprehensive System Specification & UI/UX Design System
> **Version:** 1.0.10+11  
> **Platform:** Flutter (Android & iOS) — Target SDK: Android 16 (API 36) / SDK ^3.11.4  
> **Target Audience:** Seluruh Mahasiswa Politeknik IDN (TRPL, RPL, TKJ, DMM)  
> **Backend Integration:** Politeknik IDN Digital Learning LMS (`https://lms.politeknikidn.id`)  
> **Design Philosophy:** 100% Solid Flat (Zero Gradients), Modern Floating Capsule Navigation, Thumb-Friendly, Zero Cognitive Overload.

---

## 1. 📌 Ikhtisar Aplikasi (App Overview)

**MyIDN** adalah aplikasi mobile asisten akademik resmi untuk seluruh mahasiswa **Politeknik IDN**. Aplikasi ini mengotomatiskan interaksi harian mahasiswa dengan sistem LMS kampus, menyediakan pelacakan jadwal kuliah & sesi pembinaan asrama/harian (Tahfidz, English, Diniyyah), presensi cerdas 1-klik, pengumpulan tugas, pembuatan surat izin resmi berformat PDF dengan tanda tangan digital, serta pencatatan mutaba'ah ibadah.

Aplikasi ini bersifat **Universal & Multi-Tenant**: Tidak dikhususkan untuk satu orang/jurusan, melainkan secara dinamis menyesuaikan data prodi, semester, kelas, dan foto profil mahasiswa langsung dari API LMS IDN.

---

## 2. 🎨 UI/UX Design System & Aturan Desain Ketat

### A. Aturan Emas Desain (Golden Rules)
1. **STRICTLY ZERO GRADIENTS (100% Solid Flat):**
   * Dilarang keras menggunakan `LinearGradient`, `RadialGradient`, atau efek gradasi warna apa pun di seluruh aplikasi.
   * Seluruh permukaan menggunakan warna solid (*pure flat color*), border tipis berpresisi tinggi (`1.w` - `1.5.w`), dan *soft drop shadow* minimalis.
2. **Ikon 100% Seragam (Material Rounded System):**
   * Seluruh ikon di setiap layar wajib menggunakan keluarga **`Icons.*_rounded`** (Google Material Rounded).
   * Menjamin konsistensi visual: radius sudut membulat seragam, *stroke-weight* setara, dan estetika yang lembut serta modern.
3. **Ergonomi Jempol (*Thumb-Friendly Navigation*):**
   * Elemen interaktif utama diletakkan di area jangkauan jempol (bagian bawah dan tengah layar).
   * Mengganti deretan tombol sempit dengan sistem kartu kisi 2-kolom yang lapang.
4. **Bebas Polusi Visual (*Zero Cognitive Overload*):**
   * Menggunakan hierarki informasi yang terarah: metrik status ringkas di atas -> aksi terpenting hari ini -> menu akses -> daftar tugas berbatas waktu.

---

### B. Palet Warna Resmi (Solid Flat Color Tokens)

| Token Name | Hex Code | Deskripsi & Penggunaan |
| :--- | :--- | :--- |
| **Primary Brand** | `#1F81FF` | Aksi utama, tombol aktif, badge pill semester, active nav tab |
| **Dark Slate (Main Text)** | `#0F172A` / `#111827` | Tipografi judul, heading, kontras tinggi |
| **Muted Slate (Subtext)** | `#64748B` / `#6B7280` | Subtitle, label tanggal, ikon tidak aktif |
| **Canvas Background** | `#F8FAFC` | Latar belakang seluruh halaman aplikasi (Slate 50) |
| **Surface Card** | `#FFFFFF` | Latar kartu konten dengan border `#E2E8F0` |
| **Border Neutral** | `#E2E8F0` | Border tipis tegas untuk semua card dan container |
| **Emerald (Presence / Active)** | `#10B981` (Bg: `#ECFDF5`, Border: `#A7F3D0`) | Indikator LMS Online, badge Hadir, status presensi siap |
| **Amber (Deadline / Tugas)** | `#D97706` (Bg: `#FFFBEB`, Border: `#FDE68A`) | Peringatan deadline tugas, counter tugas pending |
| **Rose / Crimson (Absent / Error)** | `#DC2626` (Bg: `#FEF2F2`, Border: `#FECACA`) | Status Sakit, pesan error, peringatan update darurat |
| **Purple (Ibadah / Mutaba'ah)** | `#7E22CE` (Bg: `#FAF5FF`) | Menu checklist mutaba'ah ibadah |
| **Teal (Surat Izin)** | `#0D9488` (Bg: `#F0FDFA`) | Menu pembuatan surat izin resmi PDF |
| **Creator Studio (Private)** | `#1E1B4B` (Border: `#6366F1`) | Menu khusus admin keygen (Creator Allam Permata Putra) |

---

### C. Floating Capsule Bottom Navigation Bar (Pilihan B)

Komponen navigasi bawah dirancang khusus (*anti-pasaran*) dengan konsep **Floating Island Capsule**:
* **Bentuk & Penempatan:** Kapsul berwarna putih solid (`#FFFFFF`) dengan sudut melengkung penuh (`BorderRadius.circular(36.r)`), melayang di atas konten dengan margin bawah `14.h` dan padding samping `20.w`.
* **Properti Scaffold:** `extendBody: true` agar konten scroll mengalir mulus di balik dock melayang.
* **Active Pill State:** Tab yang aktif bertransformasi menjadi kapsul biru solid (`#1F81FF`) yang memuat ikon putih dan label teks bold (`Row(Icon, Text)`), memberikan kepastian posisi layar bagi pengguna.
* **Inactive State:** Ikon minimalis abu-abu netral (`#64748B`) dengan *haptic feedback* ringan (`HapticFeedback.lightImpact()`).
* **Struktur 4 Tab Utama:**
  1. `Index 0: Beranda` (`Icons.home_rounded`) — Dashboard ringkasan harian.
  2. `Index 1: Jadwal` (`Icons.calendar_month_rounded`) — Jadwal kuliah & sesi harian lengkap.
  3. `Index 2: Tugas` (`Icons.assignment_rounded`) — Manajemen tugas kuliah & tugas harian.
  4. `Index 3: Akun` (`Icons.person_rounded`) — Profil mahasiswa, status akademik, & settings.

---

## 3. 🏗️ Arsitektur Layar & Komponen UI (Screen Architecture)

```mermaid
flowchart TD
    App[MyApp - ScreenUtilInit 402x874] --> Splash[SplashPage]
    Splash --> AuthCheck{Autentikasi LMS?}
    AuthCheck -- Belum Login --> Login[LoginPage]
    AuthCheck -- Sudah Login --> Dashboard[DashboardPage - Scaffold with extendBody]
    
    Dashboard --> NavDock[FloatingCapsuleNavBar - Pilihan B]
    Dashboard --> Stack[IndexedStack]
    
    Stack --> Tab0[Tab 0: Beranda Dashboard]
    Stack --> Tab1[Tab 1: Jadwal Kuliah & Sesi]
    Stack --> Tab2[Tab 2: TugasPage isTab: true]
    Stack --> Tab3[Tab 3: ProfilePage isTab: true]
    
    Tab0 --> Header[Solid App Bar + Online Chip + Avatar]
    Tab0 --> KPI[3 KPI Metric Strip: Kuliah, Tugas, Presensi]
    Tab0 --> HeroKuliah[Hero Card: Kuliah Hari Ini + 1-Tap Presensi]
    Tab0 --> GridMenu[Akses Menu Cepat: Grid 2-Kolom]
    Tab0 --> TaskList[Daftar Tugas Berbatas Waktu]
    Tab0 --> SesiList[Sesi Harian & Pembinaan Asrama]
```

### 1. Tab 0: Beranda (Dashboard)
1. **Top Bar Header (Solid Flat):**
   * Logo MyIDN dalam wadah biru solid (`Icons.school_rounded` atau SVG brand IDN).
   * Teks `MyIDN - Politeknik IDN`.
   * Chip status koneksi real-time: `🟢 Aktif LMS`.
   * Avatar pengguna berbentuk lingkaran solid biru dengan inisial nama atau foto mahasiswa asli dari LMS (klik untuk langsung lompat ke Tab 3 Akun).
   * Tombol eksklusif *Key Studio* (hanya muncul otomatis jika akun terverifikasi sebagai Creator Allam Permata Putra).
2. **Greeting & Semester Strip:**
   * "Halo, {Nama Mahasiswa}! 👋"
   * Subtitle dinamis: "{Hari, Tanggal Bulan Tahun} • {Program Studi, misal: TRPL}".
   * Pill semester solid: `Semester 1`.
3. **3 Kartu Metrik Cepat (KPI Metric Cards):**
   * **Kartu Kuliah:** Ikon `Icons.calendar_month_rounded` biru, angka jumlah kelas hari ini, badge `Hari Ini`.
   * **Kartu Tugas:** Ikon `Icons.assignment_rounded` amber, counter tugas pending, badge nama matkul terdekat.
   * **Kartu Presensi:** Ikon `Icons.check_circle_rounded` emerald, status ketersediaan presensi (`Siap Isi` / `Selesai`), badge `Mandiri`.
4. **Hero Card: Kuliah Dosen Hari Ini:**
   * Kartu prioritas utama paling atas untuk matkul yang sedang aktif atau terdekat.
   * Header: Pill jam kuliah (`09:00 - 12:00 WIB`) & Pill ruangan (`Ruang A102`).
   * Body: Nama Mata Kuliah tebal, Nama Dosen lengkap dengan gelar, dan bobot SKS.
   * Action Strip:
     - Tombol cepat Google Meet (`Icons.videocam_rounded`).
     - Tombol cepat WhatsApp Dosen (`Icons.chat_rounded`).
     - Tombol utama **"Isi Presensi Hadir (1-Klik)"** (`Icons.touch_app_rounded`).
5. **Akses Menu Cepat (Grid 2 Kolom Lega - `DashboardNavCard`):**
   * Menggantikan 6 ikon sempit sebelumnya. Format kartu 2 kolom ber-subtitle:
     * **Materi Kuliah:** `Icons.menu_book_rounded` (Biru) -> Buka repositori modul & slide.
     * **Tugas Kuliah:** `Icons.assignment_rounded` (Amber) -> Lompat ke Tab Tugas.
     * **Surat Izin:** `Icons.description_rounded` (Teal) -> Form generator PDF izin resmi.
     * **Mutaba'ah:** `Icons.favorite_rounded` (Purple) -> Form laporan ibadah & status harian.
     * **Poin Kebaikan:** `Icons.stars_rounded` (Rose) -> Form pencatatan amal kebaikan.
     * **Pengguna Aktif:** `Icons.people_alt_rounded` (Hijau) -> Daftar mahasiswa online LMS.
6. **Daftar Tugas Perlu Diselesaikan:**
   * Kartu tugas dengan indikator waktu sisa (misal: `⏳ 5 Hari Lagi`), judul tugas, deadline jam, dan tombol submit tugas.
   * Tautan "Lihat Semua" langsung mengarahkan ke Tab Tugas.

### 2. Tab 1: Jadwal Perkuliahan & Sesi Lengkap
* Menampilkan daftar menyeluruh seluruh sesi perkuliahan reguler semester dan sesi pembinaan asrama (Tahfidz Qur'an, Muhadhoroh/English, Diniah) hari ini dan hari mendatang.
* Dilengkapi status presensi mahasiswa per sesi (Hadir, Izin, Sakit, Terjadwal) dan waktu real-time.

### 3. Tab 2: Manajemen Tugas (`TugasPage`)
* Sistem tab ganda: **Kuliah Dosen** & **Tugas Harian**.
* Indikator status: *Pending*, *Submitted (Sudah Dikirim)*, dan *Overdue*.
* Form pengiriman tugas lengkap dengan integrasi picker berkas dan deskripsi catatan.

### 4. Tab 3: Akun & Profil Mahasiswa (`ProfilePage`)
* Hero card data diri mahasiswa: Nama Lengkap, NIM (bisa 1-tap copy), Username, Email, Program Studi, Semester, Kelas, dan Angkatan.
* Pemeriksa pembaruan aplikasi langsung ke rilis GitHub secara OTA (*Over-The-Air Update*).
* Tombol keluar aman (*Graceful Logout*).

---

## 4. ⚙️ Logika Teknis & Integrasi API LMS (Technical Logic)

### A. Presensi Mandiri Pintar (*1-Click Presence Engine*)
* **Endpoint:** `POST https://lms.politeknikidn.id/my/mhs/absensi/doPresence`
* **Mekanisme Dinamis:**
  * Payload jadwal LMS diinspeksi secara otomatis:
    - Flag `boleh_pilih_status: true`
    - Flag `bebas_waktu: true`
    - Parameter `kode_presensi` (jika dosen sudah membuat token sebelumnya)
  * Ketika mode mandiri aktif:
    - Validasi blocking kode (`if (kode.isEmpty) return;`) ditiadakan.
    - Mahasiswa dapat langsung mengirim status `hadir`, `izin`, atau `sakit`.
    - Token otomatis dikirim string kosong `""` atau kode yang telah disediakan server tanpa menuntut ketikan manual mahasiswa.

### B. Keamanan Sesi Kampus (*Auto Graceful Signout*)
* **Problem:** Server LMS kampus Politeknik IDN membatasi sesi login tunggal; sesi yang menggantung (*stuck session*) menyebabkan akun terkunci.
* **Solusi di MyIDN:**
  * Diimplementasikan `AppLifecycleListener` di root `main.dart`.
  * Saat aplikasi masuk state `onDetach` atau `onExitRequested`, sistem secara otomatis memanggil `POST /signout` untuk membersihkan cookie sesi di server kampus.

### C. Modul Surat Izin Resmi (PDF & Canvas Signature)
* Menghasilkan dokumen resmi bertanda tangan digital langsung di atas layar HP (`PencilSignaturePad`).
* Menghasilkan file PDF standar A4 berlogo resmi Politeknik IDN tanpa memerlukan koneksi internet, siap dikirim via WhatsApp ke Bagian Pengasuhan/Dosen.

---

## 5. 🛠️ Tech Stack & Dependencies

```yaml
Flutter SDK: ^3.11.4
State Management: flutter_riverpod: ^2.6.1
UI Scaling: flutter_screenutil: ^5.9.3 (Base: 402x874)
Typography: google_fonts: ^8.2.1 (DM Sans & Plus Jakarta Sans)
HTTP Client: dio: ^5.7.0 + cookie_jar: ^4.0.8 + dio_cookie_manager: ^3.1.1
Vector Assets: flutter_svg: ^2.3.0
Notifications: flutter_local_notifications: ^22.3.0 + timezone: ^0.11.1
Document Generator: pdf: ^3.12.0 + printing: ^5.14.3
```

---

## 6. 💡 Prompt Template Singkat untuk AI Lain
Jika ingin memasukkan konteks aplikasi ini ke prompt AI lain, gunakan snippet berikut:

```text
Kamu adalah asisten pengembang untuk aplikasi "MyIDN Mobile", aplikasi asisten mahasiswa Politeknik IDN berbasis Flutter & Riverpod yang terintegrasi dengan LMS Politeknik IDN (lms.politeknikidn.id).

Pedoman Utama:
1. DESAIN UI/UX: 100% Solid Flat. DILARANG KERAS MENGGUNAKAN GRADIEN WARNA. Gunakan palet solid (Slate-900 #0F172A, Primary Blue #1F81FF, Emerald #10B981, Amber #D97706, Canvas #F8FAFC, Card #FFFFFF border #E2E8F0).
2. IKONOGRAFI: Semua ikon WAJIB seragam menggunakan Google Material Rounded (Icons.*_rounded).
3. NAVIGASI: Menggunakan Floating Capsule Bottom Navigation Bar (kapsul putih solid melayang di atas konten dengan tab aktif melebar berupa pill biru).
4. CAKUPAN: Universal untuk seluruh mahasiswa IDN (TRPL, RPL, TKJ, DMM) tanpa hardcoding.
5. FITUR: Presensi mandiri pintar 1-klik, pelacakan jadwal kuliah & sesi asrama, manajemen tugas, generator PDF surat izin resmi, dan sinkronisasi laporan ibadah harian.
```
