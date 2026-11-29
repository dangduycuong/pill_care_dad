import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/medication_config.dart';
import '../services/alarm_service.dart';
import '../services/firebase_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _medNameController = TextEditingController();
  final _strengthMgController = TextEditingController();
  final _dosageController = TextEditingController();
  final _pillsController = TextEditingController(text: '30');
  DateTime _startDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);

  final FirebaseService _firebaseService = FirebaseService();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentConfig();
  }

  Future<void> _loadCurrentConfig() async {
    final config = await _firebaseService.getMedicationConfigStream().first;
    if (config != null && mounted) {
      setState(() {
        _medNameController.text = config.medName;
        // Cắt chữ " mg" nếu có để hiện số gọn gàng trong ô nhập
        _strengthMgController.text = config.strengthMg
            .replaceAll(' mg', '')
            .trim();
        _dosageController.text = config.dosage;
        _pillsController.text = config.remainingPills.toString();
        _startDate = config.startDate;
        _selectedTime = TimeOfDay(
          hour: config.alarmHour,
          minute: config.alarmMinute,
        );
      });
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('vi', 'VN'),
      initialDate: _startDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final rawMg = _strengthMgController.text.trim();
      final formattedMg = rawMg.isEmpty ? '' : '$rawMg mg';
      final totalPills = int.parse(_pillsController.text.trim());

      final config = MedicationConfig(
        medName: _medNameController.text.trim(),
        strengthMg: formattedMg,
        dosage: _dosageController.text.trim(),
        totalPills: totalPills,
        remainingPills: totalPills,
        startDate: _startDate,
        alarmHour: _selectedTime.hour,
        alarmMinute: _selectedTime.minute,
      );

      await _firebaseService.saveMedicationConfig(config);

      await AlarmService.scheduleDailyAlarm(
        hour: config.alarmHour,
        minute: config.alarmMinute,
        medName: formattedMg.isNotEmpty
            ? '${config.medName} ($formattedMg)'
            : config.medName,
        dosage: config.dosage,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Đã cập nhật đợt thuốc mới & đặt báo thức!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi lưu: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _deleteButton(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.red,
        side: const BorderSide(color: Colors.red),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      onPressed: () async {
        await _firebaseService.resetAllDevData();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🗑️ Đã xóa sạch toàn bộ dữ liệu test!'),
          ),
        );
        Navigator.pop(context);
      },
      icon: const Icon(Icons.delete_forever),
      label: const Text(
        'XÓA SẠCH DỮ LIỆU TEST (DEV)',
        style: TextStyle(fontSize: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timeFormatted =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cập Nhật Đợt Thuốc Mới',
          style: TextStyle(fontSize: 22),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _medNameController,
              style: const TextStyle(fontSize: 20),
              decoration: const InputDecoration(
                labelText: 'Tên thuốc',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Vui lòng nhập tên thuốc'
                  : null,
            ),
            const SizedBox(height: 18),
            // Ô nhập hàm lượng miligam
            TextFormField(
              controller: _strengthMgController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontSize: 20),
              decoration: const InputDecoration(
                labelText: 'Hàm lượng mỗi viên (VD: 400)',
                suffixText: 'mg',
                suffixStyle: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Vui lòng nhập số miligam'
                  : null,
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _dosageController,
              style: const TextStyle(fontSize: 20),
              decoration: const InputDecoration(
                labelText: 'Liều lượng mỗi ngày (VD: 1 viên)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Vui lòng nhập liều lượng'
                  : null,
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _pillsController,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 20),
              decoration: const InputDecoration(
                labelText: 'Số viên được phát đợt này (VD: 30)',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || int.tryParse(v) == null)
                  ? 'Vui lòng nhập số hợp lệ'
                  : null,
            ),
            const SizedBox(height: 18),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.grey),
              ),
              leading: const Icon(
                Icons.calendar_today,
                color: Colors.teal,
                size: 30,
              ),
              title: const Text(
                'Ngày bắt đầu uống đợt này',
                style: TextStyle(fontSize: 18),
              ),
              subtitle: Text(
                DateFormat('dd/MM/yyyy').format(_startDate),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              trailing: const Icon(Icons.edit),
              onTap: _pickStartDate,
            ),
            const SizedBox(height: 18),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.grey),
              ),
              leading: const Icon(Icons.alarm, color: Colors.teal, size: 32),
              title: const Text(
                'Giờ nhắc uống thuốc hàng ngày',
                style: TextStyle(fontSize: 18),
              ),
              subtitle: Text(
                timeFormatted,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              trailing: const Icon(Icons.edit),
              onTap: _pickTime,
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                ),
                onPressed: _isSaving ? null : _saveSettings,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'BẮT ĐẦU ĐỢT THUỐC MỚI',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 24),
              _deleteButton(context),
            ],
          ],
        ),
      ),
    );
  }
}
