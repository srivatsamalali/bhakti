import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../audio/bhagavatam_speech_engine.dart';

enum VoiceListeningState {
  idle,
  initializing,
  listening,
  processing,
  error,
}

class VoiceService extends ChangeNotifier {
  final SpeechToText _speech = SpeechToText();

  bool _isSpeechAvailable = false;
  VoiceListeningState _listeningState = VoiceListeningState.idle;
  String _lastRecognizedWords = '';
  String? _errorMessage;

  bool get isSpeechAvailable => _isSpeechAvailable;
  VoiceListeningState get listeningState => _listeningState;
  String get lastRecognizedWords => _lastRecognizedWords;
  String? get errorMessage => _errorMessage;
  bool get isListening => _listeningState == VoiceListeningState.listening;

  VoiceService() {
    BhagavatamSpeechEngine.instance.init();
  }

  /// Initialize speech recognition engine
  Future<bool> initSpeech() async {
    if (_isSpeechAvailable) return true;
    _listeningState = VoiceListeningState.initializing;
    notifyListeners();

    try {
      _isSpeechAvailable = await _speech.initialize(
        onError: (val) {
          debugPrint('STT error: ${val.errorMsg}');
          _listeningState = VoiceListeningState.idle;
          _errorMessage = val.errorMsg;
          notifyListeners();
        },
        onStatus: (status) {
          if (status == 'listening') {
            _listeningState = VoiceListeningState.listening;
          } else if (status == 'notListening' || status == 'done') {
            if (_listeningState == VoiceListeningState.listening) {
              _listeningState = VoiceListeningState.processing;
            }
          }
          notifyListeners();
        },
      );
    } catch (e) {
      debugPrint('Speech init failed or platform unsupported: $e');
      _isSpeechAvailable = false;
      _listeningState = VoiceListeningState.idle;
    }
    notifyListeners();
    return _isSpeechAvailable;
  }

  /// Start listening for voice input
  Future<void> startListening({
    required Function(String text) onResult,
    String? languageLocale,
  }) async {
    _errorMessage = null;
    _lastRecognizedWords = '';

    final hasInit = await initSpeech();
    if (!hasInit) {
      _listeningState = VoiceListeningState.error;
      _errorMessage = 'Speech recognition unavailable on this device.';
      notifyListeners();
      return;
    }

    _listeningState = VoiceListeningState.listening;
    notifyListeners();

    try {
      await _speech.listen(
        onResult: (result) {
          _lastRecognizedWords = result.recognizedWords;
          notifyListeners();
          if (result.finalResult) {
            _listeningState = VoiceListeningState.processing;
            notifyListeners();
            onResult(result.recognizedWords);
          }
        },
        localeId: languageLocale,
        listenFor: const Duration(seconds: 15),
        pauseFor: const Duration(seconds: 3),
        listenOptions: SpeechListenOptions(
          cancelOnError: true,
          partialResults: true,
        ),
      );
    } catch (e) {
      debugPrint('Error starting speech listen: $e');
      _listeningState = VoiceListeningState.idle;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Stop listening explicitly
  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (_) {}
    _listeningState = VoiceListeningState.idle;
    notifyListeners();
  }

  /// Speak devotional AI text with human punctuation pauses, warmth, and best regional voice.
  Future<void> speakText(String text, String langCode) async {
    if (text.trim().isEmpty) return;
    try {
      await BhagavatamSpeechEngine.instance.speakConversational(
        id: 'bhakti_ai_voice',
        text: text,
        targetLang: langCode,
      );
    } catch (e) {
      debugPrint('TTS speak notice: $e');
    }
  }

  /// Stop active TTS speech
  Future<void> stopSpeaking() async {
    try {
      await BhagavatamSpeechEngine.instance.stop();
    } catch (_) {}
  }

  @override
  void dispose() {
    _speech.stop();
    BhagavatamSpeechEngine.instance.stop();
    super.dispose();
  }
}
