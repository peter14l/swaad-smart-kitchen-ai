import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

export 'theme/app_theme.dart';

import '../features/home/presentation/home_screen.dart';
import '../features/recipe_detail/presentation/recipe_detail_screen.dart';
import '../features/voice_search/presentation/voice_search_screen.dart';
import '../features/meal_planner/presentation/meal_planner_screen.dart';
import '../features/smart_inventory/presentation/smart_inventory_screen.dart';
import '../features/shopping_list/presentation/shopping_list_screen.dart';
import '../features/profile_settings/presentation/profile_settings_screen.dart';
import '../features/recipes/presentation/recipes_screen.dart';
import '../features/subscription/presentation/subscription_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../widgets/app_shell.dart';

// App Constants
class AppConstants {
  // API Endpoints
  static const String baseUrl = 'https://api.swaad.app';
  static const String imageBaseUrl = 'https://images.swaad.app';

  // Languages
  static const List<String> supportedLanguages = <String>[
    'en', 'hi', 'ta', 'bn', 'te', 'mr', 'gu', 'kn', 'ml', 'pa', 'as', 'ur'
  ];

  // Cuisine Types
  static const List<String> cuisineTypes = <String>[
    'Indian',
    'North Indian',
    'South Indian',
    'East Indian',
    'West Indian',
    'Maharashtrian',
    'Gujarati',
    'Punjabi',
    'Bengali',
    'Tamil',
    'Kerala',
    'Rajasthani',
    'Gujarati',
    'Maharashtrian',
    'Goan',
    'Kashmiri',
    'Assamese',
  ];

  // Dietary Preferences
  static const List<String> dietaryPreferences = <String>[
    'Vegetarian',
    'Vegan',
    'Non-Vegetarian',
    'No Garlic',
    'No Onion',
    'Gluten-Free',
    'Keto',
    'Low-Carb',
    'High-Protein',
  ];

  // Cooking Levels
  static const List<String> cookingLevels = <String>[
    'Beginner',
    'Easy',
    'Intermediate',
    'Advanced',
    'Expert',
  ];

  // Meal Types
  static const List<String> mealTypes = <String>[
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Dessert',
    'Appetizer',
  ];

  // Recipe Categories
  static const List<String> recipeCategories = <String>[
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Dessert',
    'Appetizer',
    'Soup',
    'Salad',
    'Main Course',
    'Side Dish',
    'Beverage',
    'Condiment',
  ];
}

// State Management
class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier() : super(const AppState()) {
    _loadState();
  }

  Future<void> _loadState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool onboardingComplete = prefs.getBool('onboarding_complete') ?? false;
    final String? userJson = prefs.getString('user_profile');
    User? user;
    if (userJson != null) {
      try {
        final Map<String, dynamic> json = _parseUserJson(userJson);
        user = User.fromJson(json);
      } catch (_) {}
    }
    state = state.copyWith(
      onboardingComplete: onboardingComplete,
      user: user,
    );
  }

  Map<String, dynamic> _parseUserJson(final String raw) {
    final String cleaned = raw
        .replaceAll('{', '')
        .replaceAll('}', '')
        .trim();
    final Map<String, dynamic> result = <String, dynamic>{};
    for (final String pair in cleaned.split(', ')) {
      final List<String> parts = pair.split(': ');
      if (parts.length == 2) {
        final String value = parts[1].trim().replaceAll("'", '');
        result[parts[0].trim()] = value == 'null' ? null : value;
      }
    }
    return result;
  }

  void setLanguage(final String language) {
    state = state.copyWith(language: language);
  }

  void setTheme(final ThemeMode themeMode) {
    state = state.copyWith(themeMode: themeMode);
  }

  void setUser(final User user) {
    state = state.copyWith(user: user);
  }

  void clearUser() {
    state = state.copyWith(user: null);
  }

  void setOnboardingComplete(final bool completed) {
    state = state.copyWith(onboardingComplete: completed);
  }

  void setLoading(final bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }

  void addError(final String error) {
    state = state.copyWith(error: error);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

class AppState {

  const AppState({
    this.language = 'en',
    this.themeMode = ThemeMode.system,
    this.user,
    this.onboardingComplete = false,
    this.isLoading = false,
    this.error,
  });
  final String language;
  final ThemeMode themeMode;
  final User? user;
  final bool onboardingComplete;
  final bool isLoading;
  final String? error;

  AppState copyWith({
    final String? language,
    final ThemeMode? themeMode,
    final User? user,
    final bool? onboardingComplete,
    final bool? isLoading,
    final String? error,
  }) => AppState(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      user: user ?? this.user,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
}

class User {

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.language = 'en',
    this.dietaryPreference = 'Vegetarian',
    this.favoriteIngredients = const <String>[],
    this.allergies = const <String>[],
  });

  factory User.fromJson(final Map<String, dynamic> json) => User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      photoUrl: json['photoUrl'] as String?,
      language: json['language'] as String? ?? 'en',
      dietaryPreference: json['dietaryPreference'] as String? ?? 'Vegetarian',
      favoriteIngredients: (json['favoriteIngredients'] as List? ?? <dynamic>[]).cast<String>(),
      allergies: (json['allergies'] as List? ?? <dynamic>[]).cast<String>(),
    );
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final String language;
  final String dietaryPreference;
  final List<String> favoriteIngredients;
  final List<String> allergies;

  Map<String, dynamic> toJson() => <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'language': language,
      'dietaryPreference': dietaryPreference,
      'favoriteIngredients': favoriteIngredients,
      'allergies': allergies,
    };
}

