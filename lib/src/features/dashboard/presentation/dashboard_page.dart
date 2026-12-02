import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../services/notification_service.dart';
import '../../../utils/date_utils.dart';
import '../../ibadah/presentation/laporan_ibadah_page.dart';
import '../../materi/presentation/materi_page.dart';
import '../../poin_kebaikan/data/poin_kebaikan_data.dart';
import '../../poin_kebaikan/presentation/poin_kebaikan_page.dart';
import '../../tugas/presentation/tugas_page.dart';
import '../../surat_izin/presentation/surat_izin_form_page.dart';
import '../../update/presentation/update_dialog.dart';
import '../../update/presentation/update_providers.dart';
import '../application/dashboard_helpers.dart';
import 'dashboard_providers.dart';
import 'dashboard_utils.dart';
import 'kelas_utils.dart';
import 'pengguna_aktif_page.dart';
import 'profile_page.dart';
import 'widgets/class_schedule_card.dart';
import 'widgets/dashboard_nav_button.dart';
import 'widgets/floating_capsule_nav_bar.dart';
import 'widgets/jadwal_kuliah_section.dart';
import 'widgets/semua_matkul_section.dart';
import 'widgets/task_item_card.dart';

/// Dashboard Utama MyIDN Politeknik IDN
/// - Desain 100% Solid Flat (Tanpa Gradien)
/// - Bottom Nav Floating Capsule (Pilihan B)
/// - Ikon seragam Material Rounded di seluruh antarmuka
/// - Universal untuk seluruh program studi & angkatan mahasiswa
class DashboardPage extends ConsumerStatefulWidget {
  final int initialTab;
  const DashboardPage({super.key, this.initialTab = 0});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  late int _currentNavIndex;

  @override
  void initState() {
    super.initState();
    _currentNavIndex = widget.initialTab.clamp(0, 3);
  }

  void _refreshAll() {
    ref.invalidate(kelasHarianProvider);
    ref.invalidate(tugasHarianProvider);
    ref.invalidate(materiHarianProvider);
    ref.invalidate(dashboardMahasiswaProvider);
    ref.invalidate(ibadahHarianProvider);
    ref.invalidate(poinKebaikanStatusProvider);
    ref.invalidate(appUpdateInfoProvider);
    ref.invalidate(absensiHarianProvider);
    ref.invalidate(kelasMatkulProvider);
    ref.invalidate(cachedScheduleProvider);
  }

