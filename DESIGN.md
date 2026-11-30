# Design System: MyIDN Mobile (Politeknik IDN)
> Built with **Google Stitch Design Taste** & **Anti-AI-Slop Architecture**  
> Single Source of Truth for Visual Hierarchy, Color Calibration, and Component Standards.

---

## 1. Visual Theme & Atmosphere
- **Atmosphere:** Restrained, architectural, and utilitarian academic companion. Designed for pragmatic daily operation by Politeknik IDN students with rapid single-handed thumb interactions.
- **Density:** 7/10 (High utility density with comfortable breathing room).
- **Variance:** 6/10 (Functional asymmetry prioritizing active schedules over decorative tiles).
- **Surface Philosophy:** 100% Solid Flat. Nol gradient (`LinearGradient`, `RadialGradient`, `SweepGradient`), nol blur (`BackdropFilter`), and nol ambient glow. Separation is built exclusively through surface luminance contrast, `1.w` hairline solid borders, and typographic hierarchy.

---

## 2. Color Calibration & Functional Roles

### Neutral Base (90% of Surface Area)
- **Canvas Base:** `#F8FAFC` (Slate 50) — Root scaffold background
- **Surface Pure:** `#FFFFFF` — Cards, modals, sheets, and active containers
- **Surface Muted:** `#F1F5F9` (Slate 100) — Neutral icon wells, subtle chips, inactive fields
- **Structural Border:** `#E2E8F0` (Slate 200) — Hairline `1.w` separation borders
- **Border Subtle:** `#CBD5E1` (Slate 300) — Input focused outlines
- **Text Primary:** `#0F172A` (Slate 900) — High-contrast headlines and critical data
- **Text Secondary:** `#475569` (Slate 600) — Descriptions, secondary metadata, hints
- **Text Muted:** `#94A3B8` (Slate 400) — Disabled indicators, timestamps, borders

### Single Identity Accent (Max 1 Accent, Saturation < 80%)
- **Cobalt Blue:** `#1D4ED8` (Primary Action, Active Tab Pill, Focused Links)
- **Cobalt Tint:** `#EFF6FF` (Active item backgrounds, focused input wells)
- **Cobalt Border:** `#BFDBFE` (Hairline accent boundaries)

### Semantic Colors (Strictly Reserved for Real Operational States)
*Dilarang keras memakai warna semantik sebagai dekorasi menu navigasi.*
- **Emerald Green:** `#059669` (Tint `#ECFDF5`, Border `#A7F3D0`) — Presensi Hadir, LMS Online
- **Amber Orange:** `#D97706` (Tint `#FFFBEB`, Border `#FDE68A`) — Status Izin, Tenggat Tugas Dekat (<24 jam)
- **Crimson Red:** `#DC2626` (Tint `#FEF2F2`, Border `#FECACA`) — Status Sakit, Tugas Terlambat, Aksi Hapus/Keluar

---

## 3. Typographic Architecture
- **Heading / UI:** `Plus Jakarta Sans` (Geometric, crisp, professional)
- **Body / Metadata:** `DM Sans` (High legibility, comfortable leading)
- **High-Density Data:** All numerical data (course codes, jam perkuliahan, countdown tenggat, NIM, SKS) **wajib** mengaktifkan `FontFeature.tabularFigures()` agar digit sejajar sempurna secara vertikal.

### Scale Hierarchy
- **Header Title:** `17.sp` (FontWeight.w800, letterSpacing: -0.4, color: `#0F172A`)
- **Section Heading:** `15.sp` (FontWeight.w700, letterSpacing: -0.3, color: `#0F172A`)
- **Card Title / Course Name:** `14.5.sp` (FontWeight.w700, color: `#0F172A`)
- **Body Regular:** `13.sp` (FontWeight.w500, color: `#475569`)
- **Caption / Metadata:** `11.5.sp` (FontWeight.w600, color: `#64748B`)
- **Badge / Tag:** `10.5.sp` (FontWeight.w700, uppercase letterSpacing: 0.2)

---

## 4. Component Stylings