// Providers
final StateNotifierProvider<AppStateNotifier, AppState> appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((final StateNotifierProviderRef<AppStateNotifier, AppState> ref) => AppStateNotifier());

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((final ProviderRef<GoRouter> ref) => GoRouter(
    initialLocation: '/',
    redirect: (final BuildContext context, final GoRouterState state) {
      final bool onboardingComplete = ref.read(appStateProvider).onboardingComplete;
      final bool isOnboardingRoute = state.matchedLocation == '/onboarding';

      if (!onboardingComplete && !isOnboardingRoute) {
        return '/onboarding';
      }
      if (onboardingComplete && isOnboardingRoute) {
        return '/';
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/recipe-detail/:id',
        builder: (final BuildContext context, final GoRouterState state) {
          var recipeId = state.pathParameters['id'] ?? '';
          return RecipeDetailScreen(recipeId: recipeId);
        },
      ),
      GoRoute(
        path: '/profile-settings',
        builder: (final BuildContext context, final GoRouterState state) => const ProfileSettingsScreen(),
      ),
      GoRoute(
        path: '/subscription',
        builder: (final BuildContext context, final GoRouterState state) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (final BuildContext context, final GoRouterState state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (final BuildContext context, final GoRouterState state, final StatefulNavigationShell navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder: (final BuildContext context, final GoRouterState state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/voice-search',
                builder: (final BuildContext context, final GoRouterState state) => const VoiceSearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/smart-inventory',
                builder: (final BuildContext context, final GoRouterState state) => const SmartInventoryScreen(),
              ),
              GoRoute(
                path: '/shopping-list',
                builder: (final BuildContext context, final GoRouterState state) => const ShoppingListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/recipes-tab',
                builder: (final BuildContext context, final GoRouterState state) => const RecipesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/meal-planner',
                builder: (final BuildContext context, final GoRouterState state) => const MealPlannerScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (final BuildContext context, final GoRouterState state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.error, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text('Page not found', style: Theme.of(context).textTheme.headlineMedium),
            SizedBox(height: 8),
            Text(
              state.error?.toString() ?? 'An error occurred',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => GoRouter.of(context).go('/'),
              icon: Icon(Icons.home),
              label: Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  ));

// Gemini AI Service
class GeminiService {
  static String? _apiKey;

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _apiKey = prefs.getString('gemini_api_key') ?? 
          (const String.fromEnvironment('GEMINI_API_KEY').isNotEmpty 
              ? const String.fromEnvironment('GEMINI_API_KEY') 
              : dotenv.env['GEMINI_API_KEY']);
    } catch (_) {}
  }

  static Future<void> saveApiKey(final String key) async {
    _apiKey = key;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('gemini_api_key', key);
    } catch (_) {}
  }

  static String? get apiKey => _apiKey;

  static bool get isAvailable => _apiKey != null && _apiKey!.isNotEmpty;

  // Semantic query parser for Swaad's recipe catalog
  static Future<List<Recipe>> searchRecipesSemantic(final String query, final List<Recipe> availableRecipes) async {
    if (!isAvailable) return <Recipe>[];
    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey!);
      final prompt = '''
You are the AI assistant for Swaad Smart Kitchen.
Given the user's search query: "$query"
And the list of available verified recipes in our database:
${availableRecipes.map((final Recipe r) => '- ID: ${r.id}, Title: "${r.title}", Cuisine: "${r.cuisine}", Time: ${r.cookingTime} mins, Ingredients: ${r.ingredients.join(', ')}').join('\n')}

Select the most relevant recipes from the list that match the user's query, dietary preferences, or available ingredients. Be precise — only match recipes from the provided list. Do not invent or suggest recipes not in this list.
Return only a comma-separated list of the recipe IDs (e.g. "1,2,5"). Do not write any other text or explanation. If no recipes match, return "none".
''';
      final response = await model.generateContent(<Content>[Content.text(prompt)]);
      final text = response.text?.trim() ?? '';
      if (text.toLowerCase() == 'none') return <Recipe>[];
      final ids = text.split(',').map((final String s) => s.trim()).toList();
      return availableRecipes.where((final Recipe r) => ids.contains(r.id)).toList();
    } catch (e) {
      debugPrint('Gemini semantic search error: $e');
      return <Recipe>[];
    }
  }

  // AI Recipe Q&A Assistant
  static Future<String> askRecipeQuestion(
    final String recipeTitle,
    final List<String> ingredients,
    final List<String> instructions,
    final String question,
  ) async {
    if (!isAvailable) return 'Gemini API Key is not set. Please configure it in Profile & Settings.';
    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: _apiKey!);
      final prompt = '''
You are the Swaad Chef Assistant, a highly knowledgeable culinary expert helping a home cook prepare this recipe accurately and safely.

Recipe: $recipeTitle

Ingredients:
${ingredients.map((final String i) => '- $i').join('\n')}

Instructions:
${instructions.map((final String step) => '- $step').join('\n')}

The user has a question: "$question"

CRITICAL RULES — Accuracy is paramount:
1. Every instruction, measurement, substitute, timing, and temperature you suggest must be **culinarily accurate**. Incorrect guidance can ruin a dish or cause food safety issues.
2. If you are unsure about a specific measurement, technique, or substitution, say "I recommend checking a trusted source for this" rather than guessing.
3. For ingredient substitutions: suggest equivalents only when you are confident they work. Mention the ratio clearly (e.g., "replace 1 cup buttermilk with 1 cup milk + 1 tbsp lemon juice, let sit 5 min").
4. For cooking times and temperatures: remind the user that ovens, stoves, and altitudes vary — advise visual/tactile doneness cues (e.g., "bake until golden brown and a skewer inserted comes out clean").
5. Food safety warnings: mention when raw eggs, poultry, or seafood are involved. Remind about proper internal temperatures (e.g., "chicken should reach 74°C / 165°F").
6. Salt and spice adjustments: always remind the user to season to taste and adjust spices gradually.
7. Use your training knowledge (web-trained data) to verify any substitutions, techniques, or cultural cooking methods before suggesting them.
8. Keep the answer concise and actionable (under 200 words). Format with bullet points for clarity when listing multiple steps.

If the user asks about something not directly related to this recipe (e.g., a completely different dish), politely steer them back to the current recipe.
''';
      final response = await model.generateContent(<Content>[Content.text(prompt)]);
      return response.text ?? 'Sorry, I could not generate an answer right now.';
    } catch (e) {
      return 'Error querying Gemini: $e';
    }
  }
}

