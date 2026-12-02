
class FoodItem {
  final String name;
  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;

  // Additional nutrition information
  final double fiber;
  final double sugar;
  final double sodium;

  // Product information
  final String? brand;
  final String source;
  final String? barcode;

  // All nutrition values are stored per 100 grams.
  const FoodItem({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    this.fiber = 0,
    this.sugar = 0,
    this.sodium = 0,
    this.brand,
    this.source = 'Custom',
    this.barcode,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbohydrates': carbohydrates,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'brand': brand,
      'source': source,
      'barcode': barcode,
    };
  }

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      name: json['name'] as String,
      calories: (json['calories'] as num).toDouble(),
      protein: (json['protein'] as num).toDouble(),
      carbohydrates: (json['carbohydrates'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      fiber: (json['fiber'] as num?)?.toDouble() ?? 0,
      sugar: (json['sugar'] as num?)?.toDouble() ?? 0,
      sodium: (json['sodium'] as num?)?.toDouble() ?? 0,
      brand: json['brand'] as String?,
      source: json['source'] as String? ?? 'Custom',
      barcode: json['barcode'] as String?,
    );
  }
}

// Builder Pattern
class FoodItemBuilder {
  String? _name;
  double? _calories;
  double? _protein;
  double? _carbohydrates;
  double? _fat;

  double _fiber = 0;
  double _sugar = 0;
  double _sodium = 0;

  String? _brand;
  String _source = 'Custom';
  String? _barcode;

  FoodItemBuilder setName(String value) {
    _name = value;
    return this;
  }

  FoodItemBuilder setCalories(double value) {
    _calories = value;
    return this;
  }

  FoodItemBuilder setProtein(double value) {
    _protein = value;
    return this;
  }

  FoodItemBuilder setCarbohydrates(double value) {
    _carbohydrates = value;
    return this;
  }

  FoodItemBuilder setFat(double value) {
    _fat = value;
    return this;
  }

  FoodItemBuilder setFiber(double value) {
    _fiber = value;
    return this;
  }

  FoodItemBuilder setSugar(double value) {
    _sugar = value;
    return this;
  }

  FoodItemBuilder setSodium(double value) {
    _sodium = value;
    return this;
  }

  FoodItemBuilder setBrand(String? value) {
    _brand = value;
    return this;
  }

  FoodItemBuilder setSource(String value) {
    _source = value;
    return this;
  }

  FoodItemBuilder setBarcode(String? value) {
    _barcode = value;
    return this;
  }

  FoodItem build() {
    if (_name == null ||
        _calories == null ||
        _protein == null ||
        _carbohydrates == null ||
        _fat == null) {
      throw StateError('All required food information must be completed.');
    }

    return FoodItem(
      name: _name!,
      calories: _calories!,
      protein: _protein!,
      carbohydrates: _carbohydrates!,
      fat: _fat!,
      fiber: _fiber,
      sugar: _sugar,
      sodium: _sodium,
      brand: _brand,
      source: _source,
      barcode: _barcode,
    );
  }
}
