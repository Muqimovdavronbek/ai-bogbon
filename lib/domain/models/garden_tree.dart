import 'dart:convert';
import 'analysis_result.dart';

class GardenTree {
  const GardenTree({
    required this.id,
    required this.nomi,
    required this.hudud,
    required this.svetofor,
    required this.qoshilganSana,
    required this.keyingiIshSana,
    required this.keyingiIshMatni,
    required this.eslatmaKunSoni,
    required this.shaxsiyNatija,
    this.rasmYoli,
  });

  final String id;
  final String nomi;
  final String hudud;
  final SvetoforStatus svetofor;
  final DateTime qoshilganSana;
  final DateTime keyingiIshSana;
  final String keyingiIshMatni;
  final int eslatmaKunSoni;
  final AnalysisResult shaxsiyNatija;
  final String? rasmYoli;

  bool get isDueTodayOrOverdue {
    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return !keyingiIshSana.isAfter(todayEnd);
  }

  String get keyingiIshVaqtiLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
      keyingiIshSana.year,
      keyingiIshSana.month,
      keyingiIshSana.day,
    );
    final diff = due.difference(today).inDays;
    if (diff < 0) return 'Bugun (kechikkan)';
    if (diff == 0) return 'Bugun qilish kerak';
    if (diff == 1) return 'Ertaga';
    return '$diff kundan keyin';
  }

  GardenTree markTaskCompleted() {
    final nextDays = eslatmaKunSoni <= 0 ? 14 : eslatmaKunSoni;
    return GardenTree(
      id: id,
      nomi: nomi,
      hudud: hudud,
      svetofor: SvetoforStatus.yashil,
      qoshilganSana: qoshilganSana,
      keyingiIshSana: DateTime.now().add(Duration(days: nextDays)),
      keyingiIshMatni: keyingiIshMatni,
      eslatmaKunSoni: nextDays,
      shaxsiyNatija: shaxsiyNatija,
      rasmYoli: rasmYoli,
    );
  }

  factory GardenTree.fromJson(Map<String, dynamic> json) {
    return GardenTree(
      id: (json['id'] ?? '').toString(),
      nomi: (json['nomi'] ?? 'Daraxt').toString(),
      hudud: (json['hudud'] ?? "Farg'ona").toString(),
      svetofor: SvetoforStatus.fromString(json['svetofor']?.toString()),
      qoshilganSana:
          DateTime.tryParse(json['qoshilgan_sana']?.toString() ?? '') ??
          DateTime.now(),
      keyingiIshSana:
          DateTime.tryParse(json['keyingi_ish_sana']?.toString() ?? '') ??
          DateTime.now().add(const Duration(days: 7)),
      keyingiIshMatni: (json['keyingi_ish_matni'] ?? 'Sug\'orish va tekshirish')
          .toString(),
      eslatmaKunSoni: (json['eslatma_kun_soni'] is num)
          ? (json['eslatma_kun_soni'] as num).round()
          : 14,
      shaxsiyNatija: AnalysisResult.fromJson(
        (json['shaxsiy_natija'] as Map<String, dynamic>?) ?? const {},
      ),
      rasmYoli: json['rasm_yoli']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nomi': nomi,
    'hudud': hudud,
    'svetofor': svetofor.name,
    'qoshilgan_sana': qoshilganSana.toIso8601String(),
    'keyingi_ish_sana': keyingiIshSana.toIso8601String(),
    'keyingi_ish_matni': keyingiIshMatni,
    'eslatma_kun_soni': eslatmaKunSoni,
    'shaxsiy_natija': shaxsiyNatija.toJson(),
    'rasm_yoli': rasmYoli,
  };

  static String encodeList(List<GardenTree> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());

  static List<GardenTree> decodeList(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(GardenTree.fromJson)
        .toList();
  }
}
