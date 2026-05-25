import 'package:cloud_firestore/cloud_firestore.dart';

enum EmergencyCategory {
  medical,
  fire,
  crime,
  accident,
  disaster,
  threat,
}

enum EmergencyStatus {
  pending,
  assigned,
  inProgress,
  resolved,
  cancelled,
}

class EmergencyModel {
  final String id;
  final String civilianId;
  final String? civilianName;
  final String? civilianPhone;
  final EmergencyCategory category;
  final EmergencyStatus status;
  final String? description;
  final GeoPoint location;
  final String? address;
  final String? assignedResponderId;
  final String? assignedResponderName;
  final DateTime createdAt;
  final DateTime? assignedAt;
  final DateTime? resolvedAt;
  final String? estimatedArrival;
  final double? distanceToResponder;
  final List<String>? imageUrls;
  final bool isUrgent;
  final Map<String, dynamic>? metadata;

  EmergencyModel({
    required this.id,
    required this.civilianId,
    this.civilianName,
    this.civilianPhone,
    required this.category,
    required this.status,
    this.description,
    required this.location,
    this.address,
    this.assignedResponderId,
    this.assignedResponderName,
    required this.createdAt,
    this.assignedAt,
    this.resolvedAt,
    this.estimatedArrival,
    this.distanceToResponder,
    this.imageUrls,
    this.isUrgent = false,
    this.metadata,
  });

  factory EmergencyModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EmergencyModel(
      id: doc.id,
      civilianId: data['civilianId'] ?? '',
      civilianName: data['civilianName'],
      civilianPhone: data['civilianPhone'],
      category: EmergencyCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => EmergencyCategory.medical,
      ),
      status: EmergencyStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => EmergencyStatus.pending,
      ),
      description: data['description'],
      location: data['location'] ?? const GeoPoint(0, 0),
      address: data['address'],
      assignedResponderId: data['assignedResponderId'],
      assignedResponderName: data['assignedResponderName'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      assignedAt: data['assignedAt'] != null
          ? (data['assignedAt'] as Timestamp).toDate()
          : null,
      resolvedAt: data['resolvedAt'] != null
          ? (data['resolvedAt'] as Timestamp).toDate()
          : null,
      estimatedArrival: data['estimatedArrival'],
      distanceToResponder: data['distanceToResponder']?.toDouble(),
      imageUrls: data['imageUrls'] != null
          ? List<String>.from(data['imageUrls'])
          : null,
      isUrgent: data['isUrgent'] ?? false,
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'civilianId': civilianId,
      'civilianName': civilianName,
      'civilianPhone': civilianPhone,
      'category': category.name,
      'status': status.name,
      'description': description,
      'location': location,
      'address': address,
      'assignedResponderId': assignedResponderId,
      'assignedResponderName': assignedResponderName,
      'createdAt': Timestamp.fromDate(createdAt),
      'assignedAt': assignedAt != null
          ? Timestamp.fromDate(assignedAt!)
          : null,
      'resolvedAt': resolvedAt != null
          ? Timestamp.fromDate(resolvedAt!)
          : null,
      'estimatedArrival': estimatedArrival,
      'distanceToResponder': distanceToResponder,
      'imageUrls': imageUrls,
      'isUrgent': isUrgent,
      'metadata': metadata,
    };
  }

  EmergencyModel copyWith({
    String? id,
    String? civilianId,
    String? civilianName,
    String? civilianPhone,
    EmergencyCategory? category,
    EmergencyStatus? status,
    String? description,
    GeoPoint? location,
    String? address,
    String? assignedResponderId,
    String? assignedResponderName,
    DateTime? createdAt,
    DateTime? assignedAt,
    DateTime? resolvedAt,
    String? estimatedArrival,
    double? distanceToResponder,
    List<String>? imageUrls,
    bool? isUrgent,
    Map<String, dynamic>? metadata,
  }) {
    return EmergencyModel(
      id: id ?? this.id,
      civilianId: civilianId ?? this.civilianId,
      civilianName: civilianName ?? this.civilianName,
      civilianPhone: civilianPhone ?? this.civilianPhone,
      category: category ?? this.category,
      status: status ?? this.status,
      description: description ?? this.description,
      location: location ?? this.location,
      address: address ?? this.address,
      assignedResponderId: assignedResponderId ?? this.assignedResponderId,
      assignedResponderName: assignedResponderName ?? this.assignedResponderName,
      createdAt: createdAt ?? this.createdAt,
      assignedAt: assignedAt ?? this.assignedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      estimatedArrival: estimatedArrival ?? this.estimatedArrival,
      distanceToResponder: distanceToResponder ?? this.distanceToResponder,
      imageUrls: imageUrls ?? this.imageUrls,
      isUrgent: isUrgent ?? this.isUrgent,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isAssigned => status == EmergencyStatus.assigned;
  bool get isInProgress => status == EmergencyStatus.inProgress;
  bool get isResolved => status == EmergencyStatus.resolved;
  bool get isCancelled => status == EmergencyStatus.cancelled;
  bool get isActive => status == EmergencyStatus.pending ||
                       status == EmergencyStatus.assigned ||
                       status == EmergencyStatus.inProgress;
}
