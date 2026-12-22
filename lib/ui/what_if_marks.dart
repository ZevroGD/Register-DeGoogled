import 'package:built_collection/built_collection.dart';
import 'package:dr/actions/app_actions.dart';
import 'package:dr/app_state.dart';
import 'package:dr/data.dart';
import 'package:dr/i18n/app_localizations.dart';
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
  String? _name;
  List<WhatIfMark>? _marks;
  double _target = 6;
  int _weight = 100;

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

  Future<void> _edit(List<WhatIfMark> marks, [int? index]) async {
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
    setState(() => _marks = next);
  }

  @override
  Widget build(BuildContext context) {
    Subject? subject;
    for (final candidate in widget.subjects) {
      if (candidate.name == _name) subject = candidate;
    }
    final marks = _marks ?? (subject == null ? <WhatIfMark>[] : _real(subject));
    final average = weightedAverage(marks);
    final needed = neededMark(marks, _target, _weight);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t('whatIf.title')),
        actions: [
          if (_marks != null)
            IconButton(
              tooltip: context.t('whatIf.reset'),
              icon: const Icon(Icons.restart_alt),
              onPressed: () => setState(() => _marks = null),
            ),
        ],
      ),
      floatingActionButton: subject == null
          ? null
          : FloatingActionButton(
              tooltip: context.t('whatIf.add'),
              onPressed: () => _edit(marks),
              child: const Icon(Icons.add),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          DropdownButton<String>(
            isExpanded: true,
            value: subject?.name,
            hint: Text(context.t('gradeCalculator.selectSubject')),
            items: [
              for (final s in widget.subjects)
                DropdownMenuItem(
                  value: s.name,
                  child: Text(context.l10n.translateSubjectName(s.name)),
                ),
            ],
            onChanged: (name) => setState(() {
              _name = name;
              _marks = null;
            }),
          ),
          if (subject != null) ...[
            Card(
              child: ListTile(
                title: Text(context.t('gradeCalculator.average')),
                trailing: Text(
                  average?.toStringAsFixed(2) ?? '/',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      '${context.t('whatIf.target')}: '
                      '${_target.toStringAsFixed(2)}',
                    ),
                    Slider(
                      value: _target,
                      min: 4,
                      max: 10,
                      divisions: 24,
                      onChanged: (next) => setState(() => _target = next),
                    ),
                    Text('${context.t('whatIf.weight')}: $_weight%'),
                    Slider(
                      value: _weight.toDouble(),
                      min: 5,
                      max: 200,
                      divisions: 39,
                      onChanged: (next) =>
                          setState(() => _weight = next.round()),
                    ),
                    Text(
                      needed > 10
                          ? context.t('whatIf.impossible')
                          : needed <= 4
                              ? context.t('whatIf.safe')
                              : '${context.t('whatIf.needed')}: '
                                  '${needed.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),
            for (final (index, mark) in marks.indexed)
              ListTile(
                title: Text((mark.value / 100).toStringAsFixed(2)),
                subtitle: Text('${mark.label} · ${mark.weight}%'),
                onTap: () => _edit(marks, index),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      setState(() => _marks = [...marks]..removeAt(index)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
