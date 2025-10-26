import 'package:flutter/foundation.dart';
import 'package:oasis/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef JsonMap = Map<String, dynamic>;

abstract class TableGateway {
  Future<List<JsonMap>> select({
    required String table,
    required String orgId,
    List<String>? columns,
    JsonMap? filters,
  });

  Future<JsonMap> insert({
    required String table,
    required JsonMap values,
  });

  Future<JsonMap> update({
    required String table,
    required String id,
    required JsonMap values,
  });

  Future<void> delete({
    required String table,
    required String id,
    required String orgId,
  });
}

class SupabaseTableGateway implements TableGateway {
  SupabaseClient get _client {
    final client = SupabaseService.clientOrNull;
    if (client == null) {
      throw StateError('Supabase client unavailable');
    }
    return client;
  }

  @override
  Future<List<JsonMap>> select({
    required String table,
    required String orgId,
    List<String>? columns,
    JsonMap? filters,
  }) async {
    final builder = _client
        .from(table)
        .select(columns?.join(',') ?? '*')
        .eq('org_id', orgId);

    filters?.forEach((key, value) {
      builder.eq(key, value);
    });

    final data = await builder.order(
      'created_at',
      ascending: false,
    );
    return SupabaseService.dataList(data);
  }

  @override
  Future<JsonMap> insert({
    required String table,
    required JsonMap values,
  }) async {
    final data =
        await _client.from(table).insert(values).select().maybeSingle();
    final map = SupabaseService.dataMap(data);
    if (map == null) {
      throw StateError('Insert on $table returned empty result');
    }
    return map;
  }

  @override
  Future<JsonMap> update({
    required String table,
    required String id,
    required JsonMap values,
  }) async {
    final data = await _client
        .from(table)
        .update(values)
        .eq('id', id)
        .select()
        .maybeSingle();
    final map = SupabaseService.dataMap(data);
    if (map == null) {
      throw StateError('Update on $table returned empty result');
    }
    return map;
  }

  @override
  Future<void> delete({
    required String table,
    required String id,
    required String orgId,
  }) async {
    final result = await _client
        .from(table)
        .delete()
        .eq('id', id)
        .eq('org_id', orgId)
        .select()
        .maybeSingle();
    if (result == null) {
      debugPrint('Delete on $table did not return payload (id=$id)');
    }
  }
}

class InMemoryTableGateway implements TableGateway {
  InMemoryTableGateway();

  final Map<String, List<JsonMap>> _storage = {};

  @override
  Future<List<JsonMap>> select({
    required String table,
    required String orgId,
    List<String>? columns,
    JsonMap? filters,
  }) async {
    final rows = List<JsonMap>.from(_storage[table] ?? const []);
    final filtered = rows.where((row) {
      if (row['org_id'] != orgId) return false;
      if (filters != null) {
        return filters.entries.every((entry) => row[entry.key] == entry.value);
      }
      return true;
    });

    if (columns == null || columns.isEmpty) {
      return filtered.toList();
    }

    return filtered.map((row) {
      final projected = <String, dynamic>{};
      for (final key in columns) {
        if (row.containsKey(key)) {
          projected[key] = row[key];
        }
      }
      return projected;
    }).toList();
  }

  @override
  Future<JsonMap> insert({
    required String table,
    required JsonMap values,
  }) async {
    _storage.putIfAbsent(table, () => <JsonMap>[]);
    _storage[table]!.add(Map<String, dynamic>.from(values));
    return values;
  }

  @override
  Future<JsonMap> update({
    required String table,
    required String id,
    required JsonMap values,
  }) async {
    final rows = _storage[table];
    if (rows == null) {
      throw StateError('Table $table is empty');
    }
    final index = rows.indexWhere((row) => row['id'] == id);
    if (index == -1) throw StateError('Row $id not found in $table');

    final updated = Map<String, dynamic>.from(rows[index])..addAll(values);
    rows[index] = updated;
    return updated;
  }

  @override
  Future<void> delete({
    required String table,
    required String id,
    required String orgId,
  }) async {
    final rows = _storage[table];
    if (rows == null) return;

    rows.removeWhere(
      (row) => row['id'] == id && row['org_id'] == orgId,
    );
  }
}
