import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class SelectedFile {
  final String? path;
  final Uint8List bytes;
  final String name;

  SelectedFile({
    this.path,
    required this.bytes,
    required this.name,
  });
}

class FilePickerService {
  static final ImagePicker _picker = ImagePicker();

  /// Captures a photo using the device camera
  static Future<SelectedFile?> pickFromCamera() async {
    if (kIsWeb) {
      return pickFromFile();
    }
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (image == null) return null;
      final bytes = await image.readAsBytes();
      return SelectedFile(
        path: image.path,
        bytes: bytes,
        name: image.name,
      );
    } catch (e) {
      debugPrint("Error in pickFromCamera: $e");
      return null;
    }
  }

  /// Selects an image from the photo gallery
  static Future<SelectedFile?> pickFromGallery() async {
    if (kIsWeb) {
      return pickFromFile();
    }
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null) return null;
      final bytes = await image.readAsBytes();
      return SelectedFile(
        path: image.path,
        bytes: bytes,
        name: image.name,
      );
    } catch (e) {
      debugPrint("Error in pickFromGallery: $e");
      return null;
    }
  }

  /// Opens the device document/file picker to choose an image or file
  static Future<SelectedFile?> pickFromFile() async {
    try {
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return null;
      final file = result.files.first;

      Uint8List? bytes = file.bytes;
      if (bytes == null && !kIsWeb) {
        final path = file.path;
        if (path != null) {
          bytes = await XFile(path).readAsBytes();
        }
      }

      if (bytes == null) return null;

      return SelectedFile(
        path: kIsWeb ? null : file.path,
        bytes: bytes,
        name: file.name,
      );
    } catch (e) {
      debugPrint("Error in pickFromFile: $e");
      return null;
    }
  }
}
