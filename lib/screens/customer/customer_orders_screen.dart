import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/booking_model.dart';
import '../../providers/ballboy_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/booking_card.dart';
import '../../widgets/empty_state.dart';
import 'customer_order_detail_screen.dart';

class CustomerOrdersScreen extends StatelessWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final ballboyProvider = context.watch<BallboyProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pesanan Saya'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Aktif (${bookingProvider.activeBookings.length})'),
              Tab(text: 'Riwayat (${bookingProvider.historyBookings.length})'),
            ],
          ),
        ),
        body: Builder(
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

            return TabBarView(
              children: [
                _OrderListTab(
                  bookings: bookingProvider.activeBookings,
                  ballboyProvider: ballboyProvider,
                  emptyTitle: 'Belum Ada Pesanan Aktif',
                  emptyMessage:
                      'Pilih ballboy di tab Beranda untuk mulai membuat pesanan baru.',
                ),
                _OrderListTab(
                  bookings: bookingProvider.historyBookings,
                  ballboyProvider: ballboyProvider,
                  emptyTitle: 'Riwayat Kosong',
                  emptyMessage:
                      'Pesanan yang selesai, ditolak, atau dibatalkan akan muncul di sini.',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OrderListTab extends StatelessWidget {
  final List<BookingModel> bookings;
  final BallboyProvider ballboyProvider;
  final String emptyTitle;
  final String emptyMessage;

  const _OrderListTab({
    required this.bookings,
    required this.ballboyProvider,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyStateView(
        icon: Icons.receipt_long_outlined,
        title: emptyTitle,
        message: emptyMessage,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final ballboy = ballboyProvider.findById(booking.ballboyId);
        return BookingCard(
          booking: booking,
          ballboyName: ballboy?.nama ?? 'Ballboy',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CustomerOrderDetailScreen(bookingId: booking.id),
              ),
            );
          },
        );
      },
    );
  }
}
