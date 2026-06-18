import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final subState = ref.watch(subscriptionProvider);
    final subNotifier = ref.read(subscriptionProvider.notifier);

    ref.listen<SubscriptionState>(subscriptionProvider, (final SubscriptionState? prev, final SubscriptionState next) {
      if (next.mockPaymentSuccess && (prev == null || !prev.mockPaymentSuccess)) {
        AnalyticsService.trackSubscriptionCompleted(next.tier.name);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((final Duration _) {
      AnalyticsService.trackSubscriptionView();
    });

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Theme.of(context).colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Unlock Swaad',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: <Widget>[
            SizedBox(height: 8),
            Text(
              'Get the most out of your kitchen',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            // Current tier badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Current Plan: ${subNotifier.tierLabel}',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: 32),
            // Premium Monthly Card
            _buildPlanCard(
              context,
              title: 'Premium Monthly',
              price: '₹199',
              period: '/month',
              features: <String>[
                'AI Chef Q&A on any recipe',
                'AI-generated meal plans',
                'Advanced inventory analytics',
                'Expiry predictions & alerts',
                'Auto-generated shopping lists',
              ],
              isHighlighted: false,
              onTap: () {
                AnalyticsService.trackSubscriptionStarted('${SubscriptionPeriod.monthly.name}_premium');
                _mockPurchase(context, ref, () => subNotifier.purchasePremium(SubscriptionPeriod.monthly));
              },
              isLoading: subState.isLoading,
            ),
            SizedBox(height: 16),
            // Premium Yearly Card (best value)
            _buildPlanCard(
              context,
              title: 'Premium Yearly',
              price: '₹1,999',
              period: '/year',
              features: <String>[
                'Everything in Premium Monthly',
                '2 months free (₹2,388 value)',
                'Priority AI responses',
                'Early access to new features',
              ],
              isHighlighted: true,
              badge: 'Best Value',
              onTap: () {
                AnalyticsService.trackSubscriptionStarted('${SubscriptionPeriod.yearly.name}_premium');
                _mockPurchase(context, ref, () => subNotifier.purchasePremium(SubscriptionPeriod.yearly));
              },
              isLoading: subState.isLoading,
            ),
            SizedBox(height: 16),
            // Pro One-Time Card
            _buildPlanCard(
              context,
              title: 'Pro (Lifetime)',
              price: '₹499',
              period: ' one-time',
              features: <String>[
                'Everything in Premium',
                'No recurring charges',
                'All future AI features',
                'Lifetime access',
              ],
              isHighlighted: false,
              onTap: () {
                AnalyticsService.trackSubscriptionStarted('pro_lifetime');
                _mockPurchase(context, ref, () => subNotifier.purchasePro());
              },
              isLoading: subState.isLoading,
            ),
            SizedBox(height: 32),
            // Restore purchases link
            TextButton(
              onPressed: () {
                AnalyticsService.trackSubscriptionRestored();
                subNotifier.restorePurchases();
              },
              child: Text(
                subState.isLoading ? 'Restoring...' : 'Restore Purchases',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.tertiary,
                ),
              ),
            ),
            SizedBox(height: 16),
            if (subState.mockPaymentSuccess)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.check_circle, color: Theme.of(context).colorScheme.secondary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Mock payment successful! You are now on the ${subNotifier.tierLabel} plan.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _mockPurchase(
    final BuildContext context,
    final WidgetRef ref,
    final Future<void> Function() purchase,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: <Widget>[
            SizedBox(
              width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            SizedBox(width: 12),
            Text('Processing mock payment...'),
          ],
        ),
        duration: const Duration(seconds: 3),
      ),
    );
    purchase();
  }

  Widget _buildPlanCard(
    final BuildContext context, {
    required final String title,
    required final String price,
    required final String period,
    required final List<String> features,
    required final bool isHighlighted,
    required final VoidCallback onTap,
    required final bool isLoading,
    final String? badge,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isHighlighted
              ? Theme.of(context).colorScheme.primary.withValues(alpha: isDark ? 0.15 : 0.08)
              : Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isHighlighted
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
            width: isHighlighted ? 2 : 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: isHighlighted
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: isHighlighted ? 16 : 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (badge != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      price,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: isHighlighted
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        period,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16),
            ...features.map(
              (final String feature) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.check_circle,
                      size: 18,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    SizedBox(width: 10),
                    Text(
                      feature,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isLoading ? null : onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isHighlighted
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.surfaceContainerHigh,
                  foregroundColor: isHighlighted
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: isLoading
                    ? SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        'Subscribe',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
