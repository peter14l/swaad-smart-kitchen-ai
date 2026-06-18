import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/core.dart';
import '../../../services/pdf_export_service.dart';
import '../../../widgets/widgets.dart';

class RecipeDetailScreen extends ConsumerWidget {

  const RecipeDetailScreen({super.key, required this.recipeId});
  final String recipeId;

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    AsyncValue<Recipe> recipeAsyncValue = ref.watch(recipeProvider(recipeId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Swaad',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.picture_as_pdf, color: Theme.of(context).colorScheme.tertiary),
            onPressed: () {
              recipeAsyncValue.whenData((final Recipe recipe) {
                _exportRecipePdf(context, recipe);
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.share, color: Theme.of(context).colorScheme.tertiary),
            onPressed: () {
              // TODO: Share recipe
            },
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
              ),
            ),
          ),
        ],
      ),
      body: recipeAsyncValue.when(
        data: (final Recipe recipe) => _buildRecipeContent(context, recipe),
        loading: () => const AppLoading(message: 'Loading recipe...'),
        error: (final Object error, final StackTrace stackTrace) => AppError(
          message: error.toString(),
          onRetry: () {
            ref.invalidate(recipeProvider(recipeId));
          },
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          FloatingActionButton.small(
            heroTag: 'save_recipe',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recipe saved successfully.')),
              );
            },
            backgroundColor: Theme.of(context).colorScheme.secondary,
            child: Icon(Icons.bookmark, color: Colors.white),
          ),
          const SizedBox(width: 12),
          FloatingActionButton.small(
            heroTag: 'shop_ingredients',
            onPressed: () {
              recipeAsyncValue.whenData((final Recipe recipe) {
                showModalBottomSheet<void>(
                  context: context,
                  builder: (final BuildContext context) => _buildShopIngredientsSheet(context, recipe),
                );
              });
            },
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            child: Icon(Icons.shopping_cart, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Consumer(
            builder: (final BuildContext context, final WidgetRef ref, final Widget? child) {
              final bool isPremium = ref.watch(isPremiumProvider);
              return FloatingActionButton.extended(
                heroTag: 'ask_ai',
                onPressed: isPremium
                    ? () {
                        AnalyticsService.trackPremiumFeatureAccessed('ai_chef_qna');
                        recipeAsyncValue.whenData((final Recipe recipe) {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (final BuildContext context) => RecipeAIChatSheet(recipe: recipe),
                          );
                        });
                      }
                    : () {
                        AnalyticsService.trackPremiumFeatureBlocked('ai_chef_qna');
                        context.push('/subscription');
                      },
                backgroundColor: Theme.of(context).colorScheme.primary,
                icon: Icon(
                  isPremium ? Icons.auto_awesome : Icons.lock,
                  color: Colors.white,
                ),
                label: Text(
                  isPremium ? 'Ask Swaad Chef AI' : 'Upgrade to Ask Chef',
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeContent(final BuildContext context, final Recipe recipe) => SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Hero Section
          _buildHeroSection(context, recipe),
          SizedBox(height: 24),
          // Stats Grid
          _buildStatsGrid(context, recipe),
          SizedBox(height: 24),
          // Description
          _buildDescription(context, recipe),
          SizedBox(height: 32),
          // Bento Grid: Ingredients & Features
          _buildBentoGrid(context, recipe),
          SizedBox(height: 32),
          // Step-by-Step Instructions
          _buildInstructions(context, recipe),
          SizedBox(height: 32),
        ],
      ),
    );

  Widget _buildHeroSection(final BuildContext context, final Recipe recipe) => Container(
      width: double.infinity,
      height: 320,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CachedNetworkImage(
              imageUrl: recipe.imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Dietary badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      recipe.dietary,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: <Shadow>[
                        Shadow(
                          color: Colors.black.withOpacity(0.5),
                          offset: const Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

  Widget _buildStatsGrid(final BuildContext context, final Recipe recipe) => Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
          style: BorderStyle.solid,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _buildStatItem(
              context,
              Icons.star,
              Theme.of(context).colorScheme.primary,
              '${recipe.rating}',
              '${recipe.ratingCount} Ratings',
            ),
          ),
          Container(
            width: 1,
            height: 60,
            color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5),
          ),
          Expanded(
            child: _buildStatItem(
              context,
              Icons.schedule,
              Theme.of(context).colorScheme.tertiary,
              '${recipe.cookingTime}',
              'Minutes',
            ),
          ),
          Container(
            width: 1,
            height: 60,
            color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5),
          ),
          Expanded(
            child: _buildStatItem(
              context,
              Icons.trending_up,
              Theme.of(context).colorScheme.primaryContainer,
              recipe.difficulty == 1 ? 'Easy' :
              recipe.difficulty == 2 ? 'Medium' : 'Hard',
              'Difficulty',
            ),
          ),
        ],
      ),
    );

  Widget _buildStatItem(
    final BuildContext context,
    final IconData icon,
    final Color color,
    final String value,
    final String label,
  ) => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(icon, color: color, size: 24),
        SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.tertiary,
          ),
        ),
      ],
    );

  Widget _buildDescription(final BuildContext context, final Recipe recipe) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Description',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12),
        Text(
          recipe.description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            height: 1.6,
          ),
        ),
      ],
    );

  Widget _buildBentoGrid(final BuildContext context, final Recipe recipe) => GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      children: <Widget>[
        // Ingredients Checklist Card
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
              style: BorderStyle.solid,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Ingredients',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${recipe.ingredients.length} Items',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.tertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    itemCount: recipe.ingredients.length,
                    itemBuilder: (final BuildContext context, final int index) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 20,
                              height: 20,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.outlineVariant,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Icon(
                                Icons.check_box_outline_blank,
                                size: 16,
                                color: Theme.of(context).colorScheme.tertiary,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                recipe.ingredients[index],
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Nutritional Info (Small Bento)
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.3),
              style: BorderStyle.solid,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.analytics, color: Theme.of(context).colorScheme.primary, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Nutrition',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                _buildNutritionItem(context, 'Calories', '${recipe.nutrition.calories} kcal'),
                _buildNutritionItem(context, 'Protein', '${recipe.nutrition.protein}g'),
                _buildNutritionItem(context, 'Carbs', '${recipe.nutrition.carbs}g'),
                _buildNutritionItem(context, 'Fat', '${recipe.nutrition.fat}g'),
              ],
            ),
          ),
        ),
      ],
    );

  Widget _buildNutritionItem(final BuildContext context, final String label, final String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

  Widget _buildInstructions(final BuildContext context, final Recipe recipe) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Cooking Guide',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 20),
        ...List.generate(recipe.instructions.length, (final int index) => Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Step number
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                // Step content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        recipe.instructions[index],
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                          height: 1.5,
                        ),
                      ),
                      if (index < recipe.instructions.length - 1) SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          )),
      ],
    );

  Widget _buildShopIngredientsSheet(final BuildContext context, final Recipe recipe) {
    final List<String> ingredients = recipe.ingredients.map((final String i) => i.trim()).toList();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Buy Ingredients',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, color: Theme.of(context).colorScheme.onSurfaceVariant),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          SizedBox(height: 16),
          // Grocery stores
          _buildStoreOption(
            context,
            'Amazon Fresh',
            Icons.shopping_bag,
            '2-day delivery',
            ingredients,
          ),
          SizedBox(height: 12),
          _buildStoreOption(
            context,
            'BigBasket',
            Icons.local_grocery_store,
            'Today delivery',
            ingredients,
          ),
          SizedBox(height: 12),
          _buildStoreOption(
            context,
            'Zepto',
            Icons.flash_on,
            '10 min delivery',
            ingredients,
          ),
        ],
      ),
    );
  }

  Widget _buildStoreOption(
    final BuildContext context,
    final String storeName,
    final IconData icon,
    final String tag,
    final List<String> ingredients,
  ) {
    return GestureDetector(
      onTap: () {
        AnalyticsService.trackAffiliateLinkTapped(storeName);
        final String url = AffiliateService.getGroceryListUrl(ingredients);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening $storeName...'),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () {
                // Mock: would launch URL
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Affiliate link: $url')),
                );
              },
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    storeName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    tag,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Shop',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportRecipePdf(final BuildContext context, final Recipe recipe) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (final BuildContext ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        content: Row(
          children: <Widget>[
            SizedBox(
              width: 24, height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Text('Generating PDF...'),
          ],
        ),
      ),
    );
    try {
      final Uint8List pdf = await PdfExportService.generateRecipePdf(recipe);
      if (context.mounted) Navigator.of(context).pop();
      if (context.mounted) {
        await PdfExportService.sharePdf(pdf, recipe.title);
      }
    } catch (e) {
      if (context.mounted) Navigator.of(context).pop();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to export: $e')),
        );
      }
    }
  }
}

