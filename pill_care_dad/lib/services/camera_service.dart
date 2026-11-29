import 'dart:io';

import 'package:image_picker/image_picker.dart';

class CameraService {
  final ImagePicker _picker = ImagePicker();

  Future<File?> takeMedicationPhoto() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      maxWidth: 600, // Thu nhỏ chiều ngang còn 600px (vẫn rất rõ nét)
      imageQuality: 50, // Nén 50% -> ảnh chỉ nặng khoảng 40-60KB
    );

    if (photo == null) return null;
    return File(photo.path);
  }
}
