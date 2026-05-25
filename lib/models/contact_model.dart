import 'package:cloud_firestore/cloud_firestore.dart';

class ContactModel {
  final String id;
  final String userId;
  final String name;
  final String phoneNumber;
  final String? email;
  final String? relationship;
  final bool isEmergencyContact;
  final String? groupId;
  final DateTime createdAt;
  final DateTime? lastContactedAt;
  final Map<String, dynamic>? metadata;

  ContactModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.phoneNumber,
    this.email,
    this.relationship,
    this.isEmergencyContact = false,
    this.groupId,
    required this.createdAt,
    this.lastContactedAt,
    this.metadata,
  });

  factory ContactModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ContactModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      email: data['email'],
      relationship: data['relationship'],
      isEmergencyContact: data['isEmergencyContact'] ?? false,
      groupId: data['groupId'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastContactedAt: data['lastContactedAt'] != null
          ? (data['lastContactedAt'] as Timestamp).toDate()
          : null,
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'phoneNumber': phoneNumber,
      'email': email,
      'relationship': relationship,
      'isEmergencyContact': isEmergencyContact,
      'groupId': groupId,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastContactedAt': lastContactedAt != null
          ? Timestamp.fromDate(lastContactedAt!)
          : null,
      'metadata': metadata,
    };
  }

  ContactModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? phoneNumber,
    String? email,
    String? relationship,
    bool? isEmergencyContact,
    String? groupId,
    DateTime? createdAt,
    DateTime? lastContactedAt,
    Map<String, dynamic>? metadata,
  }) {
    return ContactModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      relationship: relationship ?? this.relationship,
      isEmergencyContact: isEmergencyContact ?? this.isEmergencyContact,
      groupId: groupId ?? this.groupId,
      createdAt: createdAt ?? this.createdAt,
      lastContactedAt: lastContactedAt ?? this.lastContactedAt,
      metadata: metadata ?? this.metadata,
    );
  }
}

class ContactGroupModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final DateTime createdAt;
  final Map<String, dynamic>? metadata;

  ContactGroupModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.createdAt,
    this.metadata,
  });

  factory ContactGroupModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ContactGroupModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      description: data['description'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'metadata': metadata,
    };
  }

  ContactGroupModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    DateTime? createdAt,
    Map<String, dynamic>? metadata,
  }) {
    return ContactGroupModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
    );
  }
}
