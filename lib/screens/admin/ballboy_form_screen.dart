import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/ballboy_model.dart';
import '../../providers/ballboy_provider.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';

class BallboyFormScreen extends StatefulWidget {
  final BallboyModel? ballboy;

  const BallboyFormScreen({super.key, this.ballboy});

  @override
  State<BallboyFormScreen> createState() => _BallboyFormScreenState();
}

class _BallboyFormScreenState extends State<BallboyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _usiaController;
  late final TextEditingController _keahlianController;
  late final TextEditingController _pengalamanController;
  late final TextEditingController _tarifController;
  late bool _aktif;

  bool get _isEdit => widget.ballboy != null;

  @override
  void initState() {
    super.initState();
    final b = widget.ballboy;
    _namaController = TextEditingController(text: b?.nama ?? '');
    _usiaController = TextEditingController(text: b?.usia.toString() ?? '');
    _keahlianController = TextEditingController(text: b?.keahlian ?? '');
    _pengalamanController = TextEditingController(text: b?.pengalaman ?? '');
    _tarifController =
        TextEditingController(text: b?.tarifPerJam.toString() ?? '');
    _aktif = b?.aktif ?? true;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _usiaController.dispose();
    _keahlianController.dispose();
    _pengalamanController.dispose();
    _tarifController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final ballboy = BallboyModel(
      id: widget.ballboy?.id ?? '',
      nama: _namaController.text.trim(),
      usia: int.parse(_usiaController.text.trim()),
      keahlian: _keahlianController.text.trim(),
      pengalaman: _pengalamanController.text.trim(),
      tarifPerJam: int.parse(
        _tarifController.text.replaceAll(RegExp(r'[^0-9]'), ''),
      ),
      aktif: _aktif,
    );

    final error = await context.read<BallboyProvider>().saveBallboy(ballboy);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEdit
              ? 'Data ballboy berhasil diperbarui.'
              : 'Ballboy baru berhasil ditambahkan.',
        ),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<BallboyProvider>().isSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Ballboy' : 'Tambah Ballboy'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _namaController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) => AppValidators.requiredField(v, 'Nama lengkap'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _usiaController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Usia (minimal ${AppConstants.minBallboyAge} tahun)',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: AppValidators.ballboyAge,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pengalamanController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Pengalaman',
                hintText: 'Contoh: 2 tahun turnamen kampus',
                prefixIcon: Icon(Icons.work_history_outlined),
              ),
              validator: (v) => AppValidators.requiredField(v, 'Pengalaman'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _keahlianController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Keahlian (pisahkan dengan koma)',
                hintText: 'Contoh: Tenis, Padel, Cepat & Responsif',
                prefixIcon: Icon(Icons.star_outline_rounded),
              ),
              validator: (v) => AppValidators.requiredField(v, 'Keahlian'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _tarifController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Tarif per Jam (Rp)',
                hintText: 'Contoh: 50000',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: AppValidators.hourlyRate,
            ),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                value: _aktif,
                onChanged: (value) => setState(() => _aktif = value),
                title: const Text(
                  'Status Aktif',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  _aktif
                      ? 'Dapat dipesan oleh pelanggan'
                      : 'Tidak tersedia untuk pemesanan baru',
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: isSaving ? null : _save,
              child: isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(_isEdit ? 'Simpan Perubahan' : 'Tambahkan Ballboy'),
            ),
          ],
        ),
      ),
    );
  }
}
