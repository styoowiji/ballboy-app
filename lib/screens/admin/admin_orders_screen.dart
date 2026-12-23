import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/ballboy_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/empty_state.dart';
import 'admin_order_detail_screen.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  static const String _allFilter = 'Semua';
  String _selectedStatus = _allFilter;

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final ballboyProvider = context.watch<BallboyProvider>();
    final filters = [_allFilter, ...BookingStatus.all];

    final filtered = _selectedStatus == _allFilter
        ? bookingProvider.bookings
        : bookingProvider.bookings
            .where((b) => b.status == _selectedStatus)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Pesanan (Admin)'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final status = filters[index];
                final count = status == _allFilter
                    ? bookingProvider.bookings.length
                    : bookingProvider.countByStatus(status);
                final isSelected = _selectedStatus == status;
                return ChoiceChip(
                  label: Text('$status ($count)'),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedStatus = status),
                );
              },
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (bookingProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (bookingProvider.errorMessage != null) {
                  return EmptyStateView(
                    icon: Icons.error_outline_rounded,
                    title: 'Gagal Memuat Pesanan',
                    message: bookingProvider.errorMessage!,
                  );
                }
                if (filtered.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.inbox_outlined,
                    title: 'Tidak Ada Pesanan',
                    message: _selectedStatus == _allFilter
                        ? 'Belum ada pesanan masuk dari pelanggan.'
                        : 'Tidak ada pesanan dengan status "$_selectedStatus".',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final booking = filtered[index];
                    final ballboy = ballboyProvider.findById(booking.ballboyId);
                    final customer =
                        bookingProvider.findUserById(booking.userId);
                    return BookingCard(
                      booking: booking,
                      ballboyName: ballboy?.nama ?? 'Ballboy',
                      customerName: customer?.nama ?? 'Pelanggan',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AdminOrderDetailScreen(bookingId: booking.id),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
