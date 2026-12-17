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

import 'package:built_collection/built_collection.dart';
import 'package:dr/actions/app_actions.dart';
import 'package:dr/app_state.dart';
import 'package:dr/data.dart';
import 'package:dr/i18n/app_localizations.dart';
import 'package:dr/notification_feed.dart';
import 'package:dr/ui/server_notifications/server_notification_center.dart';
import 'package:dr/ui/server_notifications/server_notification_visuals.dart';
import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_built_redux/flutter_built_redux.dart';

/// The school's notifications at the top of the Legacy dashboard, as the first
/// thing to see. They stay until they are marked as read. The new design has
/// its own dashboard events instead.
class DashboardNotificationsSection extends StatelessWidget {
  const DashboardNotificationsSection({super.key});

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
                        : () => actions.notificationsActions.deleteAll(),
                    icon: const Icon(Icons.done_all),
                    label: Text(l10n.text('notifications.markAllRead')),
                  ),
                ],
              ),
              for (final item in vm.notifications)
                SchoolNotificationTile(
                  key: ValueKey('dashboard-notification-${item.id}'),
                  item: item,
                  icon: SchoolNotificationIcon.of(item,
                      colorGrades: vm.colorGrades),
                  noInternet: vm.noInternet,
                  selected: false,
                  onTap: () {
                    notificationCenterFocus.value = item.id;
                    actions.routingActions.showNotifications();
                  },
                  onMarkRead: () => actions.notificationsActions.delete(item),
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

typedef _NotificationsState = ({
  BuiltList<Notification> notifications,
  bool noInternet,
  bool colorGrades,
});
