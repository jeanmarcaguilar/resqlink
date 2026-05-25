import 'package:cloud_firestore/cloud_firestore.dart';

enum AlertType {
  weather,
  earthquake,
  flood,
  fire,
  tsunami,
  hurricane,
  tornado,
  amber,
  civilEmergency,
}

enum AlertSeverity {
  low,
  moderate,
  high,
  extreme,
}

class AlertModel {
  final String id;
  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String description;
  final String? details;
  final GeoPoint? location;
  final String? area;
  final DateTime issuedAt;
  final DateTime? expiresAt;
  final String? source;
  final List<String>? affectedAreas;
  final List<String>? evacuationRoutes;
  final String? shelterLocations;
  final bool isActive;
  final Map<String, dynamic>? metadata;

  AlertModel({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.description,
    this.details,
    this.location,
    this.area,
    required this.issuedAt,
    this.expiresAt,
    this.source,
    this.affectedAreas,
    this.evacuationRoutes,
    this.shelterLocations,
    this.isActive = true,
    this.metadata,
  });

  factory AlertModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AlertModel(
      id: doc.id,
      type: AlertType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => AlertType.weather,
      ),
      severity: AlertSeverity.values.firstWhere(
        (e) => e.name == data['severity'],
        orElse: () => AlertSeverity.moderate,
      ),
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      details: data['details'],
      location: data['location'],
      area: data['area'],
      issuedAt: (data['issuedAt'] as Timestamp).toDate(),
      expiresAt: data['expiresAt'] != null
          ? (data['expiresAt'] as Timestamp).toDate()
          : null,
      source: data['source'],
      affectedAreas: data['affectedAreas'] != null
          ? List<String>.from(data['affectedAreas'])
          : null,
      evacuationRoutes: data['evacuationRoutes'] != null
          ? List<String>.from(data['evacuationRoutes'])
          : null,
      shelterLocations: data['shelterLocations'],
      isActive: data['isActive'] ?? true,
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type.name,
      'severity': severity.name,
      'title': title,
      'description': description,
      'details': details,
      'location': location,
      'area': area,
      'issuedAt': Timestamp.fromDate(issuedAt),
      'expiresAt': expiresAt != null
          ? Timestamp.fromDate(expiresAt!)
          : null,
      'source': source,
      'affectedAreas': affectedAreas,
      'evacuationRoutes': evacuationRoutes,
      'shelterLocations': shelterLocations,
      'isActive': isActive,
      'metadata': metadata,
    };
  }

  AlertModel copyWith({
    String? id,
    AlertType? type,
    AlertSeverity? severity,
    String? title,
    String? description,
    String? details,
    GeoPoint? location,
    String? area,
    DateTime? issuedAt,
    DateTime? expiresAt,
    String? source,
    List<String>? affectedAreas,
    List<String>? evacuationRoutes,
    String? shelterLocations,
    bool? isActive,
    Map<String, dynamic>? metadata,
  }) {
    return AlertModel(
      id: id ?? this.id,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      description: description ?? this.description,
      details: details ?? this.details,
      location: location ?? this.location,
      area: area ?? this.area,
      issuedAt: issuedAt ?? this.issuedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      source: source ?? this.source,
      affectedAreas: affectedAreas ?? this.affectedAreas,
      evacuationRoutes: evacuationRoutes ?? this.evacuationRoutes,
      shelterLocations: shelterLocations ?? this.shelterLocations,
      isActive: isActive ?? this.isActive,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get isExtreme => severity == AlertSeverity.extreme;
  bool get isHigh => severity == AlertSeverity.high || severity == AlertSeverity.extreme;
}
