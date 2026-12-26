import 'package:flutter/foundation.dart';

import '../../../../data/repositories/library_repository.dart';
import '../../../../data/services/voice_service.dart';
import '../../../../domain/models/analysis_result.dart';
import '../../../../domain/models/library_content.dart';

class LibraryViewModel extends ChangeNotifier {
  LibraryViewModel({
    required this._libraryRepository,
    required this._voiceService,
  }) {
    _libraryRepository.addListener(_onDependencyChanged);
    _voiceService.addListener(_onDependencyChanged);
  }

  final LibraryRepository _libraryRepository;
  final VoiceService _voiceService;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  LibraryCategory? _selectedCategory;
  LibraryCategory? get selectedCategory => _selectedCategory;

  /// 0 = Videodarslar, 1 = Oflayn qo'llanmalar
  int _activeTabIndex = 0;
  int get activeTabIndex => _activeTabIndex;

  String _speakingGuideId = '';
  bool isSpeakingGuide(String guideId) =>
      _voiceService.isSpeaking && _speakingGuideId == guideId;

  bool get isListening => _voiceService.isListening;
  List<LibraryCategory> get categories => _libraryRepository.categories;

  List<StepGuide> get savedOfflineGuides =>
      _libraryRepository.savedOfflineGuides.values.toList();

  void _onDependencyChanged() {
    if (!_voiceService.isSpeaking) {
      _speakingGuideId = '';
    }
    notifyListeners();
  }

  Future<void> init() async {
    await _libraryRepository.load();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.trim();
    notifyListeners();
  }

  void selectCategory(LibraryCategory? category) {
    _selectedCategory = category;
    _activeTabIndex = 0;
    notifyListeners();
  }

  void setActiveTab(int index) {
    _activeTabIndex = index;
    notifyListeners();
  }

  bool isGuideSavedOffline(String guideId) =>
      _libraryRepository.isGuideSavedOffline(guideId);

  Future<void> toggleOfflineSave(StepGuide guide) async {
    await _libraryRepository.toggleOfflineGuide(guide);
  }

  Future<void> toggleSpeakGuide(StepGuide guide) async {
    if (isSpeakingGuide(guide.id)) {
      _speakingGuideId = '';
      await _voiceService.stopSpeaking();
      return;
    }
    _speakingGuideId = guide.id;
    notifyListeners();
    await _voiceService.speak(guide.ttsFullText);
  }

  Future<void> toggleVoiceSearch({required ValueChanged<String> onQuery}) async {
    if (_voiceService.isListening) {
      final text = await _voiceService.stopListening();
      if (text.isNotEmpty) {
        setSearchQuery(text);
        onQuery(text);
      }
      return;
    }

    await _voiceService.startListening(
      onResult: (partial) {
        setSearchQuery(partial);
        onQuery(partial);
      },
    );
  }

  List<VideoLesson> get filteredVideos {
    final q = _searchQuery.toLowerCase();
    final source = _selectedCategory != null
        ? _selectedCategory!.videodarslar
        : categories.expand((c) => c.videodarslar).toList();
    if (q.isEmpty) return source;
    return source.where((v) {
      final hay =
          '${v.sarlavha} ${v.youtubeQidiruvUz} ${v.videodaNimagaQarang} ${v.kategoriyaTegi}'
              .toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  List<StepGuide> get filteredGuides {
    final q = _searchQuery.toLowerCase();
    final source = <StepGuide>[
      if (_selectedCategory != null)
        ..._selectedCategory!.qollanmalar
      else
        ...categories.expand((c) => c.qollanmalar),
    ];

    // Also include user's extra offline-saved guides from AI results when browsing all
    if (_selectedCategory == null) {
      for (final saved in _libraryRepository.savedOfflineGuides.values) {
        if (!source.any((g) => g.id == saved.id)) {
          source.add(saved);
        }
      }
    }

    if (q.isEmpty) return source;
    return source.where((g) {
      final stepsText = g.qadamlar
          .map((s) => '${s.sarlavha} ${s.matn}')
          .join(' ');
      final hay = '${g.nomi} $stepsText'.toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _voiceService.stopSpeaking();
    _libraryRepository.removeListener(_onDependencyChanged);
    _voiceService.removeListener(_onDependencyChanged);
    super.dispose();
  }
}
