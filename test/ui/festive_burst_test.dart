import 'package:dr/ui/festive_burst.dart';
import 'package:dr/ui/seasonal_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    SeasonalOverlay.enabled = false;
    SeasonalOverlay.clock = DateTime.now;
    FestiveBurst.played.clear();
  });

  test('the festive days', () {
    expect(easterSunday(2027), DateTime.utc(2027, 3, 28));
    expect(festivityOn(DateTime(2026, 12, 31)), Festivity.newYear);
    expect(festivityOn(DateTime(2027, 2, 4)), Festivity.carnival);
    expect(festivityOn(DateTime(2027, 2, 9, 23)), Festivity.carnival);
    expect(festivityOn(DateTime(2027, 2, 10)), isNull);
    expect(festivityOn(DateTime(2027, 10, 31)), Festivity.halloween);
  });

  testWidgets('the effect plays once and then is gone', (tester) async {
    SeasonalOverlay.enabled = true;
    SeasonalOverlay.clock = () => DateTime(2027, 10, 31);
    const app = MaterialApp(home: FestiveBurst(child: Text('hello')));
    const effect = Key('festive-burst');

    await tester.pumpWidget(app);
    expect(find.byKey(effect), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(effect), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(app);
    expect(find.byKey(effect), findsNothing);
  });

  testWidgets('the New Year fireworks do not stop', (tester) async {
    SeasonalOverlay.enabled = true;
    SeasonalOverlay.clock = () => DateTime(2026, 12, 31);
    await tester.pumpWidget(
      const MaterialApp(home: FestiveBurst(child: Text('hello'))),
    );
    await tester.pump(const Duration(minutes: 2));
    expect(find.byKey(const Key('festive-burst')), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);
  });
}
