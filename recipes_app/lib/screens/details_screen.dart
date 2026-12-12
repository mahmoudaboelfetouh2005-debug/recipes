import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';
import '../theme/app_theme.dart';
import '../widgets/error_view.dart';

/// Receives a Meal through named-route arguments and loads full details.
class DetailsScreen extends StatefulWidget {
  static const String routeName = '/details';

  const DetailsScreen({super.key});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final MealService _service = MealService();
  Future<Meal>? _detailsFuture;
  Meal? _meal;
  bool _isFavorite = false;
  bool _showContent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_meal == null) {
      _meal = ModalRoute.of(context)!.settings.arguments as Meal;
      _isFavorite = FavoritesService.instance.isFavorite(_meal!.id);
      _detailsFuture = _service.getMealById(_meal!.id);
    }
  }

  void _loadDetails() {
    setState(() {
      _showContent = false;
      _detailsFuture = _service.getMealById(_meal!.id);
    });
  }

  void _toggleFavorite(Meal meal) {
    final added = FavoritesService.instance.toggle(meal);
    setState(() => _isFavorite = added);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added ? 'Added to favorites' : 'Removed from favorites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final meal = _meal!;

    return Scaffold(
      appBar: AppBar(
        title: Text(meal.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            onPressed: () => _toggleFavorite(meal),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                key: ValueKey<bool>(_isFavorite),
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          Hero(
            tag: 'meal-image-${meal.id}',
            child: Image.network(
              meal.thumbnail,
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => const SizedBox(
                height: 260,
                child: Center(child: Icon(Icons.broken_image, size: 48)),
              ),
            ),
          ),
          FutureBuilder<Meal>(
            future: _detailsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: ErrorView(
                    message: 'Could not load the recipe details.',
                    onRetry: _loadDetails,
                  ),
                );
              }

              // Fade the content in once it is loaded (implicit animation).
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && !_showContent) {
                  setState(() => _showContent = true);
                }
              });

              final details = snapshot.data!;
              return AnimatedOpacity(
                opacity: _showContent ? 1 : 0,
                duration: const Duration(milliseconds: 600),
                child: _DetailsContent(meal: details),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DetailsContent extends StatelessWidget {
  final Meal meal;

  const _DetailsContent({required this.meal});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            meal.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              if (meal.category != null)
                Chip(
                  avatar: const Icon(Icons.category, size: 18),
                  label: Text(meal.category!),
                ),
              if (meal.area != null)
                Chip(
                  avatar: const Icon(Icons.public, size: 18),
                  label: Text(meal.area!),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Ingredients',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: meal.ingredients
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 18,
                              color: AppTheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Instructions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            meal.instructions ?? 'No instructions available.',
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
        ],
      ),
    );
  }
}
