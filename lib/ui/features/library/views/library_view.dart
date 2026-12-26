import 'package:flutter/material.dart';

import '../../../../domain/models/analysis_result.dart';
import '../../../../domain/models/library_content.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/guide_viewer_section.dart';
import '../../../core/widgets/video_player_sheet.dart';
import '../view_models/library_view_model.dart';

class LibraryView extends StatefulWidget {
  const LibraryView({super.key, required this.viewModel});

  final LibraryViewModel viewModel;

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.init();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final selected = vm.selectedCategory;
        final isSearching = vm.searchQuery.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            leadingWidth: 64,
            title: Text(
              selected != null
                  ? '${selected.emoji} ${selected.nomi}'
                  : "🎬 Darslik va Qo'llanmalar",
            ),
            leading: IconButton(
              tooltip: 'Orqaga',
              constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
              icon: const Icon(Icons.arrow_back_rounded, size: 30),
              onPressed: () {
                if (selected != null) {
                  vm.selectCategory(null);
                } else {
                  Navigator.of(context).pop();
                }
              },
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                // 1. BIG VOICE SEARCH BAR
                Container(
                  constraints: const BoxConstraints(minHeight: 68),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primaryGreen,
                      width: 2.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('library_search_input'),
                          controller: _searchController,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          decoration: const InputDecoration(
                            hintText: '🎤 Qaysi daraxtni qidiryapsiz?',
                            hintStyle: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                          ),
                          onChanged: vm.setSearchQuery,
                        ),
                      ),
                      if (isSearching) ...[
                        IconButton(
                          tooltip: 'Qidiruvni tozalash',
                          constraints: const BoxConstraints(
                            minWidth: 56,
                            minHeight: 56,
                          ),
                          icon: const Icon(Icons.close_rounded, size: 28),
                          onPressed: () {
                            _searchController.clear();
                            vm.setSearchQuery('');
                          },
                        ),
                        const SizedBox(width: 8),
                      ] else
                        const SizedBox(width: 4),
                      Semantics(
                        button: true,
                        label: vm.isListening
                            ? "Ovozli qidiruvni to'xtatish"
                            : 'Ovoz bilan qidirish',
                        child: Tooltip(
                          message: vm.isListening
                              ? "Ovozli qidiruvni to'xtatish"
                              : 'Ovoz bilan qidirish',
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: ElevatedButton(
                              key: const Key('btn_library_voice_search'),
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                backgroundColor: vm.isListening
                                    ? AppColors.statusRedFg
                                    : AppColors.voiceBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => vm.toggleVoiceSearch(
                                onQuery: (q) {
                                  _searchController.text = q;
                                },
                              ),
                              child: Icon(
                                vm.isListening
                                    ? Icons.stop_rounded
                                    : Icons.mic_rounded,
                                size: 30,
                                semanticLabel: vm.isListening
                                    ? "Ovozli qidiruvni to'xtatish"
                                    : 'Ovoz bilan qidirish',
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // 2. EITHER 5 BIG CATEGORY CARDS OR CATEGORY/SEARCH CONTENT WITH 2 SIMPLE TABS
                if (selected == null && !isSearching) ...[
                  if (vm.savedOfflineGuides.isNotEmpty) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreenSoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primaryGreen,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.offline_pin_rounded,
                            color: AppColors.primaryGreen,
                            size: 32,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Telefoningizda ${vm.savedOfflineGuides.length} ta oflayn qo'llanma saqlangan",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  ...vm.categories.map(
                    (cat) => _CategoryCard(
                      category: cat,
                      onTap: () => vm.selectCategory(cat),
                    ),
                  ),
                ] else ...[
                  // 2 SIMPLE LARGE TABS: ▶️ Videodarslar | 📖 Oflayn qo'llanmalar
                  Row(
                    children: [
                      Expanded(
                        child: _BigTabButton(
                          key: const Key('tab_videos'),
                          label: '▶️ Videodarslar',
                          selected: vm.activeTabIndex == 0,
                          onTap: () => vm.setActiveTab(0),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BigTabButton(
                          key: const Key('tab_guides'),
                          label: "📖 Oflayn qo'llanmalar",
                          selected: vm.activeTabIndex == 1,
                          onTap: () => vm.setActiveTab(1),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  if (vm.activeTabIndex == 0) ...[
                    if (vm.filteredVideos.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          "Mos videodars topilmadi. Boshqa so'z bilan qidiring.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 19),
                        ),
                      )
                    else
                      ...vm.filteredVideos.map(
                        (video) => _LibraryVideoCard(
                          video: video,
                          onPlay: () => VideoPlayerSheet.show(context, video),
                        ),
                      ),
                  ] else ...[
                    if (vm.filteredGuides.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          "Mos qo'llanma topilmadi. Boshqa so'z bilan qidiring.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 19),
                        ),
                      )
                    else
                      ...vm.filteredGuides.map(
                        (guide) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: GuideViewerSection(
                            guide: guide,
                            isSavedOffline: vm.isGuideSavedOffline(guide.id),
                            isSpeaking: vm.isSpeakingGuide(guide.id),
                            onToggleOfflineSave: () =>
                                vm.toggleOfflineSave(guide),
                            onSpeakGuide: () => vm.toggleSpeakGuide(guide),
                          ),
                        ),
                      ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});

  final LibraryCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Color(category.accentHex);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: MergeSemantics(
        child: Material(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: accent, width: 2.4),
              ),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: accent, width: 1.8),
                    ),
                    child: Text(
                      category.emoji,
                      style: const TextStyle(fontSize: 36),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.nomi,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          category.qisqaIzoh,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: accent,
                    size: 26,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BigTabButton extends StatelessWidget {
  const _BigTabButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: selected ? AppColors.primaryGreen : Colors.white,
            foregroundColor: selected ? Colors.white : AppColors.textPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.primaryGreen, width: 2.2),
            ),
          ),
          child: Text(
            selected ? '✓ $label' : label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

class _LibraryVideoCard extends StatelessWidget {
  const _LibraryVideoCard({required this.video, required this.onPlay});

  final VideoLesson video;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: MergeSemantics(
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onPlay,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFDC2626), width: 2.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 46,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              video.sarlavha,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '▶ Videoni ochish • ${video.davomiylikTavsiyasi}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.voiceGoldSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '👀 Videoda nimaga qarang: ${video.videodaNimagaQarang}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
