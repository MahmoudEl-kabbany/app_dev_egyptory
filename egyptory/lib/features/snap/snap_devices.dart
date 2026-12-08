import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/config/app_config.dart';

/// OWNER: Rana Ali. Camera, gallery and microphone for Snap and Listen,
/// behind one class so tests can replace them.
class SnapDevices {
  ImagePicker? _picker;
  SpeechToText? _speech;

  /// A photo from the camera or the gallery, downscaled so its longest edge
  /// is at most [AppConfig.snapMaxImageEdge]. Null when cancelled or failed.
  Future<Uint8List?> pickPhoto({required bool camera}) async {
    try {
      final edge = AppConfig.snapMaxImageEdge.toDouble();
      final file = await (_picker ??= ImagePicker()).pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: edge,
        maxHeight: edge,
        imageQuality: 85,
      );
      return file == null ? null : await file.readAsBytes();
    } catch (e) {
      debugPrint('Snap photo: $e');
      return null;
    }
  }

  /// Listens once and returns the words heard, or null when the microphone
  /// is not available or nothing was said.
  Future<String?> listenOnce() async {
    try {
      final speech = _speech ??= SpeechToText();
      if (!await speech.initialize()) return null;
      final done = Completer<String?>();
      await speech.listen(
        onResult: (r) {
          if (r.finalResult && !done.isCompleted) done.complete(r.recognizedWords.trim().isEmpty ? null : r.recognizedWords);
        },
        listenOptions: SpeechListenOptions(partialResults: false),
      );
      return await done.future.timeout(const Duration(seconds: 14), onTimeout: () async {
        await speech.stop();
        return null;
      });
    } catch (e) {
      debugPrint('Snap mic: $e');
      return null;
    }
  }
}
