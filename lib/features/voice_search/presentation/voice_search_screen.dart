import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/core.dart';
import '../../../widgets/widgets.dart';

class VoiceSearchScreen extends ConsumerStatefulWidget {
  const VoiceSearchScreen({super.key});

  @override
  ConsumerState<VoiceSearchScreen> createState() => _VoiceSearchScreenState();
}

class _VoiceSearchScreenState extends ConsumerState<VoiceSearchScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _ring1Animation;
  late Animation<double> _ring2Animation;
  late Animation<double> _ring3Animation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOutSine),
    );
    _ring1Animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );
    _ring2Animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: const Interval(0.15, 0.75, curve: Curves.easeOutCubic),
      ),
    );
    _ring3Animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: const Interval(0.3, 0.9, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _startPulse() {
    _pulseController.repeat(reverse: true);
  }

  void _stopPulse() {
    _pulseController.stop();
    _pulseController.reset();
  }

  @override
  Widget build(final BuildContext context) {
    VoiceSearchState searchState = ref.watch(voiceSearchStateProvider);
    VoiceSearchNotifier searchNotifier = ref.read(voiceSearchStateProvider.notifier);
    bool isListening = searchState.isListening;

    if (isListening && !_pulseController.isAnimating) {
      _startPulse();
    } else if (!isListening && _pulseController.isAnimating) {
      _stopPulse();
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Theme.of(context).colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Swaad Voice Search',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: <Widget>[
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
      body: PremiumFeatureGate(
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Greeting Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'नमस्ते',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Namaste,',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'what would you like to cook?',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),
            // Main Voice Input Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: <Widget>[
                  // Pulsing Rings
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (final BuildContext context, final Widget? child) {
                      final bool showRings = isListening || _pulseController.isAnimating;

                      return Stack(
                        alignment: Alignment.center,
                        children: <Widget>[
                          if (showRings)
                            _buildPulsingRing(
                              context,
                              baseSize: 180,
                              animatedScale: 1.0 + _ring1Animation.value * 0.3,
                              opacity: (0.12 * (1.0 - _ring1Animation.value * 0.6)).clamp(0.0, 0.12),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          if (showRings)
                            _buildPulsingRing(
                              context,
                              baseSize: 150,
                              animatedScale: 1.0 + _ring2Animation.value * 0.25,
                              opacity: (0.18 * (1.0 - _ring2Animation.value * 0.5)).clamp(0.0, 0.18),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          if (showRings)
                            _buildPulsingRing(
                              context,
                              baseSize: 120,
                              animatedScale: 1.0 + _ring3Animation.value * 0.2,
                              opacity: (0.25 * (1.0 - _ring3Animation.value * 0.4)).clamp(0.0, 0.25),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          GestureDetector(
                            onTap: () {
                              if (isListening) {
                                searchNotifier.stopListening();
                              } else {
                                searchNotifier.startListening();
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOutCubic,
                              width: isListening ? 88 : 80,
                              height: isListening ? 88 : 80,
                              decoration: BoxDecoration(
                                color: isListening ? Colors.red : Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: (isListening ? Colors.red : Theme.of(context).colorScheme.primary).withValues(alpha: isListening ? 0.5 : 0.3),
                                    blurRadius: isListening ? 20 : 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                isListening ? Icons.stop : Icons.mic,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 24),
                  // Listening State Text / Recognized Words
                  if (isListening)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeInOut,
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: Colors.red.withValues(alpha: 0.6),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'LISTENING...',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      'Tap microphone to search by voice',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.tertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (searchState.recognizedText.isNotEmpty) ...<Widget>[
                    SizedBox(height: 16),
                    Text(
                      searchState.recognizedText,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (searchState.error.isNotEmpty) ...<Widget>[
                    SizedBox(height: 12),
                    Text(
                      searchState.error,
                      style: TextStyle(color: Colors.red, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 24),
            // Loading indicator for voice search results
            if (searchState.isLoading)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
                ),
              ),
            // Voice Search Results
            if (searchState.searchResults.isNotEmpty) ...<Widget>[
              Text(
                'Recipes Found',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 16),
              SizedBox(
                height: 240,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: searchState.searchResults.length,
                  itemBuilder: (final BuildContext context, final int index) {
                    Recipe recipe = searchState.searchResults[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: RecipeCard(
                        title: recipe.title,
                        imageUrl: recipe.imageUrl,
                        time: '${recipe.cookingTime}m',
                        difficulty: recipe.difficulty == 1
                            ? 'Easy'
                            : recipe.difficulty == 2
                                ? 'Medium'
                                : 'Hard',
                        isVegetarian: recipe.dietary.toLowerCase() == 'vegetarian',
                        onTap: () => GoRouter.of(context).push('/recipe-detail/${recipe.id}'),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 32),
            ],
            // Language Selector
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Prefer another language?',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
                SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _buildLanguageButton(context, 'English', 'en'),
                    _buildLanguageButton(context, 'हिंदी', 'hi'),
                    _buildLanguageButton(context, 'தமிழ்', 'ta'),
                    _buildLanguageButton(context, 'বাঙালি', 'bn'),
                    _buildLanguageButton(context, 'తెలుగు', 'te'),
                  ],
                ),
              ],
            ),
            SizedBox(height: 32),
            // Recent Voice Searches
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Recent voice searches',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 16),
                _buildRecentSearchItem(
                  context,
                  Icons.history,
                  'Butter Chicken recipe with low fat',
                  Icons.north_west,
                  searchNotifier,
                ),
                SizedBox(height: 12),
                _buildRecentSearchItem(
                  context,
                  Icons.history,
                  'Healthy breakfast for kids',
                  Icons.north_west,
                  searchNotifier,
                ),
                SizedBox(height: 12),
                _buildRecentSearchItem(
                  context,
                  Icons.history,
                  'Quick dinner ideas for 2 people',
                  Icons.north_west,
                  searchNotifier,
                ),
              ],
            ),
            SizedBox(height: 32),
            // Text Search Fallback
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Or type your recipe here...',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
                SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.search,
                        color: Theme.of(context).colorScheme.tertiary,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          decoration: InputDecoration(
                            hintText: 'e.g., How do I make Paneer?',
                            hintStyle: TextStyle(
                              color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.7),
                            ),
                            border: InputBorder.none,
                          ),
                          onSubmitted: (final String value) {
                            if (value.isNotEmpty) {
                              searchNotifier.searchRecipes(value);
                            }
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          if (_textController.text.isNotEmpty) {
                            searchNotifier.searchRecipes(_textController.text);
                          }
                        },
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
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
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  }

  Widget _buildPulsingRing(
    final BuildContext context, {
    required final double baseSize,
    required final double animatedScale,
    required final double opacity,
    required final Color color,
  }) {
    final double size = baseSize * animatedScale;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: opacity),
      ),
    );
  }

  Widget _buildLanguageButton(final BuildContext context, final String name, final String code) => GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Language switched to $name')),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
              style: BorderStyle.solid,
            ),
          ),
          child: Text(
            name,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );

  Widget _buildRecentSearchItem(
    final BuildContext context,
    final IconData icon,
    final String text,
    final IconData trailingIcon,
    final VoiceSearchNotifier searchNotifier,
  ) => GestureDetector(
        onTap: () {
          _textController.text = text;
          searchNotifier.searchRecipes(text);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
              style: BorderStyle.solid,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                color: Theme.of(context).colorScheme.tertiary,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              Icon(
                trailingIcon,
                color: Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      );
  }

