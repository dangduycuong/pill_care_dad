import 'dart:io';

import 'package:image_picker/image_picker.dart';

class CameraService {
  final ImagePicker _picker = ImagePicker();

  Future<File?> takeMedicationPhoto() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      imageQuality: 60, // Nén còn 60% (~200KB) giúp upload cực nhanh mà vẫn nhìn rõ viên thuốc
    );

    if (photo == null) return null;
    return File(photo.path);
  }
}
