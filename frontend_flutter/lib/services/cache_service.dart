import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oasis/core/utils/logger.dart';

/// Cache service using Hive for complex data and SharedPreferences for simple KV pairs
class CacheService {
  CacheService._();

  static late SharedPreferences _prefs;
  static late Box _box;
  static bool _initialized = false;

  // Cache box names
  static const String _mainBoxName = 'oasis_cache';

  // Cache TTL configurations (in seconds)
  static const Map<String, int> cacheTTL = {
    'user_profile': 300, // 5 minutes
    'org_data': 600, // 10 minutes
    'modules_list': 3600, // 1 hour
    'pricing': 3600, // 1 hour
    'settings': 1800, // 30 minutes
    'clients_list': 180, // 3 minutes
    'products_list': 300, // 5 minutes
    'dashboard_stats': 120, // 2 minutes
  };

  /// Initialize cache service (call this early in app lifecycle)
  static Future<void> init() async {
    if (_initialized) return;

    try {
      // Initialize Hive
      await Hive.initFlutter();
      _box = await Hive.openBox(_mainBoxName);

      // Initialize SharedPreferences
      _prefs = await SharedPreferences.getInstance();

      _initialized = true;
      AppLogger.info('CacheService initialized successfully');
    } catch (e, stack) {
      AppLogger.error('Failed to initialize CacheService', error: e, stackTrace: stack);
      rethrow;
    }
  }

  /// Check if cache is initialized
  static bool get isInitialized => _initialized;

  // ===== SharedPreferences Methods (for simple data) =====

  /// Get string value from SharedPreferences
  static String? getString(String key) {
    return _prefs.getString(key);
  }

  /// Set string value in SharedPreferences
  static Future<bool> setString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  /// Get int value from SharedPreferences
  static int? getInt(String key) {
    return _prefs.getInt(key);
  }

  /// Set int value in SharedPreferences
  static Future<bool> setInt(String key, int value) async {
    return await _prefs.setInt(key, value);
  }

  /// Get bool value from SharedPreferences
  static bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  /// Set bool value in SharedPreferences
  static Future<bool> setBool(String key, bool value) async {
    return await _prefs.setBool(key, value);
  }

  /// Remove key from SharedPreferences
  static Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  // ===== Hive Methods (for complex data with TTL) =====

