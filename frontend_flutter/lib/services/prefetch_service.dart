import 'package:flutter/material.dart';
import 'package:oasis/core/utils/logger.dart';
import 'package:oasis/services/cache_service.dart';
import 'package:oasis/services/supabase_service.dart';

/// Service for prefetching commonly used data and assets
class PrefetchService {
  PrefetchService._();

  static bool _prefetched = false;

  /// Prefetch common data after user login
  static Future<void> prefetchUserData(String userId, String orgId) async {
    if (_prefetched) return;

    try {
      AppLogger.info('Starting data prefetch for user: $userId');

      // Prefetch in parallel for better performance
      await Future.wait([
        _prefetchUserProfile(userId),
        _prefetchOrgData(orgId),
        _prefetchModulesList(orgId),
        _prefetchDashboardStats(orgId),
        _prefetchRecentClients(orgId),
        _prefetchRecentProducts(orgId),
      ]);

      _prefetched = true;
      AppLogger.info('Data prefetch completed successfully');
    } catch (e, stack) {
      AppLogger.error('Error during data prefetch', error: e, stackTrace: stack);
    }
  }

  /// Prefetch user profile
  static Future<void> _prefetchUserProfile(String userId) async {
    try {
      final client = SupabaseService.client;
      final response = await client
          .from('user_profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (response != null) {
        await CacheService.setJson('user_profile_$userId', response);
        AppLogger.debug('Prefetched user profile');
      }
    } catch (e) {
      AppLogger.warning('Failed to prefetch user profile', error: e);
    }
  }

  /// Prefetch organization data
  static Future<void> _prefetchOrgData(String orgId) async {
    try {
      final client = SupabaseService.client;
      final response = await client
          .from('organisations')
          .select()
          .eq('id', orgId)
          .single();

      await CacheService.setJson('org_data_$orgId', response);
      AppLogger.debug('Prefetched org data');
    } catch (e) {
      AppLogger.warning('Failed to prefetch org data', error: e);
    }
  }

  /// Prefetch modules list
  static Future<void> _prefetchModulesList(String orgId) async {
    try {
      final client = SupabaseService.client;
      final response = await client
          .from('org_modules')
          .select('*, modules(*)')
          .eq('org_id', orgId);

      await CacheService.setList('modules_list_$orgId', response);
      AppLogger.debug('Prefetched modules list');
    } catch (e) {
      AppLogger.warning('Failed to prefetch modules list', error: e);
    }
  }

  /// Prefetch dashboard statistics
  static Future<void> _prefetchDashboardStats(String orgId) async {
    try {
      final client = SupabaseService.client;

      // Prefetch key metrics by fetching all and counting
      final clientsResponse = await client.from('clients').select('id').eq('org_id', orgId);
      final productsResponse = await client.from('products').select('id').eq('org_id', orgId);
      final invoicesResponse = await client.from('invoices').select('id').eq('org_id', orgId);

      final stats = {
        'clients_count': (clientsResponse as List).length,
        'products_count': (productsResponse as List).length,
        'invoices_count': (invoicesResponse as List).length,
        'timestamp': DateTime.now().toIso8601String(),
      };

      await CacheService.setJson('dashboard_stats_$orgId', stats);
      AppLogger.debug('Prefetched dashboard stats');
    } catch (e) {
      AppLogger.warning('Failed to prefetch dashboard stats', error: e);
    }
  }

  /// Prefetch recent clients
  static Future<void> _prefetchRecentClients(String orgId) async {
    try {
      final client = SupabaseService.client;
      final response = await client
          .from('clients')
          .select()
          .eq('org_id', orgId)
          .order('updated_at', ascending: false)
          .limit(20);

      await CacheService.setList('clients_list_recent_$orgId', response, ttl: 180);
      AppLogger.debug('Prefetched recent clients');
    } catch (e) {
      AppLogger.warning('Failed to prefetch recent clients', error: e);
    }
  }

  /// Prefetch recent products
  static Future<void> _prefetchRecentProducts(String orgId) async {
    try {
      final client = SupabaseService.client;
      final response = await client
          .from('products')
          .select()
          .eq('org_id', orgId)
          .order('updated_at', ascending: false)
          .limit(50);

      await CacheService.setList('products_list_recent_$orgId', response, ttl: 300);
      AppLogger.debug('Prefetched recent products');
    } catch (e) {
      AppLogger.warning('Failed to prefetch recent products', error: e);
    }
  }

  /// Prefetch images for faster loading
  static Future<void> prefetchImages(BuildContext context, List<String> imageUrls) async {
    for (final url in imageUrls) {
      try {
        await precacheImage(NetworkImage(url), context);
      } catch (e) {
        AppLogger.debug('Failed to precache image: $url', context: {'error': e.toString()});
      }
    }
  }

  /// Reset prefetch flag (for testing or re-prefetch)
  static void reset() {
    _prefetched = false;
  }

  /// Check if data has been prefetched
  static bool get isPrefetched => _prefetched;
}
