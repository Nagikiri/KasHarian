import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasharian/services/gemini_service.dart';

// Bentuk body generateContent, dengan teks jawaban model di dalamnya.
String buatBody(String teksModel) {
  return jsonEncode({
    'candidates': [
      {
        'content': {
          'role': 'model',
          'parts': [
            {'text': teksModel},
          ],
        },
      },
    ],
  });
}

void main() {
  group('bacaJawaban', () {
    test('JSON valid: jawaban dan lanjutan terbaca', () {
      String teks = jsonEncode({
        'jawaban': 'Pengeluaranmu aman.',
        'lanjutan': ['Di mana bisa hemat?', 'Cukup sampai akhir bulan?'],
      });
      var hasil = bacaJawaban(buatBody(teks));
      expect(hasil.jawaban, 'Pengeluaranmu aman.');
      expect(hasil.lanjutan, [
        'Di mana bisa hemat?',
        'Cukup sampai akhir bulan?',
      ]);
    });

    test('JSON rusak: teks mentah jadi jawaban, lanjutan kosong', () {
      var hasil = bacaJawaban(buatBody('Jawaban biasa tanpa JSON'));
      expect(hasil.jawaban, 'Jawaban biasa tanpa JSON');
      expect(hasil.lanjutan, isEmpty);
    });
  });

  group('jenisGagal', () {
    test('429 berarti kuota habis', () {
      expect(jenisGagal(429), JenisGagal.kuotaHabis);
    });

    test('SocketException berarti tanpa internet', () {
      expect(
        jenisGagal(const SocketException('putus')),
        JenisGagal.tanpaInternet,
      );
    });

    test('TimeoutException berarti terlalu lama', () {
      expect(jenisGagal(TimeoutException('lama')), JenisGagal.terlaluLama);
    });

    test('400, 401, 403, dan 5xx berarti tidak tersedia', () {
      for (int status in [400, 401, 403, 500, 503]) {
        expect(jenisGagal(status), JenisGagal.tidakTersedia);
      }
    });
  });
}
