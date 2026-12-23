import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ballboy_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ballboy_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/ballboy_avatar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import 'ballboy_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _onlyActive = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<AuthProvider>().userProfile;
    final provider = context.watch<BallboyProvider>();
    final items = _onlyActive ? provider.activeBallboys : provider.ballboys;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Daftar Ballboy'),
            if (user != null)
              Text(
                'Halo, ${user.nama}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: const Text('Hanya Aktif'),
              selected: _onlyActive,
              onSelected: (value) => setState(() => _onlyActive = value),
            ),
          ),
        ],
      ),
      body: Builder(
        builder: (context) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.errorMessage != null) {
            return EmptyStateView(
              icon: Icons.error_outline_rounded,
              title: 'Terjadi Kesalahan',
              message: provider.errorMessage!,
            );
          }
          if (items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.sports_tennis_outlined,
              title: 'Belum Ada Ballboy',
              message:
                  'Saat ini belum ada data ballboy yang tersedia. Silakan cek lagi nanti.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final ballboy = items[index];
              return _BallboyListCard(
                ballboy: ballboy,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BallboyDetailScreen(ballboyId: ballboy.id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _BallboyListCard extends StatelessWidget {
  final BallboyModel ballboy;
  final VoidCallback onTap;

  const _BallboyListCard({
    required this.ballboy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              BallboyAvatar(
                name: ballboy.nama,
                radius: 28,
                aktif: ballboy.aktif,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ballboy.nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ActiveStatusBadge(aktif: ballboy.aktif),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.work_history_outlined,
                          size: 15,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Pengalaman: ${ballboy.pengalaman}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppFormatters.rupiah(ballboy.tarifPerJam)} / jam',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
