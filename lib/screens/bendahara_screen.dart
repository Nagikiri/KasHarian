import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/app_data.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_bar_turunan.dart';
import '../widgets/area_tanya_bendahara.dart';
import '../widgets/dialog_konfirmasi_hapus.dart';
import '../widgets/dialog_persetujuan_ai.dart';
import '../widgets/gelembung_pesan.dart';
import '../widgets/tombol_pill.dart';

class BendaharaScreen extends StatefulWidget {
  final DateTime bulan;

  const BendaharaScreen({super.key, required this.bulan});

  @override
  State<BendaharaScreen> createState() => _BendaharaScreenState();
}

class _BendaharaScreenState extends State<BendaharaScreen> {
  final ScrollController _gulir = ScrollController();
  JenisGagal? _gagal;
  String _pertanyaanTerakhir = '';

  @override
  void dispose() {
    _gulir.dispose();
    super.dispose();
  }

  bool get _menunggu => AppData.pertanyaanMenunggu != null;

  Future<void> _tanya(String pertanyaan) async {
    if (_menunggu) return;
    Future<void> permintaan = AppData.tanyaBendahara(pertanyaan, widget.bulan);
    setState(() {
      _gagal = null;
      _pertanyaanTerakhir = pertanyaan;
    });
    _gulirKeBawah();
    JenisGagal? gagal;
    try {
      await permintaan;
    } on GagalGemini catch (e) {
      gagal = e.jenis;
    } catch (_) {
      gagal = JenisGagal.tidakTersedia;
    }
    if (!mounted) return;
    setState(() => _gagal = gagal);
    _gulirKeBawah();
  }

  Future<void> _mulaiBaru() async {
    bool? setuju = await showDialog<bool>(
      context: context,
      builder: (context) => const DialogKonfirmasiHapus(
        judul: 'Mulai percakapan baru?',
        pesan: 'Riwayat percakapan dengan Bendahara akan dihapus.',
      ),
    );
    if (setuju != true) return;
    await AppData.mulaiPercakapanBaru();
    if (!mounted) return;
    setState(() => _gagal = null);
  }

  void _gulirKeBawah() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_gulir.hasClients) return;
      _gulir.animateTo(
        _gulir.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppData.refreshNotifier,
      builder: (context, nilai, child) => _bangunHalaman(),
    );
  }

  Widget _bangunHalaman() {
    bool bisaMulaiBaru = AppData.percakapanAi.isNotEmpty && !_menunggu;
    return Scaffold(
      backgroundColor: WarnaApp.latar,
      appBar: buatAppBarTurunan(
        'Bendahara AI',
        aksi: [
          if (bisaMulaiBaru)
            IconButton(
              tooltip: 'Mulai percakapan baru',
              icon: const Icon(
                LucideIcons.messageSquarePlus,
                size: 20,
                color: WarnaApp.teksUtama,
              ),
              onPressed: _mulaiBaru,
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _gulir,
              padding: const EdgeInsets.all(JarakApp.tepiHalaman),
              children: _bangunDaftarPesan(),
            ),
          ),
          if (AppData.butuhPersetujuanAi())
            _bangunAiMati()
          else
            AreaTanyaBendahara(
              chip: AppData.chipBendahara(widget.bulan),
              menunggu: _menunggu,
              sisaJatah: AppData.sisaJatah(DateTime.now()),
              onKirim: _tanya,
            ),
        ],
      ),
    );
  }

  Widget _bangunAiMati() {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(JarakApp.tepiHalaman),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Analisis AI dimatikan.', style: TeksApp.isi),
                ),
                const SizedBox(width: JarakApp.j12),
                TombolPill(
                  teks: 'Nyalakan',
                  onTekan: () => mintaPersetujuanAi(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _bangunDaftarPesan() {
    List<Widget> hasil = [];
    if (AppData.percakapanAi.isEmpty) {
      String teksBulan =
          '${namaBulanPanjang[widget.bulan.month - 1]} ${widget.bulan.year}';
      hasil.add(
        _bangunTeks(
          'Halo! Pilih atau tulis pertanyaan di bawah, nanti aku baca '
          'catatan $teksBulan-mu.',
        ),
      );
    }
    for (var pesan in AppData.percakapanAi) {
      hasil.add(_bangunTeks(pesan.teks, dariPengguna: pesan.dariPengguna));
    }
    if (_menunggu) hasil.add(_bangunMenunggu());
    JenisGagal? gagal = _gagal;
    if (gagal != null) hasil.add(_bangunGagal(gagal));
    return hasil;
  }

  Widget _bangunTeks(String teks, {bool dariPengguna = false}) {
    Color warna = dariPengguna ? WarnaApp.diAtasPrimer : WarnaApp.teksUtama;
    return GelembungPesan(
      dariPengguna: dariPengguna,
      child: Text(teks, style: TeksApp.isi.copyWith(color: warna, height: 1.5)),
    );
  }

  Widget _bangunMenunggu() {
    return const GelembungPesan(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: WarnaApp.primer,
            ),
          ),
          SizedBox(width: JarakApp.j8),
          Flexible(
            child: Text(
              'Bendahara sedang membaca catatanmu…',
              style: TeksApp.kecil,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bangunGagal(JenisGagal jenis) {
    String teks = switch (jenis) {
      JenisGagal.kuotaHabis =>
        'Bendahara sedang istirahat karena kuota hari ini habis. '
            'Coba lagi besok.',
      JenisGagal.tanpaInternet =>
        'Tidak ada koneksi internet. Coba lagi setelah tersambung.',
      JenisGagal.terlaluLama => 'Bendahara terlalu lama menjawab. Coba lagi.',
      JenisGagal.tidakTersedia => 'Bendahara sedang tidak tersedia.',
    };
    bool bisaUlang =
        jenis != JenisGagal.kuotaHabis &&
        AppData.sisaJatah(DateTime.now()) > 0 &&
        !AppData.butuhPersetujuanAi();
    return GelembungPesan(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(teks, style: TeksApp.isi),
          if (bisaUlang) ...[
            const SizedBox(height: JarakApp.j8),
            TombolPill(
              teks: 'Coba lagi',
              kecil: true,
              onTekan: () => _tanya(_pertanyaanTerakhir),
            ),
          ],
        ],
      ),
    );
  }
}
