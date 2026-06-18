import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';

class SmartInventoryScreen extends ConsumerWidget {
  const SmartInventoryScreen({super.key});

  Color _getCategoryColor(final String category) {
    switch (category.toLowerCase()) {
      case 'vegetables':
        return Colors.green;
      case 'spices':
        return Colors.orange;
      case 'dairy':
        return Colors.blue;
      case 'grains':
        return Colors.amber;
      case 'fruits':
        return Colors.red;
      case 'dry fruits':
        return Colors.brown;
      default:
        return Colors.purple;
    }
  }

  IconData _getCategoryIcon(final String category) {
    switch (category.toLowerCase()) {
      case 'vegetables':
        return Icons.eco;
      case 'spices':
        return Icons.local_fire_department;
      case 'dairy':
        return Icons.kitchen;
      case 'grains':
        return Icons.grain;
      case 'fruits':
        return Icons.apple;
      default:
        return Icons.restaurant;
    }
  }

  void _showAddEditDialog(
    final BuildContext context,
    final WidgetRef ref, [
    final Ingredient? ingredientToEdit,
  ]) {
    bool isEdit = ingredientToEdit != null;
    TextEditingController nameController = TextEditingController(text: ingredientToEdit?.name ?? '');
    TextEditingController quantityController = TextEditingController(text: ingredientToEdit?.quantity.toString() ?? '1');
    TextEditingController unitController = TextEditingController(text: ingredientToEdit?.unit ?? 'pcs');
    TextEditingController expDateController = TextEditingController(text: ingredientToEdit?.expirationDate ?? '');
    TextEditingController notesController = TextEditingController(text: ingredientToEdit?.notes ?? '');
    String selectedCategory = ingredientToEdit?.category ?? 'Vegetables';
    List<String> categories = <String>['Vegetables', 'Spices', 'Dairy', 'Grains', 'Fruits', 'Dry Fruits'];

    showDialog(
      context: context,
      builder: (final BuildContext ctx) => StatefulBuilder(
        builder: (final BuildContext context, final StateSetter setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isEdit ? 'Edit Ingredient' : 'Add Ingredient',
            style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Ingredient Name',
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
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: quantityController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Quantity',
                          hintText: 'e.g. 500, 2',
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          hintText: 'e.g. g, kg, L, pcs',
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                TextField(
                  controller: expDateController,
                  decoration: const InputDecoration(
                    labelText: 'Expiration Date (YYYY-MM-DD)',
                    hintText: 'e.g. 2026-06-25',
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'e.g. Fresh from local market',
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
                String name = nameController.text.trim();
                double? qty = double.tryParse(quantityController.text.trim());
                String unit = unitController.text.trim();
                String expDate = expDateController.text.trim();
                String notes = notesController.text.trim();

                if (name.isNotEmpty && qty != null && unit.isNotEmpty) {
                  if (isEdit) {
                    ref.read(smartInventoryProvider.notifier).updateIngredient(
                      ingredientToEdit.copyWith(
                        name: name,
                        category: selectedCategory,
                        quantity: qty,
                        unit: unit,
                        expirationDate: expDate.isNotEmpty ? expDate : null,
                        notes: notes.isNotEmpty ? notes : null,
                      ),
                    );
                  } else {
                    ref.read(smartInventoryProvider.notifier).addIngredient(
                      Ingredient(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: name,
                        category: selectedCategory,
                        unit: unit,
                        quantity: qty,
                        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&q=80&w=200',
                        expirationDate: expDate.isNotEmpty ? expDate : null,
                        isAvailable: true,
                        notes: notes.isNotEmpty ? notes : null,
                      ),
                    );
                  }
                  Navigator.of(ctx).pop();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill in Name, valid Quantity and Unit')),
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
    List<Ingredient> ingredients = ref.watch(smartInventoryProvider);
    int totalCount = ingredients.length;

    // Dynamically calculate category counts
    int vegetablesCount = ingredients.where((final Ingredient i) => i.category.toLowerCase() == 'vegetables').length;
    int spicesCount = ingredients.where((final Ingredient i) => i.category.toLowerCase() == 'spices').length;
    int dairyCount = ingredients.where((final Ingredient i) => i.category.toLowerCase() == 'dairy').length;
    int grainsCount = ingredients.where((final Ingredient i) => i.category.toLowerCase() == 'grains').length;

    // Count expiring soon items (e.g. expiration date present and within 7 days, or marked with soon/expiring)
    int expiringSoonCount = 0;
    for (Ingredient item in ingredients) {
      if (item.expirationDate != null) {
        try {
          DateTime expDate = DateTime.parse(item.expirationDate!);
          int diffDays = expDate.difference(DateTime.now()).inDays;
          if (diffDays <= 7) {
            expiringSoonCount++;
          }
        } catch (e) {
          if (item.expirationDate!.toLowerCase().contains('soon') || item.expirationDate!.toLowerCase().contains('day')) {
            expiringSoonCount++;
          }
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          'Smart Inventory',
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
            // Inventory Overview Card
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
                        'Your Pantry Overview',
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
                  // Categories Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: <Widget>[
                      _buildCategoryItem(context, 'Vegetables', vegetablesCount, Colors.green),
                      _buildCategoryItem(context, 'Spices', spicesCount, Colors.orange),
                      _buildCategoryItem(context, 'Dairy', dairyCount, Colors.blue),
                      _buildCategoryItem(context, 'Grains', grainsCount, Colors.amber),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            // Fresh Items Alert (Only show if there are expiring items)
            if (expiringSoonCount > 0)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.warning,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '$expiringSoonCount items expiring soon',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Check your inventory before they spoil!',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: 24),
            // Ingredient Scanner Card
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
                          Icons.camera_alt,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Ingredient Scanner',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Quick scan to add items to your pantry',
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
                            const SnackBar(content: Text('AI Camera Scanner opening...')),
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
            SizedBox(height: 24),
            // Pantry Items List Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Digital Pantry Items',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showAddEditDialog(context, ref),
                  icon: Icon(Icons.add, size: 16),
                  label: Text('Add Item'),
                ),
              ],
            ),
            SizedBox(height: 12),
            if (ingredients.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No ingredients in your pantry. Tap + to add!'),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: ingredients.length,
                itemBuilder: (final BuildContext context, final int index) {
                  Ingredient item = ingredients[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildIngredientRow(context, ref, item),
                  );
                },
              ),
            SizedBox(height: 24),
            // Quick Filter Categories Grid
            Text(
              'Filter Categories',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.3,
              children: <Widget>[
                _buildCategoryCard(context, 'Vegetables', Icons.eco, Colors.green),
                _buildCategoryCard(context, 'Spices', Icons.local_fire_department, Colors.orange),
                _buildCategoryCard(context, 'Dairy', Icons.kitchen, Colors.blue),
                _buildCategoryCard(context, 'Grains', Icons.grain, Colors.amber),
                _buildCategoryCard(context, 'Fruits', Icons.apple, Colors.red),
                _buildCategoryCard(context, 'Dry Fruits', Icons.inventory_2, Colors.brown),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(final BuildContext context, final String name, final int count, final Color color) => Column(
        children: <Widget>[
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '$count',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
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

  Widget _buildIngredientRow(
    final BuildContext context,
    final WidgetRef ref,
    final Ingredient item,
  ) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: <Widget>[
            // Image / Status indicator
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: item.imageUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorWidget: (final BuildContext c, final String u, final Object e) => Container(
                  color: _getCategoryColor(item.category).withValues(alpha: 0.2),
                  child: Icon(_getCategoryIcon(item.category), color: _getCategoryColor(item.category)),
                ),
              ),
            ),
            SizedBox(width: 12),
            // Name / Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: item.isAvailable ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.tertiary,
                      decoration: item.isAvailable ? null : TextDecoration.lineThrough,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _getCategoryColor(item.category),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${item.category} • ${item.quantity} ${item.unit}',
                          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.tertiary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (item.expirationDate != null) ...<Widget>[
                    SizedBox(height: 2),
                    Text(
                      'Expires: ${item.expirationDate}',
                      style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.w500),
                    ),
                  ],
                ],
              ),
            ),
            // Action Buttons (compact to prevent overflow)
            Transform.scale(
              scale: 0.75,
              child: Switch(
                value: item.isAvailable,
                activeTrackColor: Theme.of(context).colorScheme.secondary,
                onChanged: (final bool value) {
                  ref.read(smartInventoryProvider.notifier).toggleAvailable(item.id);
                },
              ),
            ),
            SizedBox(
              width: 32,
              height: 32,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(Icons.edit, size: 16, color: Theme.of(context).colorScheme.tertiary),
                onPressed: () => _showAddEditDialog(context, ref, item),
              ),
            ),
            SizedBox(
              width: 32,
              height: 32,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(Icons.delete, size: 16, color: Theme.of(context).colorScheme.error),
                onPressed: () {
                  ref.read(smartInventoryProvider.notifier).removeIngredient(item.id);
                },
              ),
            ),
          ],
        ),
      );

  Widget _buildCategoryCard(
    final BuildContext context,
    final String title,
    final IconData icon,
    final Color color,
  ) => GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Filtering by $title...')),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
}
