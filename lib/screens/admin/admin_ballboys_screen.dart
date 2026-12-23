import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/ballboy_model.dart';
import '../../providers/ballboy_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/action_dialogs.dart';
import '../../widgets/ballboy_avatar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_badge.dart';
import 'ballboy_form_screen.dart';

class AdminBallboysScreen extends StatelessWidget {
  const AdminBallboysScreen({super.key});

  Future<void> _toggleActive(BuildContext context, BallboyModel ballboy) async {
    final willActivate = !ballboy.aktif;
    final confirmed = await showConfirmDialog(
      context,
      title: willActivate ? 'Aktifkan Ballboy' : 'Nonaktifkan Ballboy',
      message: willActivate
          ? 'Aktifkan kembali ${ballboy.nama} agar dapat dipesan pelanggan?'
          : 'Nonaktifkan ${ballboy.nama}? Pelanggan tidak akan bisa membuat pesanan baru untuk ballboy ini.',
      confirmLabel: willActivate ? 'Aktifkan' : 'Nonaktifkan',
      isDestructive: !willActivate,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<BallboyProvider>().toggleActive(ballboy);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ??
              (willActivate
                  ? '${ballboy.nama} berhasil diaktifkan.'
                  : '${ballboy.nama} berhasil dinonaktifkan.'),
        ),
        backgroundColor: error != null ? const Color(0xFFDC2626) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BallboyProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Ballboy')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const BallboyFormScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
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
          if (provider.ballboys.isEmpty) {
            return const EmptyStateView(
              icon: Icons.groups_outlined,
              title: 'Belum Ada Data Ballboy',
              message: 'Tekan tombol Tambah untuk menambahkan ballboy baru.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: provider.ballboys.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final ballboy = provider.ballboys[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          BallboyAvatar(
                            name: ballboy.nama,
                            radius: 24,
                            aktif: ballboy.aktif,
                          ),
                          const SizedBox(width: 12),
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
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ActiveStatusBadge(aktif: ballboy.aktif),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${ballboy.usia} th • ${ballboy.pengalaman}',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  '${AppFormatters.rupiah(ballboy.tarifPerJam)} / jam',
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      BallboyFormScreen(ballboy: ballboy),
                                ),
                              );
                            },
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Ubah'),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: ballboy.aktif
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF16A34A),
                            ),
                            onPressed: provider.isSaving
                                ? null
                                : () => _toggleActive(context, ballboy),
                            icon: Icon(
                              ballboy.aktif
                                  ? Icons.block_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 18,
                            ),
                            label: Text(
                              ballboy.aktif ? 'Nonaktifkan' : 'Aktifkan',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
