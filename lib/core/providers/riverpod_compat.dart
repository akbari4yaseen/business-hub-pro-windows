import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as rp;

import 'package:BusinessHubPro/features/accounts/presentation/providers/account_provider.dart';
import 'bottom_navigation_provider.dart';
import 'info_provider.dart';
import 'package:BusinessHubPro/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:BusinessHubPro/features/invoices/presentation/providers/invoice_provider.dart';
import 'package:BusinessHubPro/features/notifications/presentation/providers/notification_provider.dart';
import 'package:BusinessHubPro/features/purchases/presentation/providers/purchase_provider.dart';
import 'package:BusinessHubPro/features/settings/presentation/providers/settings_provider.dart';
import 'theme_provider.dart';
import 'package:BusinessHubPro/features/accounts/presentation/pages/transactions/controllers/transactions_screen_controller.dart';
import 'package:BusinessHubPro/features/purchases/presentation/pages/controllers/purchase_screen_controller.dart';

final settingsStateProvider =
    rp.ChangeNotifierProvider<SettingsProvider>((ref) => SettingsProvider());
final themeStateProvider = rp.ChangeNotifierProvider<ThemeProvider>(
    (ref) => ThemeProvider(ref.watch(settingsStateProvider)));
final notificationStateProvider =
    rp.ChangeNotifierProvider<NotificationProvider>(
        (ref) => NotificationProvider());
final bottomNavigationStateProvider =
    rp.ChangeNotifierProvider<BottomNavigationProvider>(
        (ref) => BottomNavigationProvider());
final infoStateProvider =
    rp.ChangeNotifierProvider<InfoProvider>((ref) => InfoProvider());
final inventoryStateProvider =
    rp.ChangeNotifierProvider<InventoryProvider>((ref) => InventoryProvider());
final purchaseStateProvider =
    rp.ChangeNotifierProvider<PurchaseProvider>((ref) => PurchaseProvider());
final accountStateProvider =
    rp.ChangeNotifierProvider<AccountProvider>((ref) => AccountProvider());
final invoiceStateProvider = rp.ChangeNotifierProvider<InvoiceProvider>(
    (ref) => InvoiceProvider(ref.watch(inventoryStateProvider)));
final purchaseScreenControllerStateProvider =
    rp.ChangeNotifierProvider<PurchaseScreenController>(
        (ref) => throw StateError('Scoped purchase controller is required'));
final transactionsScreenControllerStateProvider =
    rp.ChangeNotifierProvider<TransactionsScreenController>((ref) =>
        throw StateError('Scoped transactions controller is required'));

rp.ProviderListenable<T> providerFor<T>() {
  switch (T) {
    case SettingsProvider:
      return settingsStateProvider as rp.ProviderListenable<T>;
    case ThemeProvider:
      return themeStateProvider as rp.ProviderListenable<T>;
    case NotificationProvider:
      return notificationStateProvider as rp.ProviderListenable<T>;
    case BottomNavigationProvider:
      return bottomNavigationStateProvider as rp.ProviderListenable<T>;
    case InfoProvider:
      return infoStateProvider as rp.ProviderListenable<T>;
    case InventoryProvider:
      return inventoryStateProvider as rp.ProviderListenable<T>;
    case PurchaseProvider:
      return purchaseStateProvider as rp.ProviderListenable<T>;
    case AccountProvider:
      return accountStateProvider as rp.ProviderListenable<T>;
    case InvoiceProvider:
      return invoiceStateProvider as rp.ProviderListenable<T>;
    case PurchaseScreenController:
      return purchaseScreenControllerStateProvider as rp.ProviderListenable<T>;
    case TransactionsScreenController:
      return transactionsScreenControllerStateProvider
          as rp.ProviderListenable<T>;
    default:
      throw StateError('No Riverpod provider registered for $T');
  }
}

class Consumer<T extends ChangeNotifier> extends rp.ConsumerWidget {
  final Widget Function(BuildContext context, T value, Widget? child) builder;
  final Widget? child;

  const Consumer({super.key, required this.builder, this.child});

  @override
  Widget build(BuildContext context, rp.WidgetRef ref) {
    final localScope =
        context.dependOnInheritedWidgetOfExactType<_CompatNotifierScope<T>>();
    final localValue = localScope?.notifier;
    if (localValue != null) {
      return builder(context, localValue, child);
    }
    return builder(context, ref.watch(providerFor<T>()), child);
  }
}

class Provider {
  static T of<T extends ChangeNotifier>(BuildContext context,
      {bool listen = true}) {
    final localScope = listen
        ? context.dependOnInheritedWidgetOfExactType<_CompatNotifierScope<T>>()
        : context.getInheritedWidgetOfExactType<_CompatNotifierScope<T>>();
    if (localScope != null) return localScope.notifier!;

    final container = rp.ProviderScope.containerOf(context, listen: listen);
    return container.read(providerFor<T>());
  }
}

extension RiverpodContext on BuildContext {
  T read<T extends ChangeNotifier>() {
    final localScope = getInheritedWidgetOfExactType<_CompatNotifierScope<T>>();
    if (localScope != null) return localScope.notifier!;
    return rp.ProviderScope.containerOf(this, listen: false).read(providerFor<T>());
  }

  T watch<T extends ChangeNotifier>() {
    final localScope =
        dependOnInheritedWidgetOfExactType<_CompatNotifierScope<T>>();
    if (localScope != null) return localScope.notifier!;
    return rp.ProviderScope.containerOf(this).read(providerFor<T>());
  }
}

class ChangeNotifierProvider<T extends ChangeNotifier> extends StatelessWidget {
  final T value;
  final Widget child;

  const ChangeNotifierProvider.value({
    super.key,
    required this.value,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return _CompatNotifierScope<T>(notifier: value, child: child);
  }
}

class _CompatNotifierScope<T extends ChangeNotifier> extends InheritedNotifier<T> {
  const _CompatNotifierScope({
    required super.notifier,
    required super.child,
  });
}
