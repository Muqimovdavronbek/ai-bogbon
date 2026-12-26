import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../domain/models/analysis_result.dart';
import '../../../../domain/models/garden_tree.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/big_action_button.dart';
import '../view_models/my_garden_view_model.dart';

class MyGardenView extends StatefulWidget {
  const MyGardenView({
    super.key,
    required this.viewModel,
    required this.onOpenTreeGuide,
  });

  final MyGardenViewModel viewModel;
  final void Function(GardenTree tree) onOpenTreeGuide;

  @override
  State<MyGardenView> createState() => _MyGardenViewState();
}

class _MyGardenViewState extends State<MyGardenView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.init();
  }

  Future<void> _confirmDelete(GardenTree tree) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(
          "Daraxtni o'chirasizmi?",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        content: Text(
          '"${tree.nomi}" ro\'yxatdan olib tashlanadi.',
          style: const TextStyle(fontSize: 19),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(64, 60),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Bekor qilish',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(64, 60),
              backgroundColor: AppColors.statusRedFg,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.viewModel.deleteTree(tree.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final trees = widget.viewModel.trees;
        return Scaffold(
          appBar: AppBar(title: const Text("🌳 Mening bog'im")),
          body: SafeArea(
            child: trees.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          '🌱',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 72),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Bog'ingizda hali saqlangan daraxt yo'q.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Bosh ekranda rasmga olib yoki savol berib, daraxtni \"Bog'imga qo'shish\" tugmasi bilan saqlang.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        BigActionButton(
                          label: 'Bosh ekranga qaytish',
                          icon: Icons.arrow_back_rounded,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: trees.length,
                    itemBuilder: (context, index) {
                      final tree = trees[index];
                      return _GardenTreeCard(
                        tree: tree,
                        onOpenGuide: () => widget.onOpenTreeGuide(tree),
                        onMarkDone: () async {
                          await widget.viewModel.markTaskDone(tree.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Barakalla! \"${tree.nomi}\" uchun keyingi eslatma ${tree.eslatmaKunSoni} kundan keyinga belgilandi.",
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          );
                        },
                        onDelete: () => _confirmDelete(tree),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _GardenTreeCard extends StatelessWidget {
  const _GardenTreeCard({
    required this.tree,
    required this.onOpenGuide,
    required this.onMarkDone,
    required this.onDelete,
  });

  final GardenTree tree;
  final VoidCallback onOpenGuide;
  final VoidCallback onMarkDone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isDue = tree.isDueTodayOrOverdue;
    final statusEmoji = switch (tree.svetofor) {
      SvetoforStatus.yashil => '🟢',
      SvetoforStatus.sariq => '🟡',
      SvetoforStatus.qizil => '🔴',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDue ? AppColors.voiceGold : AppColors.primaryGreen,
          width: 2.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TreeAvatar(imagePath: tree.rasmYoli),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(statusEmoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            tree.nomi,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Holat: ${tree.svetofor.uzbekLabel} • 📍 ${tree.hudud}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDue
                            ? AppColors.voiceGoldSoft
                            : AppColors.primaryGreenSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '⏰ ${tree.keyingiIshVaqtiLabel}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: isDue
                              ? AppColors.voiceGold
                              : AppColors.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: "${tree.nomi} ni o'chirish",
                constraints: const BoxConstraints(minWidth: 60, minHeight: 60),
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 30,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              tree.keyingiIshMatni,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          BigActionButton(
            label: "📖 Shaxsiy qo'llanma",
            icon: Icons.menu_book_rounded,
            backgroundColor: AppColors.primaryGreen,
            onPressed: onOpenGuide,
          ),
          const SizedBox(height: 10),
          BigActionButton(
            label: isDue ? '✅ Bugungi ishni bajardim' : '✅ Ishni bajardim',
            icon: Icons.check_circle_outline_rounded,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.primaryGreen,
            borderColor: AppColors.primaryGreen,
            onPressed: onMarkDone,
          ),
        ],
      ),
    );
  }
}

class _TreeAvatar extends StatelessWidget {
  const _TreeAvatar({this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (!kIsWeb && path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            file,
            width: 78,
            height: 78,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        );
      }
    }

    return ExcludeSemantics(
      child: Container(
        width: 78,
        height: 78,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primaryGreenSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryGreen, width: 2),
        ),
        child: const Text('🌳', style: TextStyle(fontSize: 40)),
      ),
    );
  }
}
