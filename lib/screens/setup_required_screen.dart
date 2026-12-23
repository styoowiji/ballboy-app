import 'package:flutter/material.dart';

class SetupRequiredScreen extends StatelessWidget {
  final String? errorDetail;

  const SetupRequiredScreen({super.key, this.errorDetail});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Konfigurasi Firebase Diperlukan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(Icons.cloud_off_rounded, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'Aplikasi belum terhubung ke Firebase',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Ikuti langkah berikut di terminal dalam folder ballboy_app untuk menghubungkan proyek Firebase Anda:',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade700),
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: SelectableText(
                '1. Buat proyek di Firebase Console\n'
                '2. Aktifkan Authentication (Email/Password)\n'
                '3. Buat Cloud Firestore Database\n'
                '4. Jalankan perintah:\n'
                '   dart pub global activate flutterfire_cli\n'
                '   flutterfire configure\n'
                '5. Pasang firestore.rules di Firebase Console\n'
                '6. Jalankan ulang aplikasi (flutter run)',
                style: TextStyle(height: 1.5, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          if (errorDetail != null && errorDetail!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  errorDetail!,
                  style: TextStyle(color: Colors.red.shade900, fontSize: 12.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
