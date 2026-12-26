import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../data/repositories/agronom_repository.dart';
import '../../../../data/repositories/garden_repository.dart';
import '../../../../data/services/local_storage_service.dart';
import '../../../../data/services/voice_service.dart';
import '../../../../data/services/weather_service.dart';
import '../../../../domain/models/analysis_result.dart';
import '../../../../domain/models/weather_context.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this._agronomRepository,
    required this._gardenRepository,
    required this._weatherService,
    required this._voiceService,
    required this._storageService,
    ImagePicker? imagePicker,
  }) : _imagePicker = imagePicker ?? ImagePicker() {
    _weather = WeatherContext(
      region: UzbekistanRegion.all.first,
      temperatureC: UzbekistanRegion.all.first.defaultTempC,
      conditionUz: 'Ochiq havo',
      date: DateTime.now(),
    );
    _gardenRepository.addListener(_onDependencyChanged);
    _voiceService.addListener(_onDependencyChanged);
  }

  final AgronomRepository _agronomRepository;
  final GardenRepository _gardenRepository;
  final WeatherService _weatherService;
  final VoiceService _voiceService;
  final LocalStorageService _storageService;
  final ImagePicker _imagePicker;

  late WeatherContext _weather;
  WeatherContext get weather => _weather;

  bool _isAnalyzing = false;
  bool get isAnalyzing => _isAnalyzing;

  String _analyzingMessage = "O'simlik tekshirilmoqda...";
  String get analyzingMessage => _analyzingMessage;

  bool get isListening => _voiceService.isListening;
  String get liveVoiceText => _voiceService.recognizedText;
  String? get voiceStatusMessage => _voiceService.statusMessage;
  int get todayTaskCount => _gardenRepository.todayTaskCount;
  int get savedTreesCount => _gardenRepository.trees.length;

  void _onDependencyChanged() {
    notifyListeners();
  }

  Future<void> init() async {
    await _gardenRepository.load();
    final savedRegionName = await _storageService.loadSelectedRegion();
    final region = UzbekistanRegion.byName(savedRegionName);
    _weather = await _weatherService.fetchWeather(region);
    notifyListeners();
  }

  Future<void> selectRegion(UzbekistanRegion region) async {
    await _storageService.saveSelectedRegion(region.nomi);
    _weather = WeatherContext(
      region: region,
      temperatureC: region.defaultTempC,
      conditionUz: 'Yangilanmoqda...',
      date: DateTime.now(),
    );
    notifyListeners();
    _weather = await _weatherService.fetchWeather(region);
    notifyListeners();
  }

  Future<({AnalysisResult result, String? imagePath})?> captureAndAnalyze({
    required ImageSource source,
  }) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );
      if (picked == null) return null;

      final bytes = await picked.readAsBytes();
      final result = await _runAnalysis(
        imageBytes: bytes,
        question: '',
        loadingText: "Rasmdan ko'chat va kasallik aniqlanmoqda...",
      );
      return (result: result, imagePath: picked.path);
    } catch (_) {
      return null;
    }
  }

  Future<AnalysisResult> analyzeDemoSample({String question = ''}) {
    return _runAnalysis(
      question: question,
      imageBytes: Uint8List(0),
      loadingText: "AI Bog'bon tahlil qilmoqda...",
    );
  }

  Future<AnalysisResult> analyzeVoiceOrTextQuestion(String question) {
    return _runAnalysis(
      question: question,
      loadingText: "Savolingizga aniq agronom javobi tayyorlanmoqda...",
    );
  }

  Future<bool> startHoldToSpeak({required ValueChanged<String> onPartial}) {
    return _voiceService.startListening(onResult: onPartial);
  }

  Future<String> stopHoldToSpeak() {
    return _voiceService.stopListening();
  }

  Future<AnalysisResult> _runAnalysis({
    required String question,
    Uint8List? imageBytes,
    required String loadingText,
  }) async {
    _isAnalyzing = true;
    _analyzingMessage = loadingText;
    notifyListeners();
    try {
      return await _agronomRepository.analyzePlant(
        weather: _weather,
        question: question,
        imageBytes: (imageBytes != null && imageBytes.isNotEmpty)
            ? imageBytes
            : null,
      );
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _gardenRepository.removeListener(_onDependencyChanged);
    _voiceService.removeListener(_onDependencyChanged);
    super.dispose();
  }
}
