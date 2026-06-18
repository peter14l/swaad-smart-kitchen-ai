import 'dart:io';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/core.dart';
import '../../../widgets/widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    GoRouter router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(appStateProvider.select((state) => state.themeMode));
    final User? user = ref.watch(appStateProvider.select((state) => state.user));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        flexibleSpace: LayoutBuilder(
          builder: (final BuildContext context, final BoxConstraints constraints) {
            final double totalHeight = constraints.maxHeight;
            final double fullBlurHeight = totalHeight * 0.4;
            final double fadeHeight = totalHeight * 0.6;
            const int fadeSteps = 6;
            final double stepHeight = fadeHeight / fadeSteps;

            return Column(
              children: <Widget>[
                ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      height: fullBlurHeight,
                      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                ...List<Widget>.generate(fadeSteps, (final int index) {
                  final double ratio = 1.0 - (index + 1) / (fadeSteps + 1);
                  final double sigma = 12.0 * ratio;
                  final double opacity = 0.4 * ratio;

                  return ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: Container(
                        height: stepHeight,
                        color: Theme.of(context).colorScheme.surface.withValues(alpha: opacity),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            'Swaad',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
        actions: <Widget>[
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: IconButton(
              icon: Icon(
                themeMode == ThemeMode.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              onPressed: () {
                final newMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
                ref.read(appStateProvider.notifier).setTheme(newMode);
              },
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
              ),
            ),
            child: IconButton(
              icon: Icon(
                Icons.notifications,
                color: Theme.of(context).colorScheme.tertiary,
                size: 20,
              ),
              onPressed: () {
                // TODO: Navigate to notifications
              },
            ),
          ),
          GestureDetector(
            onTap: () => router.push('/profile-settings'),
            child: Container(
              margin: const EdgeInsets.only(left: 4, right: 12, top: 8, bottom: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: user?.photoUrl != null
                  ? _buildAvatar(user!.photoUrl!, 40)
                  : const AppLogo(size: 40, borderRadius: 20),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
          left: 16,
          right: 16,
          bottom: 96,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Welcome Greeting
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Namaste,',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user != null ? user.name.split(' ').first : 'Chef',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.tertiary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.restaurant, color: Theme.of(context).colorScheme.secondary, size: 16),
                      SizedBox(width: 4),
                      Text(
                        '3 recipes today',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            // Daily Special Hero Card
            GestureDetector(
              onTap: () => router.push('/recipe-detail/1'),
              child: Container(
                width: double.infinity,
                height: 240,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Stack(
                  children: <Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        imageUrl: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?auto=format&fit=crop&q=80&w=600',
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
                            Colors.black.withValues(alpha: 0.8),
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
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.secondary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Daily Special',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Smoky Makhani Murgh',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: <Shadow>[
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    offset: const Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12),
                            Row(
                              children: <Widget>[
                                _buildInfoChip(
                                  context,
                                  Icons.schedule,
                                  '45 mins',
                                ),
                                SizedBox(width: 16),
                                _buildInfoChip(
                                  context,
                                  Icons.star,
                                  '4.9 (1.2k)',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            // Voice Search Anchor
            GestureDetector(
              onTap: () => router.push('/voice-search'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4),
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Icon(
                        Icons.mic,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '"How do I make Paneer?"',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Tap to search by voice',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.tertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            // Sponsored Recipes Row
            _buildSponsoredRow(context, ref),
            SizedBox(height: 16),
            // Category: Popular Indian Spices (Horizontal Scroll)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Popular Indian Spices',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: Navigate to all spices
                  },
                  child: Text(
                    'View All',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 4,
                itemBuilder: (final BuildContext context, final int index) {
                  List<Map<String, String>> spices = <Map<String, String>>[
                    <String, String>{
                      'name': 'Turmeric',
                      'image': 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&q=80&w=200',
                    },
                    <String, String>{
                      'name': 'Cardamom',
                      'image': 'https://images.unsplash.com/photo-1509358271058-acd22cc93898?auto=format&fit=crop&q=80&w=200',
                    },
                    <String, String>{
                      'name': 'Kashmiri Chili',
                      'image': 'https://images.unsplash.com/photo-1596797038530-2c107229654b?auto=format&fit=crop&q=80&w=200',
                    },
                    <String, String>{
                      'name': 'Cumin',
                      'image': 'https://images.unsplash.com/photo-1615485500704-8e990f9900f7?auto=format&fit=crop&q=80&w=200',
                    },
                  ];
                  return Padding(
                    padding: EdgeInsets.only(right: index < 3 ? 20 : 0),
                    child: SpiceItem(
                      name: spices[index]['name']!,
                      imageUrl: spices[index]['image']!,
                      onTap: () {},
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 32),
            // Category: Quick Breakfast
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Quick Breakfast',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // TODO: Navigate to all breakfast recipes
                  },
                  child: Text(
                    'View All',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            SizedBox(
              height: 240,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 2,
                itemBuilder: (final BuildContext context, final int index) {
                  List<Map<String, Object>> recipes = <Map<String, Object>>[
                    <String, Object>{
                      'title': 'Instant Rava Dosa',
                      'image': 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?auto=format&fit=crop&q=80&w=600',
                      'time': '15 mins',
                      'difficulty': 'Easy',
                      'isVegetarian': true,
                    },
                    <String, Object>{
                      'title': 'Indori Kanda Poha',
                      'image': 'https://images.unsplash.com/photo-1601050690597-df056fb4ce78?auto=format&fit=crop&q=80&w=600',
                      'time': '10 mins',
                      'difficulty': 'Quick',
                      'isVegetarian': true,
                    },
                  ];
                  return Padding(
                    padding: EdgeInsets.only(right: index < 1 ? 20 : 0),
                    child: RecipeCard(
                      title: recipes[index]['title'] as String,
                      imageUrl: recipes[index]['image'] as String,
                      time: recipes[index]['time'] as String,
                      difficulty: recipes[index]['difficulty'] as String,
                      isVegetarian: recipes[index]['isVegetarian'] as bool,
                      onTap: () => router.push('/recipe-detail/${index + 2}'),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 32),
            // Category: Festive Special (Asymmetric / Masonry vibe)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'Festive Special',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'New Season',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.75,
              children: <Widget>[
                // Royal Biryani Feast
                GestureDetector(
                  onTap: () => router.push('/recipe-detail/3'),
                  child: _buildFestiveCard(
                    context,
                    'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&q=80&w=600',
                    'Royal Biryani Feast',
                    'Master the art of layering',
                  ),
                ),
                // Kesari Jalebi
                GestureDetector(
                  onTap: () => router.push('/recipe-detail/4'),
                  child: _buildFestiveCard(
                    context,
                    'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?auto=format&fit=crop&q=80&w=600',
                    'Kesari Jalebi',
                    'Festive Sweet',
                  ),
                ),
                // Gajar Halwa
                GestureDetector(
                  onTap: () => router.push('/recipe-detail/5'),
                  child: _buildFestiveCard(
                    context,
                    'https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?auto=format&fit=crop&q=80&w=600',
                    'Gajar Halwa',
                    'Winter Classic',
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 72),
        child: FloatingActionButton(
          onPressed: () {
            // TODO: Navigate to create new recipe
          },
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildInfoChip(final BuildContext context, final IconData icon, final String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          icon,
          size: 16,
          color: Colors.white.withValues(alpha: 0.9),
        ),
        SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

  Widget _buildFestiveCard(
    final BuildContext context,
    final String imageUrl,
    final String title,
    final String subtitle,
  ) {
    final double borderRadius = 16;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          children: <Widget>[
            CachedNetworkImage(
              imageUrl: imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSponsoredRow(final BuildContext context, final WidgetRef ref) {
    final List<SponsoredRecipe> sponsored = mockSponsoredRecipes;
    if (sponsored.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.campaign, size: 18, color: Theme.of(context).colorScheme.tertiary),
                SizedBox(width: 6),
                Text(
                  'Sponsored Recipes',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () => context.push('/subscription'),
              child: Text(
                'Learn More',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.tertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: sponsored.length,
            separatorBuilder: (final BuildContext context, final int index) => const SizedBox(width: 16),
            itemBuilder: (final BuildContext context, final int index) {
              final SponsoredRecipe sr = sponsored[index];
              return SponsoredRecipeCard(
                recipe: sr,
                onTap: sr.onTapRecipeId != null
                    ? () {
                        AnalyticsService.trackSponsoredRecipeTapped(sr.brand);
                        context.push('/recipe-detail/${sr.onTapRecipeId}');
                      }
                    : null,
                onBrandTap: () {
                  AnalyticsService.trackSponsoredRecipeTapped(sr.brand);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Visit ${sr.brand} website')),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAvatar(final String photoUrl, final double size) {
    final bool isNetwork = photoUrl.startsWith('http');
    if (isNetwork) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: photoUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }
    return ClipOval(
      child: Image.file(
        File(photoUrl),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (final BuildContext context, final Object error, final StackTrace? stackTrace) =>
            const AppLogo(size: 40, borderRadius: 20),
      ),
    );
  }
}
