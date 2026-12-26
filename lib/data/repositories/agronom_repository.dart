import 'dart:typed_data';

import '../../domain/models/analysis_result.dart';
import '../../domain/models/weather_context.dart';
import '../services/gemini_agronom_service.dart';

class AgronomRepository {
  AgronomRepository({required this._geminiService});

  final GeminiAgronomService _geminiService;

  bool get isLiveAiConfigured => _geminiService.hasApiKey;

  Future<AnalysisResult> analyzePlant({
    required WeatherContext weather,
    String question = '',
    Uint8List? imageBytes,
    String imageMimeType = 'image/jpeg',
  }) {
    return _geminiService.analyze(
      weather: weather,
      question: question,
      imageBytes: imageBytes,
      imageMimeType: imageMimeType,
    );
  }
}
