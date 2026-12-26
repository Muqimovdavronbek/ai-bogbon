import 'analysis_result.dart';

class LibraryCategory {
  const LibraryCategory({
    required this.id,
    required this.emoji,
    required this.nomi,
    required this.qisqaIzoh,
    required this.accentHex,
    required this.videodarslar,
    required this.qollanmalar,
  });

  final String id;
  final String emoji;
  final String nomi;
  final String qisqaIzoh;
  final int accentHex;
  final List<VideoLesson> videodarslar;
  final List<StepGuide> qollanmalar;
}
