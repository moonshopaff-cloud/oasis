enum OnboardingStep {
  profile,
  client,
  product,
  completed,
}

class OnboardingState {
  final String id;
  final String userId;
  final String tenantId;
  final OnboardingStep currentStep;
  final bool completed;
  final DateTime? completedAt;
  final Map<String, dynamic> profileData;
  final Map<String, dynamic> clientData;
  final Map<String, dynamic> productData;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OnboardingState({
    required this.id,
    required this.userId,
    required this.tenantId,
    required this.currentStep,
    required this.completed,
    this.completedAt,
    this.profileData = const {},
    this.clientData = const {},
    this.productData = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory OnboardingState.fromJson(Map<String, dynamic> json) {
    return OnboardingState(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      tenantId: json['tenant_id'] as String,
      currentStep: OnboardingStep.values.firstWhere(
        (e) => e.name == json['current_step'],
        orElse: () => OnboardingStep.profile,
      ),
      completed: json['completed'] as bool? ?? false,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      profileData: json['profile_data'] as Map<String, dynamic>? ?? {},
      clientData: json['client_data'] as Map<String, dynamic>? ?? {},
      productData: json['product_data'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'tenant_id': tenantId,
      'current_step': currentStep.name,
      'completed': completed,
      'completed_at': completedAt?.toIso8601String(),
      'profile_data': profileData,
      'client_data': clientData,
      'product_data': productData,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  OnboardingState copyWith({
    String? id,
    String? userId,
    String? tenantId,
    OnboardingStep? currentStep,
    bool? completed,
    DateTime? completedAt,
    Map<String, dynamic>? profileData,
    Map<String, dynamic>? clientData,
    Map<String, dynamic>? productData,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return OnboardingState(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      tenantId: tenantId ?? this.tenantId,
      currentStep: currentStep ?? this.currentStep,
      completed: completed ?? this.completed,
      completedAt: completedAt ?? this.completedAt,
      profileData: profileData ?? this.profileData,
      clientData: clientData ?? this.clientData,
      productData: productData ?? this.productData,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
