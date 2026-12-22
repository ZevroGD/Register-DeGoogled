import 'package:built_collection/built_collection.dart';
import 'package:dr/actions/app_actions.dart';
import 'package:dr/app_state.dart';
import 'package:dr/data.dart';
import 'package:dr/i18n/app_localizations.dart';
import 'package:dr/ui/animated_number.dart';
import 'package:flutter/material.dart';
import 'package:flutter_built_redux/flutter_built_redux.dart';

/// A mark in hundredths (750 = 7.5) with the weight the school lists for it.
typedef WhatIfMark = ({int value, int weight, String label});

double? weightedAverage(List<WhatIfMark> marks) {
  var sum = 0;
  var weight = 0;
  for (final mark in marks) {
    sum += mark.value * mark.weight;
    weight += mark.weight;
  }
  return weight > 0 ? sum / weight / 100 : null;
}

/// The mark a new entry of [weight] needs for the average to become [target].
double neededMark(List<WhatIfMark> marks, double target, int weight) {
  var sum = 0.0;
  var total = 0;
  for (final mark in marks) {
    sum += mark.value / 100 * mark.weight;
    total += mark.weight;
  }
  return (target * (total + weight) - sum) / weight;
}

/// The real marks of a subject as a copy to play with. Nothing is saved.
class WhatIfMarks extends StatelessWidget {
  const WhatIfMarks({super.key});

  @override
  Widget build(BuildContext context) =>
      StoreConnection<AppState, AppActions, BuiltList<Subject>>(
        connect: (state) => state.gradesState.subjects,
        builder: (context, subjects, actions) => _WhatIfView(subjects.toList()),
      );
}

class _WhatIfView extends StatefulWidget {
  const _WhatIfView(this.subjects);

  final List<Subject> subjects;

  @override
  State<_WhatIfView> createState() => _WhatIfViewState();
}

class _WhatIfViewState extends State<_WhatIfView> {
  /// The subjects that were played with; the others show the real marks.
  final Map<String, List<WhatIfMark>> _changed = {};
  final Map<String, double> _targets = {};
  final Map<String, int> _weights = {};

  List<WhatIfMark> _real(Subject subject) => [
        for (final entry
            in subject.basicGrades(Semester.all) ?? const <GradeAll>[])
          if (!entry.cancelled && entry.weightPercentage > 0)
            if (entry.grade case final grade?)
              (
                value: grade,
                weight: entry.weightPercentage,
                label: context.l10n.translateSchoolTerm(entry.type),
              ),
      ];

  Future<void> _edit(String name, List<WhatIfMark> marks, [int? index]) async {
    final old = index == null ? null : marks[index];
    var value = (old?.value ?? 700) / 100;
    var weight = old?.weight ?? 100;
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(old?.label ?? context.t('whatIf.add')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value.toStringAsFixed(2),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              Slider(
                value: value.clamp(4, 10),
                min: 4,
                max: 10,
                divisions: 24,
                onChanged: (next) => update(() => value = next),
              ),
              Text('${context.t('whatIf.weight')}: $weight%'),
              Slider(
                value: weight.clamp(5, 200).toDouble(),
                min: 5,
                max: 200,
                divisions: 39,
                onChanged: (next) => update(() => weight = next.round()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.t('common.cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
    if (save != true || !mounted) return;
    final mark = (
      value: (value * 100).round(),
      weight: weight,
      label: old?.label ?? context.t('whatIf.added'),
    );
    final next = [...marks];
    if (index == null) {
      next.insert(0, mark);
    } else {
      next[index] = mark;
    }
    setState(() => _changed[name] = next);
  }

  @override
  Widget build(BuildContext context) {
    final marks = {
      for (final subject in widget.subjects)
        subject.name: _changed[subject.name] ?? _real(subject),
    };
    final averages = [
      for (final list in marks.values)
        if (weightedAverage(list) case final average?) average,
    ];
    final overall = averages.isEmpty
        ? null
        : averages.reduce((a, b) => a + b) / averages.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('gradeCalculator.title')),
        actions: [
          if (_changed.isNotEmpty)
            IconButton(
              tooltip: context.t('whatIf.reset'),
              icon: const Icon(Icons.restart_alt),
              onPressed: () => setState(_changed.clear),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Card(
            child: ListTile(
              title: Text(context.t('gradeCalculator.average')),
              trailing: _number(context, overall),
            ),
          ),
          for (final subject in widget.subjects)
            _subject(context, subject.name, marks[subject.name]!),
        ],
      ),
    );
  }

  Widget _number(BuildContext context, double? value) => AnimatedNumber(
        value,
        style: Theme.of(context).textTheme.titleLarge,
      );

  Widget _subject(BuildContext context, String name, List<WhatIfMark> marks) {
    final target = _targets[name] ?? 6;
    final weight = _weights[name] ?? 100;
    final needed = neededMark(marks, target, weight);
    return Card(
      child: ExpansionTile(
        key: PageStorageKey(name),
        shape: const Border(),
        title: Text(context.l10n.translateSubjectName(name)),
        subtitle: _changed.containsKey(name)
            ? Text(context.t('whatIf.changed'))
            : null,
        trailing: _number(context, weightedAverage(marks)),
        children: [
          for (final (index, mark) in marks.indexed)
            ListTile(
              title: Text((mark.value / 100).toStringAsFixed(2)),
              subtitle: Text('${mark.label} · ${mark.weight}%'),
              onTap: () => _edit(name, marks, index),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(
                  () => _changed[name] = [...marks]..removeAt(index),
                ),
              ),
            ),
          TextButton.icon(
            onPressed: () => _edit(name, marks),
            icon: const Icon(Icons.add),
            label: Text(context.t('whatIf.add')),
          ),
          const Divider(),
          Text('${context.t('whatIf.target')}: ${target.toStringAsFixed(2)}'),
          Slider(
            value: target,
            min: 4,
            max: 10,
            divisions: 24,
            onChanged: (next) => setState(() => _targets[name] = next),
          ),
          Text('${context.t('whatIf.weight')}: $weight%'),
          Slider(
            value: weight.toDouble(),
            min: 5,
            max: 200,
            divisions: 39,
            onChanged: (next) => setState(() => _weights[name] = next.round()),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: needed > 10 || needed <= 4
                ? Text(
                    context
                        .t(needed > 10 ? 'whatIf.impossible' : 'whatIf.safe'),
                    style: Theme.of(context).textTheme.titleMedium,
                  )
                : AnimatedNumber(
                    needed,
                    format: (number) =>
                        '${context.t('whatIf.needed')}: $number',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
          ),
        ],
      ),
    );
  }
}
