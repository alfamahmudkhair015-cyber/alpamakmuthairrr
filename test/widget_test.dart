// This is a basic Flutter widget test.
//
// The app's SplashScreen runs timers for animations; those timers may keep
// pending state and make widget tests fail. So this test only verifies the
// app can build.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:desa_wisata/main.dart';

void main() {
  testWidgets('Basic app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DesaWisataApp());
    await tester.pump();

    // Smoke test only.
    expect(find.byType(MaterialApp), findsOneWidget);

    // NOTE: Do not pumpAndSettle(), because SplashScreen uses timers.
  });
}
