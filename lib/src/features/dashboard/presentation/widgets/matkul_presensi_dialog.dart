import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../jadwal_absensi/presentation/absensi_providers.dart';
import '../dashboard_providers.dart';

/// Dialog presensi terpadu untuk mata kuliah dosen (Hadir, Izin, Sakit + Kode Presensi)
Future<void> showMatkulPresensiDialog({
  required BuildContext context,
  required WidgetRef ref,
  required int jadwalId,
  required String kodeKelas,
  required String namaMatkul,
  String namaKelas = '-',
  String ruangan = '-',
  String defaultKode = '',
}) async {
  final textController = TextEditingController(text: defaultKode);
  String selectedStatus = 'hadir';

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        final isHadir = selectedStatus == 'hadir';
        final activeColor = isHadir
            ? const Color(0xFF16A34A)
            : (selectedStatus == 'izin'
                ? const Color(0xFFD97706)
                : const Color(0xFFDC2626));

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.r),
          ),
          backgroundColor: Colors.white,
          titlePadding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 8.h),
          contentPadding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  color: const Color(0xFF1D4ED8),
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Presensi Kuliah Dosen',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '$namaMatkul ($namaKelas)',
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ruangan.isNotEmpty && ruangan != '-') ...[
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 5.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13.sp,
                          color: const Color(0xFF475569),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'Ruang: $ruangan',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF334155),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                ],
                Text(
                  'Status Kehadiran',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF334155),
                  ),
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    _StatusOptionChip(
                      label: 'Hadir',
                      icon: Icons.check_circle_rounded,
                      isSelected: selectedStatus == 'hadir',
                      color: const Color(0xFF16A34A),
                      onTap: () =>
                          setDialogState(() => selectedStatus = 'hadir'),
                    ),
                    SizedBox(width: 6.w),
                    _StatusOptionChip(
                      label: 'Izin',
                      icon: Icons.info_rounded,
                      isSelected: selectedStatus == 'izin',
                      color: const Color(0xFFD97706),
                      onTap: () =>
                          setDialogState(() => selectedStatus = 'izin'),
                    ),
                    SizedBox(width: 6.w),
                    _StatusOptionChip(
                      label: 'Sakit',
                      icon: Icons.medical_services_rounded,
                      isSelected: selectedStatus == 'sakit',
                      color: const Color(0xFFDC2626),
                      onTap: () =>
                          setDialogState(() => selectedStatus = 'sakit'),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Text(
                  'Kode Presensi dari Dosen',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF334155),
                  ),
                ),
                SizedBox(height: 6.h),
                TextField(
                  controller: textController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'Masukkan kode (cth: AB123)',
                    hintStyle: TextStyle(
                      fontSize: 12.5.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: const BorderSide(
                        color: Color(0xFF1D4ED8),
                        width: 1.5,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 11.h,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actionsPadding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Batal',
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: activeColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              onPressed: () async {
                final kode = textController.text.trim();
                if (kode.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Kode presensi wajib diisi.'),
                      backgroundColor: Color(0xFFDC2626),
                    ),
                  );
                  return;
                }
                Navigator.pop(ctx);

                final result = await ref
                    .read(presensiSubmitControllerProvider.notifier)
                    .submitMatkul(
                      kodeKelas: kodeKelas,
                      jadwalId: jadwalId,
                      kodePresensi: kode,
                      status: selectedStatus,
                    );

                if (!context.mounted) return;
                if (result.success) {
                  ref.invalidate(detailAbsensiMatkulProvider(kodeKelas));
                  ref.invalidate(dashboardMahasiswaProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Presensi ($selectedStatus) berhasil dikirim!',
                      ),
                      backgroundColor: const Color(0xFF16A34A),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        result.message ??
                            'Gagal mengirim presensi. Periksa kode atau jam kuliah.',
                      ),
                      backgroundColor: const Color(0xFFDC2626),
                    ),
                  );
                }
              },
              child: Text(
                'Kirim Presensi',
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _StatusOptionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _StatusOptionChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.12)
                : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFE2E8F0),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14.sp,
                color: isSelected ? color : const Color(0xFF64748B),
              ),
              SizedBox(width: 4.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? color : const Color(0xFF475569),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
