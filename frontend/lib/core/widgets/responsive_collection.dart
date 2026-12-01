import 'package:flutter/material.dart';

class ResponsiveCollection<T> extends StatelessWidget {
  const ResponsiveCollection({
    required this.items,
    required this.listItemBuilder,
    required this.tableBuilder,
    required this.emptyState,
    this.tableBreakpoint = 760,
    super.key,
  });

  final List<T> items;
  final Widget Function(BuildContext, T) listItemBuilder;
  final Widget Function(BuildContext, List<T>) tableBuilder;
  final Widget emptyState;
  final double tableBreakpoint;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return emptyState;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= tableBreakpoint) {
          return tableBuilder(context, items);
        }

        return ListView.separated(
          itemCount: items.length,
          itemBuilder: (context, index) =>
              listItemBuilder(context, items[index]),
          separatorBuilder: (context, index) => const SizedBox(height: 8),
        );
      },
    );
  }
}
