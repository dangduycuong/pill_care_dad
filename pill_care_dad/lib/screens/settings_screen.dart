import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' as m;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubits/settings/settings_cubit.dart';
import '../cubits/settings/settings_state.dart';
import '../services/firebase_service.dart';
import '../widgets/alarm_time_selector.dart';

class SettingsScreen extends m.StatefulWidget {
  const SettingsScreen({super.key});

  @override
  m.State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends m.State<SettingsScreen> {
  final _formKey = m.GlobalKey<m.FormState>();
  final _medNameController = m.TextEditingController();
  final _strengthMgController = m.TextEditingController();
  final _pillsPerDoseController = m.TextEditingController(text: '1');
  final _totalPillsController = m.TextEditingController(text: '30');
  final _firebaseService = FirebaseService();
  late final SettingsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = SettingsCubit(_firebaseService);
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    final config = await _firebaseService.getMedicationConfigStream().first;
    if (config != null && mounted) {
      _medNameController.text = config.medName;
      _strengthMgController.text = config.strengthMg
          .replaceAll(' mg', '')
          .trim();
      _pillsPerDoseController.text = config.pillsPerDose.toString();
      _totalPillsController.text = config.remainingPills.toString();
      _cubit.initFromConfig(config);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  m.Widget build(m.BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<SettingsCubit, SettingsState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            m.ScaffoldMessenger.of(context).showSnackBar(
              m.SnackBar(
                content: m.Text(state.errorMessage!),
                backgroundColor: m.Colors.red,
              ),
            );
          }
          if (state.isSavedSuccess) {
            m.ScaffoldMessenger.of(context).showSnackBar(
              const m.SnackBar(
                content: m.Text(
                  '✅ Đã cập nhật đợt thuốc & đặt toàn bộ giờ báo thức!',
                ),
                backgroundColor: m.Colors.green,
              ),
            );
            m.Navigator.pop(context);
          }
        },
        builder: (context, state) {
          return m.Scaffold(
            appBar: m.AppBar(
              title: const m.Text(
                'Cập Nhật Đợt Thuốc Mới',
                style: m.TextStyle(fontSize: 22),
              ),
              backgroundColor: m.Colors.teal,
              foregroundColor: m.Colors.white,
            ),
            body: m.Form(
              key: _formKey,
              child: m.ListView(
                padding: const m.EdgeInsets.all(20),
                children: [
                  m.TextFormField(
                    controller: _medNameController,
                    style: const m.TextStyle(fontSize: 20),
                    decoration: const m.InputDecoration(
                      labelText: 'Tên thuốc',
                      border: m.OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Vui lòng nhập tên thuốc'
                        : null,
                  ),
                  const m.SizedBox(height: 16),
                  m.TextFormField(
                    controller: _strengthMgController,
                    keyboardType: const m.TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const m.TextStyle(fontSize: 20),
                    decoration: const m.InputDecoration(
                      labelText: 'Hàm lượng mỗi viên (VD: 400)',
                      suffixText: 'mg',
                      border: m.OutlineInputBorder(),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Vui lòng nhập số miligam'
                        : null,
                  ),
                  const m.SizedBox(height: 16),
                  m.Row(
                    children: [
                      m.Expanded(
                        child: m.TextFormField(
                          controller: _pillsPerDoseController,
                          keyboardType: m.TextInputType.number,
                          style: const m.TextStyle(fontSize: 20),
                          decoration: const m.InputDecoration(
                            labelText: 'Số viên / 1 lần',
                            border: m.OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              (v == null || (int.tryParse(v) ?? 0) <= 0)
                              ? 'Nhập số > 0'
                              : null,
                        ),
                      ),
                      const m.SizedBox(width: 12),
                      m.Expanded(
                        child: m.TextFormField(
                          controller: _totalPillsController,
                          keyboardType: m.TextInputType.number,
                          style: const m.TextStyle(fontSize: 20),
                          decoration: const m.InputDecoration(
                            labelText: 'Tổng viên được phát',
                            border: m.OutlineInputBorder(),
                          ),
                          validator: (v) =>
                              (v == null || (int.tryParse(v) ?? 0) <= 0)
                              ? 'Nhập số > 0'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const m.SizedBox(height: 18),
                  m.ListTile(
                    shape: m.RoundedRectangleBorder(
                      borderRadius: m.BorderRadius.circular(12),
                      side: const m.BorderSide(color: m.Colors.grey),
                    ),
                    leading: const m.Icon(
                      m.Icons.calendar_today,
                      color: m.Colors.teal,
                      size: 30,
                    ),
                    title: const m.Text(
                      'Ngày bắt đầu uống đợt này',
                      style: m.TextStyle(fontSize: 18),
                    ),
                    subtitle: m.Text(
                      DateFormat('dd/MM/yyyy').format(state.startDate),
                      style: const m.TextStyle(
                        fontSize: 22,
                        fontWeight: m.FontWeight.bold,
                        color: m.Colors.teal,
                      ),
                    ),
                    trailing: const m.Icon(m.Icons.edit),
                    onTap: () async {
                      final picked = await m.showDatePicker(
                        context: context,
                        locale: const m.Locale('vi', 'VN'),
                        initialDate: state.startDate,
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) _cubit.updateStartDate(picked);
                    },
                  ),
                  const m.SizedBox(height: 20),
                  AlarmTimeSelector(
                    alarmTimes: state.alarmTimes,
                    onAddTime: () async {
                      final picked = await m.showTimePicker(
                        context: context,
                        initialTime: const m.TimeOfDay(hour: 20, minute: 0),
                      );
                      if (picked != null) {
                        _cubit.addAlarmTime(
                          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
                        );
                      }
                    },
                    onEditTime: (index) async {
                      final parts = state.alarmTimes[index].split(':');
                      final picked = await m.showTimePicker(
                        context: context,
                        initialTime: m.TimeOfDay(
                          hour: int.parse(parts[0]), // <-- Thêm [0]
                          minute: int.parse(parts[1]), // <-- Thêm [1]
                        ),
                      );
                      if (picked != null) {
                        _cubit.editAlarmTime(
                          index,
                          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
                        );
                      }
                    },

                    onRemoveTime: _cubit.removeAlarmTime,
                  ),
                  const m.SizedBox(height: 28),
                  m.SizedBox(
                    height: 60,
                    child: m.ElevatedButton(
                      style: m.ElevatedButton.styleFrom(
                        backgroundColor: m.Colors.teal,
                        foregroundColor: m.Colors.white,
                      ),
                      onPressed: state.isSaving
                          ? null
                          : () {
                              if (!_formKey.currentState!.validate()) return;
                              _cubit.saveSettings(
                                medName: _medNameController.text.trim(),
                                rawMg: _strengthMgController.text.trim(),
                                pillsPerDose: int.parse(
                                  _pillsPerDoseController.text.trim(),
                                ),
                                totalPills: int.parse(
                                  _totalPillsController.text.trim(),
                                ),
                              );
                            },
                      child: state.isSaving
                          ? const m.CircularProgressIndicator(
                              color: m.Colors.white,
                            )
                          : const m.Text(
                              'BẮT ĐẦU ĐỢT THUỐC MỚI',
                              style: m.TextStyle(
                                fontSize: 20,
                                fontWeight: m.FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  if (kDebugMode) ...[
                    const m.SizedBox(height: 24),
                    m.OutlinedButton.icon(
                      style: m.OutlinedButton.styleFrom(
                        foregroundColor: m.Colors.red,
                        side: const m.BorderSide(color: m.Colors.red),
                        padding: const m.EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        await _firebaseService.resetAllDevData();
                        if (!context.mounted) return;
                        m.ScaffoldMessenger.of(context).showSnackBar(
                          const m.SnackBar(
                            content: m.Text(
                              '🗑️ Đã xóa sạch toàn bộ dữ liệu test!',
                            ),
                          ),
                        );
                        m.Navigator.pop(context);
                      },
                      icon: const m.Icon(m.Icons.delete_forever),
                      label: const m.Text('XÓA SẠCH DỮ LIỆU TEST (DEV)'),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
