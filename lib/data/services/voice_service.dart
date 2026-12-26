import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService extends ChangeNotifier {
  VoiceService({this._enablePlatformPlugins = true});

  final bool _enablePlatformPlugins;
  FlutterTts? _tts;
  SpeechToText? _speech;

  bool _isSpeaking = false;
  bool get isSpeaking => _isSpeaking;

  bool _isListening = false;
  bool get isListening => _isListening;

  String _recognizedText = '';
  String get recognizedText => _recognizedText;

  String? _statusMessage;
  String? get statusMessage => _statusMessage;

  Future<void> _ensureTtsReady() async {
    if (!_enablePlatformPlugins || _tts != null) return;
    try {
      final tts = FlutterTts();
      await tts.setSpeechRate(0.46);
      await tts.setPitch(1.0);
      await tts.setVolume(1.0);
      try {
        final isUzAvailable = await tts.isLanguageAvailable('uz-UZ');
        if (isUzAvailable == true) {
          await tts.setLanguage('uz-UZ');
        } else {
          await tts.setLanguage('ru-RU');
        }
      } catch (_) {
        // Default system TTS voice if locale check is unsupported.
      }
      tts.setCompletionHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });
      tts.setCancelHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });
      tts.setErrorHandler((_) {
        _isSpeaking = false;
        notifyListeners();
      });
      _tts = tts;
    } catch (_) {
      _tts = null;
    }
  }

  Future<void> speak(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    if (_isSpeaking) {
      await stopSpeaking();
      return;
    }

    _isSpeaking = true;
    notifyListeners();

    if (!_enablePlatformPlugins) {
      return;
    }

    try {
      await _ensureTtsReady();
      if (_tts != null) {
        await _tts!.stop();
        await _tts!.speak(trimmed);
      } else {
        _isSpeaking = false;
        notifyListeners();
      }
    } catch (_) {
      _isSpeaking = false;
      notifyListeners();
    }
  }

  Future<void> stopSpeaking() async {
    _isSpeaking = false;
    notifyListeners();
    if (!_enablePlatformPlugins || _tts == null) return;
    try {
      await _tts!.stop();
    } catch (_) {
      // Ignore platform errors on unsupported targets.
    }
  }

  Future<bool> startListening({
    required ValueChanged<String> onResult,
  }) async {
    _recognizedText = '';
    _statusMessage = null;

    if (!_enablePlatformPlugins) {
      _isListening = true;
      _statusMessage = 'Mikrofon tayyor — savolingizni ayting';
      notifyListeners();
      return true;
    }

    try {
      _speech ??= SpeechToText();
      final available = await _speech!.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
            notifyListeners();
          }
        },
        onError: (_) {
          _isListening = false;
          _statusMessage = "Ovoz aniqlanmadi. Qaytadan gapiring yoki yozing.";
          notifyListeners();
        },
      );

      if (!available) {
        _statusMessage =
            "Bu qurilmada ovozli kiritish mavjud emas. Pastdagi tayyor savolni bosing yoki yozing.";
        notifyListeners();
        return false;
      }

      String? localeId;
      try {
        final locales = await _speech!.locales();
        for (final loc in locales) {
          if (loc.localeId.toLowerCase().startsWith('uz')) {
            localeId = loc.localeId;
            break;
          }
        }
        localeId ??= locales.any((l) => l.localeId.toLowerCase().startsWith('ru'))
            ? locales
                .firstWhere((l) => l.localeId.toLowerCase().startsWith('ru'))
                .localeId
            : null;
      } catch (_) {
        localeId = null;
      }

      _isListening = true;
      _statusMessage = 'Tinglayapman... Gapiravering';
      notifyListeners();

      await _speech!.listen(
        listenOptions: SpeechListenOptions(
          partialResults: true,
          localeId: localeId,
        ),
        onResult: (result) {
          _recognizedText = result.recognizedWords;
          onResult(_recognizedText);
          notifyListeners();
        },
      );
      return true;
    } catch (_) {
      _isListening = false;
      _statusMessage =
          "Mikrofon ulanmadi. Savolni pastga yozib yoki tayyor tugmani bosib yuboring.";
      notifyListeners();
      return false;
    }
  }

  Future<String> stopListening() async {
    _isListening = false;
    notifyListeners();
    if (_enablePlatformPlugins && _speech != null) {
      try {
        await _speech!.stop();
      } catch (_) {
        // Ignore stop errors.
      }
    }
    return _recognizedText;
  }

  @override
  void dispose() {
    _tts?.stop();
    _speech?.stop();
    super.dispose();
  }
}
