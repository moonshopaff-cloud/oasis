import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../services/local_store.dart';

const _kFavoritesKey = 'oasis.favorites.v1';

class FavoriteItem {
  final String id; // internal favorite id
  final String refId; // referenced entity id
  final String type; // e.g., 'client' | 'product' | 'document'
  final String label;
  final DateTime createdAt;

  FavoriteItem({
    String? id,
    required this.refId,
    required this.type,
    required this.label,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'refId': refId,
        'type': type,
        'label': label,
        'createdAt': createdAt.toIso8601String(),
      };

  static FavoriteItem fromJson(Map<String, dynamic> m) => FavoriteItem(
        id: m['id'] as String?,
        refId: m['refId'] as String,
        type: m['type'] as String,
        label: m['label'] as String,
        createdAt: DateTime.tryParse(m['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class FavoritesNotifier extends StateNotifier<AsyncValue<List<FavoriteItem>>> {
  FavoritesNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await LocalStore.getJsonList(_kFavoritesKey);
      final items = raw.map(FavoriteItem.fromJson).toList();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> _persist(List<FavoriteItem> items) async {
    await LocalStore.setJsonList(
        _kFavoritesKey, items.map((e) => e.toJson()).toList());
  }

  Future<void> add(FavoriteItem item) async {
    final current = state.value ?? <FavoriteItem>[];
    final exists =
        current.any((e) => e.refId == item.refId && e.type == item.type);
    if (exists) return;
    final next = [...current, item];
    state = AsyncValue.data(next);
    await _persist(next);
  }

  Future<void> removeById(String id) async {
    final current = state.value ?? <FavoriteItem>[];
    final next = current.where((e) => e.id != id).toList();
    state = AsyncValue.data(next);
    await _persist(next);
  }

  Future<void> toggle(FavoriteItem item) async {
    final current = state.value ?? <FavoriteItem>[];
    final idx =
        current.indexWhere((e) => e.refId == item.refId && e.type == item.type);
    if (idx >= 0) {
      final next = [...current]..removeAt(idx);
      state = AsyncValue.data(next);
      await _persist(next);
    } else {
      await add(item);
    }
  }

  Future<void> clear() async {
    state = const AsyncValue.data([]);
    await _persist(const []);
  }
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, AsyncValue<List<FavoriteItem>>>(
  (ref) => FavoritesNotifier(),
);
