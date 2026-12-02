import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../dashboard_providers.dart';
import '../kelas_utils.dart';
import '../matkul_detail_page.dart';

/// Bagian "Semua Matkul Dosen" di halaman Beranda agar seluruh mata kuliah aktif
/// selalu tampil konsisten dan dapat dibuka untuk melihat Presensi, Materi, dan Tugas.
class SemuaMatkulSection extends ConsumerWidget {
  const SemuaMatkulSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kelasAsync = ref.watch(kelasMatkulProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 4.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D4ED8),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  'Semua Matkul Dosen',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            kelasAsync.maybeWhen(
              data: (raw) {
                final list = _extractKelasList(raw);
                if (list.isEmpty) return const SizedBox.shrink();
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Text(
                    '${list.length} Matkul',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D4ED8),
                    ),
                  ),
                );
              },
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        kelasAsync.when(
          loading: () => Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Color(0xFF1D4ED8),
                ),
              ),
            ),
          ),
          error: (err, _) => Container(
            width: double.infinity,
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  size: 18.sp,
                  color: const Color(0xFF64748B),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'Gagal memuat daftar matkul dosen.',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(kelasMatkulProvider),
                  child: Text(
                    'Muat Ulang',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D4ED8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          data: (raw) {
            final list = _extractKelasList(raw);
            if (list.isEmpty) {
              return Container(
                width: double.infinity,
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  'Belum ada mata kuliah dosen yang terdaftar pada semester ini.',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (_, _) => SizedBox(height: 10.h),
              itemBuilder: (context, index) {
                final item = list[index];
                final matkulMap = item['matkul'] is Map ? item['matkul'] : {};
                final kodeKelas = item['kode_kelas']?.toString() ?? '-';
                final namaKelas = item['nama_kelas']?.toString() ?? '-';
                final namaMatkul =
                    matkulMap['nama_matkul']?.toString() ?? namaKelas;
                final sks = matkulMap['sks']?.toString() ?? '0';
                final dosenName = KelasUtils.extractDosenName(
                  item['dosen'],
                  item['nama_dosen'],
                );
                final jadwalsCount = item['jadwals_count']?.toString() ?? '0';
                final materisCount = item['materis_count']?.toString() ?? '0';
                final tugasCount = item['tugas_count']?.toString() ?? '0';

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14.r),
                  child: InkWell(
                    onTap: () {
                      if (kodeKelas.isEmpty || kodeKelas == '-') return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MatkulDetailPage(
                            kodeKelas: kodeKelas,
                            namaMatkul: namaMatkul,
                            namaKelas: namaKelas,
                            dosenName: dosenName,
                            sks: sks,
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 7.w,
                                        vertical: 2.5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(
                                          6.r,
                                        ),
                                      ),
                                      child: Text(
                                        kodeKelas,
                                        style: TextStyle(
                                          fontSize: 10.5.sp,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF1D4ED8),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      '$namaKelas${sks != '0' ? ' • $sks SKS' : ''}',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  namaMatkul,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F172A),
                                    letterSpacing: -0.2,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (dosenName.isNotEmpty &&
                                    dosenName != '-') ...[
                                  SizedBox(height: 4.h),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.person_outline_rounded,
                                        size: 13.sp,
                                        color: const Color(0xFF64748B),
                                      ),
                                      SizedBox(width: 4.w),
                                      Expanded(
                                        child: Text(
                                          dosenName,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            color: const Color(0xFF475569),
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                SizedBox(height: 8.h),
                                Wrap(
                                  spacing: 6.w,
                                  runSpacing: 4.h,
                                  children: [
                                    _CountPill(
                                      icon: Icons.fact_check_outlined,
                                      label: '$jadwalsCount Sesi',
                                    ),
                                    _CountPill(
                                      icon: Icons.menu_book_outlined,
                                      label: '$materisCount Materi',
                                    ),
                                    _CountPill(
                                      icon: Icons.assignment_outlined,
                                      label: '$tugasCount Tugas',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 22.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _extractKelasList(dynamic raw) {
    if (raw is! Map || raw['props'] is! Map) return [];
    final props = raw['props'];
    final kelasObj = props['kelas'];
    final rawList = (kelasObj is Map && kelasObj['data'] is List)
        ? kelasObj['data']
        : (kelasObj is List ? kelasObj : []);
    final result = <Map<String, dynamic>>[];
    for (final item in rawList) {
      if (item is Map) {
        result.add(Map<String, dynamic>.from(item));
      }
    }
    return result;
  }
}

class _CountPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _CountPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5.sp, color: const Color(0xFF475569)),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}
