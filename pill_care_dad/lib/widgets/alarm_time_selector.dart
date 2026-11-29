import 'package:material_ui/material_ui.dart' as m;

class AlarmTimeSelector extends m.StatelessWidget {
  final List<String> alarmTimes;
  final m.VoidCallback onAddTime;
  final void Function(int index) onEditTime;
  final void Function(String time) onRemoveTime;

  const AlarmTimeSelector({
    super.key,
    required this.alarmTimes,
    required this.onAddTime,
    required this.onEditTime,
    required this.onRemoveTime,
  });

  @override
  m.Widget build(m.BuildContext context) {
    return m.Column(
      crossAxisAlignment: m.CrossAxisAlignment.start,
      children: [
        m.Row(
          mainAxisAlignment: m.MainAxisAlignment.spaceBetween,
          children: [
            m.Expanded(
              child: m.Text(
                'Các giờ uống (${alarmTimes.length} lần/ngày):',
                style: const m.TextStyle(
                  fontSize: 18,
                  fontWeight: m.FontWeight.bold,
                ),
              ),
            ),
            const m.SizedBox(width: 8),
            m.OutlinedButton.icon(
              style: m.OutlinedButton.styleFrom(
                foregroundColor: m.Colors.teal,
                side: const m.BorderSide(color: m.Colors.teal),
                padding: const m.EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onPressed: onAddTime,
              icon: const m.Icon(m.Icons.add_alarm, size: 22),
              label: const m.Text('Thêm giờ', style: m.TextStyle(fontSize: 16)),
            ),
          ],
        ),
        const m.SizedBox(height: 8),
        m.Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(alarmTimes.length, (index) {
            final time = alarmTimes[index];
            return m.InputChip(
              backgroundColor: m.Colors.teal.shade50,
              side: const m.BorderSide(color: m.Colors.teal),
              avatar: const m.Icon(
                m.Icons.edit_calendar,
                color: m.Colors.teal,
                size: 20,
              ),
              label: m.Text(
                time,
                style: const m.TextStyle(
                  fontSize: 20,
                  fontWeight: m.FontWeight.bold,
                  color: m.Colors.teal,
                ),
              ),
              onPressed: () => onEditTime(index),
              deleteIcon: const m.Icon(
                m.Icons.close,
                color: m.Colors.red,
                size: 20,
              ),
              onDeleted: () => onRemoveTime(time),
            );
          }),
        ),
      ],
    );
  }
}
