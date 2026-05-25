import 'package:cloud_firestore/cloud_firestore.dart';

enum BloodType {
  aPositive,
  aNegative,
  bPositive,
  bNegative,
  abPositive,
  abNegative,
  oPositive,
  oNegative,
  unknown,
}

class MedicalProfileModel {
  final String id;
  final String userId;
  final BloodType bloodType;
  final List<String> allergies;
  final List<Medication> medications;
  final List<String> medicalConditions;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? insuranceProvider;
  final String? insuranceNumber;
  final String? doctorName;
  final String? doctorPhone;
  final double? weight;
  final double? height;
  final DateTime? dateOfBirth;
  final String? organDonorStatus;
  final String? qrCodeData;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata;

  MedicalProfileModel({
    required this.id,
    required this.userId,
    required this.bloodType,
    this.allergies = const [],
    this.medications = const [],
    this.medicalConditions = const [],
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.insuranceProvider,
    this.insuranceNumber,
    this.doctorName,
    this.doctorPhone,
    this.weight,
    this.height,
    this.dateOfBirth,
    this.organDonorStatus,
    this.qrCodeData,
    required this.createdAt,
    required this.updatedAt,
    this.metadata,
  });

  factory MedicalProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicalProfileModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      bloodType: BloodType.values.firstWhere(
        (e) => e.name == data['bloodType'],
        orElse: () => BloodType.unknown,
      ),
      allergies: data['allergies'] != null
          ? List<String>.from(data['allergies'])
          : [],
      medications: data['medications'] != null
          ? (data['medications'] as List)
              .map((e) => Medication.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
      medicalConditions: data['medicalConditions'] != null
          ? List<String>.from(data['medicalConditions'])
          : [],
      emergencyContactName: data['emergencyContactName'],
      emergencyContactPhone: data['emergencyContactPhone'],
      insuranceProvider: data['insuranceProvider'],
      insuranceNumber: data['insuranceNumber'],
      doctorName: data['doctorName'],
      doctorPhone: data['doctorPhone'],
      weight: data['weight']?.toDouble(),
      height: data['height']?.toDouble(),
      dateOfBirth: data['dateOfBirth'] != null
          ? (data['dateOfBirth'] as Timestamp).toDate()
          : null,
      organDonorStatus: data['organDonorStatus'],
      qrCodeData: data['qrCodeData'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'bloodType': bloodType.name,
      'allergies': allergies,
      'medications': medications.map((e) => e.toJson()).toList(),
      'medicalConditions': medicalConditions,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'insuranceProvider': insuranceProvider,
      'insuranceNumber': insuranceNumber,
      'doctorName': doctorName,
      'doctorPhone': doctorPhone,
      'weight': weight,
      'height': height,
      'dateOfBirth': dateOfBirth != null
          ? Timestamp.fromDate(dateOfBirth!)
          : null,
      'organDonorStatus': organDonorStatus,
      'qrCodeData': qrCodeData,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'metadata': metadata,
    };
  }

  MedicalProfileModel copyWith({
    String? id,
    String? userId,
    BloodType? bloodType,
    List<String>? allergies,
    List<Medication>? medications,
    List<String>? medicalConditions,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? insuranceProvider,
    String? insuranceNumber,
    String? doctorName,
    String? doctorPhone,
    double? weight,
    double? height,
    DateTime? dateOfBirth,
    String? organDonorStatus,
    String? qrCodeData,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return MedicalProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      bloodType: bloodType ?? this.bloodType,
      allergies: allergies ?? this.allergies,
      medications: medications ?? this.medications,
      medicalConditions: medicalConditions ?? this.medicalConditions,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      insuranceProvider: insuranceProvider ?? this.insuranceProvider,
      insuranceNumber: insuranceNumber ?? this.insuranceNumber,
      doctorName: doctorName ?? this.doctorName,
      doctorPhone: doctorPhone ?? this.doctorPhone,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      organDonorStatus: organDonorStatus ?? this.organDonorStatus,
      qrCodeData: qrCodeData ?? this.qrCodeData,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }
}

class Medication {
  final String name;
  final String? dosage;
  final String? frequency;
  final String? notes;

  Medication({
    required this.name,
    this.dosage,
    this.frequency,
    this.notes,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      name: json['name'] ?? '',
      dosage: json['dosage'],
      frequency: json['frequency'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'notes': notes,
    };
  }

  Medication copyWith({
    String? name,
    String? dosage,
    String? frequency,
    String? notes,
  }) {
    return Medication(
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      notes: notes ?? this.notes,
    );
  }
}
