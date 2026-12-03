import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../theme.dart';

/// The message to show for any error.
String errorMessage(Object error) => error is ApiException
    ? error.message
    : 'Something went wrong. Please try again.';

/// A red message box for errors. liveRegion makes screen readers announce it
/// when it appears.
class ErrorBox extends StatelessWidget {
  const ErrorBox(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.badBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          message,
          style: const TextStyle(fontSize: 13.5, color: AppColors.badFg),
        ),
      ),
    );
  }
}

/// WEEK 17 - Empty state: a short message shown when a list has no items.
class EmptyBox extends StatelessWidget {
  const EmptyBox(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 10),
      child: Center(
        child: Text(message, textAlign: TextAlign.center, style: AppText.sub),
      ),
    );
  }
}

/// Coloured label for an appointment status.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    // Colour by status. Both colours are chosen together so the text stays
    // readable on its background.
    final (background, foreground) = switch (status) {
      'Booked' || 'Checked in' => (AppColors.waitBg, AppColors.waitFg),
      'Completed' => (AppColors.okBg, AppColors.okFg),
      'No-show' => (AppColors.badBg, AppColors.badFg),
      _ => (AppColors.muteBg, AppColors.muteFg),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: foreground,
        ),
      ),
    );
  }
}

/// A rounded panel: tinted by default, or white with an outline.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.outlined = false});

  final Widget child;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: outlined ? Colors.white : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: outlined ? Border.all(color: AppColors.line, width: 1.5) : null,
      ),
      child: child,
    );
  }
}

/// A button label that turns into a spinner while work is in progress.
class BusyLabel extends StatelessWidget {
  const BusyLabel(this.text, {super.key, required this.busy});

  final String text;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    // While busy, show a spinner in place of the label. semanticsLabel keeps
    // the button's name for screen readers.
    if (!busy) return Text(text);
    return SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2.5, semanticsLabel: text),
    );
  }
}

/// Outline style for actions such as Cancel and Log out.
// Red outline used for destructive actions (Cancel, Log out).
final ButtonStyle dangerButtonStyle = OutlinedButton.styleFrom(
  foregroundColor: AppColors.badFg,
  side: const BorderSide(color: AppColors.badFg, width: 1.5),
);

/// Two or three equal-width tabs, such as Upcoming and Past.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selected,
                child: Material(
                  color: i == selected ? Colors.white : Colors.transparent,
                  elevation: i == selected ? 1 : 0,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => onChanged(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: i == selected
                              ? AppColors.ink
                              : AppColors.muted,
                          fontWeight: i == selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
