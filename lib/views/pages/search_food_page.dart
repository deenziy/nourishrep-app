
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/food_item.dart';
import '../../viewmodels/food_viewmodel.dart';
import 'food_detail_page.dart';

class SearchFoodPage extends StatefulWidget {
  const SearchFoodPage({super.key});

  @override
  State<SearchFoodPage> createState() => _SearchFoodPageState();
}

class _SearchFoodPageState extends State<SearchFoodPage> {
  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openFoodDetails(BuildContext context, FoodItem food) {
    context.read<FoodViewModel>().selectFood(food);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FoodDetailPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Food'),
      ),
      body: Consumer<FoodViewModel>(
        builder: (context, viewModel, child) {
          // Combine default food and user-saved foods.
          final List<FoodItem> allFoods = [
            viewModel.defaultFood,
            ...viewModel.foods,
          ];

          // Remove duplicate food names.
          final Map<String, FoodItem> uniqueFoods = {};

          for (final food in allFoods) {
            uniqueFoods[food.name.toLowerCase()] = food;
          }

          final foods = uniqueFoods.values.toList();

          // Filter foods based on the search query.
          final results = _searchQuery.trim().isEmpty
              ? <FoodItem>[]
              : foods.where((food) {
                  return food.name.toLowerCase().contains(
                        _searchQuery.trim().toLowerCase(),
                      );
                }).toList();

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search food...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                if (_searchQuery.trim().isEmpty)
                  const Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search,
                            size: 48,
                            color: Color(0xFF9AA89E),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Find Your Food',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF263D30),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Search for a food by entering its name.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  Text(
                    'Search Results (${results.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF263D30),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: results.isEmpty
                        ? const Center(
                            child: Text(
                              'No food found. Try another keyword.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: results.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final food = results[index];

                              return ListTile(
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 4,
                                ),
                                leading: Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F0EA),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.restaurant,
                                    color: Color(0xFF527A62),
                                  ),
                                ),
                                title: Text(
                                  food.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF263D30),
                                  ),
                                ),
                                subtitle: Text(
                                  '${food.calories.toStringAsFixed(0)} kcal · '
                                  'Protein ${food.protein.toStringAsFixed(1)} g',
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right,
                                  color: Color(0xFF527A62),
                                ),
                                onTap: () {
                                  _openFoodDetails(context, food);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