### A. Navigation Bar (Floating Capsule)
- Container: White solid (`#FFFFFF`), `1.5.w` border `#E2E8F0`, `BorderRadius.circular(36.r)`.
- Active Pill: Solid Cobalt Blue (`#1D4ED8`), `24.r` radius, white text & icon.
- Inactive Items: Slate Grey (`#64748B`), min tap target `48x48` px.
- Scroll Clearance: Seluruh halaman scrollable wajib memiliki bottom padding minimal `130.h` agar konten terbawah tidak tertutup kapsul.

### B. Cards & Containers
- Radius: Uniform `12.r` (konsisten di seluruh aplikasi).
- Background: `#FFFFFF` solid.
- Border: `1.w` solid `#E2E8F0`.
- Shadow: Flat atau soft diffused (`alpha: 0.04`, `blurRadius: 8.r`, `offset: (0, 2.h)`).

### C. Buttons
- **Primary:** Solid Cobalt Blue (`#1D4ED8`), white text, radius `8.r`, min height `44.h`.
- **Secondary / Outline:** White surface, border `1.w` `#E2E8F0`, text `#0F172A`.
- **Ghost:** Transparent, padding tight, text `#1D4ED8` or `#475569`.

### D. Campus Services (Layanan Kampus)
- **Neutral Uniformity:** Semua tile layanan (Materi, Surat Izin, Mutaba'ah, Poin Kebaikan, Pengguna Aktif) wajib menggunakan styling seragam:
  - Surface: `#FFFFFF`
  - Border: `1.w` `#E2E8F0`
  - Icon Well: Surface `#F1F5F9` dengan ikon `#334155`
  - *Dilarang keras memakai kotak warna-warni pelangi (ungu, teal, merah muda, kuning).*

---

## 5. Screen Hierarchy (Beranda Mahasiswa)

1. **Top Identity Bar:**
   - Brand mark: `MyIDN` + `Politeknik IDN`
   - LMS Status Dot: Solid 8.w emerald circle + teks `Online`
   - Avatar Profil Mahasiswa
2. **Context Strip:**
   - Nama Mahasiswa (`16.sp`, `#0F172A`)
   - Program Studi & Semester (contoh: `TRPL • Semester 1`) + Tanggal hari ini
3. **Primary Action Hero (Kelas Terdekat / Sesi Aktif):**
   - Menghilangkan 3 kartu KPI pajangan!
   - Menampilkan status langsung: Jam, Ruang, Mata Kuliah, Dosen, dan tombol 1-klik `Presensi Sekarang`.
4. **Prioritas Tugas Terdekat:**
   - Maksimal 2-3 tugas paling mendesak dengan indikator sisa waktu dan tombol kumpul tugas.
5. **Layanan Kampus Terpadu:**
   - Grid netral 2 kolom seragam untuk Materi, Surat Izin, Mutaba'ah, Poin Kebaikan, dan Pengguna Aktif.
6. **Sesi Harian & Pembinaan:**
   - Daftar jadwal pembinaan asrama (Tahfidz, Diniyyah, English).

---

## 6. Anti-Patterns & Banned AI Slop
1. **Nol Emoji di Seluruh UI:** Dilarang menggunakan emoji apa pun (`👋`, `🎉`, `🟢`, `⏳`, `📚`, dll.). Gunakan Material Rounded Icons dan solid indicator dot.
2. **Nol 3 KPI Cards Pajangan:** Dilarang membuat deretan 3 kartu metrik simetris palsu (`4 Kelas`, `3 Belum`, `Siap Isi`).
3. **Nol Gradien & Glow:** Dilarang menggunakan `LinearGradient`, `ShaderMask`, atau glow tebal.
4. **Nol Menu Pelangi:** Dilarang memberikan warna-warni berbeda untuk tiap kotak menu.
5. **Nol Sapaan Basa-Basi:** Hapus "Halo, {Nama}! 👋", "Selamat datang kembali", atau kalimat klise AI ("Tingkatkan produktivitasmu"). Tampilkan informasi akademik langsung ke inti.
6. **Nol Em-Dash (—):** Gunakan tanda pisah rapi atau struktur kalimat langsung.