// API Services
class ApiService {
  static final Dio _client = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  static Future<List<Recipe>> getRecipes({
    final String? query,
    final String? cuisine,
    final String? dietary,
    final List<String>? ingredients,
    final int? page,
    final int? limit,
  }) async {
    try {
      Response<dynamic> response = await _client.get(
        '/recipes',
        queryParameters: <String, dynamic>{
          if (query != null) 'query': query,
          if (cuisine != null) 'cuisine': cuisine,
          if (dietary != null) 'dietary': dietary,
          if (ingredients != null) 'ingredients': ingredients,
          if (page != null) 'page': page,
          if (limit != null) 'limit': limit,
        },
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> data = response.data as Map<String, dynamic>;
        return (data['recipes'] as List)
            .map((final json) => Recipe.fromJson(json))
            .toList();
      }
    } catch (_) {}

    // Offline / Mock fallback
    Iterable<Recipe> results = mockRecipes;
    if (query != null && query.isNotEmpty) {
      String q = query.toLowerCase();
      results = results.where((final Recipe r) =>
          r.title.toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q) ||
          r.cuisine.toLowerCase().contains(q) ||
          r.tags.any((final String t) => t.toLowerCase().contains(q)));
    }
    if (cuisine != null && cuisine.isNotEmpty) {
      results = results.where((final Recipe r) => r.cuisine.toLowerCase() == cuisine.toLowerCase());
    }
    if (dietary != null && dietary.isNotEmpty) {
      results = results.where((final Recipe r) => r.dietary.toLowerCase() == dietary.toLowerCase());
    }
    if (ingredients != null && ingredients.isNotEmpty) {
      results = results.where((final Recipe r) => ingredients.any((final String ing) =>
          r.ingredients.any((final String ring) => ring.toLowerCase().contains(ing.toLowerCase()))));
    }

    List<Recipe> list = results.toList();
    if (limit != null && limit < list.length) {
      list = list.sublist(0, limit);
    }
    return list;
  }

  static Future<Recipe> getRecipeById(final String id) async {
    try {
      Response<dynamic> response = await _client.get('/recipes/$id');
      if (response.statusCode == 200) {
        return Recipe.fromJson(response.data as Map<String, dynamic>);
      }
    } catch (_) {}

    // Offline / Mock fallback
    return mockRecipes.firstWhere(
      (final Recipe r) => r.id == id,
      orElse: () => mockRecipes.first,
    );
  }

  static Future<List<Ingredient>> getIngredients({
    final String? query,
    final String? category,
  }) async {
    try {
      Response<dynamic> response = await _client.get(
        '/ingredients',
        queryParameters: <String, dynamic>{
          if (query != null) 'query': query,
          if (category != null) 'category': category,
        },
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> data = response.data as Map<String, dynamic>;
        return (data['ingredients'] as List)
            .map((final json) => Ingredient.fromJson(json))
            .toList();
      }
    } catch (_) {}

    // Offline / Mock fallback
    Iterable<Ingredient> results = defaultIngredientsList;
    if (query != null && query.isNotEmpty) {
      String q = query.toLowerCase();
      results = results.where((final Ingredient i) => i.name.toLowerCase().contains(q));
    }
    if (category != null && category.isNotEmpty) {
      results = results.where((final Ingredient i) => i.category.toLowerCase() == category.toLowerCase());
    }
    return results.toList();
  }

  static Future<List<Recipe>> searchRecipesByVoice(final String voiceText) async {
    if (GeminiService.isAvailable) {
      final List<Recipe> geminiResults = await GeminiService.searchRecipesSemantic(voiceText, mockRecipes);
      if (geminiResults.isNotEmpty) {
        return geminiResults;
      }
    }
    try {
      Response<dynamic> response = await _client.post(
        '/recipes/search/voice',
        data: <String, String>{'text': voiceText},
      );
      if (response.statusCode == 200) {
        Map<String, dynamic> data = response.data as Map<String, dynamic>;
        return (data['recipes'] as List)
            .map((final json) => Recipe.fromJson(json))
            .toList();
      }
    } catch (_) {}

    return getRecipes(query: voiceText);
  }

  static Future<List<Recipe>> getPersonalizedRecipes() async {
    try {
      Response<dynamic> response = await _client.get('/recipes/personalized');
      if (response.statusCode == 200) {
        Map<String, dynamic> data = response.data as Map<String, dynamic>;
        return (data['recipes'] as List)
            .map((final json) => Recipe.fromJson(json))
            .toList();
      }
    } catch (_) {}

    return mockRecipes;
  }
}

// Models
class Recipe {

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.cuisine,
    required this.dietary,
    required this.cookingTime,
    required this.prepTime,
    required this.difficulty,
    required this.rating,
    required this.ratingCount,
    required this.ingredients,
    required this.instructions,
    required this.tags,
    required this.imageUrl,
    required this.videoUrl,
    required this.nutrition,
    required this.reviews,
  });

  factory Recipe.fromJson(final Map<String, dynamic> json) => Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      cuisine: json['cuisine'] as String,
      dietary: json['dietary'] as String,
      cookingTime: json['cookingTime'] as int,
      prepTime: json['prepTime'] as int,
      difficulty: json['difficulty'] as int,
      rating: (json['rating'] as num).toDouble(),
      ratingCount: json['ratingCount'] as int,
      ingredients: (json['ingredients'] as List).cast<String>(),
      instructions: (json['instructions'] as List).cast<String>(),
      tags: (json['tags'] as List).cast<String>(),
      imageUrl: json['imageUrl'] as String,
      videoUrl: json['videoUrl'] as String,
      nutrition: Nutrition.fromJson(json['nutrition'] as Map<String, dynamic>),
      reviews: (json['reviews'] as List)
          .map((final r) => Review.fromJson(r as Map<String, dynamic>))
          .toList(),
    );
  final String id;
  final String title;
  final String description;
  final String cuisine;
  final String dietary;
  final int cookingTime;
  final int prepTime;
  final int difficulty;
  final double rating;
  final int ratingCount;
  final List<String> ingredients;
  final List<String> instructions;
  final List<String> tags;
  final String imageUrl;
  final String videoUrl;
  final Nutrition nutrition;
  final List<Review> reviews;

  Map<String, dynamic> toJson() => <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'cuisine': cuisine,
      'dietary': dietary,
      'cookingTime': cookingTime,
      'prepTime': prepTime,
      'difficulty': difficulty,
      'rating': rating,
      'ratingCount': ratingCount,
      'ingredients': ingredients,
      'instructions': instructions,
      'tags': tags,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'nutrition': nutrition.toJson(),
      'reviews': reviews.map((final Review r) => r.toJson()).toList(),
    };
}

