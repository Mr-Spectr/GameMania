import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:game_mania/main.dart';

void main() {
  testWidgets('Game Mania home screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const GameManiaApp());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(GameManiaHomePage), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
