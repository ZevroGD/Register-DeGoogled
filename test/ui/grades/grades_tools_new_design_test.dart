import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:built_redux/built_redux.dart';
import 'package:dr/actions/app_actions.dart';
import 'package:dr/app_state.dart';
import 'package:dr/container/days_container.dart';
import 'package:dr/container/grades_page_container.dart';
import 'package:dr/data.dart';
import 'package:dr/main.dart' show nestedNavKey, scaffoldKey;
import 'package:dr/middleware/middleware.dart';
import 'package:dr/theme_controller.dart';
import 'package:dr/ui/glass_surface.dart';
import 'package:dr/ui/grade_calculator.dart';
import 'package:dr/ui/grades_chart_page.dart';
import 'package:dr/ui/grades_chart_page_new.dart';
import 'package:dr/ui/target_grade_calculator.dart';
import 'package:dr/utc_date_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_scaffold/responsive_scaffold.dart';

import '../../support/fixtures.dart';
import '../../support/test_harness.dart';

const _phone = Size(360, 640);
const _wide = Size(1280, 800);

AppState _state({
  String languageCode = 'de',
  void Function(AppStateBuilder)? updates,
}) =>
    buildGradesPageState().rebuild((b) {
      b.dashboardState.allDays = ListBuilder<Day>();
      b.loginState
        ..loggedIn = true
        ..username = 'anna';
      b.settingsState.languageCode = languageCode;
      updates?.call(b);
    });

/// A subject for the import and the target grade calculator.
Subject _math(List<GradeAll> grades) => buildSubject(
      id: 77,
      name: 'Mathematik',
      gradesAll: {Semester.first: BuiltList(grades)},
    );

AppState _mathState({int assessments = 0}) => _state(
      updates: (b) => b
        ..gradesState.subjects.replace([
          _math([
            buildGradeAll(date: UtcDateTime(2026, 4, 3), grade: 700),
            buildGradeAll(date: UtcDateTime(2026, 4, 2), grade: 800),
          ]),
        ])
        ..dashboardState.allDays = ListBuilder<Day>([
          for (var i = 0; i < assessments; i++)
            buildDay(
              date: UtcDateTime(2099, 1, 2).add(Duration(days: i)),
              homework: [
                buildHomework(
                  id: 100 + i,
                  title: 'Schularbeit',
                  subtitle: 'Thema $i',
                  label: 'Mathematik',
                  type: HomeworkType.gradeGroup,
                  warning: true,
                ),
              ],
            ),
        ]),
    );

