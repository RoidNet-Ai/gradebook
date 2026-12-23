// ignore_for_file: unused_element, unused_import
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gradebook/app.dart';
import 'package:gradebook/core/theme.dart';
import 'package:gradebook/data/store.dart';
import 'package:gradebook/ui/settings_page.dart';
import 'package:gradebook/ui/tools_page.dart';
import 'package:gradebook/ui/record_editor.dart';
import 'package:clock/clock.dart';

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

Future<AppController> _boot({bool arabic = false}) async {
  SharedPreferences.setMockInitialValues({
    'records': jsonEncode(_seed),
    if (arabic) 'language': 'ar',
  });
  return AppController.load();
}

void _size(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 4800);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _shell(WidgetTester tester, AppController controller) async {
  await tester.pumpWidget(RoidApp(controller: controller));
  // Two pumps: the first frame starts any animated appearance (an error line,
  // a fade) and the second lands it. A single pump captures the frame where the
  // new thing is present in the tree but still transparent, which is how a
  // reserved-but-blank error line was mistaken for a defect.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// A single page in the app's own theme and scope, so a capture does not depend
/// on tapping through an animated shell.
Future<void> _page(WidgetTester tester, AppController controller, Widget page) async {
  await tester.pumpWidget(
    AppScope(
      controller: controller,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(
            controller.spec,
            Brightness.light,
            arabic: controller.arabic,
          ),
          locale: controller.arabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(body: page),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// The instant these frames are drawn at.
///
/// lib/ reads the date through package:clock, so a frame drawn from the real
/// clock is a picture of the day the capture ran: it fails the next morning and
/// a re-shoot that changed nothing looks like a change. 20 December 2026 sits
/// mid-period for this app, which is why the seed data is written around it.
final _today = DateTime(2026, 12, 20, 9);

/// Runs [body] with the app's clock pinned to [_today].
Future<void> _pinned(Future<void> Function() body) =>
    withClock(Clock.fixed(_today), body);

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  // The control. It is not the app: it is a fixed screen drawn through the same
  // capture path, holding the two things that went wrong in this harness before
  // (a title drawn by the harness above the app's own, and an error line caught
  // mid-fade). If the control image shows either, the harness is the suspect
  // and the app captures are not evidence.
  testWidgets('control screen', (tester) => _pinned(() async {
    debugDisableShadows = false;
    final controller = await _boot();
    _size(tester);
    await _page(
      tester,
      controller,
      const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('Control screen', style: TextStyle(fontSize: 28)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Title',
                errorText: 'This field is required',
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/control.png'),
    );
    debugDisableShadows = true;
  }));
}
