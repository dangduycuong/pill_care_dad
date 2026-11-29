import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/medication_config.dart';
import '../../services/camera_service.dart';
import '../../services/firebase_service.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final FirebaseService _firebaseService;
  final CameraService _cameraService;

  HomeCubit(this._firebaseService, this._cameraService)
    : super(const HomeState());

  Future<void> confirmMedication({
    required MedicationConfig config,
    required int doseIndexToday,
  }) async {
    try {
      final imageFile = await _cameraService.takeMedicationPhoto();
      if (imageFile == null) return;

      emit(state.copyWith(isUploading: true));

      await _firebaseService.confirmMedicationTaken(
        currentConfig: config,
        imageFile: imageFile,
        doseIndexToday: doseIndexToday,
      );

      emit(
        state.copyWith(
          isUploading: false,
          successMessage:
              '✅ Đã lưu xác nhận uống Cữ $doseIndexToday/${config.dosesPerDay}!',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(isUploading: false, errorMessage: 'Có lỗi xảy ra: $e'),
      );
    }
  }
}
