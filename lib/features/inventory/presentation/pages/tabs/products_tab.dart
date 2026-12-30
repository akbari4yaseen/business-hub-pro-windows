import 'package:flutter/material.dart';
import 'package:BusinessHubPro/core/providers/riverpod_compat.dart';
import 'package:BusinessHubPro/app/localization/app_localizations.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/manage_categories_screen.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/manage_units_screen.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/manage_unit_conversions_screen.dart';
import 'package:BusinessHubPro/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/widgets/product_details_sheet.dart';
import 'package:BusinessHubPro/app/theme/app_theme.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/dialogs/product_form_dialog.dart';

class ProductsTab extends StatefulWidget {
  const ProductsTab({Key? key}) : super(key: key);

  @override
  State<ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends State<ProductsTab> {
  String _searchQuery = '';
  String? _selectedCategory;
  bool _showInactive = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Filter products based on search query and filters
  List<dynamic> _getFilteredProducts(InventoryProvider provider) {
    return provider.products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == null ||
          provider
              .getCategoryName(product.categoryId)
              .contains(_selectedCategory!);
      final matchesStatus = _showInactive || product.isActive;
      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      body: Consumer<InventoryProvider>(
        builder: (context, provider, child) {
          final products = _getFilteredProducts(provider);

          return Column(
            children: [
              _buildHeader(context, provider),
              Expanded(
                child: products.isEmpty
                    ? _buildEmptyState(provider)
                    : _buildProductsList(products, provider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(context),
        tooltip: loc.addProduct,
        heroTag: "add_product_product",
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, InventoryProvider provider) {
    final loc = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.all(12.0),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.products,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          tooltip: loc.refreshProducts,
                          onPressed: () => provider.refreshProducts(),
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton.icon(
                          onPressed: () => _showManageCategoriesDialog(context),
                          icon: const Icon(Icons.category, size: 16),
                          label: Text(loc.categories),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 0),
                          ),
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton.icon(
                          onPressed: () => _showManageUnitsDialog(context),
                          icon: const Icon(Icons.straighten, size: 16),
                          label: Text(loc.units),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 0),
                          ),
                        ),
                        const SizedBox(width: 4),
                        ElevatedButton.icon(
                          onPressed: () =>
                              _showManageUnitConversionsDialog(context),
                          icon: const Icon(Icons.swap_horiz, size: 16),
                          label: Text(loc.unit_conversion_management),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: loc.searchProducts,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isDense: true,
                    decoration: InputDecoration(
                      labelText: loc.category, // e.g., "Category"
                      hintText: loc.allCategories, // e.g., "All Categories"
                      border: const OutlineInputBorder(),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                    ),
                    value: _selectedCategory,
                    items: [
                      DropdownMenuItem<String>(
                        value: null,
                        child: Text(loc.allCategories),
                      ),
                      ...provider.categories.map(
                        (category) => DropdownMenuItem<String>(
                          value: category.name,
                          child: Text(
                            category.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SwitchListTile(
                    title: Text(loc.showInactive),
                    value: _showInactive,
                    onChanged: (value) => setState(() => _showInactive = value),
                    dense: true,
                    contentPadding: const EdgeInsets.only(left: 12),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(InventoryProvider provider) {
    final loc = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.inventory,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            loc.noProductsFound,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            loc.changeSearchCriteria,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => provider.refreshProducts(),
            icon: const Icon(Icons.refresh),
            label: Text(loc.refreshProducts),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList(
      List<dynamic> products, InventoryProvider provider) {
    final groupedProducts = <String, List<dynamic>>{};
    for (final product in products) {
      final category = provider.getCategoryName(product.categoryId);
      groupedProducts.putIfAbsent(category, () => []).add(product);
    }

    final categories = groupedProducts.keys.toList()..sort();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final categoryProducts = groupedProducts[category]!;

        return Padding(
          padding: EdgeInsets.only(bottom: index == categories.length - 1 ? 0 : 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCategoryHeader(category, categoryProducts.length),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 2.15,
                ),
                itemCount: categoryProducts.length,
                itemBuilder: (context, productIndex) => _buildProductCard(
                  categoryProducts[productIndex],
                  provider,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryHeader(String category, int productCount) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.category_outlined, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              category,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '$productCount ${loc.products}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(dynamic product, InventoryProvider provider) {
    final loc = AppLocalizations.of(context)!;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: product.isActive
            ? BorderSide.none
            : const BorderSide(color: Colors.grey, width: 1),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.inventory_2_outlined,
            color: product.isActive ? AppTheme.primaryColor : Colors.grey,
          ),
        ),
        title: Text(
          product.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: product.isActive ? null : Colors.grey,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text('${loc.unit}: ${provider.getUnitName(product.baseUnitId)}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!product.isActive)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Chip(
                  label: Text(loc.inactive),
                  backgroundColor: Colors.grey,
                  labelStyle:
                      const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            PopupMenuButton<String>(
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit, size: 18),
                      const SizedBox(width: 8),
                      Text(loc.edit),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: product.isActive ? 'deactivate' : 'activate',
                  child: Row(
                    children: [
                      Icon(
                        product.isActive ? Icons.toggle_off : Icons.toggle_on,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(product.isActive ? loc.deactivate : loc.activate),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete, size: 18, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(loc.delete,
                          style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) => _handleProductAction(value, product),
            ),
          ],
        ),
        onTap: () => _showProductDetails(product),
      ),
    );
  }

  void _showManageCategoriesDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ManageCategoriesScreen()),
    );
  }

  void _showManageUnitsDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ManageUnitsScreen()),
    );
  }

  void _showManageUnitConversionsDialog(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => const ManageUnitConversionsScreen()),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => WillPopScope(
        onWillPop: () async => false,
        child: ProductFormDialog(
          onSave: (product) async {
            try {
              final provider = context.read<InventoryProvider>();
              if (product.id == 0) {
                await provider.addProduct(product);
              } else {
                await provider.updateProduct(product);
              }
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.error)),
                );
              }
            }
          },
        ),
      ),
    );
  }

  void _handleProductAction(String action, dynamic product) async {
    final provider = context.read<InventoryProvider>();
    final loc = AppLocalizations.of(context)!;

    switch (action) {
      case 'edit':
        showDialog(
          context: context,
          builder: (BuildContext dialogContext) => ProductFormDialog(
            product: product,
            onSave: (updatedProduct) async {
              try {
                await provider.updateProduct(updatedProduct);
                Navigator.of(dialogContext).pop();
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(loc.error)),
                  );
                }
              }
            },
          ),
        );
        break;

      case 'activate':
      case 'deactivate':
        try {
          final updatedProduct =
              product.copyWith(isActive: action == 'activate');
          await provider.updateProduct(updatedProduct);

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '${action == 'activate' ? loc.productActivated : loc.productDeleted}'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${loc.error}: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        break;

      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(loc.deleteProduct),
            content: Text(loc.confirmDeleteProduct(product.name)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(loc.cancel),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(loc.delete),
              ),
            ],
          ),
        );

        if (confirm == true) {
          try {
            await provider.deleteProduct(product.id);

            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(loc.productDeleted),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${loc.error}: $e'),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
        break;
    }
  }

  void _showProductDetails(dynamic product) {
    showDialog(
      context: context,
      builder: (context) => ProductDetailsSheet(product: product),
    );
  }
}
