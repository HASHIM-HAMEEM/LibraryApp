import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String role; // 'student' or 'admin'
  final String status; // 'pending', 'verified', 'rejected', 'suspended'
  final String subscriptionStatus; // 'active', 'expired', 'inactive'
  final String? subscriptionType; // 'daily', 'weekly', 'monthly'
  final DateTime? subscriptionStart;
  final DateTime? subscriptionEnd;
  final String? profilePictureUrl;
  final String? idProofUrl; // Added for document verification
  final String? address; // Added for complete profile
  final String? qrCodeUrl; // Generated QR code URL
  final String? qrData; // Encrypted QR data
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLogin;
  final bool isActive;
  final String? rejectionReason; // Added for admin feedback

  UserProfile({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    required this.role,
    required this.status,
    required this.subscriptionStatus,
    this.subscriptionType,
    this.subscriptionStart,
    this.subscriptionEnd,
    this.profilePictureUrl,
    this.idProofUrl,
    this.address,
    this.qrCodeUrl,
    this.qrData,
    required this.createdAt,
    required this.updatedAt,
    this.lastLogin,
    this.isActive = true,
    this.rejectionReason,
  });

  // Helper to safely parse Firestore Timestamp, String, or int into DateTime
  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is String) {
      return DateTime.tryParse(value);
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }

  // Factory constructor from Firestore document
  factory UserProfile.fromFirestore(Map<String, dynamic> data, String id) {
    return UserProfile(
      id: id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      phone: data['phone'],
      role: data['role'] ?? 'student',
      status: data['status'] ?? 'pending',
      subscriptionStatus: data['subscription_status'] ?? 'inactive',
      subscriptionType: data['subscription_type'],
      subscriptionStart: _parseTimestamp(data['subscription_start']),
      subscriptionEnd: _parseTimestamp(data['subscription_end']),
      profilePictureUrl: data['profile_picture_url'],
      idProofUrl: data['id_proof_url'],
      address: data['address'],
      qrCodeUrl: data['qr_code_url'],
      qrData: data['qr_data'],
      createdAt: _parseTimestamp(data['created_at']) ?? DateTime.now(),
      updatedAt: _parseTimestamp(data['updated_at']) ?? DateTime.now(),
      lastLogin: _parseTimestamp(data['last_login']),
      isActive: data['is_active'] ?? true,
      rejectionReason: data['rejection_reason'],
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'role': role,
      'status': status,
      'subscription_status': subscriptionStatus,
      'subscription_type': subscriptionType,
      'subscription_start': subscriptionStart?.toIso8601String(),
      'subscription_end': subscriptionEnd?.toIso8601String(),
      'profile_picture_url': profilePictureUrl,
      'id_proof_url': idProofUrl,
      'address': address,
      'qr_code_url': qrCodeUrl,
      'qr_data': qrData,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
      'is_active': isActive,
      'rejection_reason': rejectionReason,
    };
  }

  // Copy with method for updates
  UserProfile copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    String? role,
    String? status,
    String? subscriptionStatus,
    String? subscriptionType,
    DateTime? subscriptionStart,
    DateTime? subscriptionEnd,
    String? profilePictureUrl,
    String? idProofUrl,
    String? address,
    String? qrCodeUrl,
    String? qrData,
    DateTime? updatedAt,
    DateTime? lastLogin,
    bool? isActive,
    String? rejectionReason,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      subscriptionStart: subscriptionStart ?? this.subscriptionStart,
      subscriptionEnd: subscriptionEnd ?? this.subscriptionEnd,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      idProofUrl: idProofUrl ?? this.idProofUrl,
      address: address ?? this.address,
      qrCodeUrl: qrCodeUrl ?? this.qrCodeUrl,
      qrData: qrData ?? this.qrData,
      createdAt: this.createdAt, // Required field - keep original value
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
      rejectionReason: rejectionReason ?? this.rejectionReason,
    );
  }

  // Helper getters (keep existing ones and add new ones)
  bool get isSubscriptionActive => 
      subscriptionStatus == 'active' && 
      subscriptionEnd != null && 
      subscriptionEnd!.isAfter(DateTime.now());

  bool get isSubscriptionExpiring => 
      isSubscriptionActive && 
      subscriptionEnd!.difference(DateTime.now()).inDays <= 7;

  bool get isVerified => status == 'verified';
  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';
  bool get isSuspended => status == 'suspended';
  bool get isAdmin => role == 'admin';
  bool get isStudent => role == 'student';
}
