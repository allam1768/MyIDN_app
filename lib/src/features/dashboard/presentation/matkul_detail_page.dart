import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../common_widgets/async_value_widget.dart';
import '../../jadwal_absensi/presentation/absensi_providers.dart';
import '../../materi/presentation/detail_materi_page.dart';
import '../../tugas/presentation/detail_tugas_page.dart';
import 'widgets/matkul_presensi_dialog.dart';

/// Halaman detail mata kuliah dosen dengan 3 tab: Presensi, Materi, dan Tugas.
class MatkulDetailPage extends ConsumerWidget {
  final String kodeKelas;
  final String namaMatkul;
  final String namaKelas;
  final String dosenName;
  final String sks;
  final int initialTabIndex;

  const MatkulDetailPage({
    super.key,
    required this.kodeKelas,
    required this.namaMatkul,
    this.namaKelas = '-',
    this.dosenName = '-',
    this.sks = '0',
    this.initialTabIndex = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialTabIndex.clamp(0, 2),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                namaMatkul,
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                  letterSpacing: -0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                '$kodeKelas • $namaKelas${sks != '0' ? ' • $sks SKS' : ''}',
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(76.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dosenName.isNotEmpty && dosenName != '-')
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 8.h),
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_outline_rounded,
                          size: 14.sp,
                          color: const Color(0xFF64748B),
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            'Dosen: $dosenName',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF475569),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFFF1F5F9)),
                      bottom: BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: TabBar(
                    labelColor: const Color(0xFF1D4ED8),
                    unselectedLabelColor: const Color(0xFF64748B),
                    indicatorColor: const Color(0xFF1D4ED8),
                    indicatorWeight: 2.5,
                    labelStyle: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    tabs: const [
                      Tab(text: 'Presensi'),
                      Tab(text: 'Materi'),
                      Tab(text: 'Tugas'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _PresensiMatkulTab(
              kodeKelas: kodeKelas,
              namaMatkul: namaMatkul,
              namaKelas: namaKelas,
            ),
            DetailMateriPage(
              kodeKelasHarian: kodeKelas,
              namaKelas: namaMatkul,
              isMatkulDosen: true,
              embedded: true,
            ),
            DetailTugasPage(
              kodeKelasHarian: kodeKelas,
              namaKelas: namaMatkul,
              isMatkulDosen: true,
              embedded: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _PresensiMatkulTab extends ConsumerWidget {
  final String kodeKelas;
  final String namaMatkul;
  final String namaKelas;

  const _PresensiMatkulTab({
    required this.kodeKelas,
    required this.namaMatkul,
    required this.namaKelas,
  });

  Future<void> _openMeetLink(BuildContext context, String urlString) async {
    final uri = Uri.tryParse(urlString);
    if (uri == null) return;
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat membuka link: $urlString')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presenceAsync = ref.watch(detailAbsensiMatkulProvider(kodeKelas));

    return AsyncValueWidget<dynamic>(
      value: presenceAsync,
      onRetry: () => ref.invalidate(detailAbsensiMatkulProvider(kodeKelas)),
      data: (raw) {
        final List<Map<String, dynamic>> jadwals = [];
        if (raw is Map && raw['props'] is Map) {
          final props = raw['props'];
          final rawJadwals = props['jadwals'];
          final listData = (rawJadwals is Map && rawJadwals['data'] is List)
              ? rawJadwals['data']
              : (rawJadwals is List ? rawJadwals : []);
          for (final item in listData) {
            if (item is Map) {
              jadwals.add(Map<String, dynamic>.from(item));
            }
          }
        }

        // Hitung ringkasan status presensi
        int hadirCount = 0;
        int izinSakitCount = 0;
        int alphaCount = 0;
        for (final j in jadwals) {
          final status = _extractStatus(j['absensis']);
          if (status == 'hadir') {
            hadirCount++;
          } else if (status == 'izin' || status == 'sakit') {
            izinSakitCount++;
          } else if (status == 'alpha' || status == 'alfa') {
            alphaCount++;
          }
        }

        final now = DateTime.now();
        final todayStr =
            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

        return RefreshIndicator(
          onRefresh: () async =>
              ref.invalidate(detailAbsensiMatkulProvider(kodeKelas)),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ringkasan Presensi
                Row(
                  children: [
                    _SummaryChip(
                      label: 'Pertemuan',
                      count: jadwals.length,
                      textColor: const Color(0xFF0F172A),
                      bgColor: Colors.white,
                    ),
                    SizedBox(width: 8.w),
                    _SummaryChip(
                      label: 'Hadir',
                      count: hadirCount,
                      textColor: const Color(0xFF15803D),
                      bgColor: const Color(0xFFF0FDF4),
                    ),
                    SizedBox(width: 8.w),
                    _SummaryChip(
                      label: 'Izin/Sakit',
                      count: izinSakitCount,
                      textColor: const Color(0xFFB45309),
                      bgColor: const Color(0xFFFFFBEB),
                    ),
                    SizedBox(width: 8.w),
                    _SummaryChip(
                      label: 'Alpha',
                      count: alphaCount,
                      textColor: const Color(0xFFB91C1C),
                      bgColor: const Color(0xFFFEF2F2),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                Text(
                  'Daftar Pertemuan (${jadwals.length})',
                  style: TextStyle(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 10.h),
                if (jadwals.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(24.r),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_busy_rounded,
                          size: 36.sp,
                          color: const Color(0xFF94A3B8),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Belum ada jadwal pertemuan tercatat.',
                          style: TextStyle(
                            fontSize: 13.sp,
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
                    itemCount: jadwals.length,
                    separatorBuilder: (_, _) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final j = jadwals[index];
                      final jadwalId = j['id'] as int? ?? 0;
                      final tanggal = j['tanggal']?.toString() ?? '-';
                      final jamMulai = j['jam_mulai']?.toString() ?? '-';
                      final jamSelesai = j['jam_selesai']?.toString() ?? '-';
                      final ruangan = j['ruangan']?.toString() ?? '-';
                      final mode =
                          j['mode_perkuliahan']?.toString().toUpperCase() ?? '';
                      final linkGmeet = j['link_gmeet']?.toString() ?? '';
                      final defaultKode = j['kode_presensi']?.toString() ?? '';
                      final isToday = tanggal == todayStr;
                      final status = _extractStatus(j['absensis']);

                      return Container(
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: isToday
                              ? const Color(0xFFEFF6FF)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: isToday
                                ? const Color(0xFF1D4ED8)
                                : const Color(0xFFE2E8F0),
                            width: isToday ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Text(
                                        'Pertemuan ${index + 1}',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                      if (isToday) ...[
                                        SizedBox(width: 6.w),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 6.w,
                                            vertical: 2.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF1D4ED8),
                                            borderRadius: BorderRadius.circular(
                                              5.r,
                                            ),
                                          ),
                                          child: Text(
                                            'HARI INI',
                                            style: TextStyle(
                                              fontSize: 9.sp,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                _buildStatusBadgeOrButton(
                                  context: context,
                                  ref: ref,
                                  status: status,
                                  jadwalId: jadwalId,
                                  ruangan: ruangan,
                                  defaultKode: defaultKode,
                                ),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            Wrap(
                              spacing: 10.w,
                              runSpacing: 4.h,
                              children: [
                                _MetaText(
                                  icon: Icons.calendar_today_rounded,
                                  text: tanggal,
                                ),
                                _MetaText(
                                  icon: Icons.access_time_rounded,
                                  text: '$jamMulai - $jamSelesai',
                                ),
                                if (ruangan.isNotEmpty && ruangan != '-')
                                  _MetaText(
                                    icon: Icons.room_outlined,
                                    text: mode.isNotEmpty
                                        ? '$ruangan ($mode)'
                                        : ruangan,
                                  ),
                              ],
                            ),
                            if (linkGmeet.isNotEmpty &&
                                linkGmeet.startsWith('http')) ...[
                              SizedBox(height: 8.h),
                              InkWell(
                                onTap: () => _openMeetLink(context, linkGmeet),
                                borderRadius: BorderRadius.circular(8.r),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.videocam_outlined,
                                        size: 14.sp,
                                        color: const Color(0xFF1D4ED8),
                                      ),
                                      SizedBox(width: 5.w),
                                      Text(
                                        'Buka Google Meet',
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF1D4ED8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _extractStatus(dynamic absensis) {
    if (absensis is List && absensis.isNotEmpty && absensis.first is Map) {
      final raw = absensis.first['status']?.toString().trim().toLowerCase();
      if (raw != null && raw.isNotEmpty) return raw;
    }
    return null;
  }

  Widget _buildStatusBadgeOrButton({
    required BuildContext context,
    required WidgetRef ref,
    required String? status,
    required int jadwalId,
    required String ruangan,
    required String defaultKode,
  }) {
    if (status == null) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1D4ED8),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
        onPressed: () => showMatkulPresensiDialog(
          context: context,
          ref: ref,
          jadwalId: jadwalId,
          kodeKelas: kodeKelas,
          namaMatkul: namaMatkul,
          namaKelas: namaKelas,
          ruangan: ruangan,
          defaultKode: defaultKode,
        ),
        child: Text(
          'Presensi',
          style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700),
        ),
      );
    }

    final (Color bg, Color border, Color fg, String label) = switch (status) {
      'hadir' => (
          const Color(0xFFF0FDF4),
          const Color(0xFFBBF7D0),
          const Color(0xFF15803D),
          'HADIR',
        ),
      'alpha' || 'alfa' => (
          const Color(0xFFFEF2F2),
          const Color(0xFFFECACA),
          const Color(0xFFB91C1C),
          'ALPHA',
        ),
      'izin' => (
          const Color(0xFFFFFBEB),
          const Color(0xFFFDE68A),
          const Color(0xFFB45309),
          'IZIN',
        ),
      'sakit' => (
          const Color(0xFFFFFBEB),
          const Color(0xFFFDE68A),
          const Color(0xFFB45309),
          'SAKIT',
        ),
      _ => (
          const Color(0xFFF1F5F9),
          const Color(0xFFE2E8F0),
          const Color(0xFF334155),
          status.toUpperCase(),
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color textColor;
  final Color bgColor;

  const _SummaryChip({
    required this.label,
    required this.count,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: textColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaText({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12.5.sp, color: const Color(0xFF64748B)),
        SizedBox(width: 4.w),
        Text(
          text,
          style: TextStyle(
            fontSize: 11.5.sp,
            color: const Color(0xFF475569),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
