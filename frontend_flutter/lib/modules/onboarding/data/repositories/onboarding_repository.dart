import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/onboarding_state.dart';

class OnboardingRepository {
  final SupabaseClient _supabase;

  OnboardingRepository(this._supabase);

  Future<OnboardingState?> getOnboardingState(String tenantId) async {
    try {
      final response = await _supabase
          .from('onboarding_state')
          .select()
          .eq('tenant_id', tenantId)
          .maybeSingle();

      if (response == null) return null;
      return OnboardingState.fromJson(response);
    } catch (e) {
      throw Exception('Failed to get onboarding state: $e');
    }
  }

  Future<OnboardingState> createOnboardingState(String tenantId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('onboarding_state')
          .insert({
            'user_id': userId,
            'tenant_id': tenantId,
            'current_step': 'profile',
            'completed': false,
          })
          .select()
          .single();

      return OnboardingState.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create onboarding state: $e');
    }
  }

  Future<OnboardingState> updateOnboardingState({
    required String tenantId,
    OnboardingStep? currentStep,
    Map<String, dynamic>? profileData,
    Map<String, dynamic>? clientData,
    Map<String, dynamic>? productData,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (currentStep != null) updates['current_step'] = currentStep.name;
      if (profileData != null) updates['profile_data'] = profileData;
      if (clientData != null) updates['client_data'] = clientData;
      if (productData != null) updates['product_data'] = productData;

      final response = await _supabase
          .from('onboarding_state')
          .update(updates)
          .eq('tenant_id', tenantId)
          .select()
          .single();

      return OnboardingState.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update onboarding state: $e');
    }
  }

  Future<void> completeOnboarding(String tenantId) async {
    try {
      await _supabase.rpc('complete_onboarding', params: {
        'p_tenant_id': tenantId,
      });
    } catch (e) {
      throw Exception('Failed to complete onboarding: $e');
    }
  }
}
