class Subscription {
  final String id;
  final String userId;
  final String planName;
  final String planType; // 'basic', 'premium', 'student'
  final DateTime startDate;
  final DateTime expiryDate;
  final bool isActive;
  final DateTime createdAt;

  Subscription({
    required this.id,
    required this.userId,
    required this.planName,
    required this.planType,
    required this.startDate,
    required this.expiryDate,
    required this.isActive,
    required this.createdAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      planName: json['plan_name'] ?? '',
      planType: json['plan_type'] ?? 'basic',
      startDate: DateTime.parse(json['start_date'] ?? DateTime.now().toIso8601String()),
      expiryDate: DateTime.parse(json['expiry_date'] ?? DateTime.now().add(const Duration(days: 30)).toIso8601String()),
      isActive: json['is_active'] ?? false,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'plan_name': planName,
      'plan_type': planType,
      'start_date': startDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Subscription copyWith({
    String? id,
    String? userId,
    String? planName,
    String? planType,
    DateTime? startDate,
    DateTime? expiryDate,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      planName: planName ?? this.planName,
      planType: planType ?? this.planType,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiryDate);
  
  int get daysUntilExpiry {
    final now = DateTime.now();
    if (now.isAfter(expiryDate)) return 0;
    return expiryDate.difference(now).inDays;
  }
}
