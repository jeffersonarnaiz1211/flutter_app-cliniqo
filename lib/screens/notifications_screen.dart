import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';

/// The Alerts tab: booking confirmations and reminders from the clinic.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Lets pull-to-refresh and "Mark all read" reload the list.
  final _body = GlobalKey<AsyncBodyState<Inbox>>();

  /// Reloads the notifications from the server.
  Future<void> _refresh() async => _body.currentState?.reload();

  /// Marks everything read on the server, then clears the badge.
  Future<void> _markAllRead() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await state.api.markAllRead();
      // STATE CHANGE: the badge on the bottom bar drops to zero immediately.
      state.setUnread(0);
      await _refresh();
    } catch (e) {
      // Errors are shown as a snackbar because the list itself is still valid.
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    // 0 = All, 1 = Reminders, 2 = Bookings. Kept in AppState so it is remembered.
    final filter = state.noticeFilter;
    return TabPage(
      title: 'Notifications',
      action: TextButton(
        onPressed: _markAllRead,
        child: const Text('Mark all read'),
      ),
      onRefresh: _refresh,
      children: [
        SegmentedTabs(
          labels: const ['All', 'Reminders', 'Bookings'],
          selected: filter,
          // STATE CHANGE: change the filter and rebuild.
          onChanged: (i) => setState(() => state.noticeFilter = i),
        ),
        AsyncBody<Inbox>(
          key: _body,
          load: () async {
            final inbox = await state.api.notifications();
            // STATE CHANGE: keep the bottom-bar badge in step with the server.
            state.setUnread(inbox.unread);
            return inbox;
          },
          builder: (context, inbox) {
            // Filtering happens on the phone: the list is small and this avoids another
            // request every time the filter changes.
            final list = inbox.notices
                .where((n) => filter == 0 || n.isReminder == (filter == 1))
                .toList();
            // WEEK 17 - Empty state.
            if (list.isEmpty) return const EmptyBox('Nothing here yet.');
            return Column(children: [for (final n in list) _NoticeRow(n)]);
          },
        ),
      ],
    );
  }
}

/// One notification. Unread ones have a tinted background and a dot, so they
/// can be told apart without relying on colour alone (the dot) or sight (the
/// "Unread" label for screen readers).
class _NoticeRow extends StatelessWidget {
  const _NoticeRow(this.notice);

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: notice.read ? null : 'Unread',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: notice.read ? null : AppColors.soft,
          border: const Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 6, right: 12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: notice.read ? Colors.transparent : AppColors.ink,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notice.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(notice.body, style: AppText.sub),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