class Ingredient {

  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.unit,
    required this.quantity,
    required this.imageUrl,
    this.expirationDate,
    this.isAvailable = true,
    this.notes,
  });

  factory Ingredient.fromJson(final Map<String, dynamic> json) => Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      unit: json['unit'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      expirationDate: json['expirationDate'] as String?,
      isAvailable: json['isAvailable'] as bool? ?? true,
      notes: json['notes'] as String?,
    );
  final String id;
  final String name;
  final String category;
  final String unit;
  final double quantity;
  final String imageUrl;
  final String? expirationDate;
  final bool isAvailable;
  final String? notes;

  Ingredient copyWith({
    final String? id,
    final String? name,
    final String? category,
    final String? unit,
    final double? quantity,
    final String? imageUrl,
    final String? expirationDate,
    final bool? isAvailable,
    final String? notes,
  }) => Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
      expirationDate: expirationDate ?? this.expirationDate,
      isAvailable: isAvailable ?? this.isAvailable,
      notes: notes ?? this.notes,
    );

  Map<String, dynamic> toJson() => <String, dynamic>{
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'quantity': quantity,
      'imageUrl': imageUrl,
      'expirationDate': expirationDate,
      'isAvailable': isAvailable,
      'notes': notes,
    };
}

class Nutrition {

  const Nutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.sugar,
  });

  factory Nutrition.fromJson(final Map<String, dynamic> json) => Nutrition(
      calories: json['calories'] as int,
      protein: json['protein'] as int,
      carbs: json['carbs'] as int,
      fat: json['fat'] as int,
      fiber: json['fiber'] as int,
      sugar: json['sugar'] as int,
    );
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int fiber;
  final int sugar;

  Map<String, dynamic> toJson() => <String, dynamic>{
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
    };
}

class Review {

