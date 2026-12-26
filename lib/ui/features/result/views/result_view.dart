import 'package:flutter/material.dart';

import '../../../../domain/models/analysis_result.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_action_button.dart';
import '../../../core/widgets/guide_viewer_section.dart';
import '../../../core/widgets/video_player_sheet.dart';
import '../view_models/result_view_model.dart';

class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.viewModel,
    this.onRetakePhoto,
  });

  final ResultViewModel viewModel;
  final VoidCallback? onRetakePhoto;

  void _showCareDetail(
    BuildContext context, {
    required String emoji,
    required String title,
    required List<({String label, String value})> details,
  }) {
    showModalBottomSheet<void>(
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
                Text(
                  '$emoji $title',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ...details.map(
                  (d) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.label,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          d.value,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                BigActionButton(
                  label: 'Tushunarli',
                  backgroundColor: AppColors.primaryGreen,
                  onPressed: () => Navigator.of(sheetContext).pop(),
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
      listenable: viewModel,
      builder: (context, _) {
        final result = viewModel.result;

        if (!result.rasmYaxshimi) {
          return Scaffold(
            appBar: AppBar(title: const Text('Qayta rasmga oling')),
            body: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '📷',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 72),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    result.qaytaRasmXabari ??
                        "Barg va poyani yaqinroqdan, yorug'roq joyda rasmga olib yuboring.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  BigActionButton(
                    label: 'QAYTA RASMGA OLISH',
                    icon: Icons.camera_alt_rounded,
                    minHeight: 74,
                    onPressed: () {
                      Navigator.of(context).pop();
                      onRetakePhoto?.call();
                    },
                  ),
                ],
              ),
            ),
          );
        }

        final statusColors = _svetoforColors(result.svetofor);

        return Scaffold(
          appBar: AppBar(title: const Text('Natija va Tavsiya')),
          body: SafeArea(
            child: ListView(
              key: const Key('result_scroll_list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                // 1. SVETOFOR + PLANT NAME + HUGE VOICE PLAYBACK BUTTON
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: statusColors.bg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: statusColors.fg, width: 2.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            statusColors.emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              result.svetofor.uzbekLabel.toUpperCase(),
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                color: statusColors.fg,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: statusColors.fg,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              '${result.asosiyMalumot.ishonchlilikFoiz}%',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: statusColors.fg,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        result.sarlavha,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${result.asosiyMalumot.ruschaNomi}'
                        '${result.asosiyMalumot.lotinchaNomi.isNotEmpty ? ' • ${result.asosiyMalumot.lotinchaNomi}' : ''}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${result.asosiyMalumot.taxminiyYoshi} • ${result.asosiyMalumot.kochatSifati}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      BigActionButton(
                        key: const Key('btn_listen_summary'),
                        label: viewModel.isSpeakingSummary
                            ? "TO'XTATISH"
                            : '🔊 OVOZDA ESHITISH',
                        icon: viewModel.isSpeakingSummary
                            ? Icons.stop_circle_rounded
                            : Icons.volume_up_rounded,
                        minHeight: 68,
                        backgroundColor: viewModel.isSpeakingSummary
                            ? AppColors.statusRedFg
                            : AppColors.primaryGreen,
                        onPressed: viewModel.toggleSpeakSummary,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 2. BUGUN NIMA QILISH KERAK? (3 numbered steps)
                Semantics(
                  header: true,
                  child: const Text(
                    '✅ Bugun nima qilish kerak?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(result.bugunQilishKerak.length, (index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceTint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.primaryGreen,
                        width: 1.8,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            result.bugunQilishKerak[index],
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 16),

                // 3. 2x2 CARE CARDS: KESISH | SUV | O'G'IT | DORI
                Semantics(
                  header: true,
                  child: const Text(
                    '📋 Parvarish kartalari (batafsil uchun bosing):',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _CareGridCard(
                        emoji: '✂️',
                        title: 'Kesish',
                        value: result.kartalar.kesish.qisqaBelgi,
                        accentColor: const Color(0xFF14532D),
                        bgColor: const Color(0xFFE8F5E9),
                        onTap: () => _showCareDetail(
                          context,
                          emoji: '✂️',
                          title: 'Kesish (Butalash)',
                          details: [
                            (label: 'Qisqa reja', value: result.kartalar.kesish.qisqaBelgi),
                            (label: 'Vaqti', value: result.kartalar.kesish.vaqti),
                            (label: 'Qancha', value: result.kartalar.kesish.qancha),
                            (label: 'Qanday kesish', value: result.kartalar.kesish.qanday),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CareGridCard(
                        emoji: '💧',
                        title: 'Suv',
                        value: result.kartalar.suv.qisqaBelgi,
                        accentColor: const Color(0xFF0369A1),
                        bgColor: const Color(0xFFE0F2FE),
                        onTap: () => _showCareDetail(
                          context,
                          emoji: '💧',
                          title: "Sug'orish",
                          details: [
                            (label: "Me'yor", value: result.kartalar.suv.qisqaBelgi),
                            (label: 'Izoh', value: result.kartalar.suv.izoh),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _CareGridCard(
                        emoji: '🌱',
                        title: "O'g'it",
                        value: result.kartalar.ogit.qisqaBelgi,
                        accentColor: const Color(0xFF92400E),
                        bgColor: const Color(0xFFFEF3C7),
                        onTap: () => _showCareDetail(
                          context,
                          emoji: '🌱',
                          title: "O'g'itlash",
                          details: [
                            (label: "Me'yor", value: result.kartalar.ogit.qisqaBelgi),
                            (label: 'Izoh', value: result.kartalar.ogit.izoh),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _CareGridCard(
                        emoji: '🛡️',
                        title: 'Dori',
                        value: result.kartalar.dori.qisqaBelgi,
                        badge: result.kartalar.dori.kutishKuni > 0
                            ? 'Kutish: ${result.kartalar.dori.kutishKuni} kun'
                            : null,
                        accentColor: const Color(0xFF991B1B),
                        bgColor: const Color(0xFFFEE2E2),
                        onTap: () => _showCareDetail(
                          context,
                          emoji: '🛡️',
                          title: 'Kasallikdan himoya',
                          details: [
                            (label: 'Tavsiya', value: result.kartalar.dori.qisqaBelgi),
                            (label: 'Chora', value: result.kartalar.dori.chora),
                            (
                              label: 'Majburiy kutish muddati',
                              value: result.kartalar.dori.kutishKuni > 0
                                  ? '${result.kartalar.dori.kutishKuni} kun meva yemang'
                                  : "Kutish muddati yo'q",
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // Ko'p hosil siri & Qilmaslik kerak
                if (result.kopHosilSiri.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.voiceGoldSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.voiceGold, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "🏆 Ko'p hosil siri:",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.voiceGold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          result.kopHosilSiri,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (result.qilmaslikKerak.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.statusRedBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.statusRedFg,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '⛔ Qilmaslik kerak:',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.statusRedFg,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...result.qilmaslikKerak.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '• $item',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // 4. VIDEO LESSONS SECTION
                if (result.videodarsliklar.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Semantics(
                    header: true,
                    child: const Text(
                      '🎥 Mavzuga mos videodarslar',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...result.videodarsliklar.map(
                    (lesson) => _VideoLessonCard(
                      lesson: lesson,
                      onPlay: () => VideoPlayerSheet.show(context, lesson),
                    ),
                  ),
                ],

                // 5. OFFLINE STEP-BY-STEP GUIDE SECTION
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: const Text(
                    "📖 Qadamma-qadam qo'llanma",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                GuideViewerSection(
                  guide: result.qollanma,
                  isSavedOffline: viewModel.isGuideSavedOffline,
                  isSpeaking: viewModel.isSpeakingGuide,
                  onToggleOfflineSave: viewModel.toggleSaveGuideOffline,
                  onSpeakGuide: viewModel.toggleSpeakGuide,
                ),

                const SizedBox(height: 22),

                // 6. BOTTOM BUTTON: ADD TO MY GARDEN (ENABLE REMINDER)
                BigActionButton(
                  key: const Key('btn_add_to_garden'),
                  label: viewModel.addedToGarden
                      ? "✅ Bog'ingizga qo'shildi"
                      : "➕ Bog'imga qo'shish (Eslatma yoqish)",
                  subtitle: viewModel.addedToGarden
                      ? "Keyingi eslatma: ${result.keyingiEslatma.kunSoni} kundan keyin"
                      : "Har ${result.keyingiEslatma.kunSoni} kunda eslatib turadi",
                  icon: viewModel.addedToGarden
                      ? Icons.check_circle_rounded
                      : Icons.add_circle_rounded,
                  minHeight: 74,
                  backgroundColor: viewModel.addedToGarden
                      ? AppColors.primaryGreenSoft
                      : AppColors.primaryGreen,
                  foregroundColor: viewModel.addedToGarden
                      ? AppColors.primaryGreen
                      : Colors.white,
                  borderColor: AppColors.primaryGreen,
                  onPressed: viewModel.addedToGarden
                      ? null
                      : () async {
                          await viewModel.addToMyGarden();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Daraxt \"Mening bog'im\"ga saqlandi va eslatma yoqildi!",
                                style: TextStyle(fontSize: 18),
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ({Color bg, Color fg, String emoji}) _svetoforColors(SvetoforStatus status) {
    switch (status) {
      case SvetoforStatus.yashil:
        return (
          bg: AppColors.statusGreenBg,
          fg: AppColors.statusGreenFg,
          emoji: '🟢',
        );
      case SvetoforStatus.sariq:
        return (
          bg: AppColors.statusYellowBg,
          fg: AppColors.statusYellowFg,
          emoji: '🟡',
        );
      case SvetoforStatus.qizil:
        return (
          bg: AppColors.statusRedBg,
          fg: AppColors.statusRedFg,
          emoji: '🔴',
        );
    }
  }
}

class _CareGridCard extends StatelessWidget {
  const _CareGridCard({
    required this.emoji,
    required this.title,
    required this.value,
    required this.accentColor,
    required this.bgColor,
    required this.onTap,
    this.badge,
  });

  final String emoji;
  final String title;
  final String value;
  final Color accentColor;
  final Color bgColor;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final badgePart = badge != null ? ' $badge.' : '';
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: "$title: $value.$badgePart Batafsil ko'rish uchun bosing.",
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            constraints: const BoxConstraints(minHeight: 140),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: accentColor, width: 2.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoLessonCard extends StatelessWidget {
  const _VideoLessonCard({required this.lesson, required this.onPlay});

  final VideoLesson lesson;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MergeSemantics(
        child: Material(
          color: AppColors.background,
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
                          lesson.sarlavha,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '▶ PLAY • ${lesson.davomiylikTavsiyasi}',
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.voiceGoldSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '👀 Videoda nimaga qarang: ${lesson.videodaNimagaQarang}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