/// Opens [page] on top of the grades page inside the shell, as the routing of
/// the new design does it.
Future<Store<AppState, AppStateBuilder, AppActions>> _pumpTool(
  WidgetTester tester,
  Widget page, {
  AppState? state,
  Size size = _phone,
  bool newDesign = true,
  ThemeMode themeMode = ThemeMode.light,
  bool amoled = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = createStore(
    initialState: state ?? _state(),
    newDesign: newDesign,
  );
  await pumpApp(
    tester,
    store: store,
    home: DaysContainer(),
    themeMode: themeMode,
    darkTheme: themeController.buildTheme(
      brightness: Brightness.dark,
      amoledMode: amoled,
    ),
  );
  await settleFor(tester);
  scaffoldKey!.currentState!
      .selectContentWidget(const GradesPageContainer(), Pages.grades);
  await settleFor(tester);
  unawaited(nestedNavKey.currentState!.push(
    MaterialPageRoute<void>(builder: (_) => page),
  ));
  await settleFor(tester, duration: const Duration(milliseconds: 600));
  return store;
}

bool _inShell(WidgetTester tester, Finder finder) =>
    ResponsiveNavigationScope.isActive(tester.element(finder));

/// Blur only in the header and the navigation.
void _expectBlurOnlyInHeader(WidgetTester tester, Key header) {
  final allowed = [
    header,
    const Key('app-navigation-bar'),
    const Key('app-navigation-rail'),
  ];
  expect(
    find.descendant(
        of: find.byKey(header), matching: find.byType(BackdropFilter)),
    findsOneWidget,
  );
  for (final element in find.byType(BackdropFilter).evaluate()) {
    final allowedPlace = allowed.any(
      (key) => find
          .ancestor(
              of: find.byWidget(element.widget), matching: find.byKey(key))
          .evaluate()
          .isNotEmpty,
    );
    expect(allowedPlace, isTrue);
  }
}

void main() {
  setUp(bootstrapTestEnvironment);
  tearDown(resetTestState);

  group('the design switch', () {
    testWidgets('the chart in the shell is the new page', (tester) async {
      await _pumpTool(tester, const GradesChartPage());
      expect(find.byType(GradesChartPageNew), findsOneWidget);
      expect(find.byKey(const Key('grades-chart-header')), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(BackButton), findsOneWidget);
      expect(_inShell(tester, find.byType(GradesChartPageNew)), isTrue);
    });

    testWidgets('Legacy keeps the old pages', (tester) async {
      await tester.pumpWidget(const SizedBox());

      await _pumpTool(tester, const GradesChartPage(), newDesign: false);
      expect(find.byType(GradesChartPageNew), findsNothing);
      expect(find.text('Legende'), findsOneWidget);
    });
  });

  group('chart', () {
    testWidgets('chart and folded legend on a phone', (tester) async {
      final store = await _pumpTool(tester, const GradesChartPage());
      expect(find.byKey(const Key('grades-chart-full')), findsOneWidget);
      expect(find.byKey(const Key('grades-chart-legend')), findsOneWidget);
      expect(find.byKey(const Key('grades-chart-legend-list')), findsNothing);

      await tester.tap(find.byKey(const Key('grades-chart-legend-toggle')));
      await settleFor(tester);
      expect(find.text('Fach1'), findsOneWidget);
      expect(find.text('Fach2'), findsOneWidget);
      // The chart keeps most of the height.
      expect(
        tester.getSize(find.byKey(const Key('grades-chart-full'))).height,
        greaterThan(200),
      );

      // The slider hides a subject, as in Legacy.
      final slider = find.descendant(
        of: find
            .ancestor(
              of: find.text('Fach1'),
              matching: find.byType(Row),
            )
            .first,
        matching: find.byType(Slider),
      );
      await tester.drag(slider, const Offset(-400, 0));
      await tester.pump(const Duration(milliseconds: 200));
      await settleFor(tester);
      expect(store.state.settingsState.subjectThemes['Fach1']?.thick, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the legend stands beside the chart on a phone held sideways',
        (tester) async {
      await _pumpTool(
        tester,
        const GradesChartPage(),
        size: const Size(915, 412),
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('grades-chart-legend-toggle')), findsNothing);
      expect(find.text('Fach1'), findsOneWidget);
      final chart = tester.getRect(find.byKey(const Key('grades-chart-full')));
      final legend =
          tester.getRect(find.byKey(const Key('grades-chart-legend')));
      expect(legend.left, greaterThan(chart.right));
      expect(chart.height, greaterThan(250));
    });

    testWidgets('without grades a state card', (tester) async {
      await _pumpTool(
        tester,
        const GradesChartPage(),
        state: _state(updates: (b) => b.gradesState.subjects.clear()),
      );
      expect(find.byKey(const Key('grades-chart-empty')), findsOneWidget);
    });

    testWidgets('a tap shows the details in the colours of the scheme',
        (tester) async {
      await _pumpTool(tester, const GradesChartPage(), size: _wide);
      expect(
        find.text('Tippe auf das Diagramm, um Details zu sehen'),
        findsOneWidget,
      );
      final chart = tester.getRect(find.byKey(const Key('grades-chart-full')));
      await tester.tapAt(Offset(chart.right - 30, chart.top + 150));
      await settleFor(tester);
      expect(find.textContaining('Fach1 – Schularbeit3'), findsOneWidget);
    });
  });

  group('layouts, themes and access', () {
    for (final (name, page, header) in [
      ('chart', const GradesChartPage(), 'grades-chart-header'),
    ]) {
      for (final size in [_phone, _wide]) {
        for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
          testWidgets('$name at $size in ${themeMode.name}', (tester) async {
            await _pumpTool(
              tester,
              page,
              size: size,
              themeMode: themeMode,
              amoled: themeMode == ThemeMode.dark,
            );
            expect(tester.takeException(), isNull);
            expect(find.byKey(Key(header)), findsOneWidget);
            _expectBlurOnlyInHeader(tester, Key(header));
          });
        }
      }

      testWidgets('$name at 320 px with text at 200 %', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await _pumpTool(tester, page, size: const Size(320, 640));
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name in high contrast has no blur', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(highContrast: true);
        addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        await _pumpTool(tester, page);
        expect(find.byType(BackdropFilter), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$name with reduced motion', (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        await _pumpTool(tester, page);
        expect(tester.takeException(), isNull);
      });

      for (final language in ['it', 'en', 'lld']) {
        testWidgets('$name in $language', (tester) async {
          await _pumpTool(tester, page, state: _state(languageCode: language));
          expect(tester.takeException(), isNull);
          expect(find.textContaining('.title'), findsNothing);
          expect(find.textContaining('ui.'), findsNothing);
        });
      }
    }
  });
}
