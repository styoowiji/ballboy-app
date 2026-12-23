import 'package:ballboy_app/main.dart';
import 'package:ballboy_app/models/booking_model.dart';
import 'package:ballboy_app/utils/constants.dart';
import 'package:ballboy_app/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Perhitungan Total, DP 30%, dan Sisa Bayar akurat', () {
    final pricing = BookingPricing.calculate(tarifPerJam: 50000, durasi: 3);
    expect(pricing.total, 150000);
    expect(pricing.dp, 45000);
    expect(pricing.sisa, 105000);
  });

  test('Validasi nomor HP dan usia ballboy berjalan benar', () {
    expect(AppValidators.phoneNumber('081234567890'), isNull);
    expect(AppValidators.phoneNumber('+6281234567890'), isNull);
    expect(AppValidators.phoneNumber('12345'), isNotNull);

    expect(AppValidators.ballboyAge('17'), isNotNull);
    expect(AppValidators.ballboyAge('18'), isNull);
  });

  test('Aturan pengembalian DP saat pembatalan sesuai ketentuan', () {
    final now = DateTime(2026, 12, 23, 10, 0);
    final farBooking = BookingModel(
      id: 'b1',
      userId: 'u1',
      ballboyId: 'bb1',
      waktuMulai: now.add(const Duration(hours: 30)),
      durasi: 2,
      lokasi: 'Lapangan A',
      catatan: '',
      total: 100000,
      dp: 30000,
      sisa: 70000,
      status: BookingStatus.terjadwal,
    );
    expect(
      farBooking.buildRefundNote(
        reasonType: CancellationReasonType.pelanggan,
        now: now,
      ),
      contains('pengembalian DP penuh'),
    );

    final soonBooking = BookingModel(
      id: 'b2',
      userId: 'u1',
      ballboyId: 'bb1',
      waktuMulai: now.add(const Duration(hours: 12)),
      durasi: 2,
      lokasi: 'Lapangan A',
      catatan: '',
      total: 100000,
      dp: 30000,
      sisa: 70000,
      status: BookingStatus.terjadwal,
    );
    expect(
      soonBooking.buildRefundNote(
        reasonType: CancellationReasonType.pelanggan,
        now: now,
      ),
      contains('DP hangus'),
    );
    expect(
      soonBooking.buildRefundNote(
        reasonType: CancellationReasonType.ballboy,
        now: now,
      ),
      contains('pengembalian DP penuh'),
    );
    expect(
      soonBooking.buildRefundNote(
        reasonType: CancellationReasonType.hujan,
        now: now,
      ),
      contains('pengembalian DP penuh'),
    );
  });

  testWidgets('Menampilkan layar panduan setup saat Firebase belum dikonfigurasi',
      (tester) async {
    await tester.pumpWidget(const BallboyApp(firebaseReady: false));
    expect(find.text('Konfigurasi Firebase Diperlukan'), findsOneWidget);
  });
}
