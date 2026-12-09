import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/app_config.dart';
import '../models/pesan_ai.dart';

typedef JawabanAi = ({String jawaban, List<String> lanjutan});

enum JenisGagal { kuotaHabis, tanpaInternet, terlaluLama, tidakTersedia }

class GagalGemini implements Exception {
  final JenisGagal jenis;

  GagalGemini(this.jenis);
}

JenisGagal jenisGagal(Object galat) {
  if (galat == 429) return JenisGagal.kuotaHabis;
  if (galat is SocketException) return JenisGagal.tanpaInternet;
  if (galat is TimeoutException) return JenisGagal.terlaluLama;
  return JenisGagal.tidakTersedia;
}

// Baca jawaban dari Gemini
JawabanAi bacaJawaban(String body) {
  Map<String, dynamic> data = jsonDecode(body);
  String teks = '';
  for (var bagian in data['candidates'][0]['content']['parts']) {
    if (bagian['thought'] == true) continue;
    teks += bagian['text'] ?? '';
  }
  try {
    Map<String, dynamic> isi = jsonDecode(teks);
    return (
      jawaban: isi['jawaban'] as String,
      lanjutan: List<String>.from(isi['lanjutan']).take(3).toList(),
    );
  } catch (_) {
    return (jawaban: teks.trim(), lanjutan: <String>[]);
  }
}

class GeminiService {
  static const String modelUtama = 'gemini-3.5-flash-lite';
  // Model cadangan saat kuota habis
  static const String modelCadangan = 'gemini-3.1-flash-lite';
  static const String _alamat =
      'https://generativelanguage.googleapis.com/v1beta/models';
  static const Duration _batasWaktu = Duration(seconds: 20);
  static const String _instruksi =
      'Kamu Bendahara, asisten keuangan pribadi di aplikasi KasHarian. '
      'Jawab hanya soal keuangan pengguna berdasarkan data yang diberikan. '
      'Jawab singkat, maksimal sekitar 120 kata, ramah, tanpa format '
      'markdown berat. Kalau ditanya di luar keuangan, tolak dengan sopan.';

  static Future<JawabanAi> tanya(
    String rekap,
    List<PesanAi> riwayat,
    String pertanyaan,
  ) async {
    Map<String, dynamic> isi = _buatIsi(rekap, riwayat, pertanyaan);
    try {
      var (status, body) = await _kirim(modelUtama, isi).timeout(_batasWaktu);
      if (status == 429) {
        (status, body) = await _kirim(modelCadangan, isi).timeout(_batasWaktu);
      }
      if (status != 200) throw GagalGemini(jenisGagal(status));
      return bacaJawaban(body);
    } on GagalGemini {
      rethrow;
    } catch (e) {
      throw GagalGemini(jenisGagal(e));
    }
  }

  static Map<String, dynamic> _buatIsi(
    String rekap,
    List<PesanAi> riwayat,
    String pertanyaan,
  ) {
    List<Map<String, dynamic>> contents = [];
    // Gabung pesan dari peran sama
    void tambah(String peran, String teks) {
      if (contents.isNotEmpty && contents.last['role'] == peran) {
        contents.last['parts'].add({'text': teks});
      } else {
        contents.add({
          'role': peran,
          'parts': [
            {'text': teks},
          ],
        });
      }
    }

    tambah('user', 'Data keuangan saya:\n$rekap');
    for (var pesan in riwayat) {
      tambah(pesan.dariPengguna ? 'user' : 'model', pesan.teks);
    }
    tambah('user', pertanyaan);

    return {
      'systemInstruction': {
        'parts': [
          {'text': _instruksi},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'jawaban': {'type': 'STRING'},
            'lanjutan': {
              'type': 'ARRAY',
              'description':
                  'Pertanyaan lanjutan yang mungkin ditanyakan pengguna, '
                  'masing-masing maksimal sekitar 40 karakter',
              'items': {'type': 'STRING'},
              'minItems': 2,
              'maxItems': 3,
            },
          },
          'required': ['jawaban', 'lanjutan'],
        },
        'maxOutputTokens': 512,
      },
    };
  }

  // Kirim pertanyaan ke Gemini
  static Future<(int, String)> _kirim(
    String model,
    Map<String, dynamic> isi,
  ) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.parse('$_alamat/$model:generateContent'),
      );
      request.headers.contentType = ContentType.json;
      request.headers.set('x-goog-api-key', AppConfig.geminiKey);
      request.add(utf8.encode(jsonEncode(isi)));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      return (response.statusCode, body);
    } finally {
      client.close();
    }
  }
}
