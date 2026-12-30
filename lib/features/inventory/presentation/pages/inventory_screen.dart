import 'package:flutter/material.dart';
import 'package:BusinessHubPro/core/providers/riverpod_compat.dart';
import 'package:BusinessHubPro/app/localization/app_localizations.dart';

import 'package:BusinessHubPro/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:BusinessHubPro/features/invoices/presentation/providers/invoice_provider.dart';

import 'package:BusinessHubPro/features/inventory/presentation/pages/tabs/warehouses_tab.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/tabs/products_tab.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/tabs/current_stock_tab.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/tabs/stock_movements_tab.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({Key? key}) : super(key: key);

  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    Future.microtask(() async {
      if (!mounted) return;
      await context.read<InventoryProvider>().initialize();
      if (!mounted) return;
      await context.read<InventoryProvider>().refreshWarehouses();
      if (!mounted) return;
      await context.read<InventoryProvider>().refreshProducts();
      if (!mounted) return;
      await context.read<InvoiceProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final local = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(local.inventoryManagement),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          tabs: [
            Tab(icon: const Icon(Icons.inventory_2_outlined), text: local.currentStock),
            Tab(icon: const Icon(Icons.category_outlined), text: local.products),
            Tab(icon: const Icon(Icons.warehouse_outlined), text: local.warehouses),
            Tab(icon: const Icon(Icons.swap_horiz_outlined), text: local.stockMovements),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: TabBarView(
            controller: _tabController,
            children: const [
              CurrentStockTab(),
              ProductsTab(),
              WarehousesTab(),
              StockMovementsTab(),
            ],
          ),
        ),
      ),
    );
  }
}
