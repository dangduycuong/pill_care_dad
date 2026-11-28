import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/medication_config.dart';
import '../models/medication_log.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Đường dẫn cố định vì app chỉ phục vụ 1 loại thuốc cho bố
  DocumentReference get _configRef =>
      _db.collection('settings').doc('current_medication');
  CollectionReference get _logsRef => _db.collection('medication_logs');

  // 1. Lấy cấu hình thuốc hiện tại (Realtime)
  Stream<MedicationConfig?> getMedicationConfigStream() {
    return _configRef.snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return MedicationConfig.fromMap(doc.data() as Map<String, dynamic>);
    });
  }

  // 2. Cập nhật cấu hình thuốc mới (Dùng sau mỗi lần đi khám hàng tháng)
  Future<void> saveMedicationConfig(MedicationConfig config) async {
    await _configRef.set(config.toMap());
  }

  // 3. Xác nhận đã uống thuốc: Upload ảnh -> Lưu Log -> Trừ 1 viên thuốc
  Future<void> confirmMedicationTaken({
    required MedicationConfig currentConfig,
    required File imageFile,
  }) async {
    final DateTime now = DateTime.now();
    final String fileName = 'med_${now.millisecondsSinceEpoch}.jpg';

    // Bước A: Tải ảnh lên Firebase Storage
    final storageRef = _storage.ref().child('medication_photos/$fileName');
    await storageRef.putFile(imageFile);
    final String downloadUrl = await storageRef.getDownloadURL();

    // Bước B: Lưu bản ghi vào Firestore
    final newLog = MedicationLog(
      id: '',
      medName: currentConfig.medName,
      dosage: currentConfig.dosage,
      takenAt: now,
      imageUrl: downloadUrl,
    );
    await _logsRef.add(newLog.toMap());

    // Bước C: Trừ đi 1 viên trong kho thuốc tháng này (nếu > 0)
    if (currentConfig.remainingPills > 0) {
      await _configRef.update({
        'remaining_pills': currentConfig.remainingPills - 1,
      });
    }
  }

  // 4. Lấy danh sách lịch sử uống thuốc (Mới nhất xếp trên cùng)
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
}
