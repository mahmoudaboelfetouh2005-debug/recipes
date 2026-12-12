import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_service.dart';
import '../widgets/category_chips.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _categories = [
    'Chicken',
    'Beef',
    'Seafood',
    'Dessert',
    'Vegetarian',
    'Pasta',
  ];

  final MealService _service = MealService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Meal>> _mealsFuture;
  String? _selectedCategory = 'Chicken';

  @override
  void initState() {
    super.initState();
    _mealsFuture = _service.getMealsByCategory('Chicken');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _searchController.clear();
      _mealsFuture = _service.getMealsByCategory(category);
    });
  }

  void _search() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final query = _searchController.text.trim();
    setState(() {
      _selectedCategory = null;
      _mealsFuture = _service.searchMeals(query);
    });
  }

  void _retry() {
    setState(() {
      final query = _searchController.text.trim();
      if (_selectedCategory != null) {
        _mealsFuture = _service.getMealsByCategory(_selectedCategory!);
      } else {
        _mealsFuture = _service.searchMeals(query);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onFieldSubmitted: (_) => _search(),
                      decoration: InputDecoration(
                        hintText: 'Search for a meal...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) return 'Please enter a meal name';
                        if (text.length < 2) return 'Enter at least 2 characters';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _search,
                      child: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
          ),
          CategoryChips(
            categories: _categories,
            selected: _selectedCategory,
            onSelected: _selectCategory,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _mealsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(
                    message: 'Please check your internet connection.',
                    onRetry: _retry,
                  );
                }
                final meals = snapshot.data ?? [];
                if (meals.isEmpty) {
                  return const Center(child: Text('No meals found'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final meal = meals[index];
                    return MealCard(
                      meal: meal,
                      onTap: () => Navigator.pushNamed(
                        context,
                        DetailsScreen.routeName,
                        arguments: meal,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
