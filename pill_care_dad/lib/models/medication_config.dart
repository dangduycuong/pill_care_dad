import 'package:cloud_firestore/cloud_firestore.dart';

class MedicationConfig {
  final String medName;       // Tên thuốc
  final String strengthMg;    // Hàm lượng thuốc (VD: "400 mg")
  final String dosage;        // Liều lượng uống (VD: "1 viên")
  final int totalPills;       // Tổng số viên được phát đợt này
  final int remainingPills;   // Số viên còn lại thực tế
  final DateTime startDate;   // Ngày bắt đầu uống
  final int alarmHour;        // Giờ nhắc
  final int alarmMinute;      // Phút nhắc

  MedicationConfig({
    required this.medName,
    required this.strengthMg,
    required this.dosage,
    required this.totalPills,
    required this.remainingPills,
    required this.startDate,
    required this.alarmHour,
    required this.alarmMinute,
  });

  DateTime get estimatedEndDate =>
      DateTime.now().add(Duration(days: remainingPills));

  Map<String, dynamic> toMap() => {
        'med_name': medName,
        'strength_mg': strengthMg,
        'dosage': dosage,
        'total_pills': totalPills,
        'remaining_pills': remainingPills,
        'start_date': Timestamp.fromDate(startDate),
        'alarm_hour': alarmHour,
        'alarm_minute': alarmMinute,
      };

  factory MedicationConfig.fromMap(Map<String, dynamic> map) => MedicationConfig(
        medName: map['med_name'] ?? '',
        strengthMg: map['strength_mg'] ?? '',
        dosage: map['dosage'] ?? '',
        totalPills: map['total_pills'] ?? map['remaining_pills'] ?? 30,
        remainingPills: map['remaining_pills'] ?? 0,
        startDate: map['start_date'] != null
            ? (map['start_date'] as Timestamp).toDate()
            : DateTime.now(),
        alarmHour: map['alarm_hour'] ?? 8,
        alarmMinute: map['alarm_minute'] ?? 0,
      );
}
