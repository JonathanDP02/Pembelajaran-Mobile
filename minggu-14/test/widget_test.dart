import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:minggu_14/main.dart';

void main() {
  testWidgets('telemetry nonaktif secara default dan tombol uji disabled', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(telemetryEnabled: false));

    expect(find.text('Firebase belum dikonfigurasi'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
  });
}
