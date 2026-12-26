import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../domain/models/analysis_result.dart';
import '../../../../domain/models/weather_context.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_action_button.dart';
import '../view_models/home_view_model.dart';

class HomeView extends StatefulWidget {
  const HomeView({
    super.key,
    required this.viewModel,
    required this.onOpenResult,
    required this.onOpenMyGarden,
    required this.onOpenLibrary,
  });

  final HomeViewModel viewModel;
  final void Function(AnalysisResult result, String? imagePath) onOpenResult;
  final VoidCallback onOpenMyGarden;
  final VoidCallback onOpenLibrary;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _holdVoiceTranscript = '';

  @override
  void initState() {
    super.initState();
    widget.viewModel.init();
  }

  Future<void> _showCameraChoiceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '📷 Rasmni qayerdan olasiz?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                BigActionButton(
                  label: 'Kamerada rasmga olish',
                  subtitle: "Ko'chat yoki bargni yaqindan oling",
                  icon: Icons.camera_alt_rounded,
                  minHeight: 74,
                  backgroundColor: AppColors.primaryGreen,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _handleImageSource(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 12),
                BigActionButton(
                  label: 'Galereyadan tanlash',
                  subtitle: 'Telefondagi tayyor rasmni yuklash',
                  icon: Icons.photo_library_rounded,
                  minHeight: 74,
                  backgroundColor: AppColors.voiceBlue,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _handleImageSource(ImageSource.gallery);
                  },
                ),
                const SizedBox(height: 12),
                BigActionButton(
                  label: "Namuna: Olma ko'chatini tekshirish",
                  icon: Icons.eco_rounded,
                  minHeight: 64,
                  backgroundColor: AppColors.primaryGreenSoft,
                  foregroundColor: AppColors.primaryGreen,
                  borderColor: AppColors.primaryGreen,
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _runDemoSample();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleImageSource(ImageSource source) async {
    final outcome = await widget.viewModel.captureAndAnalyze(source: source);
    if (!mounted) return;
    if (outcome == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Rasm tanlanmadi. Qayta urinib ko'ring yoki namunani bosing.",
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
      return;
    }
    widget.onOpenResult(outcome.result, outcome.imagePath);
  }

  Future<void> _runDemoSample() async {
    final result = await widget.viewModel.analyzeDemoSample();
    if (!mounted) return;
    widget.onOpenResult(result, null);
  }

  Future<void> _showVoiceQuestionSheet() async {
    final controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final listening = widget.viewModel.isListening;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        "🎤 Savolingizni gapiring",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onLongPressStart: (_) async {
                          await widget.viewModel.startHoldToSpeak(
                            onPartial: (text) {
                              controller.text = text;
                              setModalState(() {});
                            },
                          );
                          setModalState(() {});
                        },
                        onLongPressEnd: (_) async {
                          final spoken = await widget.viewModel
                              .stopHoldToSpeak();
                          if (spoken.isNotEmpty) {
                            controller.text = spoken;
                          }
                          setModalState(() {});
                        },
                        child: BigActionButton(
                          label: listening
                              ? '🎙️ Tinglayapman... Qo\'yib yuboring'
                              : '🎤 Bosib ushlab gapiring',
                          icon: listening
                              ? Icons.graphic_eq_rounded
                              : Icons.mic_rounded,
                          minHeight: 74,
                          backgroundColor: listening
                              ? AppColors.statusRedFg
                              : AppColors.voiceBlue,
                          onPressed: () async {
                            if (widget.viewModel.isListening) {
                              final spoken = await widget.viewModel
                                  .stopHoldToSpeak();
                              if (spoken.isNotEmpty) {
                                controller.text = spoken;
                              }
                            } else {
                              await widget.viewModel.startHoldToSpeak(
                                onPartial: (text) {
                                  controller.text = text;
                                  setModalState(() {});
                                },
                              );
                            }
                            setModalState(() {});
                          },
                        ),
                      ),
                      if (widget.viewModel.voiceStatusMessage != null) ...[
                        const SizedBox(height: 8),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            widget.viewModel.voiceStatusMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextField(
                        controller: controller,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        decoration: InputDecoration(
                          hintText: "Masalan: Barglar sarg'ayyapti, nima qilay?",
                          hintStyle: const TextStyle(
                            fontSize: 18,
                            color: AppColors.textSecondary,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceTint,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.primaryGreen,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Tez savollar (1 marta bosing):',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _QuickQuestionChip(
                            label: "Barglar sarg'ayyapti",
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _submitQuestion("Barglar sarg'ayyapti, nima qilay?");
                            },
                          ),
                          _QuickQuestionChip(
                            label: 'Shira (bit) tushdi',
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _submitQuestion(
                                "Daraxt barglariga shira tushib bujmayyapti",
                              );
                            },
                          ),
                          _QuickQuestionChip(
                            label: 'Shaftoli va uzum kesish',
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _submitQuestion(
                                "Shaftoli va uzumni qachon qancha butalash kerak?",
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      BigActionButton(
                        label: 'Javob olish',
                        icon: Icons.send_rounded,
                        backgroundColor: AppColors.primaryGreen,
                        onPressed: () {
                          final q = controller.text.trim();
                          Navigator.of(sheetContext).pop();
                          _submitQuestion(
                            q.isEmpty
                                ? "Olma ko'chatini qanday ekish va kesish kerak?"
                                : q,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitQuestion(String question) async {
    final result = await widget.viewModel.analyzeVoiceOrTextQuestion(question);
    if (!mounted) return;
    widget.onOpenResult(result, null);
  }

  Future<void> _showRegionPickerSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '📍 Hududingizni tanlang',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: UzbekistanRegion.all.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final region = UzbekistanRegion.all[index];
                      final selected =
                          region.nomi == widget.viewModel.weather.region.nomi;
                      return Semantics(
                        selected: selected,
                        child: BigActionButton(
                          label: selected
                              ? '✓ ${region.nomi} — ${region.iqlimZonasi}'
                              : '${region.nomi} — ${region.iqlimZonasi}',
                          minHeight: 64,
                          backgroundColor: selected
                              ? AppColors.primaryGreen
                              : Colors.white,
                          foregroundColor: selected
                              ? Colors.white
                              : AppColors.textPrimary,
                          borderColor: AppColors.primaryGreen,
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            widget.viewModel.selectRegion(region);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final headerText = vm.weather.headerSummary(vm.todayTaskCount);

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final giantCardMinHeight =
                        ((constraints.maxHeight - 250) / 2).clamp(160.0, 260.0);

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 28,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Top Weather & Today Reminder Bar
                            Semantics(
                              button: true,
                              excludeSemantics: true,
                              label:
                                  "Ob-havo va hududni o'zgartirish: $headerText",
                              child: InkWell(
                                onTap: _showRegionPickerSheet,
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 64,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryGreenSoft,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: AppColors.primaryGreen,
                                      width: 2.2,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.wb_sunny_rounded,
                                        color: AppColors.voiceGold,
                                        size: 32,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          headerText,
                                          style: const TextStyle(
                                            fontSize: 19,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.location_on_rounded,
                                        color: AppColors.primaryGreen,
                                        size: 28,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // 2. Center 2 GIANT Action Cards
                            Column(
                              children: [
                                // GIANT GREEN CARD: RASMGA OLISH
                                _GiantHomeCard(
                                  key: const Key('btn_take_photo'),
                                  minHeight: giantCardMinHeight,
                                  backgroundColor: AppColors.primaryGreen,
                                  borderColor: const Color(0xFF0A361C),
                                  emoji: '📷',
                                  title: 'RASMGA OLISH',
                                  subtitle:
                                      "Ko'chat, barg yoki daraxtni ko'rsating",
                                  onTap: _showCameraChoiceSheet,
                                ),

                                const SizedBox(height: 14),

                                // GIANT BLUE/GOLD CARD: GAPIRIB SO'RASH
                                GestureDetector(
                                  onLongPressStart: (_) async {
                                    _holdVoiceTranscript = '';
                                    await vm.startHoldToSpeak(
                                      onPartial: (t) => _holdVoiceTranscript = t,
                                    );
                                  },
                                  onLongPressEnd: (_) async {
                                    final text = await vm.stopHoldToSpeak();
                                    final finalQ = text.trim().isNotEmpty
                                        ? text.trim()
                                        : _holdVoiceTranscript.trim();
                                    if (finalQ.isNotEmpty) {
                                      await _submitQuestion(finalQ);
                                    } else if (mounted) {
                                      await _showVoiceQuestionSheet();
                                    }
                                  },
                                  child: _GiantHomeCard(
                                    key: const Key('btn_voice_ask'),
                                    minHeight: giantCardMinHeight,
                                    backgroundColor: vm.isListening
                                        ? AppColors.statusRedFg
                                        : AppColors.voiceBlue,
                                    borderColor: const Color(0xFFF59E0B),
                                    emoji: '🎤',
                                    title: vm.isListening
                                        ? 'TINGLAYAPMAN...'
                                        : "GAPIRIB SO'RASH",
                                    subtitle: vm.isListening
                                        ? "Gapirib bo'lgach barmog'ingizni oling"
                                        : 'Bosib ushlab savol bering',
                                    onTap: _showVoiceQuestionSheet,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // 3. Bottom 2 Equal-Size Large Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: _BottomSquareButton(
                                    key: const Key('btn_my_garden'),
                                    emoji: '🌳',
                                    title: "Mening bog'im",
                                    badgeText: vm.todayTaskCount > 0
                                        ? '${vm.todayTaskCount} ta ish'
                                        : '${vm.savedTreesCount} ta daraxt',
                                    accentColor: AppColors.primaryGreen,
                                    onTap: widget.onOpenMyGarden,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _BottomSquareButton(
                                    key: const Key('btn_library'),
                                    emoji: '🎬',
                                    title: "Darslik va Qo'llanmalar",
                                    badgeText: 'Video + Oflayn',
                                    accentColor: AppColors.voiceGold,
                                    onTap: widget.onOpenLibrary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                if (vm.isAnalyzing)
                  Positioned.fill(
                    child: BlockSemantics(
                      child: Container(
                        color: Colors.white.withValues(alpha: 0.94),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(24),
                        child: Semantics(
                          container: true,
                          liveRegion: true,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 68,
                                height: 68,
                                child: CircularProgressIndicator(
                                  strokeWidth: 7,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                              const SizedBox(height: 22),
                              Text(
                                vm.analyzingMessage,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GiantHomeCard extends StatelessWidget {
  const _GiantHomeCard({
    super.key,
    required this.minHeight,
    required this.backgroundColor,
    required this.borderColor,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final double minHeight;
  final Color backgroundColor;
  final Color borderColor;
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '$title. $subtitle',
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        elevation: 4,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: minHeight),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor, width: 3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomSquareButton extends StatelessWidget {
  const _BottomSquareButton({
    super.key,
    required this.emoji,
    required this.title,
    required this.badgeText,
    required this.accentColor,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String badgeText;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '$title, $badgeText',
      child: Material(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accentColor, width: 2.4),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  badgeText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickQuestionChip extends StatelessWidget {
  const _QuickQuestionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 60),
        backgroundColor: AppColors.primaryGreenSoft,
        foregroundColor: AppColors.primaryGreen,
        side: const BorderSide(color: AppColors.primaryGreen, width: 1.8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }
}
