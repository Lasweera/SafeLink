import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

/// Choosing an image and reading it, both on the phone. Nothing is uploaded.
class ScreenshotReader {
  const ScreenshotReader();

  bool get supported => Platform.isAndroid || Platform.isIOS;

  Future<String?> pick() async =>
      (await ImagePicker().pickImage(source: ImageSource.gallery))?.path;

  /// A smaller copy, so sharing it stays within the server's size limit.
  Future<String?> pickForSharing() async => (await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 85,
  ))?.path;

  Future<Uint8List> bytes(String path) => File(path).readAsBytes();

  /// ML Kit reads Latin script only here: not Sinhala or Tamil.
  Future<String> read(String path) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      return (await recognizer.processImage(
        InputImage.fromFilePath(path),
      )).text;
    } finally {
      await recognizer.close();
    }
  }

  /// Removes the picker's temporary copy, never the user's original.
  Future<void> discard(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}
