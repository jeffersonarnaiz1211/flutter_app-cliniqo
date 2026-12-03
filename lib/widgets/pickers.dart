import 'package:flutter/material.dart';

import '../core/formats.dart';
import '../core/models.dart';
import '../theme.dart';

/// A bordered tile that fills with colour when selected. Date chips and time
/// slots both use it, so choices look and behave the same everywhere.
///
/// WEEK 16 - Interactivity: GestureDetector handles the tap and
/// AnimatedContainer fades between the two looks instead of jumping.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.center = false,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  /// Centered text for date chips, left-aligned for time slots.
  final bool center;

  // How long the selection animation takes.
  static const _fade = Duration(milliseconds: 180);

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    // Semantics tells a screen reader this is a selectable button.
    return Semantics(
      button: true,
      selected: selected,
      // WEEK 16 - GestureDetector: reports taps on anything inside it.
      // `opaque` makes the whole tile tappable, including empty padding.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // WEEK 16 - Implicit animation: when `selected` changes, the colours
        // glide to their new values over _fade, with no controller needed.
        child: AnimatedContainer(
          duration: _fade,
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.ink : AppColors.line,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: center
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              // AnimatedDefaultTextStyle fades the text colour in step with
              // the box, so white text never sits on a white background.
              AnimatedDefaultTextStyle(
                duration: _fade,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: center ? FontWeight.w400 : FontWeight.w600,
                  color: selected ? Colors.white : AppColors.text,
                ),
                child: Text(title),
              ),
              if (subtitle != null)
                AnimatedDefaultTextStyle(
                  duration: _fade,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    color: selected ? AppColors.chipSubOnInk : AppColors.muted,
                  ),
                  child: Text(subtitle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A sideways list of dates from today to the last bookable day.
/// The range comes from the server (today + bookingDays), so the app never
/// offers a day the clinic would refuse.
class DateChips extends StatefulWidget {
  const DateChips({
    super.key,
    required this.today,
    required this.days,
    required this.selected,
    required this.onSelected,
  });

  final String today;
  final int days;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  State<DateChips> createState() => _DateChipsState();
}

class _DateChipsState extends State<DateChips> {
  // Marks the selected chip so we can scroll to it.
  final _selectedKey = GlobalKey();

  // WEEK 16 - Lifecycle: initState runs once, before the first build.
  @override
  void initState() {
    super.initState();
    // The chip does not exist yet, so wait until after the first frame, then
    // scroll a previously chosen later date into view (e.g. after switching
    // tabs and coming back).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _selectedKey.currentContext;
      if (chip == null || widget.selected == widget.today) return;
      final box = chip.findRenderObject();
      if (box == null) return;
      Scrollable.of(chip).position.ensureVisible(box, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    // WEEK 14 - Row inside a horizontal scroll view for a sideways list.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          for (var i = 0; i <= widget.days; i++)
            _chip(addDays(widget.today, i)),
        ],
      ),
    );
  }

  Widget _chip(String date) {
    final selected = date == widget.selected;
    return Padding(
      // Only the selected chip gets the key.
      key: selected ? _selectedKey : null,
      padding: const EdgeInsets.only(right: 8),
      // minWidth keeps short labels from looking cramped; IntrinsicWidth
      // lets longer ones grow to fit their text.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 62),
        child: IntrinsicWidth(
          child: _ChoiceTile(
            title: weekdayName(date),
            subtitle: monthDay(date),
            selected: selected,
            center: true,
            onTap: () => widget.onSelected(date),
          ),
        ),
      ),
    );
  }
}

/// Available times in two columns.
class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.slots,
    required this.onSelected,
    this.selectedTime,
    this.showProvider = true,
  });

  final List<Slot> slots;
  final ValueChanged<Slot> onSelected;

  /// Highlighted slot, used by the reschedule sheet.
  final String? selectedTime;

  /// Booking shows the doctor's name on each slot; reschedule does not,
  /// because the doctor is already fixed.
  final bool showProvider;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder gives us the available width so each tile can take
    // exactly half of it (minus the gap).
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 10) / 2;
        // Wrap flows tiles into as many rows as needed.
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final slot in slots)
              SizedBox(
                width: width,
                child: _ChoiceTile(
                  title: time12(slot.time),
                  subtitle: showProvider ? slot.providerName : null,
                  selected: slot.time == selectedTime,
                  onTap: () => onSelected(slot),
                ),
              ),
          ],
        );
      },
    );
  }
}
