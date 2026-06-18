import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  Color _getCategoryColor(final String category) {
    switch (category.toLowerCase()) {
      case 'dairy':
        return Colors.blue;
      case 'spices':
        return Colors.orange;
      case 'vegetables':
        return Colors.green;
      case 'fruits':
        return Colors.red;
      case 'grains':
        return Colors.amber;
      default:
        return Colors.purple;
    }
  }

  void _showAddEditDialog(
    final BuildContext context,
    final WidgetRef ref, [
    final ShoppingItem? itemToEdit,
  ]) {
    bool isEdit = itemToEdit != null;
    TextEditingController titleController = TextEditingController(text: itemToEdit?.title ?? '');
    TextEditingController quantityController = TextEditingController(text: itemToEdit?.quantity ?? '');
    String selectedCategory = itemToEdit?.category ?? 'Dairy';
    List<String> categories = <String>['Dairy', 'Spices', 'Vegetables', 'Fruits', 'Grains'];

    showDialog(
      context: context,
      builder: (final BuildContext ctx) => StatefulBuilder(
        builder: (final BuildContext context, final StateSetter setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isEdit ? 'Edit Shopping Item' : 'Add Shopping Item',
            style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Item Name',
                    hintText: 'e.g. Tomatoes',
                  ),
                ),
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories.map((final String cat) => DropdownMenuItem<String>(
                    value: cat,
                    child: Text(cat),
                  )).toList(),
                  onChanged: (final String? val) {
                    if (val != null) {
                      setState(() {
                        selectedCategory = val;
                      });
                    }
                  },
                ),
                SizedBox(height: 12),
                TextField(
                  controller: quantityController,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    hintText: 'e.g. 500g, 1 L, 2 kg',
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                String name = titleController.text.trim();
                String qty = quantityController.text.trim();
                if (name.isNotEmpty && qty.isNotEmpty) {
                  if (isEdit) {
                    ref.read(shoppingListProvider.notifier).editItem(
                      itemToEdit.copyWith(
                        title: name,
                        category: selectedCategory,
                        quantity: qty,
                      ),
                    );
                  } else {
                    ref.read(shoppingListProvider.notifier).addItem(
                      ShoppingItem(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: name,
                        category: selectedCategory,
                        quantity: qty,
                        isChecked: false,
                      ),
                    );
                  }
                  Navigator.of(ctx).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill in all fields')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(isEdit ? 'Save' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    List<ShoppingItem> items = ref.watch(shoppingListProvider);
    int totalCount = items.length;

    // Count categories dynamically
    int dairyCount = items.where((final ShoppingItem i) => i.category.toLowerCase() == 'dairy').length;
    int spicesCount = items.where((final ShoppingItem i) => i.category.toLowerCase() == 'spices').length;
    int vegetablesCount = items.where((final ShoppingItem i) => i.category.toLowerCase() == 'vegetables').length;
    int fruitsCount = items.where((final ShoppingItem i) => i.category.toLowerCase() == 'fruits').length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          'Shopping List',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.add, color: Theme.of(context).colorScheme.primary),
            onPressed: () => _showAddEditDialog(context, ref),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Theme.of(context).colorScheme.primaryContainer),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: CachedNetworkImage(
                imageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200',
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                placeholder: (final BuildContext context, final String url) => Icon(Icons.person),
                errorWidget: (final BuildContext context, final String url, final Object error) => Icon(Icons.person),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Shopping List Overview
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Your Shopping List',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$totalCount items',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  // Categories
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: <Widget>[
                      _buildCategoryItem(context, 'Dairy', dairyCount, Colors.blue),
                      _buildCategoryItem(context, 'Spices', spicesCount, Colors.orange),
                      _buildCategoryItem(context, 'Vegetables', vegetablesCount, Colors.green),
                      _buildCategoryItem(context, 'Fruits', fruitsCount, Colors.red),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            // Shopping List Items Section
            Text(
              'Items to Buy',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            if (items.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: <Widget>[
                      Icon(Icons.shopping_cart_outlined, size: 48, color: Theme.of(context).colorScheme.tertiary),
                      SizedBox(height: 12),
                      Text(
                        'Your shopping list is empty!',
                        style: TextStyle(color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.8)),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (final BuildContext context, final int index) {
                  ShoppingItem item = items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildShoppingListItem(
                      context,
                      item.title,
                      item.category,
                      item.quantity,
                      item.isChecked,
                      onChanged: () {
                        ref.read(shoppingListProvider.notifier).toggleItem(item.id);
                      },
                      onEdit: () {
                        _showAddEditDialog(context, ref, item);
                      },
                      onDelete: () {
                        ref.read(shoppingListProvider.notifier).removeItem(item.id);
                      },
                    ),
                  );
                },
              ),
            SizedBox(height: 24),
            // Scanner Prompt Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.qr_code_scanner,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Smart Receipt Scanner',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Scan physical grocery receipts to auto-populate',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.tertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Scanner functionality opening...')),
                          );
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(final BuildContext context, final String name, final int count, final Color color) => Column(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$count',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            name,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );

  Widget _buildShoppingListItem(
    final BuildContext context,
    final String title,
    final String category,
    final String quantity,
    final bool isChecked, {
    required final VoidCallback onChanged,
    required final VoidCallback onEdit,
    required final VoidCallback onDelete,
  }) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          children: <Widget>[
            GestureDetector(
              onTap: onChanged,
              child: Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isChecked ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.outlineVariant,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(4),
                  color: isChecked ? Theme.of(context).colorScheme.secondaryContainer : Colors.transparent,
                ),
                child: isChecked
                    ? Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: onChanged,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isChecked ? Theme.of(context).colorScheme.tertiary : Theme.of(context).colorScheme.onSurface,
                        fontWeight: isChecked ? FontWeight.w600 : FontWeight.w400,
                        decoration: isChecked ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _getCategoryColor(category),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          category,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          '• $quantity',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onEdit,
              icon: Icon(
                Icons.edit,
                color: Theme.of(context).colorScheme.tertiary,
                size: 20,
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: Icon(
                Icons.delete,
                color: Theme.of(context).colorScheme.error,
                size: 20,
              ),
            ),
          ],
        ),
      );
}