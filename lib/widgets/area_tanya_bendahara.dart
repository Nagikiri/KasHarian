import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../config/app_config.dart';
import '../theme/app_theme.dart';
import 'tombol_pill.dart';

// Area bawah halaman Bendahara: chip pertanyaan, kolom ketik, lalu info jatah.
// Kolom ketik ini pengecualian aturan isian, karena pola chat standar memang mengetik di bawah.
class AreaTanyaBendahara extends StatefulWidget {
  final List<String> chip;
  final bool menunggu;
  final int sisaJatah;
  final ValueChanged<String> onKirim;

  const AreaTanyaBendahara({
    super.key,
    required this.chip,
    required this.menunggu,
    required this.sisaJatah,
    required this.onKirim,
  });

  @override
  State<AreaTanyaBendahara> createState() => _AreaTanyaBendaharaState();
}

class _AreaTanyaBendaharaState extends State<AreaTanyaBendahara> {
  final TextEditingController _isian = TextEditingController();

  @override
  void dispose() {
    _isian.dispose();
    super.dispose();
  }

  bool get _bolehTanya => !widget.menunggu && widget.sisaJatah > 0;

  void _kirim() {
    String pertanyaan = _isian.text.trim();
    if (pertanyaan.isEmpty || !_bolehTanya) return;
    _isian.clear();
    widget.onKirim(pertanyaan);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: WarnaApp.latar,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                JarakApp.tepiHalaman,
                JarakApp.j12,
                JarakApp.tepiHalaman,
                JarakApp.j8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: JarakApp.j8,
                    runSpacing: JarakApp.j8,
                    children: [
                      // Chip yang lebih lebar dari layar (misalnya nama impian panjang) mengecil, tidak meluap.
                      for (var pertanyaan in widget.chip)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: TombolPill(
                            teks: pertanyaan,
                            onTekan: _bolehTanya
                                ? () => widget.onKirim(pertanyaan)
                                : null,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: JarakApp.j12),
                  _bangunKolom(),
                  Text(
                    _teksJatah(),
                    style: TeksApp.kecil.copyWith(color: WarnaApp.teksKedua),
                  ),
                  const SizedBox(height: JarakApp.j4),
                  const Text(
                    'Jawaban disusun dari catatan keuanganmu dan tidak '
                    'menggantikan saran dari ahli keuangan.',
                    style: TeksApp.mini,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Mode contoh tidak mengurangi jatah, jadi jumlah sisa tidak ditampilkan.
  String _teksJatah() {
    if (AppConfig.modeContohAi) return 'Mode contoh, jawaban belum memakai AI';
    if (widget.sisaJatah <= 0) {
      return 'Jatah pertanyaan hari ini sudah habis. Besok bisa bertanya lagi.';
    }
    return '${widget.sisaJatah} pertanyaan tersisa hari ini';
  }

  Widget _bangunKolom() {
    bool bisaKirim = _bolehTanya && _isian.text.trim().isNotEmpty;
    return TextField(
      controller: _isian,
      enabled: widget.sisaJatah > 0,
      maxLength: 150,
      minLines: 1,
      maxLines: 3,
      textInputAction: TextInputAction.send,
      style: TeksApp.isi,
      decoration: InputDecoration(
        hintText: 'Tulis pertanyaan soal keuanganmu',
        counterStyle: TeksApp.mini,
        suffixIcon: IconButton(
          tooltip: 'Kirim',
          icon: Icon(
            LucideIcons.send,
            size: 20,
            color: bisaKirim ? WarnaApp.primer : WarnaApp.teksNonaktif,
          ),
          onPressed: bisaKirim ? _kirim : null,
        ),
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => _kirim(),
    );
  }
}
