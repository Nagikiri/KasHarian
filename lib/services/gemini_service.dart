import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/app_config.dart';
import '../models/pesan_ai.dart';

// Hasil satu jawaban Bendahara: teks jawaban dan 2–3 pertanyaan lanjutan.
typedef JawabanAi = ({String jawaban, List<String> lanjutan});

enum JenisGagal { kuotaHabis, tanpaInternet, terlaluLama, tidakTersedia }

// Dilempar ke layar supaya pesan gagalnya bisa dipilih sesuai jenisnya.
class GagalGemini implements Exception {
  final JenisGagal jenis;

  GagalGemini(this.jenis);
}

// galat bisa berupa kode status HTTP (int) atau exception dari HttpClient.
JenisGagal jenisGagal(Object galat) {
  if (galat == 429) return JenisGagal.kuotaHabis;
  if (galat is SocketException) return JenisGagal.tanpaInternet;
  if (galat is TimeoutException) return JenisGagal.terlaluLama;
  return JenisGagal.tidakTersedia;
}

// Membaca body balasan generateContent. Kalau JSON jawabannya rusak, teks mentahnya tetap dipakai.
JawabanAi bacaJawaban(String body) {
  Map<String, dynamic> data = jsonDecode(body);
  String teks = '';
  for (var bagian in data['candidates'][0]['content']['parts']) {
    // Bagian "thought" adalah catatan berpikir model, bukan jawaban.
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
  // Dipakai sekali saat model utama membalas 429 (kuota model itu habis).
  static const String modelCadangan = 'gemini-3.1-flash-lite';
  static const String _alamat =
      'https://generativelanguage.googleapis.com/v1beta/models';
  static const Duration _batasWaktu = Duration(seconds: 20);
  static const String _instruksi =
      'Kamu Bendahara, asisten keuangan pribadi di aplikasi KasHarian. '
      'Jawab hanya soal keuangan pengguna berdasarkan data yang diberikan. '
      'Jawab singkat, maksimal sekitar 120 kata, ramah, tanpa format '
      'markdown berat. Kalau ditanya di luar keuangan, tolak dengan sopan.';

  // riwayat berisi tanya-jawab terakhir (pengguna lalu Bendahara), paling lama di depan.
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
    // Pesan berurutan dari peran yang sama digabung, karena Gemini meminta peran bergantian.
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

  // Key dikirim lewat header, bukan di URL, supaya tidak tercatat di log alamat.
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