  /// Get cached data with TTL check
  static T? get<T>(String key, {T Function(dynamic)? fromJson}) {
    if (!_initialized) {
      AppLogger.warning('CacheService not initialized, returning null for key: $key');
      return null;
    }

    try {
      final cachedData = _box.get(key);
      if (cachedData == null) return null;

      final Map<String, dynamic> cacheEntry = Map<String, dynamic>.from(cachedData);
      final timestamp = cacheEntry['timestamp'] as int;
      final ttl = cacheEntry['ttl'] as int;
      final data = cacheEntry['data'];

      // Check if cache is expired
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - timestamp > ttl * 1000) {
        // Cache expired, delete it
        _box.delete(key);
        AppLogger.debug('Cache expired for key: $key');
        return null;
      }

      // Parse data if fromJson is provided
      if (fromJson != null) {
        return fromJson(data);
      }

      return data as T;
    } catch (e, stack) {
      AppLogger.error('Error getting cache for key: $key', error: e, stackTrace: stack);
      return null;
    }
  }

  /// Set cached data with TTL
  static Future<void> set(
    String key,
    dynamic data, {
    int? ttl,
    dynamic Function(dynamic)? toJson,
  }) async {
    if (!_initialized) {
      AppLogger.warning('CacheService not initialized, cannot set cache for key: $key');
      return;
    }

    try {
      // Determine TTL
      final effectiveTTL = ttl ?? _getDefaultTTL(key);

      // Serialize data if toJson is provided
      final serializedData = toJson != null ? toJson(data) : data;

      final cacheEntry = {
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'ttl': effectiveTTL,
        'data': serializedData,
      };

      await _box.put(key, cacheEntry);
      AppLogger.debug('Cache set for key: $key with TTL: ${effectiveTTL}s');
    } catch (e, stack) {
      AppLogger.error('Error setting cache for key: $key', error: e, stackTrace: stack);
    }
  }

  /// Get JSON data from cache
  static Map<String, dynamic>? getJson(String key) {
    return get<Map<String, dynamic>>(key);
  }

  /// Set JSON data to cache
  static Future<void> setJson(String key, Map<String, dynamic> data, {int? ttl}) async {
    await set(key, data, ttl: ttl);
  }

  /// Get list from cache
  static List<T>? getList<T>(String key, {T Function(dynamic)? fromJson}) {
    final cachedData = get<List<dynamic>>(key);
    if (cachedData == null) return null;

    if (fromJson != null) {
      return cachedData.map((item) => fromJson(item)).toList();
    }

    return cachedData.cast<T>();
  }

  /// Set list to cache
  static Future<void> setList<T>(
    String key,
    List<T> data, {
    int? ttl,
    dynamic Function(T)? toJson,
  }) async {
    final serializedList = toJson != null ? data.map((item) => toJson(item)).toList() : data;
    await set(key, serializedList, ttl: ttl);
  }

  /// Delete specific cache entry
  static Future<void> delete(String key) async {
    if (!_initialized) return;
    await _box.delete(key);
    AppLogger.debug('Cache deleted for key: $key');
  }

  /// Clear all cache
  static Future<void> clearAll() async {
    if (!_initialized) return;
    await _box.clear();
    await _prefs.clear();
    AppLogger.info('All cache cleared');
  }

  /// Clear expired cache entries
  static Future<void> clearExpired() async {
    if (!_initialized) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final keysToDelete = <String>[];

    for (final key in _box.keys) {
      try {
        final cachedData = _box.get(key);
        if (cachedData == null) continue;

        final Map<String, dynamic> cacheEntry = Map<String, dynamic>.from(cachedData);
        final timestamp = cacheEntry['timestamp'] as int;
        final ttl = cacheEntry['ttl'] as int;

        if (now - timestamp > ttl * 1000) {
          keysToDelete.add(key as String);
        }
      } catch (e) {
        // Invalid entry, mark for deletion
        keysToDelete.add(key as String);
      }
    }

    for (final key in keysToDelete) {
      await _box.delete(key);
    }

    AppLogger.info('Cleared ${keysToDelete.length} expired cache entries');
  }

  /// Get cache statistics
  static Map<String, dynamic> getStats() {
    if (!_initialized) {
      return {'error': 'CacheService not initialized'};
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    int validEntries = 0;
    int expiredEntries = 0;
    int totalSize = 0;

    for (final key in _box.keys) {
      try {
        final cachedData = _box.get(key);
        if (cachedData == null) continue;

        totalSize += jsonEncode(cachedData).length;

        final Map<String, dynamic> cacheEntry = Map<String, dynamic>.from(cachedData);
        final timestamp = cacheEntry['timestamp'] as int;
        final ttl = cacheEntry['ttl'] as int;

        if (now - timestamp > ttl * 1000) {
          expiredEntries++;
        } else {
          validEntries++;
        }
      } catch (e) {
        expiredEntries++;
      }
    }

    return {
      'validEntries': validEntries,
      'expiredEntries': expiredEntries,
      'totalEntries': _box.length,
      'approximateSizeBytes': totalSize,
    };
  }

  /// Get default TTL for a key based on pattern matching
  static int _getDefaultTTL(String key) {
    for (final pattern in cacheTTL.keys) {
      if (key.contains(pattern)) {
        return cacheTTL[pattern]!;
      }
    }
    return 300; // Default 5 minutes
  }

  /// Dispose cache service
  static Future<void> dispose() async {
    if (_initialized) {
      await _box.close();
      _initialized = false;
      AppLogger.info('CacheService disposed');
    }
  }
}
