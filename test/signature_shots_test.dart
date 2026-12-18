import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gradebook/app.dart';
import 'package:gradebook/data/store.dart';

Future<void> _loadFonts() async {
  final en = FontLoader('Noto Sans')
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Bold.ttf'));
  await en.load();
  final ar = FontLoader('Almarai')
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/almarai/Almarai-Bold.ttf'));
  await ar.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

const _seed = [
  {
    "id": "1",
    "student": "Layla Nasser",
    "course": "Biology 8B",
    "assignment": "Quiz 3",
    "category": "quiz",
    "score": 18,
    "outOf": 20,
    "weight": 30,
    "date": "2026-12-10",
    "graded": true
  },
  {
    "id": "2",
    "student": "Layla Nasser",
    "course": "Biology 8B",
    "assignment": "Lab report",
    "category": "project",
    "score": 42,
    "outOf": 50,
    "weight": 20,
    "date": "2026-12-12",
    "graded": true
  },
  {
    "id": "3",
    "student": "Layla Nasser",
    "course": "Biology 8B",
    "assignment": "Midterm",
    "category": "exam",
    "score": 78,
    "outOf": 100,
    "weight": 50,
    "date": "2026-12-15",
    "graded": true
  },
  {
    "id": "4",
    "student": "Omar Khalid",
    "course": "Biology 8B",
    "assignment": "Quiz 3",
    "category": "quiz",
    "score": 14,
    "outOf": 20,
    "weight": 30,
    "date": "2026-12-10",
    "graded": true
  },
  {
    "id": "5",
    "student": "Omar Khalid",
    "course": "Biology 8B",
    "assignment": "Midterm",
    "category": "exam",
    "score": 61,
    "outOf": 100,
    "weight": 50,
    "date": "2026-12-15",
    "graded": true
  }
];

void main() {
  testWidgets('home screen with the signature surface', (tester) async {
    debugDisableShadows = false;
    await _loadFonts();
    SharedPreferences.setMockInitialValues({'records': jsonEncode(_seed)});
    final controller = await AppController.load();
    tester.view.physicalSize = const Size(1170, 4800);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/signature.png'));
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/export.png'));
    debugDisableShadows = true;
  });
}
