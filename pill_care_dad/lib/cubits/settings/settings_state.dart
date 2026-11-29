class SettingsState {
  final List<String> alarmTimes;
  final DateTime startDate;
  final bool isSaving;
  final String? errorMessage;
  final bool isSavedSuccess;

  const SettingsState({
    this.alarmTimes = const ['08:00'],
    required this.startDate,
    this.isSaving = false,
    this.errorMessage,
    this.isSavedSuccess = false,
  });

  SettingsState copyWith({
    List<String>? alarmTimes,
    DateTime? startDate,
    bool? isSaving,
    String? errorMessage,
    bool? isSavedSuccess,
  }) {
    return SettingsState(
      alarmTimes: alarmTimes ?? this.alarmTimes,
      startDate: startDate ?? this.startDate,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      isSavedSuccess: isSavedSuccess ?? this.isSavedSuccess,
    );
  }
}
