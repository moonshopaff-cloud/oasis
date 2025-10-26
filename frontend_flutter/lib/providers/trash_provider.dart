import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../services/local_store.dart';

const _kTrashKey = 'oasis.trash.v1';

class TrashItem {
  final String id; // internal id
  final String refId; // original entity id
  final String type; // 'client' | 'product' | 'document' | ...
  final String label;
  final DateTime deletedAt;

  TrashItem({
    String? id,
    required this.refId,
    required this.type,
    required this.label,
    DateTime? deletedAt,
  })  : id = id ?? const Uuid().v4(),
        deletedAt = deletedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'refId': refId,
        'type': type,
        'label': label,
        'deletedAt': deletedAt.toIso8601String(),
      };

  static TrashItem fromJson(Map<String, dynamic> m) => TrashItem(
        id: m['id'] as String?,
        refId: m['refId'] as String,
        type: m['type'] as String,
        label: m['label'] as String,
        deletedAt: DateTime.tryParse(m['deletedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class TrashNotifier extends StateNotifier<AsyncValue<List<TrashItem>>> {
  TrashNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = await LocalStore.getJsonList(_kTrashKey);
      final items = raw.map(TrashItem.fromJson).toList();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> _persist(List<TrashItem> items) async {
    await LocalStore.setJsonList(
        _kTrashKey, items.map((e) => e.toJson()).toList());
  }

  Future<void> add(TrashItem item) async {
    final current = state.value ?? <TrashItem>[];
    final next = [...current, item];
    state = AsyncValue.data(next);
    await _persist(next);
  }

  Future<void> restore(String id) async {
    final current = state.value ?? <TrashItem>[];
    final next = current.where((e) => e.id != id).toList();
    state = AsyncValue.data(next);
    await _persist(next);
  }

  Future<void> deleteForever(String id) async {
    final current = state.value ?? <TrashItem>[];
    final next = current.where((e) => e.id != id).toList();
    state = AsyncValue.data(next);
    await _persist(next);
  }

  Future<void> clear() async {
    state = const AsyncValue.data([]);
    await _persist(const []);
  }
}

final trashProvider =
    StateNotifierProvider<TrashNotifier, AsyncValue<List<TrashItem>>>(
  (ref) => TrashNotifier(),
);
