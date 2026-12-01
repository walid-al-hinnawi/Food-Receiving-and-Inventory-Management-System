import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/async_state_widgets.dart';
import '../../../l10n/app_localizations_context.dart';
import '../../auth/application/auth_controller.dart';
import '../data/inventory_repository.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String? _warehouseId;

  @override
  Widget build(BuildContext context) {
    final inventory = ref.watch(inventorySnapshotProvider);
    final roles =
        ref.watch(authControllerProvider).valueOrNull?.user.roles ??
        const <String>{};
    final canManage = roles.contains('ADMIN') || roles.contains('RECEIVER');
    final isAdmin = roles.contains('ADMIN');
    return inventory.when(
      loading: () => const LoadingState(),
      error: (_, _) => ErrorState(
        message: context.l10n.inventoryLoadFailed,
        onRetry: () => ref.invalidate(inventorySnapshotProvider),
      ),
      data: (snapshot) {
        final selectedId =
            snapshot.warehouses.any((item) => item.id == _warehouseId)
            ? _warehouseId
            : snapshot.warehouses
                      .where((item) => item.isDefault)
                      .firstOrNull
                      ?.id ??
                  snapshot.warehouses.firstOrNull?.id;
        final balances = snapshot.balances
            .where(
              (item) => selectedId == null || item.warehouseId == selectedId,
            )
            .toList();
        final movements = snapshot.movements
            .where(
              (item) => selectedId == null || item.warehouseId == selectedId,
            )
            .toList();
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(inventorySnapshotProvider),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 280,
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedId,
                      decoration: InputDecoration(
                        labelText: context.l10n.warehouse,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final warehouse in snapshot.warehouses)
                          DropdownMenuItem(
                            value: warehouse.id,
                            child: Text(warehouse.name),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _warehouseId = value),
                    ),
                  ),
                  if (isAdmin)
                    OutlinedButton.icon(
                      onPressed: () => _createWarehouse(context),
                      icon: const Icon(Icons.add_business_outlined),
                      label: Text(context.l10n.addWarehouse),
                    ),
                  if (canManage && selectedId != null) ...[
                    FilledButton.tonalIcon(
                      onPressed: () => _openOperation(
                        context,
                        snapshot,
                        _InventoryOperation.issue,
                        selectedId,
                      ),
                      icon: const Icon(Icons.outbox_outlined),
                      label: Text(context.l10n.issueStock),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _openOperation(
                        context,
                        snapshot,
                        _InventoryOperation.adjust,
                        selectedId,
                      ),
                      icon: const Icon(Icons.tune),
                      label: Text(context.l10n.adjustStock),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: snapshot.warehouses.length < 2
                          ? null
                          : () => _openOperation(
                              context,
                              snapshot,
                              _InventoryOperation.transfer,
                              selectedId,
                            ),
                      icon: const Icon(Icons.swap_horiz),
                      label: Text(context.l10n.transferStock),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 24),
              Text(
                context.l10n.stockBalances,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (balances.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(context.l10n.noInventoryBalances),
                  ),
                )
              else
                ...balances.map(
                  (balance) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(balance.productName),
                      subtitle: Text(balance.productCode),
                      trailing: Text(
                        '${_number(balance.onHand)} ${balance.unit}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                context.l10n.movementHistory,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (movements.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(context.l10n.noInventoryMovements),
                  ),
                )
              else
                ...movements.map(
                  (movement) => Card(
                    child: ListTile(
                      leading: Icon(_movementIcon(movement.type)),
                      title: Text(
                        '${movement.type.replaceAll('_', ' ')} · ${movement.productName}',
                      ),
                      subtitle: Text(
                        [
                          DateFormat.yMMMd().add_jm().format(
                            movement.createdAt,
                          ),
                          if (movement.counterpartyWarehouseName != null)
                            movement.counterpartyWarehouseName!,
                          if (movement.reason != null) movement.reason!,
                        ].join(' · '),
                      ),
                      trailing: Text(
                        '${_number(movement.quantity)} ${movement.unit}',
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _createWarehouse(BuildContext context) async {
    final name = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.addWarehouse),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: InputDecoration(labelText: context.l10n.warehouseName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, name.text.trim()),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    name.dispose();
    if (result == null || result.isEmpty) return;
    try {
      await ref.read(inventoryRepositoryProvider).createWarehouse(result);
      ref.invalidate(inventorySnapshotProvider);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _openOperation(
    BuildContext context,
    InventorySnapshot snapshot,
    _InventoryOperation operation,
    String warehouseId,
  ) async {
    if (snapshot.products.isEmpty) return;
    final formKey = GlobalKey<FormState>();
    final quantity = TextEditingController();
    final reason = TextEditingController();
    var productId = snapshot.products.first.id;
    var directionIncrease = true;
    var targetWarehouseId = snapshot.warehouses
        .firstWhere((warehouse) => warehouse.id != warehouseId)
        .id;
    final title = switch (operation) {
      _InventoryOperation.issue => context.l10n.issueStock,
      _InventoryOperation.adjust => context.l10n.adjustStock,
      _InventoryOperation.transfer => context.l10n.transferStock,
    };
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, updateDialog) => AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: productId,
                      decoration: InputDecoration(
                        labelText: context.l10n.product,
                      ),
                      items: [
                        for (final item in snapshot.products)
                          DropdownMenuItem(
                            value: item.id,
                            child: Text('${item.name} (${item.unit})'),
                          ),
                      ],
                      onChanged: (value) =>
                          updateDialog(() => productId = value!),
                    ),
                    if (operation == _InventoryOperation.transfer)
                      DropdownButtonFormField<String>(
                        initialValue: targetWarehouseId,
                        decoration: InputDecoration(
                          labelText: context.l10n.destinationWarehouse,
                        ),
                        items: [
                          for (final item in snapshot.warehouses.where(
                            (item) => item.id != warehouseId,
                          ))
                            DropdownMenuItem(
                              value: item.id,
                              child: Text(item.name),
                            ),
                        ],
                        onChanged: (value) =>
                            updateDialog(() => targetWarehouseId = value!),
                      ),
                    if (operation == _InventoryOperation.adjust)
                      DropdownButtonFormField<bool>(
                        initialValue: directionIncrease,
                        decoration: InputDecoration(
                          labelText: context.l10n.adjustmentDirection,
                        ),
                        items: [
                          DropdownMenuItem(
                            value: true,
                            child: Text(context.l10n.increase),
                          ),
                          DropdownMenuItem(
                            value: false,
                            child: Text(context.l10n.decrease),
                          ),
                        ],
                        onChanged: (value) =>
                            updateDialog(() => directionIncrease = value!),
                      ),
                    TextFormField(
                      controller: quantity,
                      decoration: InputDecoration(
                        labelText: context.l10n.quantity,
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        final parsed = num.tryParse(value ?? '');
                        return parsed == null || parsed <= 0
                            ? context.l10n.enterPositiveQuantity
                            : null;
                      },
                    ),
                    TextFormField(
                      controller: reason,
                      decoration: InputDecoration(
                        labelText: context.l10n.reason,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Text(context.l10n.confirm),
            ),
          ],
        ),
      ),
    );
    if (accepted != true) {
      quantity.dispose();
      reason.dispose();
      return;
    }
    try {
      final repository = ref.read(inventoryRepositoryProvider);
      switch (operation) {
        case _InventoryOperation.issue:
          await repository.issue(
            warehouseId: warehouseId,
            productId: productId,
            quantity: quantity.text,
            reason: reason.text,
          );
        case _InventoryOperation.adjust:
          await repository.adjust(
            warehouseId: warehouseId,
            productId: productId,
            quantity: quantity.text,
            reason: reason.text,
            increase: directionIncrease,
          );
        case _InventoryOperation.transfer:
          await repository.transfer(
            sourceWarehouseId: warehouseId,
            targetWarehouseId: targetWarehouseId,
            productId: productId,
            quantity: quantity.text,
            reason: reason.text,
          );
      }
      ref.invalidate(inventorySnapshotProvider);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    } finally {
      quantity.dispose();
      reason.dispose();
    }
  }

  void _showError(BuildContext context, Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${context.l10n.inventoryActionFailed}: $error')),
    );
  }

  String _number(num value) => value.toStringAsFixed(value % 1 == 0 ? 0 : 3);

  IconData _movementIcon(String type) => switch (type) {
    'RECEIPT' || 'TRANSFER_IN' => Icons.south_west,
    'ISSUE' || 'TRANSFER_OUT' => Icons.north_east,
    _ => Icons.tune,
  };
}

enum _InventoryOperation { issue, adjust, transfer }
