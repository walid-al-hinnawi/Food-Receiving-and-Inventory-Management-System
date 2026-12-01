import 'package:flutter/material.dart';

class ResponsiveFormSection extends StatelessWidget {
  const ResponsiveFormSection({
    required this.children,
    this.maxColumns = 2,
    this.breakpoint = 720,
    super.key,
  });

  final List<Widget> children;
  final int maxColumns;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < breakpoint
            ? 1
            : maxColumns.clamp(1, children.length);
        final spacing = 16.0;
        final fieldWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: fieldWidth, child: child),
          ],
        );
      },
    );
  }
}
