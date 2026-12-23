import 'package:flutter/material.dart';

import '../models/booking_model.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

Future<String?> showTextInputDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String confirmLabel,
  String? hint,
  String? initialValue,
  int maxLines = 3,
  bool required = true,
}) {
  final controller = TextEditingController(text: initialValue ?? '');
  final formKey = GlobalKey<FormState>();

  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          autofocus: true,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
          ),
          validator: required
              ? (value) => (value == null || value.trim().isEmpty)
                  ? '$label wajib diisi'
                  : null
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              Navigator.pop(ctx, controller.text.trim());
            }
          },
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya, Lanjutkan',
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: isDestructive
              ? FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626))
              : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

class CancelBookingResult {
  final String reasonType;
  final String reasonText;

  const CancelBookingResult({
    required this.reasonType,
    required this.reasonText,
  });
}

Future<CancelBookingResult?> showCancelBookingDialog(
  BuildContext context, {
  required BookingModel booking,
  required bool isAdmin,
}) {
  final reasonController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  String selectedType = isAdmin
      ? CancellationReasonType.ballboy
      : CancellationReasonType.pelanggan;

  return showDialog<CancelBookingResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final previewRefund = booking.buildRefundNote(reasonType: selectedType);

        return AlertDialog(
          title: const Text('Batalkan Pesanan'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alasan pembatalan:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (!isAdmin)
                        ChoiceChip(
                          label: const Text('Kebutuhan Pelanggan'),
                          selected:
                              selectedType == CancellationReasonType.pelanggan,
                          onSelected: (_) => setState(
                            () => selectedType = CancellationReasonType.pelanggan,
                          ),
                        ),
                      if (isAdmin)
                        ChoiceChip(
                          label: const Text('Ballboy Batal'),
                          selected:
                              selectedType == CancellationReasonType.ballboy,
                          onSelected: (_) => setState(
                            () => selectedType = CancellationReasonType.ballboy,
                          ),
                        ),
                      ChoiceChip(
                        label: const Text('Hujan'),
                        selected: selectedType == CancellationReasonType.hujan,
                        onSelected: (_) => setState(
                          () => selectedType = CancellationReasonType.hujan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Text(
                      'Ketentuan DP: $previewRefund',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF92400E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: reasonController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Detail Alasan',
                      hintText: 'Contoh: Acara mendadak / lapangan tergenang',
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Alasan pembatalan wajib diisi'
                            : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Kembali'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    ctx,
                    CancelBookingResult(
                      reasonType: selectedType,
                      reasonText: reasonController.text.trim(),
                    ),
                  );
                }
              },
              child: const Text('Batalkan Pesanan'),
            ),
          ],
        );
      },
    ),
  );
}

class RescheduleResult {
  final DateTime newStartTime;
  final String catatan;

  const RescheduleResult({
    required this.newStartTime,
    required this.catatan,
  });
}

Future<RescheduleResult?> showRescheduleDialog(
  BuildContext context, {
  required BookingModel booking,
}) {
  DateTime selectedDate = booking.waktuMulai.isAfter(DateTime.now())
      ? booking.waktuMulai
      : DateTime.now().add(const Duration(days: 1));
  TimeOfDay selectedTime = TimeOfDay(
    hour: selectedDate.hour,
    minute: selectedDate.minute,
  );
  final noteController = TextEditingController(text: 'Hujan');
  String? errorText;

  return showDialog<RescheduleResult>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final combined = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          selectedTime.hour,
          selectedTime.minute,
        );

        return AlertDialog(
          title: const Text('Jadwal Ulang (Hujan)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Durasi tetap: ${booking.durasi} jam',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate:
                          selectedDate.isBefore(now) ? now : selectedDate,
                      firstDate: now,
                      lastDate: now.add(const Duration(days: 90)),
                    );
                    if (picked != null) {
                      setState(() {
                        selectedDate = picked;
                        errorText = null;
                      });
                    }
                  },
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(AppFormatters.dateFull(selectedDate)),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showTimePicker(
                      context: ctx,
                      initialTime: selectedTime,
                    );
                    if (picked != null) {
                      setState(() {
                        selectedTime = picked;
                        errorText = null;
                      });
                    }
                  },
                  icon: const Icon(Icons.access_time_rounded),
                  label: Text(AppFormatters.timeOnly(combined)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    hintText: 'Contoh: Digeser karena hujan deras',
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorText!,
                    style: const TextStyle(
                      color: Color(0xFFDC2626),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!combined.isAfter(DateTime.now())) {
                  setState(() => errorText = 'Jadwal baru tidak boleh lampau.');
                  return;
                }
                Navigator.pop(
                  ctx,
                  RescheduleResult(
                    newStartTime: combined,
                    catatan: noteController.text.trim(),
                  ),
                );
              },
              child: const Text('Simpan Jadwal'),
            ),
          ],
        );
      },
    ),
  );
}
