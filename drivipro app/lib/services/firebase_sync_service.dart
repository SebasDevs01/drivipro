import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/analyzed_trip.dart';
import '../models/trip_rule.dart';

/// Capa de integración preparada para Firebase Auth y Cloud Firestore.
/// Permite respaldar reglas de tarifa e historial de viajes cuando Firebase esté inicializado.
class FirebaseSyncService {
  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  String? get currentUserId => _auth?.currentUser?.uid;

  Future<void> syncUserRules(TripRule rules) async {
    final uid = currentUserId;
    final db = _firestore;
    if (uid == null || db == null) return;

    try {
      await db.collection('drivers').doc(uid).set({
        'rules': rules.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // No bloquear la app si Firestore no está disponible u offline
    }
  }

  Future<void> logAnalyzedTrip(AnalyzedTrip trip) async {
    final uid = currentUserId;
    final db = _firestore;
    if (uid == null || db == null) return;

    try {
      await db
          .collection('drivers')
          .doc(uid)
          .collection('analyzed_trips')
          .doc(trip.id)
          .set(trip.toMap());
    } catch (_) {
      // No bloquear la app si Firestore no está disponible u offline
    }
  }
}
