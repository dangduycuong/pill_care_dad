class MedicationConfig {
  final String medName; // Tên thuốc
  final String dosage; // Liều lượng (VD: "1 viên")
  final int remainingPills; // Số viên còn lại
  final int alarmHour; // Giờ nhắc (VD: 8)
  final int alarmMinute; // Phút nhắc (VD: 0)

  MedicationConfig({
    required this.medName,
    required this.dosage,
    required this.remainingPills,
    required this.alarmHour,
    required this.alarmMinute,
  });

  Map<String, dynamic> toMap() => {
    'med_name': medName,
    'dosage': dosage,
    'remaining_pills': remainingPills,
    'alarm_hour': alarmHour,
    'alarm_minute': alarmMinute,
  };

  factory MedicationConfig.fromMap(Map<String, dynamic> map) =>
      MedicationConfig(
        medName: map['med_name'] ?? '',
        dosage: map['dosage'] ?? '',
        remainingPills: map['remaining_pills'] ?? 0,
        alarmHour: map['alarm_hour'] ?? 8,
        alarmMinute: map['alarm_minute'] ?? 0,
      );
}
