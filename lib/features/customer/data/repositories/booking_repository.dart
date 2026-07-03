import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hunarlink/features/customer/data/models/booking_model.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(FirebaseFirestore.instance);
});

class BookingRepository {
  final FirebaseFirestore _firestore;
  BookingRepository(this._firestore);

  CollectionReference get _bookings => _firestore.collection('bookings');

  Future<String> createBooking(BookingModel booking) async {
    final doc = await _bookings.add(booking.toMap());
    return doc.id;
  }

  Stream<List<BookingModel>> watchCustomerBookings(String customerId) {
    return _bookings
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => BookingModel.fromSnapshot(d))
            .toList());
  }

  Stream<BookingModel?> watchBooking(String bookingId) {
    return _bookings.doc(bookingId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return BookingModel.fromSnapshot(doc);
    });
  }

  Future<void> cancelBooking(String bookingId) async {
    await _bookings.doc(bookingId).update({'status': 'cancelled'});
  }
}