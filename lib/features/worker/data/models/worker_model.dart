import 'package:cloud_firestore/cloud_firestore.dart';

class WorkerModel {
  final String uid;
  final String name;
  final String phone;
  final String city;
  final String cnicNumber;
  final int experience;
  final List<String> skills;
  final int trustScore;
  final int totalJobs;
  final int completedJobs;
  final int cancelledJobs;
  final double avgRating;
  final bool isVerified;
  final bool isAvailable;
  final double totalEarnings;
  final DateTime? createdAt;

  const WorkerModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.city,
    required this.cnicNumber,
    required this.experience,
    required this.skills,
    this.trustScore = 50,
    this.totalJobs = 0,
    this.completedJobs = 0,
    this.cancelledJobs = 0,
    this.avgRating = 0.0,
    this.isVerified = false,
    this.isAvailable = true,
    this.totalEarnings = 0.0,
    this.createdAt,
  });

  // Cancel rate as a percentage (0-100), computed from totals.
  // Avoids storing a derived value that can drift out of sync.
  double get cancelRate {
    if (totalJobs == 0) return 0.0;
    return (cancelledJobs / totalJobs) * 100;
  }

  factory WorkerModel.fromMap(Map<String, dynamic> map, String docId) {
    return WorkerModel(
      uid: docId,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      city: map['city'] ?? '',
      cnicNumber: map['cnicNumber'] ?? '',
      experience: (map['experience'] ?? 0) is int
          ? map['experience'] ?? 0
          : int.tryParse('${map['experience']}') ?? 0,
      skills: List<String>.from(map['skills'] ?? []),
      trustScore: (map['trustScore'] ?? 50) as int,
      totalJobs: (map['totalJobs'] ?? 0) as int,
      completedJobs: (map['completedJobs'] ?? 0) as int,
      cancelledJobs: (map['cancelledJobs'] ?? 0) as int,
      avgRating: (map['avgRating'] ?? 0.0).toDouble(),
      isVerified: map['isVerified'] ?? false,
      isAvailable: map['isAvailable'] ?? true,
      totalEarnings: (map['totalEarnings'] ?? 0.0).toDouble(),
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  factory WorkerModel.fromSnapshot(DocumentSnapshot doc) {
    return WorkerModel.fromMap(
      doc.data() as Map<String, dynamic>,
      doc.id,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'city': city,
      'cnicNumber': cnicNumber,
      'experience': experience,
      'skills': skills,
      'trustScore': trustScore,
      'totalJobs': totalJobs,
      'completedJobs': completedJobs,
      'cancelledJobs': cancelledJobs,
      'avgRating': avgRating,
      'isVerified': isVerified,
      'isAvailable': isAvailable,
      'totalEarnings': totalEarnings,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  WorkerModel copyWith({
    String? name,
    String? phone,
    String? city,
    String? cnicNumber,
    int? experience,
    List<String>? skills,
    int? trustScore,
    int? totalJobs,
    int? completedJobs,
    int? cancelledJobs,
    double? avgRating,
    bool? isVerified,
    bool? isAvailable,
    double? totalEarnings,
  }) {
    return WorkerModel(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      cnicNumber: cnicNumber ?? this.cnicNumber,
      experience: experience ?? this.experience,
      skills: skills ?? this.skills,
      trustScore: trustScore ?? this.trustScore,
      totalJobs: totalJobs ?? this.totalJobs,
      completedJobs: completedJobs ?? this.completedJobs,
      cancelledJobs: cancelledJobs ?? this.cancelledJobs,
      avgRating: avgRating ?? this.avgRating,
      isVerified: isVerified ?? this.isVerified,
      isAvailable: isAvailable ?? this.isAvailable,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      createdAt: createdAt,
    );
  }
}