  const Review({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userImageUrl,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory Review.fromJson(final Map<String, dynamic> json) => Review(
      id: json['id'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      userImageUrl: json['userImageUrl'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String,
      date: json['date'] as String,
    );
  final String id;
  final String userId;
  final String userName;
  final String userImageUrl;
  final int rating;
  final String comment;
  final String date;

  Map<String, dynamic> toJson() => <String, dynamic>{
      'id': id,
      'userId': userId,
      'userName': userName,
      'userImageUrl': userImageUrl,
      'rating': rating,
      'comment': comment,
      'date': date,
    };
}

// Global lists of mock data for offline fallback
final List<Ingredient> defaultIngredientsList = <Ingredient>[
  const Ingredient(
    id: '1',
    name: 'Turmeric',
    category: 'Spices',
    unit: 'g',
    quantity: 100,
    imageUrl: 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?auto=format&fit=crop&q=80&w=200',
  ),
  const Ingredient(
    id: '2',
    name: 'Cardamom',
    category: 'Spices',
    unit: 'g',
    quantity: 50,
    imageUrl: 'https://images.unsplash.com/photo-1509358271058-acd22cc93898?auto=format&fit=crop&q=80&w=200',
  ),
  const Ingredient(
    id: '3',
    name: 'Kashmiri Chili',
    category: 'Spices',
    unit: 'g',
    quantity: 150,
    imageUrl: 'https://images.unsplash.com/photo-1596797038530-2c107229654b?auto=format&fit=crop&q=80&w=200',
  ),
  const Ingredient(
    id: '4',
    name: 'Cumin',
    category: 'Spices',
    unit: 'g',
    quantity: 200,
    imageUrl: 'https://images.unsplash.com/photo-1615485500704-8e990f9900f7?auto=format&fit=crop&q=80&w=200',
  ),
  const Ingredient(
    id: '5',
    name: 'Fresh Milk',
    category: 'Dairy',
    unit: 'L',
    quantity: 1,
    imageUrl: 'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&q=80&w=200',
    expirationDate: '2026-06-20',
  ),
  const Ingredient(
    id: '6',
    name: 'Tomatoes',
    category: 'Vegetables',
    unit: 'kg',
    quantity: 0.5,
    imageUrl: 'https://images.unsplash.com/photo-1595855759920-86582396756a?auto=format&fit=crop&q=80&w=200',
    expirationDate: '2026-06-19',
  ),
  const Ingredient(
    id: '7',
    name: 'Onion',
    category: 'Vegetables',
    unit: 'kg',
    quantity: 1,
    imageUrl: 'https://images.unsplash.com/photo-1580196785463-abf85b2e9573?auto=format&fit=crop&q=80&w=200',
  ),
  const Ingredient(
    id: '8',
    name: 'Garlic',
    category: 'Spices',
    unit: 'g',
    quantity: 200,
    imageUrl: 'https://images.unsplash.com/photo-1589618497672-882299863c37?auto=format&fit=crop&q=80&w=200',
  ),
  const Ingredient(
    id: '9',
    name: 'Paneer',
    category: 'Dairy',
    unit: 'g',
    quantity: 200,
    imageUrl: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?auto=format&fit=crop&q=80&w=200',
  ),
];

final List<Recipe> mockRecipes = <Recipe>[
  const Recipe(
    id: '1',
    title: 'Smoky Makhani Murgh',
    description: 'Experience the authentic taste of North India with this rich, creamy, and flavorful Paneer Tikka Masala. Perfectly marinated paneer cubes grilled to perfection and tossed in a lush tomato-onion gravy.',
    cuisine: 'North Indian',
    dietary: 'Vegetarian',
    cookingTime: 45,
    prepTime: 20,
    difficulty: 2,
    rating: 4.9,
    ratingCount: 1200,
    ingredients: <String>[
      '400g Paneer cubes',
      '2 Large Onions, finely chopped',
      '3 Fresh Tomatoes (Pureed)',
      '1/2 cup Greek Yogurt',
      '1 tbsp Ginger-Garlic paste',
      'Handful of Kasoori Methi',
      '2 tbsp Tomato paste',
      '1 tsp Garam Masala',
      '1 tsp Kashmiri Mirch',
      '1/4 cup Heavy cream',
      'Fresh cilantro for garnish',
      'Salt to taste',
      '2 tbsp Oil',
      '2-3 pods Garlic',
      '1 inch Ginger',
    ],
    instructions: <String>[
      'In a large bowl, whisk together yogurt, ginger-garlic paste, kashmiri mirch, and garam masala. Add paneer cubes and coat them gently. Let it rest for 20 minutes to absorb the heritage spices.',
      'Heat oil in a heavy-bottomed pan. Add whole spices like cinnamon and cloves, followed by onions. Sauté until golden brown, then add tomato puree and cook until oil separates from the masala.',
      'Gently add the grilled paneer to the bubbling gravy. Stir in heavy cream and crushed kasoori methi. Simmer for 5 minutes on low heat until the flavors meld into a creamy masterpiece.',
      'Garnish with fresh cilantro and serve hot with naan or rice.',
    ],
    tags: <String>['curry', 'north-indian', 'vegetarian', 'popular'],
    imageUrl: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?auto=format&fit=crop&q=80&w=600',
    videoUrl: 'https://example.com/videos/smoky-makhani-murgh.mp4',
    nutrition: Nutrition(
      calories: 420,
      protein: 22,
      carbs: 14,
      fat: 18,
      fiber: 6,
      sugar: 8,
    ),
    reviews: <Review>[
      Review(
        id: '1',
        userId: 'user1',
        userName: 'Ananya Sharma',
        userImageUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&q=80&w=150',
        rating: 5,
        comment: 'Absolutely delicious! The recipe was easy to follow and the taste is authentic.',
        date: '2024-01-15',
      ),
      Review(
        id: '2',
        userId: 'user2',
        userName: 'Ravi Patel',
        userImageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=150',
        rating: 4,
        comment: 'Great recipe, took a bit longer than expected but worth it!',
        date: '2024-01-10',
      ),
    ],
  ),
  const Recipe(
    id: '2',
    title: 'Paneer Tikka Masala',
    description: 'A rich and creamy tomato-based curry made with marinated paneer cubes, perfect for a comforting meal at home.',
    cuisine: 'North Indian',
    dietary: 'Vegetarian',
    cookingTime: 60,
    prepTime: 30,
    difficulty: 3,
    rating: 4.8,
    ratingCount: 850,
    ingredients: <String>[
      '500g Paneer',
      '2 Large Tomatoes, pureed',
      '1 Onion, finely chopped',
      '2 tbsp Tomato paste',
      '1/4 cup Cream',
      '2 tbsp Ginger-Garlic paste',
      '1 tsp Turmeric',
      '1/2 tsp Red Chili Powder',
      '1 tsp Coriander Powder',
      '1 tsp Garam Masala',
      '2 tbsp Oil',
      'Fresh Cilantro',
      'Salt to taste',
    ],
    instructions: <String>[
      'Marinate paneer cubes in yogurt, ginger-garlic paste, and spices for 30 minutes.',
      'Grill the marinated paneer until golden brown.',
      'In a pan, heat oil and sauté onions until golden.',
      'Add tomato puree and spices, cook until oil separates.',
      'Add cream and grilled paneer, simmer for 10 minutes.',
      'Garnish with cilantro and serve.',
    ],
    tags: <String>['curry', 'north-indian', 'vegetarian', 'popular'],
    imageUrl: 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&q=80&w=600',
    videoUrl: 'https://example.com/videos/paneer-tikka-masala.mp4',
    nutrition: Nutrition(
      calories: 380,
      protein: 18,
      carbs: 12,
      fat: 22,
      fiber: 5,
      sugar: 6,
    ),
    reviews: <Review>[
      Review(
        id: '3',
        userId: 'user3',
        userName: 'Meera Singh',
        userImageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=80&w=150',
        rating: 5,
        comment: 'Perfect recipe for a cozy Sunday dinner!',
        date: '2024-01-12',
      ),
    ],
  ),
  const Recipe(
    id: '3',
    title: 'Royal Hyderabadi Biryani',
    description: 'A majestic spread of authentic Hyderabadi Biryani with saffron-infused rice and tender meat, perfect for special occasions.',
    cuisine: 'Hyderabadi',
    dietary: 'Non-Vegetarian',
    cookingTime: 90,
    prepTime: 45,
    difficulty: 4,
    rating: 4.9,
    ratingCount: 650,
    ingredients: <String>[
      '500g Mutton',
      '2 Cups Basmati Rice',
      '1 Onion, finely sliced',
      '4 Tomatoes, pureed',
      '2 tbsp Biryani masala',
      '1 tbsp Red chili powder',
      '1 tsp Turmeric',
      '1/2 cup Yogurt',
      '1/4 cup Oil',
      'Saffron strands',
      'Fresh Cilantro',
      'Fried Onions',
      'Salt to taste',
      'Bay Leaves',
      'Cardamom',
    ],
    instructions: <String>[
      'Marinate mutton with yogurt, spices, and half the sliced onions for 2 hours.',
      'Cook rice with saffron, bay leaves, and cardamom until done.',
      'Layer rice and marinated meat in a handi, seal with dough.',
      'Steam cook for 45 minutes, ensuring layers are sealed.',
      'Garnish with fried onions and cilantro.',
      'Serve hot with raita and mirchi ka salan.',
    ],
    tags: <String>['biryani', 'non-vegetarian', 'hyderabadi', 'festive'],
    imageUrl: 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?auto=format&fit=crop&q=80&w=600',
    videoUrl: 'https://example.com/videos/royal-biryani.mp4',
    nutrition: Nutrition(
      calories: 550,
      protein: 28,
      carbs: 45,
      fat: 25,
      fiber: 8,
      sugar: 4,
    ),
    reviews: <Review>[
      Review(
        id: '4',
        userId: 'user4',
        userName: 'Karan Singh',
        userImageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&q=80&w=150',
        rating: 5,
        comment: 'The best biryani I have ever had! Worth every minute of waiting.',
        date: '2024-01-08',
      ),
    ],
  ),
  const Recipe(
    id: '4',
    title: 'Kesari Jalebi',
    description: 'Golden, crispy, and sweet jalebis soaked in sugar syrup with a hint of saffron, perfect for festive celebrations.',
    cuisine: 'Gujarati',
    dietary: 'Vegetarian',
    cookingTime: 30,
    prepTime: 20,
    difficulty: 2,
    rating: 4.7,
    ratingCount: 420,
    ingredients: <String>[
      '1 Cup Maida (All-purpose flour)',
      '1/2 Cup Sugar',
      '1/4 Cup Water',
      '1 tsp Saffron',
      '1 tbsp Ghee',
      '1/4 tsp Baking soda',
      'Color: Saffron water',
      'For syrup: Sugar + water',
      'For garnishing: Pistachios',
    ],
    instructions: <String>[
      'Mix maida, baking soda, and saffron water to make a smooth batter.',
      'Heat ghee in a pan and pour batter in circular motions to form jalebis.',
      'Fry until golden brown and crispy.',
      'Soak in sugar syrup for 5 minutes.',
      'Garnish with pistachios and serve warm.',
    ],
    tags: <String>['dessert', 'gujarati', 'sweet', 'festive'],
    imageUrl: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?auto=format&fit=crop&q=80&w=600',
    videoUrl: 'https://example.com/videos/kesari-jalebi.mp4',
    nutrition: Nutrition(
      calories: 280,
      protein: 4,
      carbs: 45,
      fat: 12,
      fiber: 2,
      sugar: 30,
    ),
    reviews: <Review>[
      Review(
        id: '5',
        userId: 'user5',
        userName: 'Priya Sharma',
        userImageUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&q=80&w=150',
        rating: 4,
        comment: 'Perfect sweet treat for Diwali! The saffron flavor makes it special.',
        date: '2024-01-05',
      ),
    ],
  ),
  const Recipe(
    id: '5',
    title: 'Gajar Halwa',
    description: 'A traditional winter dessert made with grated carrots, nuts, and spices, rich and creamy with a distinct carrot flavor.',
    cuisine: 'North Indian',
    dietary: 'Vegetarian',
    cookingTime: 45,
    prepTime: 30,
    difficulty: 3,
    rating: 4.8,
    ratingCount: 380,
    ingredients: <String>[
      '2 Cups Grated Carrots',
      '1 Cup Khoya',
      '1 Cup Sugar',
      '1/2 Cup Ghee',
      '1/4 Cup Cashews',
      '1/4 Cup Pistachios',
      '1/4 Cup Almonds',
      '1 tsp Cardamom',
      '1/2 tsp Saffron',
      '1/4 tsp Nutmeg',
      '1/2 cup Milk',
      '1/4 cup Cream',
    ],
    instructions: <String>[
      'Grate carrots and squeeze out excess water.',
      'Cook carrots in milk until soft.',
      'Add khoya and cook until mixture thickens.',
      'Stir in sugar, ghee, and spices.',
      'Add nuts and garnish with additional nuts.',
      'Cool and serve at room temperature.',
    ],
    tags: <String>['dessert', 'north-indian', 'winter', 'traditional'],
    imageUrl: 'https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?auto=format&fit=crop&q=80&w=600',
    videoUrl: 'https://example.com/videos/gajar-halwa.mp4',
    nutrition: Nutrition(
      calories: 320,
      protein: 6,
      carbs: 35,
      fat: 18,
      fiber: 4,
      sugar: 25,
    ),
    reviews: <Review>[
      Review(
        id: '6',
        userId: 'user6',
        userName: 'Vikram Singh',
        userImageUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&q=80&w=150',
        rating: 5,
        comment: 'Perfect winter comfort food! The carrot flavor is authentic.',
        date: '2024-01-03',
      ),
    ],
  ),
];

// 1. Smart Inventory State Notifier
class SmartInventoryNotifier extends StateNotifier<List<Ingredient>> {
  SmartInventoryNotifier() : super(defaultIngredientsList);

  void addIngredient(final Ingredient ingredient) {
    state = <Ingredient>[...state, ingredient];
  }

  void removeIngredient(final String id) {
    state = state.where((final Ingredient item) => item.id != id).toList();
  }

  void toggleAvailable(final String id) {
    state = state.map((final Ingredient item) {
      if (item.id == id) {
        return Ingredient(
          id: item.id,
          name: item.name,
          category: item.category,
          unit: item.unit,
          quantity: item.quantity,
          imageUrl: item.imageUrl,
          expirationDate: item.expirationDate,
          isAvailable: !item.isAvailable,
          notes: item.notes,
        );
      }
      return item;
    }).toList();
  }

  void updateIngredient(final Ingredient updated) {
    state = state.map((final Ingredient item) => item.id == updated.id ? updated : item).toList();
  }
}

final StateNotifierProvider<SmartInventoryNotifier, List<Ingredient>> smartInventoryProvider = StateNotifierProvider<SmartInventoryNotifier, List<Ingredient>>((final StateNotifierProviderRef<SmartInventoryNotifier, List<Ingredient>> ref) => SmartInventoryNotifier());

// 2. Shopping List Models and Notifier
class ShoppingItem {

  const ShoppingItem({
    required this.id,
    required this.title,
    required this.category,
    required this.quantity,
    this.isChecked = false,
  });
  final String id;
  final String title;
  final String category;
  final String quantity;
  final bool isChecked;

  ShoppingItem copyWith({
    final String? id,
    final String? title,
    final String? category,
    final String? quantity,
    final bool? isChecked,
  }) => ShoppingItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      isChecked: isChecked ?? this.isChecked,
    );
}

class ShoppingListNotifier extends StateNotifier<List<ShoppingItem>> {
  ShoppingListNotifier() : super(_defaultShoppingItems);

  void addItem(final ShoppingItem item) {
    state = <ShoppingItem>[...state, item];
  }

  void removeItem(final String id) {
    state = state.where((final ShoppingItem item) => item.id != id).toList();
  }

  void toggleItem(final String id) {
    state = state.map((final ShoppingItem item) {
      if (item.id == id) {
        return item.copyWith(isChecked: !item.isChecked);
      }
      return item;
    }).toList();
  }

  void editItem(final ShoppingItem updatedItem) {
    state = state.map((final ShoppingItem item) => item.id == updatedItem.id ? updatedItem : item).toList();
  }
}

final StateNotifierProvider<ShoppingListNotifier, List<ShoppingItem>> shoppingListProvider = StateNotifierProvider<ShoppingListNotifier, List<ShoppingItem>>((final StateNotifierProviderRef<ShoppingListNotifier, List<ShoppingItem>> ref) => ShoppingListNotifier());

final List<ShoppingItem> _defaultShoppingItems = <ShoppingItem>[
  const ShoppingItem(id: '1', title: 'Fresh Milk', category: 'Dairy', quantity: '1 L', isChecked: false),
  const ShoppingItem(id: '2', title: 'Tomatoes', category: 'Vegetables', quantity: '500g', isChecked: true),
  const ShoppingItem(id: '3', title: 'Onion', category: 'Vegetables', quantity: '1 kg', isChecked: false),
  const ShoppingItem(id: '4', title: 'Garlic', category: 'Spices', quantity: '200g', isChecked: false),
];

// 3. Voice Search State and Notifier
class VoiceSearchState {

  const VoiceSearchState({
    this.isListening = false,
    this.recognizedText = '',
    this.error = '',
    this.searchResults = const <Recipe>[],
    this.isLoading = false,
  });
  final bool isListening;
  final String recognizedText;
  final String error;
  final List<Recipe> searchResults;
  final bool isLoading;

  VoiceSearchState copyWith({
    final bool? isListening,
    final String? recognizedText,
    final String? error,
    final List<Recipe>? searchResults,
    final bool? isLoading,
  }) => VoiceSearchState(
      isListening: isListening ?? this.isListening,
      recognizedText: recognizedText ?? this.recognizedText,
      error: error ?? this.error,
      searchResults: searchResults ?? this.searchResults,
      isLoading: isLoading ?? this.isLoading,
    );
}

class VoiceSearchNotifier extends StateNotifier<VoiceSearchState> {

  VoiceSearchNotifier() : super(const VoiceSearchState());
  final SpeechToText _speech = SpeechToText();
  bool _isSpeechInitialized = false;

  Future<void> startListening() async {
    try {
      if (!_isSpeechInitialized) {
        _isSpeechInitialized = await _speech.initialize(
          onError: (final SpeechRecognitionError val) => state = state.copyWith(error: val.errorMsg, isListening: false),
          onStatus: (final String val) {
            if (val == 'done' || val == 'notListening') {
              state = state.copyWith(isListening: false);
              if (state.recognizedText.isNotEmpty) {
                searchRecipes(state.recognizedText);
              }
            }
          },
        );
      }

      if (_isSpeechInitialized) {
        state = state.copyWith(isListening: true, error: '', recognizedText: '');
        await _speech.listen(
          onResult: (final SpeechRecognitionResult val) {
            state = state.copyWith(recognizedText: val.recognizedWords);
          },
        );
      } else {
        state = state.copyWith(error: 'Speech recognition unavailable', isListening: false);
      }
    } catch (e) {
      state = state.copyWith(error: 'Failed to start recording: $e', isListening: false);
    }
  }

  Future<void> stopListening() async {
    await _speech.stop();
    state = state.copyWith(isListening: false);
    if (state.recognizedText.isNotEmpty) {
      searchRecipes(state.recognizedText);
    }
  }

  Future<void> searchRecipes(final String text) async {
    state = state.copyWith(isLoading: true, error: '');
    try {
      List<Recipe> results = await ApiService.searchRecipesByVoice(text);
      state = state.copyWith(searchResults: results, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }
}

final StateNotifierProvider<VoiceSearchNotifier, VoiceSearchState> voiceSearchStateProvider = StateNotifierProvider<VoiceSearchNotifier, VoiceSearchState>((final StateNotifierProviderRef<VoiceSearchNotifier, VoiceSearchState> ref) => VoiceSearchNotifier());

final StateProvider<String> geminiApiKeyProvider = StateProvider<String>((final StateProviderRef<String> ref) => GeminiService.apiKey ?? '');

// 4. Subscription / Monetization Models
enum SubscriptionTier { free, premium, pro }

enum SubscriptionPeriod { monthly, yearly }

class SubscriptionState {

  const SubscriptionState({
    this.tier = SubscriptionTier.free,
    this.expiryDate,
    this.isLoading = false,
    this.mockPaymentSuccess = false,
  });
  final SubscriptionTier tier;
  final DateTime? expiryDate;
  final bool isLoading;
  final bool mockPaymentSuccess;

  bool get isPremium => tier == SubscriptionTier.premium || tier == SubscriptionTier.pro;

  bool get isPro => tier == SubscriptionTier.pro;

  String get tierLabel {
    switch (tier) {
      case SubscriptionTier.free:
        return 'Free';
      case SubscriptionTier.premium:
        return 'Premium';
      case SubscriptionTier.pro:
        return 'Pro';
    }
  }

  SubscriptionState copyWith({
    final SubscriptionTier? tier,
    final DateTime? expiryDate,
    final bool? isLoading,
    final bool? mockPaymentSuccess,
  }) => SubscriptionState(
      tier: tier ?? this.tier,
      expiryDate: expiryDate ?? this.expiryDate,
      isLoading: isLoading ?? this.isLoading,
      mockPaymentSuccess: mockPaymentSuccess ?? this.mockPaymentSuccess,
    );
}

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  SubscriptionNotifier() : super(const SubscriptionState()) {
    _loadState();
  }

  Future<void> _loadState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? tierStr = prefs.getString('subscription_tier');
    if (tierStr != null) {
      final SubscriptionTier tier = SubscriptionTier.values.firstWhere(
        (final SubscriptionTier t) => t.name == tierStr,
        orElse: () => SubscriptionTier.free,
      );
      final int? expiryMs = prefs.getInt('subscription_expiry');
      state = SubscriptionState(
        tier: tier,
        expiryDate: expiryMs != null ? DateTime.fromMillisecondsSinceEpoch(expiryMs) : null,
      );
    }
    _checkExpiry();
  }

  void _checkExpiry() {
    if (state.tier == SubscriptionTier.premium &&
        state.expiryDate != null &&
        DateTime.now().isAfter(state.expiryDate!)) {
      state = const SubscriptionState(tier: SubscriptionTier.free);
      _saveState();
    }
  }

  void checkExpiry() => _checkExpiry();

  Future<void> _saveState() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('subscription_tier', state.tier.name);
    if (state.expiryDate != null) {
      await prefs.setInt('subscription_expiry', state.expiryDate!.millisecondsSinceEpoch);
    } else {
      await prefs.remove('subscription_expiry');
    }
  }

  Future<void> purchasePremium(final SubscriptionPeriod period) async {
    state = state.copyWith(isLoading: true, mockPaymentSuccess: false);
    await Future.delayed(const Duration(seconds: 2));
    final Duration validity = period == SubscriptionPeriod.monthly
        ? const Duration(days: 30)
        : const Duration(days: 365);
    state = SubscriptionState(
      tier: SubscriptionTier.premium,
      expiryDate: DateTime.now().add(validity),
      isLoading: false,
      mockPaymentSuccess: true,
    );
    await _saveState();
  }

  Future<void> purchasePro() async {
    state = state.copyWith(isLoading: true, mockPaymentSuccess: false);
    await Future.delayed(const Duration(seconds: 2));
    state = SubscriptionState(
      tier: SubscriptionTier.pro,
      expiryDate: null,
      isLoading: false,
      mockPaymentSuccess: true,
    );
    await _saveState();
  }

  Future<void> restorePurchases() async {
    state = state.copyWith(isLoading: true);
    await _loadState();
    state = state.copyWith(isLoading: false);
  }

  String get tierLabel {
    switch (state.tier) {
      case SubscriptionTier.free:
        return 'Free';
      case SubscriptionTier.premium:
        return 'Premium';
      case SubscriptionTier.pro:
        return 'Pro';
    }
  }
}

final StateNotifierProvider<SubscriptionNotifier, SubscriptionState> subscriptionProvider = StateNotifierProvider<SubscriptionNotifier, SubscriptionState>((final StateNotifierProviderRef<SubscriptionNotifier, SubscriptionState> ref) => SubscriptionNotifier());

final Provider<bool> isPremiumProvider = Provider<bool>((final ProviderRef<bool> ref) => ref.watch(subscriptionProvider.select((final SubscriptionState s) => s.isPremium)));

// 5. Sponsored Recipe Model
class SponsoredRecipe {

  const SponsoredRecipe({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.brand,
    required this.tagline,
    this.onTapRecipeId,
  });
  final String id;
  final String title;
  final String imageUrl;
  final String brand;
  final String tagline;
  final String? onTapRecipeId;
}

final List<SponsoredRecipe> mockSponsoredRecipes = <SponsoredRecipe>[
  const SponsoredRecipe(
    id: 'sp1',
    title: 'Masala Chia Pudding',
    imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&q=80&w=600',
    brand: 'Taj Mahal Tea',
    tagline: 'Made with Taj Mahal Tea',
    onTapRecipeId: '2',
  ),
  const SponsoredRecipe(
    id: 'sp2',
    title: 'Turmeric Latte',
    imageUrl: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&q=80&w=600',
    brand: 'MDH Spices',
    tagline: 'Powered by MDH Turmeric',
    onTapRecipeId: null,
  ),
];

// 6. Affiliate Link Builder
class AffiliateService {
  static const String _baseAffiliateUrl = 'https://swaad.app/buy';

  static String getAffiliateUrl(final String ingredientName) =>
      '$_baseAffiliateUrl?q=${Uri.encodeComponent(ingredientName)}&ref=swaad';

  static String getGroceryListUrl(final List<String> ingredients) {
    final String query = ingredients.map((final String i) => Uri.encodeComponent(i)).join(',');
    return '$_baseAffiliateUrl/list?items=$query&ref=swaad';
  }
}

// 7. Mock Analytics Service
class AnalyticsService {
  static void logEvent(final String name, {final Map<String, dynamic>? properties}) {
    // ignore: avoid_print
    print('[Analytics] $name ${properties != null ? properties.toString() : ''}');
  }

  static void trackSubscriptionView() => logEvent('subscription_page_viewed');

  static void trackSubscriptionStarted(final String plan) =>
      logEvent('subscription_started', properties: <String, dynamic>{'plan': plan});

  static void trackSubscriptionCompleted(final String plan) =>
      logEvent('subscription_completed', properties: <String, dynamic>{'plan': plan});

  static void trackSubscriptionRestored() => logEvent('subscription_restored');

  static void trackPremiumFeatureAccessed(final String feature) =>
      logEvent('premium_feature_accessed', properties: <String, dynamic>{'feature': feature});

  static void trackPremiumFeatureBlocked(final String feature) =>
      logEvent('premium_feature_blocked', properties: <String, dynamic>{'feature': feature});

  static void trackAffiliateLinkTapped(final String store) =>
      logEvent('affiliate_link_tapped', properties: <String, dynamic>{'store': store});

  static void trackSponsoredRecipeTapped(final String brand) =>
      logEvent('sponsored_recipe_tapped', properties: <String, dynamic>{'brand': brand});
}
