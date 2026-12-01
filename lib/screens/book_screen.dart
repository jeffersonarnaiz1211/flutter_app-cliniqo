import 'package:flutter/material.dart';

import '../core/formats.dart';
import '../core/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/async_body.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';
import '../widgets/pickers.dart';
import '../widgets/sheets.dart';
import 'booked_screen.dart';

class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  final _catalog = GlobalKey<AsyncBodyState<bool>>();

  /// Increased to reload the available times.
  int _version = 0;

  Future<void> _refresh() async {
    setState(() => _version++);
    await _catalog.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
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
        DropdownButtonFormField<int>(
          key: ValueKey(department.id),
          initialValue: department.id,
          isExpanded: true,
          items: [
            for (final d in state.departments)
              DropdownMenuItem(value: d.id, child: Text(d.name)),
          ],
          onChanged: (id) => setState(() => state.bookDepartmentId = id),
        ),
        const SizedBox(height: 16),
        const Text('Date', style: AppText.h2),
        DateChips(
          today: meta.today,
          days: meta.bookingDays,
          selected: date,
          onSelected: (d) => setState(() => state.bookDate = d),
        ),
        const SizedBox(height: 10),
        const Text('Available times', style: AppText.h2),
        const SizedBox(height: 8),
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
    state.bookDepartmentId = null;
    state.bookDate = null;
    setState(() => _version++);
    state.refreshUnread();
    await navigator.push(
      MaterialPageRoute<void>(builder: (_) => BookedScreen(booked)),
    );
  }
}
