import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:motion_lab/demos/custom_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/widgets/ring_painter.dart';
import 'package:motion_lab/widgets/wave_painter.dart';

void main() {
  group('ImplicitDemo', () {
    testWidgets('box width is between 100 and 220 mid-animation, 220 at end',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));
      expect(tester.getSize(find.byType(AnimatedContainer)).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // starts the animation
      await tester.pump(const Duration(milliseconds: 300));

      final mid = tester.getSize(find.byType(AnimatedContainer)).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedContainer)).width, 220);
    });

    testWidgets('AnimatedOpacity reaches 1.0 after the tap', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      final fade = tester.widget<FadeTransition>(find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      ));
      expect(fade.opacity.value, 1.0);
    });
  });

  group('Explicit and staggered', () {
    testWidgets('explicit demo shows 50 % after 1 s of a 2 s animation',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));
      expect(find.text('0 %'), findsOneWidget);

      await tester.tap(find.text('Forward'));
      await tester.pump(); // first frame: the ticker starts
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('50 %'), findsOneWidget);
    });

    testWidgets('staggered demo box is 200 wide at the end', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byKey(const Key('box'))).width, 200);
    });
  });

  group('Hero and list', () {
    testWidgets('list: add Item 4, then delete it', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // starts the insert animation
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Item 4'), findsOneWidget);

      await tester.pumpAndSettle(); // let the insert finish before tapping
      await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'Item 4'),
        matching: find.byIcon(Icons.delete),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('hero: tapping the first box opens box-0', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

      await tester.tap(find.byKey(const Key('tile-0')));
      await tester.pumpAndSettle();

      expect(find.text('box-0'), findsOneWidget);
    });
  });

  group('Custom', () {
    test('RingPainter.shouldRepaint compares the sweep', () {
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
      expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
    });

    testWidgets('CustomDemo runs for 1 s and paints a WavePainter',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
      await tester.pump(const Duration(seconds: 1)); // not pumpAndSettle: it repeats forever

      expect(tester.takeException(), isNull);
      final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
      expect(paints.any((p) => p.painter is WavePainter), isTrue);
    });
  });
}