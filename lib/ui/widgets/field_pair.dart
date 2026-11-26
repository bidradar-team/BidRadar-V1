import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';

/// 2 form fields side by side (3 : 2), such as an amount and its currency.
/// When large text leaves too little room for both on 1 line, they stack
/// instead. Each field keeps its state (typed text, focus, error) when the
/// layout flips, for example when the phone turns.
class FieldPair extends StatefulWidget {
  const FieldPair({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  /// The row needs this much width at normal text size, and proportionally
  /// more as the text grows. Every phone has it at normal size.
  static const minRowWidth = 280.0;

  @override
  State<FieldPair> createState() => _FieldPairState();
}

class _FieldPairState extends State<FieldPair> {
  // Global keys move each field between the row and the column without
  // rebuilding it.
  final _first = GlobalKey();
  final _second = GlobalKey();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final first = KeyedSubtree(key: _first, child: widget.first);
      final second = KeyedSubtree(key: _second, child: widget.second);
      final needed = MediaQuery.textScalerOf(context)
          .scale(FieldPair.minRowWidth);
      if (constraints.maxWidth < needed) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            first,
            const SizedBox(height: Space.lg),
            second,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: first),
          const SizedBox(width: Space.md),
          Expanded(flex: 2, child: second),
        ],
      );
    },
  );
}
