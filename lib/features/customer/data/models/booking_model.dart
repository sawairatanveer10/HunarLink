import 'package:cloud_firestore/cloud_firestore.dart';

enum BookingStatus { pending, accepted, declined, completed, cancelled }

class BookingModel {
  final String id;
  final String customerId;
  final String workerId;
  final String workerName;
  final String category;
  final String address;
  final String description;
  final BookingStatus status;
  final double earning;
  final DateTime scheduledAt;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const BookingModel({
    required this.id,
    required this.customerId,
    required this.workerId,
    required this.workerName,
    required this.category,
    required this.address,
    required this.description,
    required this.status,
    required this.scheduledAt,
    this.earning = 0.0,
    this.createdAt,
    this.completedAt,
  });

  static BookingStatus _parseStatus(String s) {
    switch (s) {
      case 'accepted': return BookingStatus.accepted;
      case 'declined': return BookingStatus.declined;
      case 'completed': return BookingStatus.completed;
      case 'cancelled': return BookingStatus.cancelled;
      default: return BookingStatus.pending;
    }
  }

  String get statusLabel {
    switch (status) {
      case BookingStatus.accepted: return 'Accepted';
      case BookingStatus.declined: return 'Declined';
      case BookingStatus.completed: return 'Completed';
      case BookingStatus.cancelled: return 'Cancelled';
      default: return 'Pending';
    }
  }

  factory BookingModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      customerId: data['customerId'] ?? '',
      workerId: data['workerId'] ?? '',
      workerName: data['workerName'] ?? '',
      category: data['category'] ?? '',
      address: data['address'] ?? '',
      description: data['description'] ?? '',
      status: _parseStatus(data['status'] ?? 'pending'),
      earning: (data['earning'] ?? 0.0).toDouble(),
      scheduledAt: data['scheduledAt'] is Timestamp
          ? (data['scheduledAt'] as Timestamp).toDate()
          : DateTime.now(),
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] is Timestamp
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    'customerId': customerId,
    'workerId': workerId,
    'workerName': workerName,
    'category': category,
    'address': address,
    'description': description,
    'status': status.name,
    'earning': earning,
    'scheduledAt': Timestamp.fromDate(scheduledAt),
    'createdAt': FieldValue.serverTimestamp(),
  };
}