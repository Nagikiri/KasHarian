import 'dart:convert';

class PesanAi {
  int? id;
  final bool dariPengguna;
  final String teks;
  final DateTime waktu;
  // Pertanyaan lanjutan dari Gemini, hanya untuk pesan Bendahara. Disimpan sebagai teks JSON.
  final List<String> lanjutan;

  PesanAi({
    this.id,
    required this.dariPengguna,
    required this.teks,
    required this.waktu,
    this.lanjutan = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dari_pengguna': dariPengguna ? 1 : 0,
      'teks': teks,
      'waktu': waktu.toIso8601String(),
      'lanjutan': jsonEncode(lanjutan),
    };
  }

  factory PesanAi.fromMap(Map<String, dynamic> map) {
    String? lanjutan = map['lanjutan'];
    return PesanAi(
      id: map['id'],
      dariPengguna: map['dari_pengguna'] == 1,
      teks: map['teks'],
      waktu: DateTime.parse(map['waktu']),
      lanjutan: lanjutan == null
          ? const []
          : List<String>.from(jsonDecode(lanjutan)),
    );
  }
}
