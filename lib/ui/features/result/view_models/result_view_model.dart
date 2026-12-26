import 'package:flutter/foundation.dart';

import '../../../../data/repositories/garden_repository.dart';
import '../../../../data/repositories/library_repository.dart';
import '../../../../data/services/voice_service.dart';
import '../../../../domain/models/analysis_result.dart';

class ResultViewModel extends ChangeNotifier {
  ResultViewModel({
    required this.result,
    required this.regionName,
    required this._gardenRepository,
    required this._libraryRepository,
    required this._voiceService,
    this.imagePath,
    this.alreadyInGarden = false,
  }) : _addedToGarden = alreadyInGarden {
    _voiceService.addListener(_onDependencyChanged);
    _libraryRepository.addListener(_onDependencyChanged);
  }

  final AnalysisResult result;
  final String regionName;
  final String? imagePath;
  final bool alreadyInGarden;

  final GardenRepository _gardenRepository;
  final LibraryRepository _libraryRepository;
  final VoiceService _voiceService;

  bool _addedToGarden;
  bool get addedToGarden => _addedToGarden;

  String _speakingTarget = '';
  bool get isSpeakingSummary =>
      _voiceService.isSpeaking && _speakingTarget == 'summary';
  bool get isSpeakingGuide =>
      _voiceService.isSpeaking && _speakingTarget == 'guide';

  bool get isGuideSavedOffline =>
      _libraryRepository.isGuideSavedOffline(result.qollanma.id);

  void _onDependencyChanged() {
    if (!_voiceService.isSpeaking) {
      _speakingTarget = '';
    }
    notifyListeners();
  }

  Future<void> toggleSpeakSummary() async {
    if (isSpeakingSummary) {
      _speakingTarget = '';
      await _voiceService.stopSpeaking();
      return;
    }
    _speakingTarget = 'summary';
    notifyListeners();
    await _voiceService.speak(result.ovozliJavob);
  }

  Future<void> toggleSpeakGuide() async {
    if (isSpeakingGuide) {
      _speakingTarget = '';
      await _voiceService.stopSpeaking();
      return;
    }
    _speakingTarget = 'guide';
    notifyListeners();
    await _voiceService.speak(result.qollanma.ttsFullText);
  }

  Future<void> toggleSaveGuideOffline() async {
    await _libraryRepository.toggleOfflineGuide(result.qollanma);
  }

  Future<void> addToMyGarden() async {
    if (_addedToGarden) return;
    await _gardenRepository.addFromResult(
      result: result,
      regionName: regionName,
      imagePath: imagePath,
    );
    await _libraryRepository.saveOfflineGuide(result.qollanma);
    _addedToGarden = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _voiceService.stopSpeaking();
    _voiceService.removeListener(_onDependencyChanged);
    _libraryRepository.removeListener(_onDependencyChanged);
    super.dispose();
  }
}
