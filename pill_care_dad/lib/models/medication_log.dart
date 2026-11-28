import 'package:cloud_firestore/cloud_firestore.dart';

class MedicationLog {
  final String id;
  final String medName;
  final String dosage;
  final DateTime takenAt;
  final String imageUrl;

  MedicationLog({
    required this.id,
    required this.medName,
    required this.dosage,
    required this.takenAt,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
    'med_name': medName,
    'dosage': dosage,
    'taken_at': Timestamp.fromDate(takenAt),
    'image_url': imageUrl,
  };

  factory MedicationLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicationLog(
      id: doc.id,
      medName: data['med_name'] ?? '',
      dosage: data['dosage'] ?? '',
      takenAt: (data['taken_at'] as Timestamp).toDate(),
      imageUrl: data['image_url'] ?? '',
    );
  }
}
