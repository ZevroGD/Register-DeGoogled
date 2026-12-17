import 'package:built_collection/built_collection.dart';
import 'package:dr/app_state.dart';
import 'package:dr/data.dart';
import 'package:dr/ui/dashboard_notifications.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';
import '../../support/test_harness.dart';

void main() {
  setUp(() async {
    await bootstrapTestEnvironment();
  });

  tearDown(resetTestState);

  testWidgets('the dashboard lists every school notification', (tester) async {
    final store = createStore(
      initialState: AppState(
        (b) => b.notificationState.notifications = ListBuilder<Notification>(
          <Notification>[
            buildNotification(id: 1, title: 'Erste Meldung'),
            buildNotification(id: 2, title: 'Zweite Meldung'),
          ],
        ),
      ),
    );

    await pumpApp(
      tester,
      store: store,
      home: const Material(child: DashboardNotificationsSection()),
    );
    await settleFor(tester, duration: const Duration(milliseconds: 200));

    expect(find.byKey(const Key('dashboard-notifications')), findsOneWidget);
    expect(find.text('Erste Meldung'), findsOneWidget);
    expect(find.text('Zweite Meldung'), findsOneWidget);
  });

  testWidgets('without notifications the dashboard shows nothing',
      (tester) async {
    final store = createStore(initialState: AppState());

    await pumpApp(
      tester,
      store: store,
      home: const Material(child: DashboardNotificationsSection()),
    );
    await settleFor(tester, duration: const Duration(milliseconds: 200));

    expect(find.byKey(const Key('dashboard-notifications')), findsNothing);
  });
}
