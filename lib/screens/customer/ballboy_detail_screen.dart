import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/ballboy_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/ballboy_avatar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import 'booking_form_screen.dart';

class BallboyDetailScreen extends StatelessWidget {
  final String ballboyId;

  const BallboyDetailScreen({super.key, required this.ballboyId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ballboy = context.watch<BallboyProvider>().findById(ballboyId);

    if (ballboy == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Ballboy')),
        body: const EmptyStateView(
          icon: Icons.person_off_outlined,
          title: 'Data Tidak Ditemukan',
          message: 'Data ballboy ini mungkin sudah dihapus.',
        ),
      );
    }

    final skills = ballboy.daftarKeahlian;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Ballboy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  BallboyAvatar(
                    name: ballboy.nama,
                    radius: 40,
                    aktif: ballboy.aktif,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ballboy.nama,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ActiveStatusBadge(aktif: ballboy.aktif),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${AppFormatters.rupiah(ballboy.tarifPerJam)} / jam',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profil & Pengalaman',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ProfileRow(
                    icon: Icons.badge_outlined,
                    label: 'Usia',
                    value: '${ballboy.usia} tahun',
                  ),
                  const SizedBox(height: 10),
                  _ProfileRow(
                    icon: Icons.work_history_outlined,
                    label: 'Pengalaman',
                    value: ballboy.pengalaman,
                  ),
                  const SizedBox(height: 10),
                  _ProfileRow(
                    icon: Icons.info_outline_rounded,
                    label: 'Status',
                    value: ballboy.aktif ? 'Tersedia untuk dipesan' : 'Sedang nonaktif',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keahlian',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (skills.isEmpty)
                    Text(
                      '-',
                      style: TextStyle(color: Colors.grey.shade600),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: skills
                          .map(
                            (skill) => Chip(
                              avatar: Icon(
                                Icons.check_circle_outline_rounded,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                              label: Text(skill),
                            ),
                          )
                          .toList(),
                    ),
                ],
              ),
            ),
          ),
          if (!ballboy.aktif) ...[
            const SizedBox(height: 12),
            Card(
              color: Colors.amber.shade50,
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: Color(0xFFB45309)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Ballboy ini sedang nonaktif sehingga tidak dapat dipesan saat ini.',
                        style: TextStyle(color: Color(0xFF92400E)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: ballboy.aktif
                ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingFormScreen(ballboy: ballboy),
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.calendar_month_rounded),
            label: Text(
              ballboy.aktif ? 'Pesan Sekarang' : 'Tidak Tersedia',
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 10),
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
