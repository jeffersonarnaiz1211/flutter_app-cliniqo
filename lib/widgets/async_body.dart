import 'package:flutter/material.dart';

import '../theme.dart';
import 'common.dart';

/// Loads data once, then shows a placeholder, an error with a retry button,
/// or [builder]. Use a [GlobalKey] to call [AsyncBodyState.reload], or change
/// the widget's key to start over with new inputs.
class AsyncBody<T> extends StatefulWidget {
  const AsyncBody({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<AsyncBody<T>> createState() => AsyncBodyState<T>();
}

class AsyncBodyState<T> extends State<AsyncBody<T>> {
  T? _data;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final request = ++_request;
    try {
      final data = await widget.load();
      // A newer request wins over a slow older one.
      if (!mounted || request != _request) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() => _error = errorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    if (error != null) {
      return Column(
        children: [
          ErrorBox(error),
          TextButton(
            onPressed: () {
              setState(() => _error = null);
              reload();
            },
            child: const Text('Try again'),
          ),
        ],
      );
    }
    final data = _data;
    if (data == null) return const _Placeholder();
    return widget.builder(context, data);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: Column(
        children: [
          for (var i = 0; i < 2; i++)
            Container(
              height: 84,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.soft,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
        ],
      ),
    );
  }
}
