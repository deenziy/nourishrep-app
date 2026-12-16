import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/json_storage.dart';

class ProfileViewModel extends ChangeNotifier {
  static const _profileKey = 'user_profile';
  static const _targetKey = 'nutrition_target';

  UserProfile? _profile;
  NutritionTarget? _target;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  UserProfile? get profile => _profile;
  NutritionTarget? get target => _target;

  Future<void> load() async {
    final profile = await JsonStorage.load(_profileKey);
    final target = await JsonStorage.load(_targetKey);

    if (profile != null) {
      _profile = UserProfile.fromJson(
        Map<String, dynamic>.from(profile as Map),
      );
    }
    if (target != null) {
      _target = NutritionTarget.fromJson(
        Map<String, dynamic>.from(target as Map),
      );
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> save(UserProfile profile, NutritionTarget target) async {
    await JsonStorage.save(_profileKey, profile.toJson());
    await JsonStorage.save(_targetKey, target.toJson());

    _profile = profile;
    _target = target;
    notifyListeners();
  }
}
