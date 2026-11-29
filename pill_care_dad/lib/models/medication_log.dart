import 'package:cloud_firestore/cloud_firestore.dart';

class MedicationLog {
  final String id;
  final String medName;
  final String strengthMg; // Lưu lại hàm lượng mg tại thời điểm uống
  final String dosage;
  final DateTime takenAt;
  final String imageUrl;

  MedicationLog({
    required this.id,
    required this.medName,
    required this.strengthMg,
    required this.dosage,
    required this.takenAt,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() => {
    'med_name': medName,
    'strength_mg': strengthMg,
    'dosage': dosage,
    'taken_at': Timestamp.fromDate(takenAt),
    'image_url': imageUrl,
  };

  factory MedicationLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MedicationLog(
      id: doc.id,
      medName: data['med_name'] ?? '',
      strengthMg: data['strength_mg'] ?? '',
      dosage: data['dosage'] ?? '',
      takenAt: (data['taken_at'] as Timestamp).toDate(),
      imageUrl: data['image_url'] ?? '',
    );
  }
}
