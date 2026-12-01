import 'package:flutter/material.dart';

import '../theme.dart';

/// Layout used by every tab: a heading above scrollable content.
class TabPage extends StatelessWidget {
  const TabPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.action,
    this.onRefresh,
  });

  final String title;

  /// Small text above the title, such as "Hello,".
  final String? subtitle;
  final Widget? action;
  final List<Widget> children;

  /// Enables pull-to-refresh.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final action = this.action;
    // A Column (not a lazy list) keeps loaded content alive while scrolling.
    final scroll = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (subtitle != null) Text(subtitle, style: AppText.sub),
                    Semantics(
                      header: true,
                      child: Text(title, style: AppText.h1),
                    ),
                  ],
                ),
              ),
              ?action,
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
    final refresh = onRefresh;
    return SafeArea(
      child: refresh == null
          ? scroll
          : RefreshIndicator(onRefresh: refresh, child: scroll),
    );
  }
}
