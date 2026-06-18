import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/core.dart';
import '../../../widgets/widgets.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final themeMode = ref.watch(appStateProvider.select((state) => state.themeMode));
    final geminiKey = ref.watch(geminiApiKeyProvider);
    final User? user = ref.watch(appStateProvider.select((state) => state.user));
    ref.read(subscriptionProvider.notifier).checkExpiry();
    String themeText;
    switch (themeMode) {
      case ThemeMode.light:
        themeText = 'Light Mode';
        break;
      case ThemeMode.dark:
        themeText = 'Dark Mode';
        break;
      case ThemeMode.system:
        themeText = 'System Default';
        break;
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        title: Text(
          'Profile & Settings',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Profile Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primaryContainer,
                            width: 3,
                          ),
                        ),
                      child: user?.photoUrl != null
                          ? _buildAvatar(user!.photoUrl!, 74)
                          : AppLogo(size: 74, borderRadius: 40),
                      ),
                      SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              user?.name ?? 'User',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              user?.email ?? '',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          // TODO: Edit profile
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.edit,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),
                  // User Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: <Widget>[
                      _buildStatItem(context, Icons.restaurant_menu, '24', 'Recipes'),
                      _buildStatItem(context, Icons.bookmark, '12', 'Saved'),
                      _buildStatItem(context, Icons.share, '8', 'Shared'),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            // Subscription Card
            _buildSubscriptionCard(context, ref),
            SizedBox(height: 16),
            _buildDataCautionCard(context),
            SizedBox(height: 24),
            // Settings Section
            Text(
              'Settings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),
            // Language Setting
            _buildSettingItem(
              context,
              Icons.language,
              'Language',
              'English (Default)',
              () {
                // TODO: Show language selection
              },
            ),
            // Theme Setting
            _buildSettingItem(
              context,
              Icons.brightness_6,
              'Theme',
              themeText,
              () {
                showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (final BuildContext context) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Choose Theme',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ListTile(
                          leading: Icon(Icons.brightness_auto),
                          title: Text('System Default'),
                          selected: themeMode == ThemeMode.system,
                          onTap: () {
                            ref.read(appStateProvider.notifier).setTheme(ThemeMode.system);
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.light_mode),
                          title: Text('Light Mode'),
                          selected: themeMode == ThemeMode.light,
                          onTap: () {
                            ref.read(appStateProvider.notifier).setTheme(ThemeMode.light);
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.dark_mode),
                          title: Text('Dark Mode'),
                          selected: themeMode == ThemeMode.dark,
                          onTap: () {
                            ref.read(appStateProvider.notifier).setTheme(ThemeMode.dark);
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            // Gemini API Key Setting
            _buildSettingItem(
              context,
              Icons.api_rounded,
              'Gemini API Key',
              geminiKey.isNotEmpty
                  ? 'Key Configured (Tap to update)'
                  : 'Not Configured (Tap to set key)',
              () {
                final controller = TextEditingController(text: geminiKey);
                showDialog<void>(
                  context: context,
                  builder: (final BuildContext context) => AlertDialog(
                    title: const Text('Configure Gemini API Key'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Swaad uses Gemini for semantic voice searches and interactive recipe assistance.',
                          style: TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: controller,
                          decoration: const InputDecoration(
                            hintText: 'Enter API Key',
                            border: OutlineInputBorder(),
                          ),
                          obscureText: true,
                        ),
                      ],
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          final newKey = controller.text.trim();
                          await GeminiService.saveApiKey(newKey);
                          ref.read(geminiApiKeyProvider.notifier).state = newKey;
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Gemini API Key saved successfully.')),
                            );
                          }
                        },
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                );
              },
            ),
            // Notifications Setting
            _buildSettingItem(
              context,
              Icons.notifications,
              'Notifications',
              'Enabled',
              () {
                // TODO: Toggle notifications
              },
            ),
            // Privacy Setting
            _buildSettingItem(
              context,
              Icons.privacy_tip,
              'Privacy',
              'Protected',
              () {
                // TODO: Show privacy settings
              },
            ),
            SizedBox(height: 24),
            // Preferences Section
            Text(
              'Preferences',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 16),
            // Dietary Preference
            _buildPreferenceItem(
              context,
              Icons.restaurant,
              'Dietary Preference',
              user?.dietaryPreference ?? 'Not set',
              () {
                // TODO: Show dietary preference options
              },
            ),
            // Favorite Ingredients
            _buildPreferenceItem(
              context,
              Icons.eco,
              'Favorite Ingredients',
              user != null && user.favoriteIngredients.isNotEmpty
                  ? '${user.favoriteIngredients.length} ingredients'
                  : 'Not set',
              () {
                // TODO: Show favorite ingredients
              },
            ),
            // Allergies
            _buildPreferenceItem(
              context,
              Icons.warning,
              'Allergies',
              user != null && user.allergies.isNotEmpty
                  ? user.allergies.join(', ')
                  : 'None',
              () {
                // TODO: Show allergies
              },
            ),
            SizedBox(height: 32),
            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // TODO: Logout
                },
                icon: Icon(Icons.logout),
                label: Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    final BuildContext context,
    final IconData icon,
    final String value,
    final String label,
  ) => Column(
      children: <Widget>[
        Icon(
          icon,
          color: Theme.of(context).colorScheme.primary,
          size: 24,
        ),
        SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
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

  Widget _buildSettingItem(
    final BuildContext context,
    final IconData icon,
    final String title,
    final String subtitle,
    final VoidCallback onTap,
  ) => GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.08),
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.tertiary,
            ),
          ],
        ),
      ),
    );

  Widget _buildPreferenceItem(
    final BuildContext context,
    final IconData icon,
    final String title,
    final String subtitle,
    final VoidCallback onTap,
  ) => GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.08),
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.tertiary,
            ),
          ],
        ),
      ),
    );

  Widget _buildSubscriptionCard(final BuildContext context, final WidgetRef ref) {
    final SubscriptionState subState = ref.watch(subscriptionProvider);
    final bool isPremium = subState.isPremium;

    return GestureDetector(
      onTap: () => context.push('/subscription'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isPremium
                ? <Color>[
                    Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                    Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
                  ]
                : <Color>[
                    Theme.of(context).cardTheme.color ?? Theme.of(context).colorScheme.surfaceContainerLow,
                    Theme.of(context).colorScheme.surfaceContainerLow,
                  ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPremium
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.4)
                : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: isPremium
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isPremium
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isPremium ? Icons.workspace_premium : Icons.lock_outline,
                color: isPremium ? Colors.white : Theme.of(context).colorScheme.primary,
                size: 28,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    isPremium ? '${subState.tierLabel} Active' : 'Free Plan',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    isPremium
                        ? (subState.expiryDate != null
                            ? 'Valid until ${subState.expiryDate!.day}/${subState.expiryDate!.month}/${subState.expiryDate!.year}'
                            : 'Lifetime access')
                        : 'Upgrade to unlock all premium features',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isPremium
                    ? Theme.of(context).colorScheme.secondaryContainer
                    : Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isPremium ? 'Manage' : 'Upgrade',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isPremium
                      ? Theme.of(context).colorScheme.secondary
                      : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataCautionCard(final BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.error.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.info_outline,
            size: 18,
            color: Theme.of(context).colorScheme.error,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'All data is stored locally. If you uninstall the app, your recipes, '
              'menus, and preferences will be lost. Export menus as PDF to keep them safe.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(final String photoUrl, final double size) {
    final bool isNetwork = photoUrl.startsWith('http');
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: isNetwork
          ? CachedNetworkImage(
              imageUrl: photoUrl,
              width: size - 6,
              height: size - 6,
              fit: BoxFit.cover,
            )
          : Image.file(
              File(photoUrl),
              width: size - 6,
              height: size - 6,
              fit: BoxFit.cover,
              errorBuilder: (final BuildContext context, final Object error, final StackTrace? stackTrace) =>
                  AppLogo(size: size - 6, borderRadius: size / 2),
            ),
    );
  }
}