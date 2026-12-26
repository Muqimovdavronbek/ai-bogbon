import 'package:flutter/material.dart';

import '../../../domain/models/analysis_result.dart';
import '../theme/app_theme.dart';
import 'big_action_button.dart';
import 'step_diagram_card.dart';

class GuideViewerSection extends StatefulWidget {
  const GuideViewerSection({
    super.key,
    required this.guide,
    required this.isSavedOffline,
    required this.isSpeaking,
    required this.onToggleOfflineSave,
    required this.onSpeakGuide,
  });

  final StepGuide guide;
  final bool isSavedOffline;
  final bool isSpeaking;
  final VoidCallback onToggleOfflineSave;
  final VoidCallback onSpeakGuide;

  @override
  State<GuideViewerSection> createState() => _GuideViewerSectionState();
}

class _GuideViewerSectionState extends State<GuideViewerSection> {
  final Set<int> _checkedTools = {};

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryGreen, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📖', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.nomi,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      "O'qish vaqti: ${guide.oqishVaqti} • Internetsiz ishlaydi",
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Voice read guide + Offline save big buttons
          BigActionButton(
            label: widget.isSpeaking
                ? "O'qishni to'xtatish"
                : "🔊 Qo'llanmani ovozda o'qish",
            icon: widget.isSpeaking
                ? Icons.stop_circle_rounded
                : Icons.volume_up_rounded,
            backgroundColor: widget.isSpeaking
                ? AppColors.statusRedFg
                : AppColors.voiceBlue,
            onPressed: widget.onSpeakGuide,
          ),
          const SizedBox(height: 10),
          BigActionButton(
            label: widget.isSavedOffline
                ? '✅ Oflayn saqlangan'
                : '💾 Oflayn saqlash',
            icon: widget.isSavedOffline
                ? Icons.offline_pin_rounded
                : Icons.download_for_offline_rounded,
            backgroundColor: widget.isSavedOffline
                ? AppColors.primaryGreenSoft
                : Colors.white,
            foregroundColor: AppColors.primaryGreen,
            borderColor: AppColors.primaryGreen,
            onPressed: widget.onToggleOfflineSave,
          ),

          if (guide.kerakliAsboblar.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Text(
              '🧰 Kerakli asboblar (bosib belgilang):',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(guide.kerakliAsboblar.length, (index) {
              final checked = _checkedTools.contains(index);
              final toolName = guide.kerakliAsboblar[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Semantics(
                  checked: checked,
                  label: toolName,
                  excludeSemantics: true,
                  child: Material(
                    color: checked ? AppColors.primaryGreenSoft : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        setState(() {
                          if (checked) {
                            _checkedTools.remove(index);
                          } else {
                            _checkedTools.add(index);
                          }
                        });
                      },
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 64),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: checked
                                ? AppColors.primaryGreen
                                : AppColors.cardBorder,
                            width: 1.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              checked
                                  ? Icons.check_box_rounded
                                  : Icons.check_box_outline_blank_rounded,
                              size: 32,
                              color: AppColors.primaryGreen,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                toolName,
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                  decoration: checked
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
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
            }),
          ],

          const SizedBox(height: 16),
          const Text(
            '📋 Qadamma-qadam bajarish:',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...guide.qadamlar.map(
            (step) => StepDiagramCard(
              stepNumber: step.qadam,
              title: step.sarlavha,
              description: step.matn,
              diagramCaption: step.rasmTavsifi,
            ),
          ),

          if (guide.kengTarqalganXatolar.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.statusRedBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.statusRedFg, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '⚠️ Keng tarqalgan xatolar:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.statusRedFg,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...guide.kengTarqalganXatolar.map(
                    (mistake) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '• ',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppColors.statusRedFg,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              mistake,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
