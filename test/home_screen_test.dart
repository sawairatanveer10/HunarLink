import 'package:flutter_test/flutter_test.dart';
import 'package:hunarlink/features/customer/presentation/screens/home_screen.dart';

void main() {
  test('parses a Firestore worker document into a home-screen worker model', () {
    final worker = parseWorkerFromFirestoreData(
      'worker-123',
      {
        'name': 'Ahmed Khan',
        'skills': ['Plumber', 'Electrician'],
        'avgRating': 4.8,
        'totalJobs': 42,
        'trustScore': 96,
      },
    );

    expect(worker.id, 'worker-123');
    expect(worker.name, 'Ahmed Khan');
    expect(worker.skill, 'Plumber, Electrician');
    expect(worker.rating, 4.8);
    expect(worker.jobs, 42);
    expect(worker.trust, 96);
  });
}