  static Future<void> _syncNightlyReminder(WidgetRef ref) async {
    final ibadahData = ref.read(ibadahHarianProvider).valueOrNull;
    final isIbadahDone = DashboardHelpers.isIbadahDone(ibadahData);
    final isKebaikanDone = await PoinKebaikanConfig.isDoneToday();

    await NotificationService.syncNightlyReminder(
      isIbadahDone: isIbadahDone,
      isKebaikanDone: isKebaikanDone,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Sinkronkan notifikasi jadwal kelas hari ini secara otomatis
    ref.listen(kelasHarianProvider, (prev, next) {
      next.whenData((data) {
        final dashboardData = ref.read(dashboardMahasiswaProvider).valueOrNull;
        final classes = KelasUtils.extractClassesList(
          data,
          dashboardData: dashboardData,
        );
        if (classes.isNotEmpty) {
          KelasUtils.cacheScheduleToday(classes);
          NotificationService.scheduleClassesForToday(classes);
        }
      });
    });

    // Sinkronkan notifikasi jika jadwal kelas didapat dari dashboardMahasiswa
    ref.listen(dashboardMahasiswaProvider, (prev, next) {
      next.whenData((data) {
        final kelasData = ref.read(kelasHarianProvider).valueOrNull;
        final classes = KelasUtils.extractClassesList(
          kelasData,
          dashboardData: data,
        );
        if (classes.isNotEmpty) {
          KelasUtils.cacheScheduleToday(classes);
          NotificationService.scheduleClassesForToday(classes);
        }
      });
    });

    // Sinkronkan pengingat malam 22:00 untuk laporan ibadah & kebaikan
    ref.listen(ibadahHarianProvider, (prev, next) {
      next.whenData((_) {
        _syncNightlyReminder(ref);
      });
    });

    // Pantau pembaruan darurat/wajib (Force Update) dari GitHub
    ref.listen(appUpdateInfoProvider, (prev, next) {
      next.whenData((info) {
        if (info != null && info.hasUpdate && info.isForceUpdate) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              UpdateDialog.show(context, info);
            }
          });
        }
      });
    });

    final updateInfo = ref.watch(appUpdateInfoProvider).valueOrNull;
    if (updateInfo != null && updateInfo.hasUpdate && updateInfo.isForceUpdate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          UpdateDialog.show(context, updateInfo);
        }
      });
    }

    // Minta izin notifikasi secara aman setelah antarmuka dashboard siap
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.requestPermissionOnce();
    });

    final dashboardAsync = ref.watch(dashboardMahasiswaProvider);
    final kelasAsync = ref.watch(kelasHarianProvider);
    final tugasAsync = ref.watch(tugasHarianProvider);
    final ibadahAsync = ref.watch(ibadahHarianProvider);
    final poinKebaikanAsync = ref.watch(poinKebaikanStatusProvider);
    final cachedScheduleAsync = ref.watch(cachedScheduleProvider);

    final dashboardData = dashboardAsync.valueOrNull;
    final kelasData = kelasAsync.valueOrNull;
    final tugasData = tugasAsync.valueOrNull;
    final ibadahData = ibadahAsync.valueOrNull;
    final cachedSchedule = cachedScheduleAsync.valueOrNull ?? [];

    // Status penyelesaian ibadah & poin kebaikan hari ini
    final bool isIbadahDone = DashboardHelpers.isIbadahDone(ibadahData);
    final bool isKebaikanDone = poinKebaikanAsync.valueOrNull ?? false;

    // Ekstraksi data profil mahasiswa (universal untuk seluruh prodi/jurusan)
    final userName = DashboardUtils.extractUserName(dashboardData, kelasData);
    final userProfile = DashboardUtils.extractUserProfile(
      dashboardData,
      kelasData,
    );

    final absensiAsync = ref.watch(absensiHarianProvider);
    final absensiData = absensiAsync.valueOrNull;

    var listKelas = KelasUtils.extractClassesList(
      kelasData,
      dashboardData: dashboardData,
      absensiData: absensiData,
    );
    if (listKelas.isEmpty && cachedSchedule.isNotEmpty) {
      listKelas = cachedSchedule;
    } else if (listKelas.isNotEmpty) {
      KelasUtils.cacheScheduleToday(listKelas);
    }

    final listTugas = DashboardUtils.extractAllTasks(
      tugasData,
      dashboardData: dashboardData,
      kelasData: kelasData,
    );
    final pendingTugas = DashboardUtils.filterPendingTasks(listTugas);

    // Jadwal Matkul Semester Reguler & Sesi Mendatang
    final matkulHariIni = DashboardUtils.extractJadwalMatkulHariIni(dashboardData);
    final matkulMendatang = DashboardUtils.extractJadwalMatkulMendatang(dashboardData);


    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      extendBody: true, // Konten mengalir di bawah floating nav bar
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 14.h),
          child: FloatingCapsuleNavBar(
            currentIndex: _currentNavIndex,
            onTap: (index) {
              setState(() => _currentNavIndex = index);
            },
          ),
        ),
      ),
      body: IndexedStack(
        index: _currentNavIndex,
        children: [
          // TAB 0: BERANDA DASHBOARD
          _buildBerandaTab(
            context: context,
            userName: userName,
            userProfile: userProfile,
            listKelas: listKelas,
            pendingTugas: pendingTugas,
            listTugas: listTugas,
            matkulHariIni: matkulHariIni,
            matkulMendatang: matkulMendatang,
            isIbadahDone: isIbadahDone,
            isKebaikanDone: isKebaikanDone,
            tugasAsync: tugasAsync,
            nowMinutes: nowMinutes,
            now: now,
          ),

          // TAB 1: JADWAL KULIAH LENGKAP
          _buildJadwalTab(
            context: context,
            matkulHariIni: matkulHariIni,
            matkulMendatang: matkulMendatang,
            listKelas: listKelas,
            nowMinutes: nowMinutes,
          ),

          // TAB 2: DAFTAR TUGAS
          TugasPage(
            isTab: true,
            onBackToHome: () => setState(() => _currentNavIndex = 0),
          ),

          // TAB 3: PROFIL / AKUN
          ProfilePage(
            isTab: true,
            onBackToHome: () => setState(() => _currentNavIndex = 0),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 0: BERANDA (NEW FLAT CLEAN UI/UX)
  // ==========================================
  Widget _buildBerandaTab({
    required BuildContext context,
    required String userName,
    required dynamic userProfile,
    required List<dynamic> listKelas,
    required List<dynamic> pendingTugas,
    required List<dynamic> listTugas,
    required List<dynamic> matkulHariIni,
    required List<dynamic> matkulMendatang,
    required bool isIbadahDone,
    required bool isKebaikanDone,
    required AsyncValue<dynamic> tugasAsync,
    required int nowMinutes,
    required DateTime now,
  }) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(56.h),
        child: SafeArea(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(
                  color: const Color(0xFFE2E8F0),
                  width: 1.w,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Brand MyIDN (Solid Flat)
                Row(
                  children: [
                    Container(
                      width: 32.r,
                      height: 32.r,
                      padding: EdgeInsets.all(5.r),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F81FF),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icon/idn_ic.svg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'MyIDN',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF0F172A),
                            letterSpacing: -0.4,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'Politeknik IDN',
                          style: TextStyle(
                            fontSize: 9.5.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Badge Online / Status LMS
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: const Color(0xFFA7F3D0),
                          width: 1.w,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6.r,
                            height: 6.r,
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Aktif LMS',
                            style: TextStyle(
                              color: const Color(0xFF047857),
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),


                    // Avatar User Profil (Solid Flat - No Gradient)
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        setState(() => _currentNavIndex = 3);
                      },
                      child: Container(
                        width: 32.r,
                        height: 32.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF1F81FF),
                          border: Border.all(
                            color: const Color(0xFFBFDBFE),
                            width: 1.5.w,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            userName.isNotEmpty
                                ? userName[0].toUpperCase()
                                : 'M',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshAll(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 130.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. IDENTITAS AKADEMIK MAHASISWA (STITCH ANTI-SLOP)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F172A),
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          '${(userProfile.prodi != '-' && userProfile.prodi.isNotEmpty) ? userProfile.prodi : 'TRPL'} • ${userProfile.semester != '-' && userProfile.semester.isNotEmpty ? userProfile.semester : 'Semester 1'}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1.w,
                      ),
                    ),
                    child: Text(
                      AppDateUtils.formatDateIndo(now),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF334155),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),

              // 2. HERO SECTION: KULIAH HARI INI & JADWAL DINAMIS
              JadwalKuliahSection(
                listHariIni: matkulHariIni,
                listMendatang: matkulMendatang,
              ),
              SizedBox(height: 18.h),

              // 2b. SEMUA MATKUL DOSEN (AKSES LANGSUNG PRESENSI, MATERI, TUGAS)
              const SemuaMatkulSection(),
              SizedBox(height: 18.h),

              // 3. LAYANAN KAMPUS (UNIFORM NEUTRAL - STITCH STANDARD)
              Row(
                children: [
                  Container(
                    width: 4.w,
                    height: 16.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF64748B),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Layanan Kampus',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 10.h,
                childAspectRatio: 2.1,
                children: [
                  DashboardNavCard(
                    title: 'Materi Kuliah',
                    subtitle: 'Modul & Slide Dosen',
                    icon: Icons.menu_book_rounded,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MateriPage()),
                    ),
                  ),
                  DashboardNavCard(
                    title: 'Tugas Kuliah',
                    subtitle: '${pendingTugas.length} Tugas Pending',
                    icon: Icons.assignment_rounded,
                    onTap: () => setState(() => _currentNavIndex = 2),
                  ),
                  DashboardNavCard(
                    title: 'Surat Izin',
                    subtitle: 'Buat PDF Resmi',
                    icon: Icons.description_rounded,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SuratIzinFormPage(),
                      ),
                    ),
                  ),
                  DashboardNavCard(
                    title: 'Mutaba\'ah',
                    subtitle: isIbadahDone
                        ? 'Sudah Dilaporkan'
                        : 'Checklist Ibadah',
                    icon: Icons.favorite_rounded,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LaporanIbadahPage(),
                        ),
                      );
                      _syncNightlyReminder(ref);
                    },
                  ),
                  DashboardNavCard(
                    title: 'Poin Kebaikan',
                    subtitle: isKebaikanDone
                        ? 'Selesai Hari Ini'
                        : 'Form Catatan Amal',
                    icon: Icons.stars_rounded,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              PoinKebaikanPage(initialUserName: userName),
                        ),
                      );
                      _syncNightlyReminder(ref);
                    },
                  ),
                  DashboardNavCard(
                    title: 'Pengguna Aktif',
                    subtitle: 'Mahasiswa Online',
                    icon: Icons.people_alt_rounded,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PenggunaAktifPage(),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // 5. DAFTAR TUGAS PERLU DISELESAIKAN
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4.w,
                        height: 16.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD97706),
                          borderRadius: BorderRadius.circular(2.r),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Daftar Tugas',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                          letterSpacing: -0.3,
                        ),
                      ),
                      if (pendingTugas.isNotEmpty) ...[
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: Text(
                            '${pendingTugas.length} Pending',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1F81FF),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _currentNavIndex = 2),
                    child: Text(
                      'Lihat Semua',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F81FF),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              if (tugasAsync.isLoading && listTugas.isEmpty)
                Padding(
                  padding: EdgeInsets.all(20.r),
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (tugasAsync.hasError && listTugas.isEmpty)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: 16.h,
                    horizontal: 16.w,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: const Color(0xFFDC2626),
                        size: 24.sp,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'Gagal memuat tugas harian.',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF991B1B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(tugasHarianProvider),
                        child: Text(
                          'Coba Lagi',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (pendingTugas.isEmpty)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    vertical: 24.h,
                    horizontal: 16.w,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                      width: 1.w,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44.r,
                        height: 44.r,
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.check_circle_rounded,
                            color: const Color(0xFF10B981),
                            size: 24.sp,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        'Tidak Ada Tugas Tertunda',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Tidak ada tugas yang menunggu untuk dikumpulkan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pendingTugas.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final item = pendingTugas[index];
                    final Map itemMap = (item is Map) ? item : {};
                    return TaskItemCard(taskMap: itemMap, index: index);
                  },
                ),
              SizedBox(height: 20.h),

              // 6. SESI HARIAN & PEMBINAAN
              if (listKelas.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 4.w,
                          height: 16.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1F81FF),
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Sesi Harian & Pembinaan',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0F172A),
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            '${listKelas.length} Sesi',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1F81FF),
                            ),
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _currentNavIndex = 1),
                      child: Text(
                        'Lihat Jadwal',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1F81FF),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: listKelas.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final item = listKelas[index];
                    final itemMap = item is Map ? item : {};
                    final namaKelas =
                        itemMap['nama_kelas']?.toString() ?? 'Mata Kuliah';
                    final rawM = itemMap['jam_mulai']?.toString() ?? '08:00';
                    final jamMulai =
                        rawM.length >= 5 ? rawM.substring(0, 5) : rawM;
                    final rawS = itemMap['jam_selesai']?.toString() ?? '10:00';
                    final jamSelesai =
                        rawS.length >= 5 ? rawS.substring(0, 5) : rawS;
                    final kodeKelas =
                        itemMap['kode_kelas_harian']?.toString() ?? '';
                    final dosenName = KelasUtils.extractDosenName(
                      itemMap['dosen'],
                      itemMap['nama_dosen'],
                    );

                    return ClassScheduleCard(
                      namaKelas: namaKelas,
                      jamMulai: jamMulai,
                      jamSelesai: jamSelesai,
                      kodeKelas: kodeKelas,
                      dosenName: dosenName,
                      nowMinutes: nowMinutes,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TAB 1: JADWAL KULIAH LENGKAP
  // ==========================================
  Widget _buildJadwalTab({
    required BuildContext context,
    required List<dynamic> matkulHariIni,
    required List<dynamic> matkulMendatang,
    required List<dynamic> listKelas,
    required int nowMinutes,
  }) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        title: Text(
          'Jadwal Kuliah & Sesi',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F172A),
            letterSpacing: -0.3,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18.sp),
          color: const Color(0xFF0F172A),
          onPressed: () => setState(() => _currentNavIndex = 0),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshAll(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 130.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Jadwal Kuliah Reguler (Hari ini & Mendatang)
              JadwalKuliahSection(
                listHariIni: matkulHariIni,
                listMendatang: matkulMendatang,
              ),
              SizedBox(height: 20.h),

              // Sesi Harian & Pembinaan
              if (listKelas.isNotEmpty) ...[
                Row(
                  children: [
                    Container(
                      width: 4.w,
                      height: 16.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F81FF),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Sesi Harian & Pembinaan Hari Ini',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: listKelas.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final item = listKelas[index];
                    final itemMap = item is Map ? item : {};
                    final namaKelas =
                        itemMap['nama_kelas']?.toString() ?? 'Mata Kuliah';
                    final rawM = itemMap['jam_mulai']?.toString() ?? '08:00';
                    final jamMulai =
                        rawM.length >= 5 ? rawM.substring(0, 5) : rawM;
                    final rawS = itemMap['jam_selesai']?.toString() ?? '10:00';
                    final jamSelesai =
                        rawS.length >= 5 ? rawS.substring(0, 5) : rawS;
                    final kodeKelas =
                        itemMap['kode_kelas_harian']?.toString() ?? '';
                    final dosenName = KelasUtils.extractDosenName(
                      itemMap['dosen'],
                      itemMap['nama_dosen'],
                    );

                    return ClassScheduleCard(
                      namaKelas: namaKelas,
                      jamMulai: jamMulai,
                      jamSelesai: jamSelesai,
                      kodeKelas: kodeKelas,
                      dosenName: dosenName,
                      nowMinutes: nowMinutes,
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