class RecipeAIChatSheet extends StatefulWidget {
  final Recipe recipe;

  const RecipeAIChatSheet({super.key, required this.recipe});

  @override
  State<RecipeAIChatSheet> createState() => _RecipeAIChatSheetState();
}

class _RecipeAIChatSheetState extends State<RecipeAIChatSheet> {
  final List<Map<String, String>> _messages = [
    {
      'role': 'assistant',
      'text': 'Namaste! I am your Swaad AI Chef Assistant. Ask me anything about preparing this recipe! (e.g., ingredient substitutions, scaling, or techniques).'
    }
  ];
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final bool isPremium = ProviderScope.containerOf(context).read(isPremiumProvider);
    if (!isPremium) {
      WidgetsBinding.instance.addPostFrameCallback((final Duration _) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('This feature requires a premium subscription.')),
        );
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
    });

    final response = await GeminiService.askRecipeQuestion(
      widget.recipe.title,
      widget.recipe.ingredients,
      widget.recipe.instructions,
      text,
    );

    if (mounted) {
      setState(() {
        _messages.add({'role': 'assistant', 'text': response});
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: <Widget>[
            // Drag handle & Header
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: <Widget>[
                  Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Swaad AI Assistant',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Message List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isUser
                            ? theme.colorScheme.primary.withOpacity(0.1)
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isUser ? 16 : 4),
                          bottomRight: Radius.circular(isUser ? 4 : 16),
                        ),
                        border: Border.all(
                          color: isUser
                              ? theme.colorScheme.primary.withOpacity(0.2)
                              : theme.colorScheme.outlineVariant.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        msg['text']!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'AI Chef is thinking...',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            // Culinary Caution Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: theme.colorScheme.surfaceContainerLowest,
              child: Text(
                '⚠️ Cautions: Adjust spices & salt to taste. Monitor cooking times visually as appliances vary.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Divider(height: 1),
            // Input Row
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Ask about substitutions, scaling, ingredients...',
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.send_rounded, color: theme.colorScheme.primary),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Provider for recipe data
final FutureProviderFamily<Recipe, String> recipeProvider = FutureProvider.family<Recipe, String>((final FutureProviderRef<Recipe> ref, final String recipeId) async => ApiService.getRecipeById(recipeId));