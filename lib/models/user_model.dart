import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  civilian,
  responder,
  admin,
}

enum ResponderType {
  police,
  firefighter,
  paramedic,
  searchAndRescue,
}

class UserModel {
  final String id;
  final String email;
  final String? fullName;
  final String? phoneNumber;
  final String? profileImageUrl;
  final UserRole role;
  final ResponderType? responderType;
  final bool isVerified;
  final bool isOnDuty;
  final DateTime createdAt;
  final DateTime? lastActiveAt;
  final GeoPoint? currentLocation;
  final Map<String, dynamic>? metadata;

  UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.phoneNumber,
    this.profileImageUrl,
    required this.role,
    this.responderType,
    this.isVerified = false,
    this.isOnDuty = false,
    required this.createdAt,
    this.lastActiveAt,
    this.currentLocation,
    this.metadata,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'],
      phoneNumber: data['phoneNumber'],
      profileImageUrl: data['profileImageUrl'],
      role: UserRole.values.firstWhere(
        (e) => e.name == data['role'],
        orElse: () => UserRole.civilian,
      ),
      responderType: data['responderType'] != null
          ? ResponderType.values.firstWhere(
              (e) => e.name == data['responderType'],
              orElse: () => ResponderType.paramedic,
            )
          : null,
      isVerified: data['isVerified'] ?? false,
      isOnDuty: data['isOnDuty'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastActiveAt: data['lastActiveAt'] != null
          ? (data['lastActiveAt'] as Timestamp).toDate()
          : null,
      currentLocation: data['currentLocation'],
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'role': role.name,
      'responderType': responderType?.name,
      'isVerified': isVerified,
      'isOnDuty': isOnDuty,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastActiveAt': lastActiveAt != null
          ? Timestamp.fromDate(lastActiveAt!)
          : null,
      'currentLocation': currentLocation,
      'metadata': metadata,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
    UserRole? role,
    ResponderType? responderType,
    bool? isVerified,
    bool? isOnDuty,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    GeoPoint? currentLocation,
    Map<String, dynamic>? metadata,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      role: role ?? this.role,
      responderType: responderType ?? this.responderType,
      isVerified: isVerified ?? this.isVerified,
      isOnDuty: isOnDuty ?? this.isOnDuty,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      currentLocation: currentLocation ?? this.currentLocation,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isResponder => role == UserRole.responder;
  bool get isAdmin => role == UserRole.admin;
  bool get isCivilian => role == UserRole.civilian;
}
