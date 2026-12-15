import '../models/food_item.dart';

// Starter catalog so search works out of the box. Values are rounded
// estimates per 100 g, NOT taken directly from TKPI / USDA. Verify them
// against an official source before relying on them.
// Fiber, sugar and sodium are not filled in (shown as 0).
FoodItem _food(String name, double kcal, double p, double c, double f) =>
    FoodItem(
      name: name,
      calories: kcal,
      protein: p,
      carbohydrates: c,
      fat: f,
      source: 'Estimate',
    );

final List<FoodItem> foodCatalog = [
  _food('Nasi Putih', 130, 2.7, 28, 0.3),
  _food('Nasi Merah', 111, 2.6, 23, 0.9),
  _food('Dada Ayam Panggang', 165, 31, 0, 3.6),
  _food('Telur Rebus', 155, 13, 1.1, 11),
  _food('Tempe Goreng', 340, 19, 15, 23),
  _food('Tempe Kukus', 195, 20, 8, 11),
  _food('Tahu Putih', 80, 8, 2, 5),
  _food('Ikan Kembung', 165, 21, 0, 9),
  _food('Ikan Tongkol', 130, 25, 0, 3),
  _food('Daging Sapi Tanpa Lemak', 200, 29, 0, 9),
  _food('Kentang Rebus', 87, 2, 20, 0.1),
  _food('Ubi Jalar Kukus', 90, 1.6, 21, 0.1),
  _food('Oatmeal (kering)', 380, 13, 67, 7),
  _food('Roti Gandum', 250, 12, 43, 4),
  _food('Pisang', 89, 1.1, 23, 0.3),
  _food('Apel', 52, 0.3, 14, 0.2),
  _food('Alpukat', 160, 2, 9, 15),
  _food('Brokoli Rebus', 35, 2.4, 7, 0.4),
  _food('Bayam Rebus', 23, 3, 3.8, 0.3),
  _food('Susu Full Cream', 61, 3.2, 4.8, 3.3),
  _food('Greek Yogurt Plain', 73, 10, 4, 2),
  _food('Kacang Tanah', 567, 26, 16, 49),
];
