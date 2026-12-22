import 'package:dr/ui/what_if_marks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const marks = <WhatIfMark>[
    (value: 600, weight: 100, label: 'a'),
    (value: 900, weight: 50, label: 'b'),
  ];

  test('the average is weighted', () {
    expect(weightedAverage(marks), 7);
    expect(weightedAverage(const []), isNull);
  });

  test('the difference has a sign and hides when there is none', () {
    expect(averageDifference(8.27, 8.32), '-0.05');
    expect(averageDifference(8.4, 8.32), '+0.08');
    expect(averageDifference(8.321, 8.319), isNull);
  });

  test('the needed mark reaches the target', () {
    expect(neededMark(marks, 8, 150), 9);
  });
}
