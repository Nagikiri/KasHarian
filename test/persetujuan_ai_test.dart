import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasharian/models/app_data.dart';
import 'package:kasharian/screens/pengaturan_screen.dart';
import 'package:kasharian/widgets/dialog_persetujuan_ai.dart';

// Tombol uji yang membuka dialog persetujuan dan mencatat hasilnya.
Widget _bungkusDialog(List<bool> hasil) {
  return MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async => hasil.add(await mintaPersetujuanAi(context)),
          child: const Text('Buka'),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() => AppData.aiDisetujui = false);

  testWidgets('Batal tidak menyimpan persetujuan', (tester) async {
    List<bool> hasil = [];
    await tester.pumpWidget(_bungkusDialog(hasil));
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Sebelum bertanya ke Bendahara'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(hasil, [false]);
    expect(AppData.aiDisetujui, isFalse);
  });

  testWidgets('Setuju menyimpan persetujuan', (tester) async {
    List<bool> hasil = [];
    await tester.pumpWidget(_bungkusDialog(hasil));
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Setuju'));
    await tester.pumpAndSettle();
    expect(hasil, [true]);
    expect(AppData.aiDisetujui, isTrue);
  });

  testWidgets('sakelar Analisis AI di Pengaturan tanpa dialog', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PengaturanScreen()));
    Finder baris = find.text('Analisis AI');
    await tester.ensureVisible(baris);
    await tester.pumpAndSettle();
    expect(
      find.text('Kirim ringkasan keuangan ke Google Gemini saat bertanya'),
      findsOneWidget,
    );

    await tester.tap(baris);
    await tester.pumpAndSettle();
    expect(AppData.aiDisetujui, isTrue);
    expect(find.text('Sebelum bertanya ke Bendahara'), findsNothing);

    await tester.tap(baris);
    await tester.pumpAndSettle();
    expect(AppData.aiDisetujui, isFalse);
  });
}
