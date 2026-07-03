import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hunarlink/features/worker/data/models/worker_model.dart';

final workerRepositoryProvider = Provider<WorkerRepository>((ref) {
  return WorkerRepository(FirebaseFirestore.instance);
});

class WorkerRepository {
  final FirebaseFirestore _firestore;
  WorkerRepository(this._firestore);

  CollectionReference get _workers => _firestore.collection('workers');
  CollectionReference get _bookings => _firestore.collection('bookings');

  // Create or fully overwrite a worker profile (used by profile setup).
  Future<void> saveProfile(WorkerModel worker) async {
    await _workers.doc(worker.uid).set(worker.toMap());
    await _firestore
        .collection('users')
        .doc(worker.uid)
        .update({'role': 'worker'});
  }

  // One-time fetch.
  Future<WorkerModel?> getWorker(String uid) async {
    final doc = await _workers.doc(uid).get();
    if (!doc.exists) return null;
    return WorkerModel.fromSnapshot(doc);
  }

  // Real-time worker profile stream — used by dashboard/profile screens.
  Stream<WorkerModel?> watchWorker(String uid) {
    return _workers.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return WorkerModel.fromSnapshot(doc);
    });
  }

  // All available workers, optionally filtered by skill/city.
  // Used by customer home screen.
  Stream<List<WorkerModel>> watchAvailableWorkers({String? skill, String? city}) {
    Query query = _workers.where('isAvailable', isEqualTo: true);

    if (skill != null && skill.isNotEmpty) {
      query = query.where('skills', arrayContains: skill);
    }
    if (city != null && city.isNotEmpty) {
      query = query.where('city', isEqualTo: city);
    }

    return query.snapshots().map((snap) =>
        snap.docs.map((d) => WorkerModel.fromSnapshot(d)).toList());
  }

  Future<void> setAvailability(String uid, bool isAvailable) async {
    await _workers.doc(uid).update({'isAvailable': isAvailable});
  }

  // Pending booking requests for a worker.
  Stream<QuerySnapshot> watchPendingRequests(String uid) {
    return _bookings
        .where('workerId', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Jobs by status — used by My Jobs / Earnings screens.
  Stream<QuerySnapshot> watchJobsByStatus(String uid, String status) {
    return _bookings
        .where('workerId', isEqualTo: uid)
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> acceptBooking(String bookingId) async {
    await _bookings.doc(bookingId).update({'status': 'accepted'});
  }

  Future<void> declineBooking(String bookingId) async {
    await _bookings.doc(bookingId).update({'status': 'declined'});
  }

  // Marks a job complete and atomically updates worker stats
  // (totalJobs, completedJobs, totalEarnings) in one transaction
  // so counts never drift out of sync with bookings.
  Future<void> completeJob({
    required String bookingId,
    required String workerId,
    required double earning,
  }) async {
    final bookingRef = _bookings.doc(bookingId);
    final workerRef = _workers.doc(workerId);

    await _firestore.runTransaction((tx) async {
      final workerSnap = await tx.get(workerRef);
      final data = workerSnap.data() as Map<String, dynamic>? ?? {};

      final currentTotal = (data['totalJobs'] ?? 0) as int;
      final currentCompleted = (data['completedJobs'] ?? 0) as int;
      final currentEarnings = (data['totalEarnings'] ?? 0.0).toDouble();

      tx.update(bookingRef, {
        'status': 'completed',
        'earning': earning,
        'completedAt': FieldValue.serverTimestamp(),
      });

      tx.update(workerRef, {
        'totalJobs': currentTotal + 1,
        'completedJobs': currentCompleted + 1,
        'totalEarnings': currentEarnings + earning,
      });
    });
  }

  Future<void> cancelJob(String bookingId, String workerId) async {
    final bookingRef = _bookings.doc(bookingId);
    final workerRef = _workers.doc(workerId);

    await _firestore.runTransaction((tx) async {
      final workerSnap = await tx.get(workerRef);
      final data = workerSnap.data() as Map<String, dynamic>? ?? {};

      final currentTotal = (data['totalJobs'] ?? 0) as int;
      final currentCancelled = (data['cancelledJobs'] ?? 0) as int;

      tx.update(bookingRef, {'status': 'cancelled'});
      tx.update(workerRef, {
        'totalJobs': currentTotal + 1,
        'cancelledJobs': currentCancelled + 1,
      });
    });
  }
}