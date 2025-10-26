import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/repositories/onboarding_repository.dart';
import '../../domain/entities/onboarding_state.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepository(Supabase.instance.client);
});

final onboardingStateProvider = StateNotifierProvider.family<
    OnboardingStateNotifier, AsyncValue<OnboardingState?>, String>(
  (ref, tenantId) {
    final repository = ref.watch(onboardingRepositoryProvider);
    return OnboardingStateNotifier(repository, tenantId);
  },
);

class OnboardingStateNotifier
    extends StateNotifier<AsyncValue<OnboardingState?>> {
  final OnboardingRepository _repository;
  final String _tenantId;

  OnboardingStateNotifier(this._repository, this._tenantId)
      : super(const AsyncValue.loading()) {
    _loadState();
  }

  Future<void> _loadState() async {
    state = const AsyncValue.loading();
    try {
      final onboardingState = await _repository.getOnboardingState(_tenantId);
      state = AsyncValue.data(onboardingState);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> startOnboarding() async {
    try {
      final newState = await _repository.createOnboardingState(_tenantId);
      state = AsyncValue.data(newState);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateStep({
    OnboardingStep? currentStep,
    Map<String, dynamic>? profileData,
    Map<String, dynamic>? clientData,
    Map<String, dynamic>? productData,
  }) async {
    try {
      final updated = await _repository.updateOnboardingState(
        tenantId: _tenantId,
        currentStep: currentStep,
        profileData: profileData,
        clientData: clientData,
        productData: productData,
      );
      state = AsyncValue.data(updated);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> completeOnboarding() async {
    try {
      await _repository.completeOnboarding(_tenantId);
      await _loadState();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
