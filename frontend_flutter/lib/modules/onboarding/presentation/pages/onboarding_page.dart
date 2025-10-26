import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/onboarding_state.dart';
import '../providers/onboarding_provider.dart';
import '../../../../providers/auth_provider.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _currentStep = 0;
  final _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  // Step 1: Profile data
  final _companyNameController = TextEditingController();
  final _sectorController = TextEditingController();

  // Step 2: Client data
  final _clientNameController = TextEditingController();
  final _clientContactController = TextEditingController();
  final _clientEmailController = TextEditingController();

  // Step 3: Product data
  final _productNameController = TextEditingController();
  final _productPriceController = TextEditingController();
  final _productStockController = TextEditingController();

  @override
  void dispose() {
    _companyNameController.dispose();
    _sectorController.dispose();
    _clientNameController.dispose();
    _clientContactController.dispose();
    _clientEmailController.dispose();
    _productNameController.dispose();
    _productPriceController.dispose();
    _productStockController.dispose();
    super.dispose();
  }

  void _nextStep() async {
    if (_currentStep < 2) {
      if (_formKeys[_currentStep].currentState?.validate() ?? false) {
        await _saveCurrentStep();
        setState(() {
          _currentStep++;
        });
      }
    } else {
      await _completeOnboarding();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _saveCurrentStep() async {
    final tenantId = ref.read(authControllerProvider).value?.orgId;
    if (tenantId == null) return;

    final notifier = ref.read(onboardingStateProvider(tenantId).notifier);

    switch (_currentStep) {
      case 0:
        await notifier.updateStep(
          currentStep: OnboardingStep.client,
          profileData: {
            'company_name': _companyNameController.text,
            'sector': _sectorController.text,
          },
        );
        break;
      case 1:
        await notifier.updateStep(
          currentStep: OnboardingStep.product,
          clientData: {
            'name': _clientNameController.text,
            'contact': _clientContactController.text,
            'email': _clientEmailController.text,
          },
        );
        break;
      case 2:
        await notifier.updateStep(
          currentStep: OnboardingStep.completed,
          productData: {
            'name': _productNameController.text,
            'price': _productPriceController.text,
            'stock': _productStockController.text,
          },
        );
        break;
    }
  }

  Future<void> _completeOnboarding() async {
    final tenantId = ref.read(authControllerProvider).value?.orgId;
    if (tenantId == null) return;

    await _saveCurrentStep();
    await ref.read(onboardingStateProvider(tenantId).notifier).completeOnboarding();

    if (mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tenantId = ref.watch(authControllerProvider).value?.orgId;

    if (tenantId == null) {
      return const Scaffold(
        body: Center(child: Text('Erreur: Aucune organisation trouvée')),
      );
    }

    final onboardingState = ref.watch(onboardingStateProvider(tenantId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bienvenue sur Oasis'),
        automaticallyImplyLeading: false,
      ),
      body: onboardingState.when(
        data: (state) {
          return _buildStepper();
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Erreur: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.read(onboardingStateProvider(tenantId).notifier).startOnboarding();
                },
                child: const Text('Commencer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepper() {
    return Stepper(
      currentStep: _currentStep,
      onStepContinue: _nextStep,
      onStepCancel: _currentStep > 0 ? _previousStep : null,
      controlsBuilder: (context, details) {
        return Row(
          children: [
            ElevatedButton(
              onPressed: details.onStepContinue,
              child: Text(_currentStep == 2 ? 'Terminer' : 'Suivant'),
            ),
            const SizedBox(width: 8),
            if (_currentStep > 0)
              TextButton(
                onPressed: details.onStepCancel,
                child: const Text('Précédent'),
              ),
          ],
        );
      },
      steps: [
        Step(
          title: const Text('Profil entreprise'),
          content: Form(
            key: _formKeys[0],
            child: Column(
              children: [
                TextFormField(
                  controller: _companyNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom de l\'entreprise',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer le nom de votre entreprise';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _sectorController,
                  decoration: const InputDecoration(
                    labelText: 'Secteur d\'activité',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer votre secteur d\'activité';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          isActive: _currentStep >= 0,
          state: _currentStep > 0 ? StepState.complete : StepState.indexed,
        ),
        Step(
          title: const Text('Premier client'),
          content: Form(
            key: _formKeys[1],
            child: Column(
              children: [
                TextFormField(
                  controller: _clientNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom du client',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer le nom du client';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _clientContactController,
                  decoration: const InputDecoration(
                    labelText: 'Contact',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _clientEmailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (!value.contains('@')) {
                        return 'Email invalide';
                      }
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          isActive: _currentStep >= 1,
          state: _currentStep > 1 ? StepState.complete : StepState.indexed,
        ),
        Step(
          title: const Text('Premier produit'),
          content: Form(
            key: _formKeys[2],
            child: Column(
              children: [
                TextFormField(
                  controller: _productNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom du produit',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer le nom du produit';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _productPriceController,
                  decoration: const InputDecoration(
                    labelText: 'Prix',
                    border: OutlineInputBorder(),
                    suffixText: '€',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un prix';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _productStockController,
                  decoration: const InputDecoration(
                    labelText: 'Stock initial',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          isActive: _currentStep >= 2,
          state: StepState.indexed,
        ),
      ],
    );
  }
}
