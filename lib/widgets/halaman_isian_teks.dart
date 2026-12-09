import 'package:flutter/material.dart';

import '../main.dart';
import '../theme/app_theme.dart';
import 'halaman_form.dart';
import 'tombol_utama.dart';

Future<String?> bukaIsianTeks(
  BuildContext context,
  String nilaiAwal, {
  String judul = 'Catatan',
  String petunjuk = 'Tulis catatan',
}) async {
  var hasil = await Navigator.push(
    context,
    buatTransisiHalaman(
      HalamanIsianTeks(nilaiAwal: nilaiAwal, judul: judul, petunjuk: petunjuk),
    ),
  );
  return hasil;
}

class HalamanIsianTeks extends StatefulWidget {
  final String nilaiAwal;
  final String judul;
  final String petunjuk;

  const HalamanIsianTeks({
    super.key,
    required this.nilaiAwal,
    required this.judul,
    required this.petunjuk,
  });

  @override
  State<HalamanIsianTeks> createState() => _HalamanIsianTeksState();
}

class _HalamanIsianTeksState extends State<HalamanIsianTeks> {
  late final TextEditingController _isian = TextEditingController(
    text: widget.nilaiAwal,
  );

  @override
  void dispose() {
    _isian.dispose();
    super.dispose();
  }

  void _simpan() => Navigator.pop(context, _isian.text.trim());

  @override
  Widget build(BuildContext context) {
    return HalamanForm(
      judul: widget.judul,
      isi: SingleChildScrollView(
        padding: const EdgeInsets.all(JarakApp.tepiHalaman),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _isian,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              style: TeksApp.judulHalaman,
              decoration: InputDecoration(hintText: widget.petunjuk),
              onSubmitted: (_) => _simpan(),
            ),
            const SizedBox(height: JarakApp.j16),
            TombolUtama(teks: 'Simpan', onTekan: _simpan),
          ],
        ),
      ),
    );
  }
}
