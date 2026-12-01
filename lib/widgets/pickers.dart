import 'package:flutter/material.dart';

import '../core/formats.dart';
import '../core/models.dart';
import '../theme.dart';

/// A bordered tile that fills with colour when selected.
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
  final bool center;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: selected ? AppColors.ink : AppColors.line,
        width: 1.5,
      ),
    );
    final subtitle = this.subtitle;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.ink : Colors.white,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: center
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: center ? FontWeight.w400 : FontWeight.w600,
                    color: selected ? Colors.white : AppColors.text,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: selected
                          ? AppColors.chipSubOnInk
                          : AppColors.muted,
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

/// A sideways list of dates from today to the last bookable day.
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
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Bring an already chosen later date into view.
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
      key: selected ? _selectedKey : null,
      padding: const EdgeInsets.only(right: 8),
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
  final String? selectedTime;
  final bool showProvider;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 10) / 2;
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
