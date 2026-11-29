import 'dart:convert';

import 'package:material_ui/material_ui.dart' as m;
import 'package:intl/intl.dart';

import '../models/medication_log.dart';

class TodayLogsList extends m.StatelessWidget {
  final List<MedicationLog> todayLogs;
  final int totalDosesPerDay;

  const TodayLogsList({
    super.key,
    required this.todayLogs,
    required this.totalDosesPerDay,
  });

  @override
  m.Widget build(m.BuildContext context) {
    if (todayLogs.isEmpty) return const m.SizedBox.shrink();

    return m.Column(
      crossAxisAlignment: m.CrossAxisAlignment.start,
      children: [
        const m.SizedBox(height: 24),
        m.Text(
          'Ảnh đã xác nhận hôm nay (${todayLogs.length}/$totalDosesPerDay):',
          style: const m.TextStyle(fontSize: 19, fontWeight: m.FontWeight.bold),
        ),
        const m.SizedBox(height: 12),
        ...List.generate(todayLogs.length, (index) {
          final log = todayLogs[index];
          return m.Card(
            margin: const m.EdgeInsets.only(bottom: 12),
            shape: m.RoundedRectangleBorder(
              borderRadius: m.BorderRadius.circular(14),
            ),
            child: m.Padding(
              padding: const m.EdgeInsets.all(12),
              child: m.Column(
                crossAxisAlignment: m.CrossAxisAlignment.start,
                children: [
                  m.Text(
                    '✅ Cữ ${index + 1} • Lúc ${DateFormat('HH:mm').format(log.takenAt)}',
                    style: const m.TextStyle(
                      fontSize: 18,
                      fontWeight: m.FontWeight.bold,
                      color: m.Colors.green,
                    ),
                  ),
                  const m.SizedBox(height: 8),
                  if (log.imageUrl.isNotEmpty)
                    m.ClipRRect(
                      borderRadius: m.BorderRadius.circular(10),
                      child: m.Image.memory(
                        base64Decode(log.imageUrl),
                        height: 180,
                        width: double.infinity,
                        fit: m.BoxFit.cover,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
