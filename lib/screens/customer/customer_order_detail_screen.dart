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
import '../../widgets/payment_info_card.dart';
import '../../widgets/price_summary_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/status_timeline.dart';

class CustomerOrderDetailScreen extends StatelessWidget {
  final String bookingId;

  const CustomerOrderDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final ballboyProvider = context.watch<BallboyProvider>();
    final booking = bookingProvider.findById(bookingId);

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Pesanan')),
        body: const EmptyStateView(
          icon: Icons.receipt_long_outlined,
          title: 'Pesanan Tidak Ditemukan',
          message: 'Data pesanan tidak tersedia atau sedang dimuat.',
        ),
      );
    }

    final ballboy = ballboyProvider.findById(booking.ballboyId);
    final ballboyName = ballboy?.nama ?? 'Ballboy';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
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
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Jadwal',
                    value: AppFormatters.scheduleRange(
                      booking.waktuMulai,
                      booking.durasi,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi',
                    value: booking.lokasi,
                  ),
                  if (booking.catatan.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _DetailRow(
                      icon: Icons.notes_rounded,
                      label: 'Catatan',
                      value: booking.catatan,
                    ),
                  ],
                  if (booking.namaPengirim != null) ...[
                    const SizedBox(height: 10),
                    _DetailRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Nama Pengirim DP',
                      value: booking.namaPengirim!,
                    ),
                  ],
                  if (booking.metodePelunasan != null) ...[
                    const SizedBox(height: 10),
                    _DetailRow(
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
          if (booking.status == BookingStatus.menungguDp) ...[
            PaymentInfoCard(
              title: 'Transfer DP 30% ke Rekening / QRIS',
              nominalLabel: 'Nominal DP: ${AppFormatters.rupiah(booking.dp)}',
            ),
            const SizedBox(height: 12),
          ],
          if (booking.status == BookingStatus.menungguPelunasan) ...[
            PaymentInfoCard(
              title: 'Pelunasan Sisa 70% (Transfer / Tunai)',
              nominalLabel:
                  'Nominal Pelunasan: ${AppFormatters.rupiah(booking.sisa)}',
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
          _CustomerActionSection(
            booking: booking,
            isSubmitting: bookingProvider.isSubmitting,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _CustomerActionSection extends StatelessWidget {
  final BookingModel booking;
  final bool isSubmitting;

  const _CustomerActionSection({
    required this.booking,
    required this.isSubmitting,
  });

  Future<void> _handlePayDp(BuildContext context) async {
    final namaPengirim = await showTextInputDialog(
      context,
      title: 'Konfirmasi Pembayaran DP',
      label: 'Nama Pengirim Rekening / E-Wallet',
      hint: 'Contoh: Budi Santoso',
      initialValue: booking.namaPengirim,
      confirmLabel: 'Kirim Konfirmasi',
      maxLines: 1,
    );
    if (namaPengirim == null || !context.mounted) return;

    final error = await context.read<BookingProvider>().submitDpPayment(
          bookingId: booking.id,
          namaPengirim: namaPengirim,
        );
    if (!context.mounted) return;
    _showResult(
      context,
      error,
      'Konfirmasi DP terkirim. Menunggu verifikasi admin.',
    );
  }

  Future<void> _handlePayOff(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Konfirmasi Pelunasan',
      message:
          'Apakah Anda sudah melunasi sisa biaya ${AppFormatters.rupiah(booking.sisa)} melalui transfer atau tunai?',
      confirmLabel: 'Saya Sudah Lunas',
    );
    if (!confirmed || !context.mounted) return;

    final error =
        await context.read<BookingProvider>().submitPelunasan(booking.id);
    if (!context.mounted) return;
    _showResult(
      context,
      error,
      'Konfirmasi pelunasan terkirim. Menunggu verifikasi admin.',
    );
  }

  Future<void> _handleCancel(BuildContext context) async {
    final result = await showCancelBookingDialog(
      context,
      booking: booking,
      isAdmin: false,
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

  void _showResult(BuildContext context, String? error, String successMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? successMessage),
        backgroundColor: error != null ? const Color(0xFFDC2626) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttons = <Widget>[];

    if (booking.status == BookingStatus.menungguDp) {
      buttons.add(
        FilledButton.icon(
          onPressed: isSubmitting ? null : () => _handlePayDp(context),
          icon: const Icon(Icons.payments_outlined),
          label: const Text('Saya Sudah Bayar DP'),
        ),
      );
    }

    if (booking.status == BookingStatus.menungguPelunasan) {
      buttons.add(
        FilledButton.icon(
          onPressed: isSubmitting ? null : () => _handlePayOff(context),
          icon: const Icon(Icons.verified_outlined),
          label: const Text('Saya Sudah Lunas'),
        ),
      );
    }

    if (booking.canCancel) {
      buttons.add(
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFDC2626),
            side: const BorderSide(color: Color(0xFFDC2626)),
          ),
          onPressed: isSubmitting ? null : () => _handleCancel(context),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('Batalkan Pesanan'),
        ),
      );
    }

    if (buttons.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < buttons.length; i++) ...[
          buttons[i],
          if (i < buttons.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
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
