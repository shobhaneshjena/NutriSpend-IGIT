import 'dart:io';
import 'package:image_picker/image_picker.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  static Future<File?> captureImage() async {
    final XFile? file =
        await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);

    if (file == null) return null;

    return File(file.path);
  }

  static Future<File?> pickFromGallery() async {
    final XFile? file =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (file == null) return null;

    return File(file.path);
  }
}