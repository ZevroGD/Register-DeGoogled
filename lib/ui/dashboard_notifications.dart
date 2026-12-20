// Copyright (C) 2021 Michael Debertol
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

import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:dr/actions/app_actions.dart';
import 'package:dr/app_state.dart';
import 'package:dr/data.dart';
import 'package:dr/i18n/app_localizations.dart';
import 'package:dr/notification_feed.dart';
import 'package:dr/ui/server_notifications/server_notification_center.dart';
import 'package:dr/ui/server_notifications/server_notification_visuals.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_built_redux/flutter_built_redux.dart';

/// How long a notification takes to fade and shrink away once it is read.
const _readDuration = Duration(milliseconds: 250);

/// The school's notifications at the top of the Legacy dashboard, as the first
/// thing to see. They stay until they are marked as read. The new design has
/// its own dashboard events instead.
class DashboardNotificationsSection extends StatefulWidget {
  const DashboardNotificationsSection({super.key});

  @override
  State<DashboardNotificationsSection> createState() =>
      _DashboardNotificationsSectionState();
}

class _DashboardNotificationsSectionState
    extends State<DashboardNotificationsSection> {
  /// Counts the presses of "mark all as read", so every tile can leave.
  final _readAll = ValueNotifier<int>(0);

  @override
  void dispose() {
    _readAll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreConnection<AppState, AppActions, _NotificationsState>(
      builder: (context, vm, actions) {
        if (vm.notifications.isEmpty) return const SizedBox.shrink();
        final l10n = context.l10n;
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          child: Column(
            key: const Key('dashboard-notifications'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        '${l10n.text('notifications.title')} '
                        '(${vm.notifications.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: vm.noInternet
                        ? null
                        : () async {
                            _readAll.value++;
                            await Future<void>.delayed(_readDuration);
                            unawaited(actions.notificationsActions.deleteAll());
                          },
                    icon: const Icon(Icons.done_all),
                    label: Text(l10n.text('notifications.markAllRead')),
                  ),
                ],
              ),
              for (final item in vm.notifications)
                _LeavingTile(
                  key: ValueKey('dashboard-notification-${item.id}'),
                  readAll: _readAll,
                  builder: (leave) => SchoolNotificationTile(
                    item: item,
                    icon: SchoolNotificationIcon.of(item,
                        colorGrades: vm.colorGrades),
                    noInternet: vm.noInternet,
                    selected: false,
                    onTap: () {
                      notificationCenterFocus.value = item.id;
                      actions.routingActions.showNotifications();
                    },
                    onMarkRead: () async {
                      await leave();
                      unawaited(actions.notificationsActions.delete(item));
                    },
                  ),
                ),
            ],
          ),
        );
      },
      connect: (state) => (
        notifications:
            state.notificationState.notifications ?? BuiltList<Notification>(),
        noInternet: state.noInternet,
        colorGrades: state.settingsState.colorGrades,
      ),
    );
  }
}

/// Fades and shrinks its child away when asked to leave, or when all are read.
class _LeavingTile extends StatefulWidget {
  const _LeavingTile({super.key, required this.readAll, required this.builder});

  final ValueListenable<int> readAll;
  final Widget Function(Future<void> Function() leave) builder;

  @override
  State<_LeavingTile> createState() => _LeavingTileState();
}

class _LeavingTileState extends State<_LeavingTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _readDuration,
    value: 1,
  );
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  @override
  void initState() {
    super.initState();
    widget.readAll.addListener(_leave);
  }

  Future<void> _leave() => _controller.reverse().orCancel.catchError((_) {});

  @override
  void dispose() {
    widget.readAll.removeListener(_leave);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: _curve,
      child: FadeTransition(
        opacity: _curve,
        child: widget.builder(_leave),
      ),
    );
  }
}

typedef _NotificationsState = ({
  BuiltList<Notification> notifications,
  bool noInternet,
  bool colorGrades,
});
