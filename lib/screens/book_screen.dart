import 'package:flutter/material.dart';

import '../core/formats.dart';
import '../core/models.dart';
import '../routes.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';
import '../widgets/pickers.dart';
import '../widgets/sheets.dart';

/// The Book tab: choose a department, a day and a time, then confirm.
/// Stateful (Week 16) because the available times reload when the choices
/// change. The choices themselves live in AppState so they survive switching
/// tabs.
class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  // Lets pull-to-refresh reload the departments and the clinic's current date.
  final _catalog = GlobalKey<AsyncBodyState<bool>>();

  /// Increased to reload the available times.
  int _version = 0;

  /// Pull-to-refresh: a new _version makes the times list reload (its key
  /// changes), and the catalog is fetched again.
  Future<void> _refresh() async {
    setState(() => _version++);
    await _catalog.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    // WEEK 13 - TabPage = heading + scrollable column, shared by all tabs.
    return TabPage(
      title: 'Book an appointment',
      onRefresh: _refresh,
      children: [
        AsyncBody<bool>(
          key: _catalog,
          // Fetched on every visit, so "today" is never out of date.
          load: () async {
            await state.loadCatalog();
            return true;
          },
          builder: (context, _) => _form(context),
        ),
      ],
    );
  }

  /// Builds the form once the departments and today's date have loaded.
  Widget _form(BuildContext context) {
    final state = AppScope.of(context);
    final meta = state.meta;
    if (meta == null || state.departments.isEmpty) {
      return const EmptyBox('No departments are available yet.');
    }

    // Keep the earlier choices while they are still valid.
    final department = state.departments.firstWhere(
      (d) => d.id == state.bookDepartmentId,
      orElse: () => state.departments.first,
    );
    // The chosen date is kept in AppState. If it is no longer bookable (for
    // example the app stayed open overnight), fall back to today.
    var date = state.bookDate ?? meta.today;
    if (date.compareTo(meta.today) < 0 ||
        date.compareTo(addDays(meta.today, meta.bookingDays)) > 0) {
      date = meta.today;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Department', style: AppText.sub),
        const SizedBox(height: 5),
        // Department picker. The key rebuilds it when the selection is reset.
        DropdownButtonFormField<int>(
          key: ValueKey(department.id),
          initialValue: department.id,
          isExpanded: true,
          items: [
            for (final d in state.departments)
              DropdownMenuItem(value: d.id, child: Text(d.name)),
          ],
          // STATE CHANGE: remember the department, then rebuild so the times reload.
          onChanged: (id) => setState(() => state.bookDepartmentId = id),
        ),
        const SizedBox(height: 16),
        const Text('Date', style: AppText.h2),
        DateChips(
          today: meta.today,
          days: meta.bookingDays,
          selected: date,
          // STATE CHANGE: remember the date, then rebuild so the times reload.
          onSelected: (d) => setState(() => state.bookDate = d),
        ),
        const SizedBox(height: 10),
        const Text('Available times', style: AppText.h2),
        const SizedBox(height: 8),
        // The key contains everything the times depend on. When any part changes,
        // Flutter treats it as a new widget and fetches the times again, so a slow
        // old response can never replace a newer one.
        AsyncBody<SlotList>(
          key: ValueKey('${department.id}/$date/$_version'),
          load: () => state.api.departmentSlots(department.id, date),
          builder: (context, list) => list.slots.isEmpty
              ? EmptyBox(
                  list.why.isEmpty ? 'No free slots on this day.' : list.why,
                )
              : SlotGrid(
                  slots: list.slots,
                  onSelected: (slot) => _confirm(slot, department, date),
                ),
        ),
      ],
    );
  }

  /// Opens the confirm sheet and, if the booking succeeds, shows the
  /// confirmation page.
  Future<void> _confirm(Slot slot, Department department, String date) async {
    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    final booked = await showConfirmSheet(
      context,
      slot: slot,
      department: department.name,
      date: date,
      onSlotTaken: () {
        if (mounted) setState(() => _version++);
      },
    );
    if (booked == null || !mounted) return;
    // STATE CHANGE: start the next booking from a clean form.
    state.bookDepartmentId = null;
    state.bookDate = null;
    setState(() => _version++);
    // A booking creates a notification, so update the Alerts badge.
    state.refreshUnread();
    // WEEK 15 - Named route with an argument: the confirmation page receives
    // the new appointment and shows it.
    await navigator.pushNamed(Routes.booked, arguments: booked);
  }
}
