// Copyright (C) 2021 Michael Debertol
// Copyright (C) 2026 Tobias Bucci
//
// This file is part of digitales_register.
//
// digitales_register is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// digitales_register is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with digitales_register.  If not, see <http://www.gnu.org/licenses/>.

import 'package:dr/i18n/app_localizations.dart';
import 'package:dr/ui/liquid_glass.dart';
import 'package:flutter/material.dart';

/// Shows a close button
class InfoDialog extends StatelessWidget {
  final Widget title;
  final Widget? content;
  final List<Widget>? actions;

  const InfoDialog({
    super.key,
    required this.title,
    this.content,
    this.actions,
    this.glass = false,
  });

  /// Liquid glass instead of a solid card. Being tried out on one dialog.
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (glass) return _buildGlass(context);
    return AlertDialog(
      titlePadding: EdgeInsets.zero,
      title: Row(
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
              ),
              child: title,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 4),
            child: IconButton(
              icon: const Icon(Icons.close),
              tooltip: l10n.text('dialog.close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: content,
      ),
      actions: actions,
    );
  }

  Widget _buildGlass(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: LiquidGlass(
        child: IntrinsicWidth(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 280, maxWidth: 348),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 8, 0),
                        child: DefaultTextStyle(
                          style: theme.textTheme.headlineSmall!,
                          child: title,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4, right: 4),
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: context.l10n.text('dialog.close'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
                if (content != null)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                      child: DefaultTextStyle(
                        style: theme.textTheme.bodyMedium!,
                        child: content!,
                      ),
                    ),
                  ),
                if (actions != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: OverflowBar(
                      alignment: MainAxisAlignment.end,
                      spacing: 8,
                      children: actions!,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
