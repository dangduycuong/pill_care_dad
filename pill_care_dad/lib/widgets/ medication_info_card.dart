import 'package:material_ui/material_ui.dart' as m;
import 'package:intl/intl.dart';

import '../models/medication_config.dart';

class MedicationInfoCard extends m.StatelessWidget {
  final MedicationConfig config;
  final DateTime now;

  const MedicationInfoCard({
    super.key,
    required this.config,
    required this.now,
  });

  @override
  m.Widget build(m.BuildContext context) {
    final isLowPills = config.remainingPills <= config.pillsPerDay * 3;

    return m.Card(
      elevation: 3,
      shape: m.RoundedRectangleBorder(
        borderRadius: m.BorderRadius.circular(16),
      ),
      child: m.Padding(
        padding: const m.EdgeInsets.all(20),
        child: m.Column(
          crossAxisAlignment: m.CrossAxisAlignment.start,
          children: [
            m.Text(
              'Hôm nay, ${DateFormat('dd/MM/yyyy').format(now)}',
              style: const m.TextStyle(fontSize: 18, color: m.Colors.grey),
            ),
            const m.Divider(height: 20),
            m.Text(
              config.strengthMg.isNotEmpty
                  ? '${config.medName} (${config.strengthMg})'
                  : config.medName,
              style: const m.TextStyle(
                fontSize: 26,
                fontWeight: m.FontWeight.bold,
                color: m.Colors.teal,
              ),
            ),
            const m.SizedBox(height: 12),
            _infoRow(
              m.Icons.medication,
              'Liều dùng:',
              '${config.pillsPerDose} viên/lần (${config.dosesPerDay} lần/ngày)',
            ),
            const m.SizedBox(height: 8),
            _infoRow(
              m.Icons.alarm,
              'Giờ uống:',
              config.alarmTimes.join('  •  '),
            ),
            const m.SizedBox(height: 8),
            _infoRow(
              m.Icons.inventory_2,
              'Còn lại:',
              '${config.remainingPills} / ${config.totalPills} viên',
              valueColor: isLowPills ? m.Colors.red : m.Colors.black87,
            ),
            const m.SizedBox(height: 8),
            _infoRow(
              m.Icons.event_available,
              'Dự kiến hết:',
              DateFormat('dd/MM/yyyy').format(config.estimatedEndDate),
              valueColor: isLowPills ? m.Colors.red : m.Colors.teal,
            ),
          ],
        ),
      ),
    );
  }

  m.Widget _infoRow(
    m.IconData icon,
    String label,
    String value, {
    m.Color valueColor = m.Colors.black87,
  }) {
    return m.Row(
      crossAxisAlignment: m.CrossAxisAlignment.start,
      children: [
        m.Icon(icon, color: m.Colors.teal, size: 26),
        const m.SizedBox(width: 10),
        m.Text(label, style: const m.TextStyle(fontSize: 19)),
        const m.SizedBox(width: 8),
        m.Expanded(
          child: m.Text(
            value,
            style: m.TextStyle(
              fontSize: 20,
              fontWeight: m.FontWeight.bold,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
