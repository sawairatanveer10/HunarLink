import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hunarlink/features/customer/data/models/booking_model.dart';
import 'package:hunarlink/features/customer/data/repositories/booking_repository.dart';

final customerBookingsProvider = StreamProvider<List<BookingModel>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();
  return ref.watch(bookingRepositoryProvider).watchCustomerBookings(uid);
});