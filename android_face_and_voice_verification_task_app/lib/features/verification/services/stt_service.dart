import 'dart:developer';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

const Map<String, String> wordToDigit = {
  'zero': '0',
  'one': '1',
  'two': '2',
  'three': '3',
  'four': '4',
  'five': '5',
  'six': '6',
  'seven': '7',
  'eight': '8',
  'nine': '9',
  'oh': '0',
};

String convertWordsToDigits(String input) {
  String result = input.toLowerCase();
  wordToDigit.forEach((word, digit) {
    result = result.replaceAll(word, digit);
  });
  return result.replaceAll(RegExp(r'\s+'), '');
}

final sttServiceProvider = Provider<SttService>((ref) {
  final service = SttService();
  ref.onDispose(() => service.dispose());
  return service;
});

class SttService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isInitialized = false;

  Future<bool> initialize() async {
    if (_isInitialized) return true;
    _isInitialized = await _speech.initialize(
      onError: (val) => log('STT Error: ${val.errorMsg}', name: 'STT'),
      onStatus: (val) => log('STT Status: $val', name: 'STT'),
    );
    return _isInitialized;
  }

  Future<void> listenForNumbers({
    required String expectedNumbers,
    required void Function() onSuccess,
    required void Function() onTimeout,
  }) async {
    if (!_isInitialized) {
      // Fallback
      await Future.delayed(const Duration(seconds: 5));
      onSuccess();
      return;
    }

    bool hasCompleted = false;

    await _speech.listen(
      onResult: (result) {
        // Convert words to digits and remove spaces
        final recognizedText = convertWordsToDigits(result.recognizedWords);
        log(recognizedText, name: "recognizedText");
        log(expectedNumbers, name: "expectedNumbers");
        if (recognizedText.contains(expectedNumbers)) {
          if (!hasCompleted) {
            hasCompleted = true;
            _speech.stop();
            onSuccess();
          }
        }
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 10), // Don't stop listening if they pause
      listenOptions: stt.SpeechListenOptions(partialResults: true),
      localeId: "en_US", // Force English numbers
    );

    // Timeout logic
    Future.delayed(const Duration(seconds: 10), () {
      if (!hasCompleted) {
        _speech.stop();
        onTimeout();
      }
    });
  }

  void stop() {
    _speech.stop();
  }

  void dispose() {
    _speech.stop();
  }
}
