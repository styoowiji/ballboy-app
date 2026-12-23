import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ballboy_model.dart';
import '../../models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/ballboy_avatar.dart';
import '../../widgets/price_summary_card.dart';
import 'customer_order_detail_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final BallboyModel ballboy;

  const BookingFormScreen({super.key, required this.ballboy});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lokasiController = TextEditingController();
  final _catatanController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _durasi = 2;
  bool _agreeRules = false;

  @override
  void initState() {
    super.initState();
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    _selectedDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  }

  @override
  void dispose() {
    _lokasiController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  DateTime? get _combinedDateTime {
    if (_selectedDate == null || _selectedTime == null) return null;
    return DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final scheduleError = AppValidators.futureSchedule(_combinedDateTime);
    if (scheduleError != null) {
      _showSnack(scheduleError, isError: true);
      return;
    }

    if (!_agreeRules) {
      _showSnack('Centang persetujuan aturan pemesanan terlebih dahulu.', isError: true);
      return;
    }

    final userId = context.read<AuthProvider>().userProfile?.uid;
    if (userId == null) {
      _showSnack('Sesi Anda berakhir. Silakan login kembali.', isError: true);
      return;
    }

    final result = await context.read<BookingProvider>().createBooking(
          userId: userId,
          ballboy: widget.ballboy,
          waktuMulai: _combinedDateTime!,
          durasi: _durasi,
          lokasi: _lokasiController.text,
          catatan: _catatanController.text,
        );

    if (!mounted) return;
    if (result.error != null) {
      _showSnack(result.error!, isError: true);
      return;
    }

    _showSnack('Pesanan berhasil dibuat. Menunggu konfirmasi admin.');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CustomerOrderDetailScreen(bookingId: result.bookingId!),
      ),
    );
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFDC2626) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSubmitting = context.watch<BookingProvider>().isSubmitting;
    final pricing = BookingPricing.calculate(
      tarifPerJam: widget.ballboy.tarifPerJam,
      durasi: _durasi,
    );
    final scheduleError = AppValidators.futureSchedule(_combinedDateTime);

    return Scaffold(
      appBar: AppBar(title: const Text('Form Booking')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    BallboyAvatar(name: widget.ballboy.nama, radius: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.ballboy.nama,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${AppFormatters.rupiah(widget.ballboy.tarifPerJam)} / jam',
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Jadwal Layanan',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(
                      _selectedDate == null
                          ? 'Pilih Tanggal'
                          : AppFormatters.dateShort(_selectedDate!),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.access_time_rounded, size: 18),
                    label: Text(
                      _combinedDateTime == null
                          ? 'Pilih Jam'
                          : AppFormatters.timeOnly(_combinedDateTime!),
                    ),
                  ),
                ),
              ],
            ),
            if (scheduleError != null) ...[
              const SizedBox(height: 6),
              Text(
                scheduleError,
                style: const TextStyle(color: Color(0xFFDC2626), fontSize: 12.5),
              ),
            ],
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              initialValue: _durasi,
              decoration: const InputDecoration(
                labelText: 'Durasi (jam)',
                prefixIcon: Icon(Icons.timer_outlined),
              ),
              items: List.generate(
                AppConstants.maxDurationHours - AppConstants.minDurationHours + 1,
                (index) {
                  final hours = AppConstants.minDurationHours + index;
                  return DropdownMenuItem(
                    value: hours,
                    child: Text('$hours jam'),
                  );
                },
              ),
              onChanged: (value) {
                if (value != null) setState(() => _durasi = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lokasiController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Lokasi Lapangan',
                hintText: 'Nama lapangan, nomor court, alamat singkat',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (v) => AppValidators.requiredField(v, 'Lokasi lapangan'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _catatanController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Contoh: Latihan tenis ganda, harap hadir 10 menit lebih awal',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 16),
            PriceSummaryCard(
              total: pricing.total,
              dp: pricing.dp,
              sisa: pricing.sisa,
              subtitle:
                  '${AppFormatters.rupiah(widget.ballboy.tarifPerJam)} x $_durasi jam',
            ),
            const SizedBox(height: 14),
            Card(
              color: Colors.amber.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.amber.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.rule_rounded, size: 18, color: Color(0xFF92400E)),
                        SizedBox(width: 6),
                        Text(
                          'Aturan Pemesanan & Pembatalan',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppConstants.aturanBookingRingkas,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: Colors.brown.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _agreeRules,
              onChanged: (value) => setState(() => _agreeRules = value ?? false),
              title: const Text(
                'Saya menyetujui aturan pemesanan, pembayaran DP 30%, dan pembatalan di atas.',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: isSubmitting ? null : _submit,
              child: isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Kirim Pesanan'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
