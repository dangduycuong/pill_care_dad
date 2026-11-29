import 'package:cloud_firestore/cloud_firestore.dart';

class MedicationConfig {
  final String medName; // Tên thuốc
  final String strengthMg; // Hàm lượng (VD: "400 mg")
  final int pillsPerDose; // Số viên mỗi lần uống (VD: 1)
  final int totalPills; // Tổng số viên được phát đợt này (VD: 60)
  final int remainingPills; // Số viên còn lại thực tế
  final DateTime startDate; // Ngày bắt đầu đợt thuốc
  final List<String>
  alarmTimes; // Danh sách giờ uống trong ngày (VD: ["08:00", "20:00"])

  MedicationConfig({
    required this.medName,
    required this.strengthMg,
    required this.pillsPerDose,
    required this.totalPills,
    required this.remainingPills,
    required this.startDate,
    required this.alarmTimes,
  });

  // Số lần uống mỗi ngày bằng số lượng khung giờ đã cài
  int get dosesPerDay => alarmTimes.isEmpty ? 1 : alarmTimes.length;

  // Tổng số viên cần uống mỗi ngày
  int get pillsPerDay => pillsPerDose * dosesPerDay;

  // Tính chính xác ngày dự kiến hết thuốc dựa trên tổng số viên uống mỗi ngày
  DateTime get estimatedEndDate {
    if (pillsPerDay <= 0) return DateTime.now();
    final daysLeft = (remainingPills / pillsPerDay).ceil();
    return DateTime.now().add(Duration(days: daysLeft));
  }

  Map<String, dynamic> toMap() => {
    'med_name': medName,
    'strength_mg': strengthMg,
    'pills_per_dose': pillsPerDose,
    'total_pills': totalPills,
    'remaining_pills': remainingPills,
    'start_date': Timestamp.fromDate(startDate),
    'alarm_times': alarmTimes,
  };

  factory MedicationConfig.fromMap(Map<String, dynamic> map) {
    // Tương thích ngược nếu dữ liệu cũ chỉ có alarm_hour & alarm_minute
    List<String> times = [];
    if (map['alarm_times'] != null) {
      times = List<String>.from(map['alarm_times']);
    } else {
      final h = (map['alarm_hour'] ?? 8).toString().padLeft(2, '0');
      final m = (map['alarm_minute'] ?? 0).toString().padLeft(2, '0');
      times = ['$h:$m'];
    }
    times.sort(); // Luôn sắp xếp giờ từ sáng đến tối

    return MedicationConfig(
      medName: map['med_name'] ?? '',
      strengthMg: map['strength_mg'] ?? '',
      pillsPerDose: map['pills_per_dose'] ?? 1,
      totalPills: map['total_pills'] ?? map['remaining_pills'] ?? 30,
      remainingPills: map['remaining_pills'] ?? 0,
      startDate: map['start_date'] != null
          ? (map['start_date'] as Timestamp).toDate()
          : DateTime.now(),
      alarmTimes: times,
    );
  }
}
