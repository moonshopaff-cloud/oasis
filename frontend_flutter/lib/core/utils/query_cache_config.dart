/// Query cache configuration for Supabase queries
///
/// This file defines TTL (Time-To-Live) values for different types of queries
/// to optimize performance and reduce unnecessary database calls.

class QueryCacheConfig {
  QueryCacheConfig._();

  // Cache durations in seconds
  static const int veryShort = 60; // 1 minute
  static const int short = 180; // 3 minutes
  static const int medium = 300; // 5 minutes
  static const int long = 600; // 10 minutes
  static const int veryLong = 3600; // 1 hour

  /// Cache configuration by entity type
  static const Map<String, int> entityCache = {
    // User and org data (changes rarely)
    'user_profile': long,
    'organisation': long,
    'org_members': medium,
    'user_roles': long,

    // Modules and pricing (changes rarely)
    'modules': veryLong,
    'pricing': veryLong,
    'org_modules': medium,

    // Transactional data (changes frequently)
    'clients': short,
    'products': short,
    'invoices': veryShort,
    'orders': veryShort,
    'transactions': veryShort,

    // Analytics and reports (can be cached longer)
    'dashboard_stats': medium,
    'reports': medium,
    'analytics': medium,

    // Settings (changes rarely)
    'settings': long,
    'branding': long,
    'tax_rates': long,

    // Logs and audit (changes frequently but read-only)
    'app_logs': short,
    'audit_logs': short,
    'ai_logs': short,
  };

  /// Get cache TTL for a specific entity type
  static int getTTL(String entityType) {
    return entityCache[entityType] ?? medium;
  }

  /// Check if caching should be skipped for write operations
  static bool shouldSkipCache(String operation) {
    return ['insert', 'update', 'delete', 'upsert'].contains(operation.toLowerCase());
  }

  /// Get cache key for a query
  static String getCacheKey(String table, {Map<String, dynamic>? filters}) {
    if (filters == null || filters.isEmpty) {
      return table;
    }

    final filterString = filters.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    return '$table?$filterString';
  }
}

/// Extension to add caching helpers to Supabase queries
///
/// Usage example:
/// ```dart
/// final response = await client
///     .from('clients')
///     .select()
///     .withCache(orgId: orgId);
/// ```
///
/// Or with custom cache service:
/// ```dart
/// final cacheKey = QueryCacheConfig.getCacheKey('clients_list', filters: {'org_id': orgId});
/// final cached = await CacheService.getList(cacheKey);
/// if (cached != null) return cached;
///
/// final response = await client.from('clients').select().eq('org_id', orgId);
/// await CacheService.setList(cacheKey, response, ttl: QueryCacheConfig.short);
/// ```
