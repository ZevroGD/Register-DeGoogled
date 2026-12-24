import 'package:built_collection/built_collection.dart';
import 'package:dr/actions/app_actions.dart';
import 'package:dr/actions/grades_actions.dart';
import 'package:dr/app_state.dart';
import 'package:dr/data.dart';
import 'package:dr/i18n/app_localizations.dart';
import 'package:dr/ui/animated_number.dart';
import 'package:dr/ui/glass_dialog.dart';
import 'package:dr/ui/pinned_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_built_redux/flutter_built_redux.dart';
import 'package:intl/intl.dart';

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
        builder: (context, subjects, actions) => _WhatIfView(
          subjects.toList(),
          // The names of the marks only come with a subject's details.
          (subject) => actions.gradesActions.loadDetails(
            LoadSubjectDetailsPayload(
              (b) => b
                ..subject = subject.toBuilder()
                ..semester = Semester.all.toBuilder(),
            ),
          ),
        ),
      );
}

class _WhatIfView extends StatefulWidget {
  const _WhatIfView(this.subjects, this.loadDetails);

  final List<Subject> subjects;
  final void Function(Subject subject) loadDetails;

  @override
  State<_WhatIfView> createState() => _WhatIfViewState();
}

class _WhatIfViewState extends State<_WhatIfView> {
  /// The subjects that were played with; the others show the real marks.
  final Map<String, List<WhatIfMark>> _changed = {};
  final Map<String, double> _targets = {};
  final Map<String, int> _weights = {};

  final Set<String> _open = {};

  void _change(String name, List<WhatIfMark> next) =>
      setState(() => _changed[name] = next);

  List<WhatIfMark> _real(Subject subject) {
    final details = [
      ...?subject.detailEntries(Semester.all)?.whereType<GradeDetail>(),
    ];
    final entries = [...?subject.basicGrades(Semester.all)]
      ..sort((a, b) => b.date.compareTo(a.date));
    final marks = <WhatIfMark>[];
    for (final entry in entries) {
      final grade = entry.grade;
      if (entry.cancelled || entry.weightPercentage <= 0 || grade == null) {
        continue;
      }
      // The list of all marks has no names, so find the same one in the
      // details. Each detail is used once, for two equal marks on a day.
      final index = details.indexWhere(
        (d) =>
            d.date == entry.date &&
            d.grade == grade &&
            d.weightPercentage == entry.weightPercentage,
      );
      final name = index < 0 ? '' : details.removeAt(index).name.trim();
      final about = '${context.l10n.translateSchoolTerm(entry.type)} · '
          '${DateFormat('dd.MM.yyyy').format(entry.date)}';
      marks.add(
        (
          value: grade,
          weight: entry.weightPercentage,
          label: name.isEmpty ? about : '$name\n$about',
        ),
      );
    }
    return marks;
  }

  Future<void> _edit(String name, List<WhatIfMark> marks, [int? index]) async {
    final old = index == null ? null : marks[index];
    var value = (old?.value ?? 700) / 100;
    var weight = old?.weight ?? 100;
    final save = await showGlassDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => GlassAlertDialog(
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
    _change(name, next);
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
    final overall = _mean(averages);
    final realOverall = _mean([
      for (final subject in widget.subjects)
        if (weightedAverage(_real(subject)) case final average?) average,
    ]);
    final real = {for (final s in widget.subjects) s.name: _real(s)};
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
      body: Column(
        children: [
          _header(context, overall, realOverall),
          const Divider(height: 1),
          Expanded(
            child: CustomScrollView(
              slivers: [
                // Subjects without marks go last. The real marks decide, so
                // nothing jumps around while playing.
                for (final subject in [
                  ...widget.subjects.where((s) => real[s.name]!.isNotEmpty),
                  ...widget.subjects.where((s) => real[s.name]!.isEmpty),
                ])
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: _subject(context, subject.name,
                        marks[subject.name]!, real[subject.name]!),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 96)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double? _mean(List<double> values) =>
      values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;

  /// The overall average, which stays in sight while scrolling.
  Widget _header(BuildContext context, double? overall, double? realOverall) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(context.t('gradeCalculator.average'), style: theme.labelLarge),
            AnimatedNumber(
              overall,
              style: theme.displayMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            _Difference(overall, realOverall),
          ],
        ),
      ),
    );
  }

  Widget _subject(
    BuildContext context,
    String name,
    List<WhatIfMark> marks,
    List<WhatIfMark> real,
  ) {
    final target = _targets[name] ?? 6;
    final weight = _weights[name] ?? 100;
    final needed = neededMark(marks, target, weight);
    final open = _open.contains(name);
    return PinnedSection(
      key: ValueKey(name),
      open: open,
      onToggle: () {
        if (!open) {
          widget.loadDetails(
            widget.subjects.firstWhere((s) => s.name == name),
          );
        }
        setState(() => open ? _open.remove(name) : _open.add(name));
      },
      header: ListTile(
        title: Text(context.l10n.translateSubjectName(name)),
        subtitle: _changed.containsKey(name)
            ? _Difference(weightedAverage(marks), weightedAverage(real))
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedNumber(
              weightedAverage(marks),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Icon(open ? Icons.expand_less : Icons.expand_more),
          ],
        ),
      ),
      body: Column(
        children: [
          for (final (index, mark) in marks.indexed)
            ListTile(
              title: Text((mark.value / 100).toStringAsFixed(2)),
              subtitle: Text('${mark.label} · ${mark.weight}%'),
              onTap: () => _edit(name, marks, index),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _change(name, [...marks]..removeAt(index)),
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

/// How far [now] is from the [real] average, as the two are shown.
String? averageDifference(double? now, double? real) {
  if (now == null || real == null) return null;
  final cents = (now * 100).round() - (real * 100).round();
  if (cents == 0) return null;
  return '${cents > 0 ? '+' : ''}${(cents / 100).toStringAsFixed(2)}';
}

class _Difference extends StatelessWidget {
  const _Difference(this.now, this.real);

  final double? now;
  final double? real;

  @override
  Widget build(BuildContext context) {
    final difference = averageDifference(now, real);
    if (difference == null) return const SizedBox.shrink();
    return Text(
      difference,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: difference.startsWith('-')
            ? const Color(0xFFEF5350)
            : const Color(0xFF43A047),
      ),
    );
  }
}
