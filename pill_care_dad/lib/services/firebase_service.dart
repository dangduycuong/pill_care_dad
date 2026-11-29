import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/medication_config.dart';
import '../models/medication_log.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference get _configRef =>
      _db.collection('settings').doc('current_medication');
  CollectionReference get _logsRef => _db.collection('medication_logs');

  Stream<MedicationConfig?> getMedicationConfigStream() {
    return _configRef.snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return MedicationConfig.fromMap(doc.data() as Map<String, dynamic>);
    });
  }

  Future<void> saveMedicationConfig(MedicationConfig config) async {
    await _configRef.set(config.toMap());
  }

  // Xác nhận đã uống thuốc: Mã hóa ảnh thành Base64 -> Lưu thẳng vào Firestore -> Trừ 1 viên

  Stream<List<MedicationLog>> getMedicationLogsStream() {
    return _logsRef
        .orderBy('taken_at', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MedicationLog.fromFirestore(doc))
              .toList(),
        );
  }

  // Hàm dọn sạch dữ liệu test (Chỉ còn xóa trên Firestore, gọn nhẹ hơn)
  Future<void> resetAllDevData() async {
    final logsSnapshot = await _logsRef.get();
    for (final doc in logsSnapshot.docs) {
      await doc.reference.delete();
    }
    await _configRef.delete();
  }

  // Xác nhận đã uống thuốc: Mã hóa ảnh thành Base64 -> Lưu thẳng vào Firestore -> Trừ 1 viên
  Future<void> confirmMedicationTaken({
    required MedicationConfig currentConfig,
    required File imageFile,
    required int doseIndexToday, // Cữ thứ mấy trong ngày (1, 2, 3...)
  }) async {
    final DateTime now = DateTime.now();
    final bytes = await imageFile.readAsBytes();
    final String base64Image = base64Encode(bytes);

    final newLog = MedicationLog(
      id: '',
      medName: currentConfig.medName,
      strengthMg: currentConfig.strengthMg,
      dosage:
          '${currentConfig.pillsPerDose} viên (Cữ $doseIndexToday/${currentConfig.dosesPerDay})',
      takenAt: now,
      imageUrl: base64Image,
    );
    await _logsRef.add(newLog.toMap());

    // Trừ đi đúng số viên của 1 lần uống (không để âm)
    final newRemaining =
        (currentConfig.remainingPills - currentConfig.pillsPerDose).clamp(
          0,
          currentConfig.totalPills,
        );

    await _configRef.update({'remaining_pills': newRemaining});
  }
}
