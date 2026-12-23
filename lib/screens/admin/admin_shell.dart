import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/ballboy_provider.dart';
import '../../providers/booking_provider.dart';
import '../../utils/constants.dart';
import '../shared/profile_screen.dart';
import 'admin_ballboys_screen.dart';
import 'admin_orders_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BallboyProvider>().startListening();
      context.read<BookingProvider>().listenForAdmin();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BookingProvider>();
    final needsAction =
        provider.countByStatus(BookingStatus.menungguKonfirmasi) +
            provider.countByStatus(BookingStatus.verifikasiDp) +
            provider.countByStatus(BookingStatus.verifikasiPelunasan);

    final pages = [
      const AdminOrdersScreen(),
      const AdminBallboysScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: needsAction > 0,
              label: Text('$needsAction'),
              child: const Icon(Icons.assignment_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: needsAction > 0,
              label: Text('$needsAction'),
              child: const Icon(Icons.assignment_rounded),
            ),
            label: 'Pesanan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Ballboy',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
