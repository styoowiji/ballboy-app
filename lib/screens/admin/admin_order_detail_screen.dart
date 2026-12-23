import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking_model.dart';
import '../../providers/ballboy_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/action_dialogs.dart';
import '../../widgets/ballboy_avatar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/price_summary_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/status_timeline.dart';

class AdminOrderDetailScreen extends StatelessWidget {
  final String bookingId;

  const AdminOrderDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final ballboyProvider = context.watch<BallboyProvider>();
    final booking = bookingProvider.findById(bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan Admin')),
        body: const EmptyStateView(
          icon: Icons.receipt_long_outlined,
          title: 'Pesanan Tidak Ditemukan',
          message: 'Data pesanan tidak tersedia atau sudah dihapus.',
        ),
      );
    }

    final ballboy = ballboyProvider.findById(booking.ballboyId);
    final customer = bookingProvider.findUserById(booking.userId);
    final ballboyName = ballboy?.nama ?? 'Ballboy';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan (Admin)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BallboyAvatar(name: ballboyName, radius: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ballboyName,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              'ID: ${booking.id.substring(0, booking.id.length >= 8 ? 8 : booking.id.length).toUpperCase()}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      BookingStatusBadge(status: booking.status),
                    ],
                  ),
                  const Divider(height: 24),
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Pelanggan',
                    value: customer != null
                        ? '${customer.nama} (${customer.noHp})'
                        : booking.userId,
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Jadwal',
                    value: AppFormatters.scheduleRange(
                      booking.waktuMulai,
                      booking.durasi,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi',
                    value: booking.lokasi,
                  ),
                  if (booking.catatan.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _InfoRow(
                      icon: Icons.notes_rounded,
                      label: 'Catatan Pelanggan',
                      value: booking.catatan,
                    ),
                  ],
                  if (booking.namaPengirim != null) ...[
                    const SizedBox(height: 10),
                    _InfoRow(
                      icon: Icons.account_balance_outlined,
                      label: 'Nama Pengirim DP',
                      value: booking.namaPengirim!,
                    ),
                  ],
                  if (booking.metodePelunasan != null) ...[
                    const SizedBox(height: 10),
                    _InfoRow(
                      icon: Icons.payments_outlined,
                      label: 'Metode Pelunasan',
                      value: booking.metodePelunasan!.toUpperCase(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (booking.alasanPenolakan != null) ...[
            Card(
              color: Colors.red.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.red.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: Colors.red.shade700),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Catatan / Alasan',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.red.shade900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            booking.alasanPenolakan!,
                            style: TextStyle(color: Colors.red.shade900),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (booking.pengembalianDp != null) ...[
            Card(
              color: Colors.amber.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.amber.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.currency_exchange_rounded,
                      color: Color(0xFFB45309),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Status Pengembalian DP',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            booking.pengembalianDp!,
                            style: const TextStyle(color: Color(0xFF78350F)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          PriceSummaryCard(
            total: booking.total,
            dp: booking.dp,
            sisa: booking.sisa,
          ),
          const SizedBox(height: 12),
          StatusTimeline(currentStatus: booking.status),
          const SizedBox(height: 16),
          _AdminActionSection(
            booking: booking,
            isSubmitting: bookingProvider.isSubmitting,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _AdminActionSection extends StatelessWidget {
  final BookingModel booking;
  final bool isSubmitting;

  const _AdminActionSection({
    required this.booking,
    required this.isSubmitting,
  });

  void _showResult(BuildContext context, String? error, String successMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? successMessage),
        backgroundColor: error != null ? const Color(0xFFDC2626) : null,
      ),
    );
  }

  Future<void> _accept(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Terima Pesanan',
      message:
          'Sistem akan memeriksa bentrok jadwal ballboy sebelum mengubah status ke "Menunggu DP".',
      confirmLabel: 'Terima',
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<BookingProvider>().acceptBooking(booking);
    if (!context.mounted) return;
    _showResult(context, error, 'Pesanan diterima. Menunggu pembayaran DP.');
  }

  Future<void> _reject(BuildContext context) async {
    final reason = await showTextInputDialog(
      context,
      title: 'Tolak Pesanan',
      label: 'Alasan Penolakan',
      hint: 'Contoh: Ballboy sedang tidak tersedia di jam tersebut',
      confirmLabel: 'Tolak Pesanan',
    );
    if (reason == null || !context.mounted) return;
    final error = await context.read<BookingProvider>().rejectBooking(
          bookingId: booking.id,
          alasan: reason,
        );
    if (!context.mounted) return;
    _showResult(context, error, 'Pesanan telah ditolak.');
  }

  Future<void> _verifyDpValid(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Validasi DP',
      message:
          'Pastikan mutasi DP ${AppFormatters.rupiah(booking.dp)} dari "${booking.namaPengirim ?? '-'}" sudah masuk. Lanjut ke status Terjadwal?',
      confirmLabel: 'DP Valid',
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<BookingProvider>().verifyDpValid(booking);
    if (!context.mounted) return;
    _showResult(context, error, 'DP terverifikasi. Pesanan resmi Terjadwal.');
  }

  Future<void> _verifyDpInvalid(BuildContext context) async {
    final reason = await showTextInputDialog(
      context,
      title: 'DP Tidak Valid',
      label: 'Alasan Penolakan DP',
      hint: 'Contoh: Mutasi belum masuk / nominal kurang',
      confirmLabel: 'Kembalikan ke Menunggu DP',
    );
    if (reason == null || !context.mounted) return;
    final error = await context.read<BookingProvider>().verifyDpInvalid(
          bookingId: booking.id,
          alasan: reason,
        );
    if (!context.mounted) return;
    _showResult(
      context,
      error,
      'Status dikembalikan ke Menunggu DP dengan alasan.',
    );
  }

  Future<void> _markJobDone(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Tandai Pekerjaan Selesai',
      message:
          'Ubah status menjadi "Menunggu Pelunasan" agar pelanggan dapat melunasi sisa ${AppFormatters.rupiah(booking.sisa)}?',
      confirmLabel: 'Pekerjaan Selesai',
    );
    if (!ok || !context.mounted) return;
    final error =
        await context.read<BookingProvider>().markJobDone(booking.id);
    if (!context.mounted) return;
    _showResult(
      context,
      error,
      'Pekerjaan ditandai selesai. Menunggu pelunasan pelanggan.',
    );
  }

  Future<void> _confirmPelunasan(BuildContext context, String metode) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Konfirmasi Pelunasan (${metode.toUpperCase()})',
      message:
          'Pastikan pelunasan ${AppFormatters.rupiah(booking.sisa)} via $metode sudah diterima. Selesaikan pesanan?',
      confirmLabel: 'Konfirmasi Lunas',
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<BookingProvider>().confirmPelunasan(
          bookingId: booking.id,
          metode: metode,
        );
    if (!context.mounted) return;
    _showResult(context, error, 'Pelunasan terkonfirmasi. Pesanan Selesai!');
  }

  Future<void> _rejectPelunasan(BuildContext context) async {
    final reason = await showTextInputDialog(
      context,
      title: 'Tolak Verifikasi Pelunasan',
      label: 'Alasan Penolakan',
      hint: 'Contoh: Pembayaran belum masuk / nominal belum sesuai',
      confirmLabel: 'Kembalikan ke Menunggu Pelunasan',
    );
    if (reason == null || !context.mounted) return;
    final error = await context.read<BookingProvider>().rejectPelunasan(
          bookingId: booking.id,
          alasan: reason,
        );
    if (!context.mounted) return;
    _showResult(
      context,
      error,
      'Status dikembalikan ke Menunggu Pelunasan.',
    );
  }

  Future<void> _reschedule(BuildContext context) async {
    final result = await showRescheduleDialog(context, booking: booking);
    if (result == null || !context.mounted) return;
    final error = await context.read<BookingProvider>().rescheduleBooking(
          booking: booking,
          newStartTime: result.newStartTime,
          catatan: result.catatan,
        );
    if (!context.mounted) return;
    _showResult(context, error, 'Jadwal pesanan berhasil diperbarui.');
  }

  Future<void> _cancel(BuildContext context) async {
    final result = await showCancelBookingDialog(
      context,
      booking: booking,
      isAdmin: true,
    );
    if (result == null || !context.mounted) return;
    final error = await context.read<BookingProvider>().cancelBooking(
          booking: booking,
          reasonType: result.reasonType,
          alasan: result.reasonText,
        );
    if (!context.mounted) return;
    _showResult(context, error, 'Pesanan berhasil dibatalkan.');
  }

  Future<void> _recordRefund(BuildContext context) async {
    final note = await showTextInputDialog(
      context,
      title: 'Catat Pengembalian DP',
      label: 'Catatan Transfer Pengembalian',
      hint:
          'Contoh: Sudah ditransfer penuh ${AppFormatters.rupiah(booking.dp)} ke BCA a.n. Pelanggan',
      initialValue:
          'Sudah dikembalikan penuh (${AppFormatters.rupiah(booking.dp)}) - ditransfer manual',
      confirmLabel: 'Simpan Catatan',
    );
    if (note == null || !context.mounted) return;
    final error = await context.read<BookingProvider>().recordDpRefund(
          bookingId: booking.id,
          catatanTransfer: note,
        );
    if (!context.mounted) return;
    _showResult(context, error, 'Catatan pengembalian DP berhasil disimpan.');
  }

  @override
  Widget build(BuildContext context) {
    final actions = <Widget>[];

    switch (booking.status) {
      case BookingStatus.menungguKonfirmasi:
        actions.add(
          FilledButton.icon(
            onPressed: isSubmitting ? null : () => _accept(context),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Terima Pesanan'),
          ),
        );
        actions.add(
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
              side: const BorderSide(color: Color(0xFFDC2626)),
            ),
            onPressed: isSubmitting ? null : () => _reject(context),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Tolak Pesanan'),
          ),
        );
        break;
      case BookingStatus.verifikasiDp:
        actions.add(
          FilledButton.icon(
            onPressed: isSubmitting ? null : () => _verifyDpValid(context),
            icon: const Icon(Icons.verified_rounded),
            label: const Text('DP Valid (Jadwalkan)'),
          ),
        );
        actions.add(
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
              side: const BorderSide(color: Color(0xFFDC2626)),
            ),
            onPressed: isSubmitting ? null : () => _verifyDpInvalid(context),
            icon: const Icon(Icons.close_rounded),
            label: const Text('DP Tidak Valid'),
          ),
        );
        break;
      case BookingStatus.terjadwal:
        actions.add(
          FilledButton.icon(
            onPressed: isSubmitting ? null : () => _markJobDone(context),
            icon: const Icon(Icons.task_alt_rounded),
            label: const Text('Pekerjaan Selesai'),
          ),
        );
        break;
      case BookingStatus.verifikasiPelunasan:
        actions.add(
          FilledButton.icon(
            onPressed: isSubmitting
                ? null
                : () =>
                    _confirmPelunasan(context, AppConstants.metodeTransfer),
            icon: const Icon(Icons.account_balance_rounded),
            label: const Text('Konfirmasi Lunas (Transfer)'),
          ),
        );
        actions.add(
          FilledButton.tonalIcon(
            onPressed: isSubmitting
                ? null
                : () => _confirmPelunasan(context, AppConstants.metodeTunai),
            icon: const Icon(Icons.payments_rounded),
            label: const Text('Konfirmasi Lunas (Tunai)'),
          ),
        );
        actions.add(
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
              side: const BorderSide(color: Color(0xFFDC2626)),
            ),
            onPressed: isSubmitting ? null : () => _rejectPelunasan(context),
            icon: const Icon(Icons.close_rounded),
            label: const Text('Tolak Pelunasan'),
          ),
        );
        break;
      case BookingStatus.dibatalkan:
        if (booking.pengembalianDp != null &&
            !booking.pengembalianDp!.toLowerCase().contains('tidak ada') &&
            !booking.pengembalianDp!.toLowerCase().contains('hangus')) {
          actions.add(
            FilledButton.icon(
              onPressed: isSubmitting ? null : () => _recordRefund(context),
              icon: const Icon(Icons.currency_exchange_rounded),
              label: const Text('Catat Pengembalian DP'),
            ),
          );
        }
        break;
    }

    if (booking.status == BookingStatus.menungguDp ||
        booking.status == BookingStatus.verifikasiDp ||
        booking.status == BookingStatus.terjadwal) {
      actions.add(
        OutlinedButton.icon(
          onPressed: isSubmitting ? null : () => _reschedule(context),
          icon: const Icon(Icons.thunderstorm_outlined),
          label: const Text('Jadwal Ulang (Hujan)'),
        ),
      );
    }

    if (booking.canCancel) {
      actions.add(
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFDC2626),
          ),
          onPressed: isSubmitting ? null : () => _cancel(context),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('Batalkan Pesanan (Ballboy / Hujan)'),
        ),
      );
    }

    if (actions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < actions.length; i++) ...[
          actions[i],
          if (i < actions.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
