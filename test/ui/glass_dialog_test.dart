import 'package:dr/ui/glass_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('without shader support popups are ordinary dialogs',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: GlassAlertDialog(title: Text('hello'))),
    );
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
