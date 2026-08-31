import 'package:flutter/material.dart';

/// Wraps a form/tab body so it stops accepting input *and* visibly dims
/// while an async action is in flight, instead of silently locking the UI
/// with no feedback (a bare `AbsorbPointer` gives no visual cue at all).
class BusyOverlay extends StatelessWidget {
  final bool busy;
  final Widget child;

  const BusyOverlay({super.key, required this.busy, required this.child});

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: busy,
      child: AnimatedOpacity(
        opacity: busy ? 0.5 : 1,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: child,
      ),
    );
  }
}
