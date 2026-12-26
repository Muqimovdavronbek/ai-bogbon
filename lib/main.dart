import 'package:flutter/material.dart';

import 'data/repositories/agronom_repository.dart';
import 'data/repositories/garden_repository.dart';
import 'data/repositories/library_repository.dart';
import 'data/services/gemini_agronom_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/voice_service.dart';
import 'data/services/weather_service.dart';
import 'domain/models/analysis_result.dart';
import 'domain/models/garden_tree.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/home/views/home_view.dart';
import 'ui/features/library/view_models/library_view_model.dart';
import 'ui/features/library/views/library_view.dart';
import 'ui/features/my_garden/view_models/my_garden_view_model.dart';
import 'ui/features/my_garden/views/my_garden_view.dart';
import 'ui/features/result/view_models/result_view_model.dart';
import 'ui/features/result/views/result_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AiBogbonApp());
}

class AiBogbonApp extends StatefulWidget {
  const AiBogbonApp({
    super.key,
    this.enablePlatformVoicePlugins = true,
  });

  final bool enablePlatformVoicePlugins;

  @override
  State<AiBogbonApp> createState() => _AiBogbonAppState();
}

class _AiBogbonAppState extends State<AiBogbonApp> {
  late final LocalStorageService _storageService;
  late final WeatherService _weatherService;
  late final VoiceService _voiceService;
  late final GeminiAgronomService _geminiService;
  late final AgronomRepository _agronomRepository;
  late final GardenRepository _gardenRepository;
  late final LibraryRepository _libraryRepository;
  late final HomeViewModel _homeViewModel;

  @override
  void initState() {
    super.initState();
    _storageService = LocalStorageService();
    _weatherService = WeatherService();
    _voiceService = VoiceService(
      enablePlatformPlugins: widget.enablePlatformVoicePlugins,
    );
    _geminiService = GeminiAgronomService();
    _agronomRepository = AgronomRepository(geminiService: _geminiService);
    _gardenRepository = GardenRepository(storageService: _storageService);
    _libraryRepository = LibraryRepository(storageService: _storageService);
    _homeViewModel = HomeViewModel(
      agronomRepository: _agronomRepository,
      gardenRepository: _gardenRepository,
      weatherService: _weatherService,
      voiceService: _voiceService,
      storageService: _storageService,
    );
    _libraryRepository.load();
  }

  @override
  void dispose() {
    _homeViewModel.dispose();
    _gardenRepository.dispose();
    _libraryRepository.dispose();
    _voiceService.dispose();
    super.dispose();
  }

  void _openResultScreen(
    BuildContext context,
    AnalysisResult result,
    String? imagePath, {
    bool alreadyInGarden = false,
  }) {
    final resultVm = ResultViewModel(
      result: result,
      regionName: _homeViewModel.weather.region.nomi,
      gardenRepository: _gardenRepository,
      libraryRepository: _libraryRepository,
      voiceService: _voiceService,
      imagePath: imagePath,
      alreadyInGarden: alreadyInGarden,
    );

    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => ResultView(viewModel: resultVm),
          ),
        )
        .whenComplete(resultVm.dispose);
  }

  void _openLibraryScreen(BuildContext context) {
    final libraryVm = LibraryViewModel(
      libraryRepository: _libraryRepository,
      voiceService: _voiceService,
    );
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => LibraryView(viewModel: libraryVm),
          ),
        )
        .whenComplete(libraryVm.dispose);
  }

  void _openMyGardenScreen(BuildContext context) {
    final gardenVm = MyGardenViewModel(gardenRepository: _gardenRepository);
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => MyGardenView(
              viewModel: gardenVm,
              onOpenTreeGuide: (GardenTree tree) => _openResultScreen(
                context,
                tree.shaxsiyNatija,
                tree.rasmYoli,
                alreadyInGarden: true,
              ),
            ),
          ),
        )
        .whenComplete(gardenVm.dispose);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "AI Bog'bon",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: Builder(
        builder: (navContext) => HomeView(
          viewModel: _homeViewModel,
          onOpenResult: (result, imagePath) =>
              _openResultScreen(navContext, result, imagePath),
          onOpenMyGarden: () => _openMyGardenScreen(navContext),
          onOpenLibrary: () => _openLibraryScreen(navContext),
        ),
      ),
    );
  }
}
