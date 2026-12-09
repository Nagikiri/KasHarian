import 'package:flutter/foundation.dart';

import '../models/app_data.dart';
import 'format.dart';

final ValueNotifier<bool> sembunyikanNominal = ValueNotifier<bool>(false);

bool nominalTersembunyi() =>
    sembunyikanNominal.value && AppData.sembunyiSemuaHalaman;

String _tersembunyi(int nilai) => '${nilai < 0 ? '-' : ''}Rp ••••••';

String rupiahTampil(int nilai) =>
    nominalTersembunyi() ? _tersembunyi(nilai) : formatRupiah(nilai);

String ringkasTampil(int nilai) =>
    nominalTersembunyi() ? _tersembunyi(nilai) : formatRingkas(nilai);

// Khusus Beranda
String rupiahBeranda(int nilai) =>
    sembunyikanNominal.value ? _tersembunyi(nilai) : formatRupiah(nilai);
