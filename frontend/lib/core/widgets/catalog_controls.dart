import 'package:flutter/material.dart';

import '../../l10n/app_localizations_context.dart';

enum ActiveFilter { all, active, inactive }

class CatalogFilterBar extends StatelessWidget {
  const CatalogFilterBar({
    required this.searchFields,
    required this.activeFilter,
    required this.onActiveFilterChanged,
    required this.onClear,
    super.key,
  });

  final List<Widget> searchFields;
  final ActiveFilter activeFilter;
  final ValueChanged<ActiveFilter> onActiveFilterChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final filter = DropdownButtonFormField<ActiveFilter>(
              initialValue: activeFilter,
              decoration: InputDecoration(labelText: l10n.status),
              items: [
                DropdownMenuItem(
                  value: ActiveFilter.all,
                  child: Text(l10n.all),
                ),
                DropdownMenuItem(
                  value: ActiveFilter.active,
                  child: Text(l10n.active),
                ),
                DropdownMenuItem(
                  value: ActiveFilter.inactive,
                  child: Text(l10n.inactive),
                ),
              ],
              onChanged: (value) {
                if (value != null) onActiveFilterChanged(value);
              },
            );
            final clear = OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.clear_all),
              label: Text(l10n.clear),
            );

            if (constraints.maxWidth >= 700) {
              return Row(
                children: [
                  for (var index = 0; index < searchFields.length; index++) ...[
                    Expanded(child: searchFields[index]),
                    const SizedBox(width: 12),
                  ],
                  SizedBox(width: 180, child: filter),
                  const SizedBox(width: 12),
                  clear,
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < searchFields.length; index++) ...[
                  searchFields[index],
                  if (index < searchFields.length - 1)
                    const SizedBox(height: 12),
                ],
                const SizedBox(height: 12),
                filter,
                const SizedBox(height: 8),
                Align(alignment: AlignmentDirectional.centerEnd, child: clear),
              ],
            );
          },
        ),
      ),
    );
  }
}

class CatalogPagination extends StatelessWidget {
  const CatalogPagination({
    required this.page,
    required this.totalPages,
    required this.totalElements,
    required this.onPageChanged,
    super.key,
  });

  final int page;
  final int totalPages;
  final int totalElements;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lastPage = totalPages > 0 ? totalPages - 1 : 0;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 8,
      children: [
        Text(
          l10n.resultsPageOf(
            totalElements,
            page + 1,
            totalPages == 0 ? 1 : totalPages,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.firstPage,
              onPressed: page > 0 ? () => onPageChanged(0) : null,
              icon: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.last_page
                    : Icons.first_page,
              ),
            ),
            IconButton(
              tooltip: l10n.previousPage,
              onPressed: page > 0 ? () => onPageChanged(page - 1) : null,
              icon: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_right
                    : Icons.chevron_left,
              ),
            ),
            IconButton(
              tooltip: l10n.nextPage,
              onPressed: page < lastPage ? () => onPageChanged(page + 1) : null,
              icon: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
              ),
            ),
            IconButton(
              tooltip: l10n.lastPage,
              onPressed: page < lastPage ? () => onPageChanged(lastPage) : null,
              icon: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.first_page
                    : Icons.last_page,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CatalogStatusLabel extends StatelessWidget {
  const CatalogStatusLabel({required this.active, super.key});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = active ? Colors.green : Theme.of(context).colorScheme.error;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          active ? l10n.active : l10n.inactive,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
