import 'package:flutter/material.dart';

import '../core/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _body = GlobalKey<AsyncBodyState<Inbox>>();

  Future<void> _refresh() async => _body.currentState?.reload();

  Future<void> _markAllRead() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await state.api.markAllRead();
      state.setUnread(0);
      await _refresh();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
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
          onChanged: (i) => setState(() => state.noticeFilter = i),
        ),
        AsyncBody<Inbox>(
          key: _body,
          load: () async {
            final inbox = await state.api.notifications();
            state.setUnread(inbox.unread);
            return inbox;
          },
          builder: (context, inbox) {
            final list = inbox.notices
                .where((n) => filter == 0 || n.isReminder == (filter == 1))
                .toList();
            if (list.isEmpty) return const EmptyBox('Nothing here yet.');
            return Column(children: [for (final n in list) _NoticeRow(n)]);
          },
        ),
      ],
    );
  }
}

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
