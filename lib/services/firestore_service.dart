import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/emergency_model.dart';
import '../models/contact_model.dart';
import '../models/medical_profile_model.dart';
import '../models/alert_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User Operations
  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Stream<UserModel?> getUserStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromFirestore(doc) : null);
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .update(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  // Emergency Operations
  Future<void> createEmergency(EmergencyModel emergency) async {
    try {
      await _firestore
          .collection('emergencies')
          .doc(emergency.id)
          .set(emergency.toFirestore());
    } catch (e) {
      throw Exception('Failed to create emergency: $e');
    }
  }

  Future<EmergencyModel?> getEmergency(String emergencyId) async {
    try {
      final doc =
          await _firestore.collection('emergencies').doc(emergencyId).get();
      if (doc.exists) {
        return EmergencyModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get emergency: $e');
    }
  }

  Stream<EmergencyModel?> getEmergencyStream(String emergencyId) {
    return _firestore
        .collection('emergencies')
        .doc(emergencyId)
        .snapshots()
        .map((doc) => doc.exists ? EmergencyModel.fromFirestore(doc) : null);
  }

  Stream<List<EmergencyModel>> getActiveEmergencies() {
    return _firestore
        .collection('emergencies')
        .where('status', whereIn: [
          EmergencyStatus.pending.name,
          EmergencyStatus.assigned.name,
          EmergencyStatus.inProgress.name,
        ])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => EmergencyModel.fromFirestore(doc)).toList());
  }

  Stream<List<EmergencyModel>> getUserEmergencies(String userId) {
    return _firestore
        .collection('emergencies')
        .where('civilianId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => EmergencyModel.fromFirestore(doc)).toList());
  }

  Stream<List<EmergencyModel>> getResponderEmergencies(String responderId) {
    return _firestore
        .collection('emergencies')
        .where('assignedResponderId', isEqualTo: responderId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => EmergencyModel.fromFirestore(doc)).toList());
  }

  Future<void> updateEmergency(EmergencyModel emergency) async {
    try {
      await _firestore
          .collection('emergencies')
          .doc(emergency.id)
          .update(emergency.toFirestore());
    } catch (e) {
      throw Exception('Failed to update emergency: $e');
    }
  }

  // Contact Operations
  Future<void> createContact(ContactModel contact) async {
    try {
      await _firestore
          .collection('contacts')
          .doc(contact.id)
          .set(contact.toFirestore());
    } catch (e) {
      throw Exception('Failed to create contact: $e');
    }
  }

  Future<void> updateContact(ContactModel contact) async {
    try {
      await _firestore
          .collection('contacts')
          .doc(contact.id)
          .update(contact.toFirestore());
    } catch (e) {
      throw Exception('Failed to update contact: $e');
    }
  }

  Future<void> deleteContact(String contactId) async {
    try {
      await _firestore.collection('contacts').doc(contactId).delete();
    } catch (e) {
      throw Exception('Failed to delete contact: $e');
    }
  }

  Stream<List<ContactModel>> getUserContacts(String userId) {
    return _firestore
        .collection('contacts')
        .where('userId', isEqualTo: userId)
        .orderBy('name')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList());
  }

  Stream<List<ContactModel>> getEmergencyContacts(String userId) {
    return _firestore
        .collection('contacts')
        .where('userId', isEqualTo: userId)
        .where('isEmergencyContact', isEqualTo: true)
        .orderBy('name')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ContactModel.fromFirestore(doc)).toList());
  }

  // Medical Profile Operations
  Future<void> createMedicalProfile(MedicalProfileModel profile) async {
    try {
      await _firestore
          .collection('medicalProfiles')
          .doc(profile.id)
          .set(profile.toFirestore());
    } catch (e) {
      throw Exception('Failed to create medical profile: $e');
    }
  }

  Future<MedicalProfileModel?> getMedicalProfile(String userId) async {
    try {
      final query = await _firestore
          .collection('medicalProfiles')
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return MedicalProfileModel.fromFirestore(query.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get medical profile: $e');
    }
  }

  Future<void> updateMedicalProfile(MedicalProfileModel profile) async {
    try {
      await _firestore
          .collection('medicalProfiles')
          .doc(profile.id)
          .update(profile.toFirestore());
    } catch (e) {
      throw Exception('Failed to update medical profile: $e');
    }
  }

  // Alert Operations
  Stream<List<AlertModel>> getActiveAlerts() {
    return _firestore
        .collection('alerts')
        .where('isActive', isEqualTo: true)
        .where('expiresAt', isGreaterThan: DateTime.now())
        .orderBy('issuedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => AlertModel.fromFirestore(doc)).toList());
  }

  Stream<List<AlertModel>> getAlertsByLocation(GeoPoint location, double radius) {
    // This would require a geohash-based query for production
    // For now, return all active alerts
    return getActiveAlerts();
  }

  // Responder Operations
  Stream<List<UserModel>> getNearbyResponders(GeoPoint location) {
    // This would require a geohash-based query for production
    // For now, return all on-duty responders
    return _firestore
        .collection('users')
        .where('role', isEqualTo: UserRole.responder.name)
        .where('isOnDuty', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  Future<void> updateResponderStatus(String responderId, bool isOnDuty) async {
    try {
      await _firestore.collection('users').doc(responderId).update({
        'isOnDuty': isOnDuty,
        'lastActiveAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update responder status: $e');
    }
  }

  Future<void> updateUserLocation(String userId, GeoPoint location) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'currentLocation': location,
        'lastActiveAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update user location: $e');
    }
  }
}
