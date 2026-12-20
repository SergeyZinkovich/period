import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/shared_preferences_provider.dart';

class SelectedTabNotifier extends StateNotifier<int?> {
  final Ref _ref;
  static const String _key = 'last_selected_tab_id';

  SelectedTabNotifier(this._ref) : super(_loadInitialTab(_ref));

  static int? _loadInitialTab(Ref ref) {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final val = prefs.getInt(_key);
      return val;
    } catch (_) {
      return null;
    }
  }

  Future<void> selectTab(int? categoryId) async {
    state = categoryId;
    final prefs = _ref.read(sharedPreferencesProvider);
    if (categoryId == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setInt(_key, categoryId);
    }
  }
}

final selectedTabProvider = StateNotifierProvider<SelectedTabNotifier, int?>((ref) {
  return SelectedTabNotifier(ref);
});
