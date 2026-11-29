import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/medication_config.dart';
import '../../services/alarm_service.dart';
import '../../services/firebase_service.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final FirebaseService _firebaseService;

  SettingsCubit(this._firebaseService)
    : super(SettingsState(startDate: DateTime.now()));

  void initFromConfig(MedicationConfig config) {
    emit(
      state.copyWith(
        alarmTimes: List<String>.from(config.alarmTimes),
        startDate: config.startDate,
      ),
    );
  }

  void updateStartDate(DateTime date) => emit(state.copyWith(startDate: date));

  void addAlarmTime(String formattedTime) {
    if (state.alarmTimes.contains(formattedTime)) return;
    final updated = [...state.alarmTimes, formattedTime]..sort();
    emit(state.copyWith(alarmTimes: updated));
  }

  void editAlarmTime(int index, String formattedTime) {
    if (state.alarmTimes.contains(formattedTime) &&
        state.alarmTimes[index] != formattedTime) {
      emit(state.copyWith(errorMessage: 'Giờ $formattedTime đã có sẵn!'));
      return;
    }
    final updated = [...state.alarmTimes];
    updated[index] = formattedTime;
    updated.sort();
    emit(state.copyWith(alarmTimes: updated));
  }

  void removeAlarmTime(String time) {
    if (state.alarmTimes.length <= 1) {
      emit(state.copyWith(errorMessage: 'Phải có ít nhất 1 khung giờ uống!'));
      return;
    }
    final updated = state.alarmTimes.where((t) => t != time).toList();
    emit(state.copyWith(alarmTimes: updated));
  }

  Future<void> saveSettings({
    required String medName,
    required String rawMg,
    required int pillsPerDose,
    required int totalPills,
  }) async {
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      final formattedMg = rawMg.isEmpty ? '' : '$rawMg mg';
      final config = MedicationConfig(
        medName: medName,
        strengthMg: formattedMg,
        pillsPerDose: pillsPerDose,
        totalPills: totalPills,
        remainingPills: totalPills,
        startDate: state.startDate,
        alarmTimes: state.alarmTimes,
      );

      await _firebaseService.saveMedicationConfig(config);
      await AlarmService.scheduleMultipleDailyAlarms(
        alarmTimes: config.alarmTimes,
        medName: formattedMg.isNotEmpty ? '$medName ($formattedMg)' : medName,
        pillsPerDose: pillsPerDose,
      );

      emit(state.copyWith(isSaving: false, isSavedSuccess: true));
    } catch (e) {
      emit(state.copyWith(isSaving: false, errorMessage: 'Lỗi khi lưu: $e'));
    }
  }
}
