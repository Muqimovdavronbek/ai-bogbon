import 'dart:convert';

enum SvetoforStatus {
  yashil,
  sariq,
  qizil;

  static SvetoforStatus fromString(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    if (normalized.contains('qizil')) return SvetoforStatus.qizil;
    if (normalized.contains('sariq')) return SvetoforStatus.sariq;
    return SvetoforStatus.yashil;
  }

  String get uzbekLabel {
    switch (this) {
      case SvetoforStatus.yashil:
        return "Sog'lom";
      case SvetoforStatus.sariq:
        return "E'tibor kerak";
      case SvetoforStatus.qizil:
        return 'Xavfli holat';
    }
  }
}

class AsosiyMalumot {
  const AsosiyMalumot({
    required this.uzbekchaNomi,
    required this.lotinchaNomi,
    required this.ruschaNomi,
    required this.ishonchlilikFoiz,
    required this.boshqaEhtimol,
    required this.taxminiyYoshi,
    required this.kochatSifati,
    required this.holati,
  });

  final String uzbekchaNomi;
  final String lotinchaNomi;
  final String ruschaNomi;
  final int ishonchlilikFoiz;
  final String boshqaEhtimol;
  final String taxminiyYoshi;
  final String kochatSifati;
  final String holati;

  factory AsosiyMalumot.fromJson(Map<String, dynamic> json) {
    return AsosiyMalumot(
      uzbekchaNomi: (json['uzbekcha_nomi'] ?? "Noma'lum o'simlik").toString(),
      lotinchaNomi: (json['lotincha_nomi'] ?? '').toString(),
      ruschaNomi: (json['ruscha_nomi'] ?? '').toString(),
      ishonchlilikFoiz: (json['ishonchlilik_foiz'] is num)
          ? (json['ishonchlilik_foiz'] as num).round()
          : int.tryParse('${json['ishonchlilik_foiz']}') ?? 85,
      boshqaEhtimol: (json['boshqa_ehtimol'] ?? '').toString(),
      taxminiyYoshi: (json['taxminiy_yoshi'] ?? 'Aniqlanmoqda').toString(),
      kochatSifati: (json['kochat_sifati'] ?? 'Yaroqli').toString(),
      holati: (json['holati'] ?? "Sog'lom").toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'uzbekcha_nomi': uzbekchaNomi,
    'lotincha_nomi': lotinchaNomi,
    'ruscha_nomi': ruschaNomi,
    'ishonchlilik_foiz': ishonchlilikFoiz,
    'boshqa_ehtimol': boshqaEhtimol,
    'taxminiy_yoshi': taxminiyYoshi,
    'kochat_sifati': kochatSifati,
    'holati': holati,
  };
}

class KesishKarta {
  const KesishKarta({
    required this.kerakmi,
    required this.qisqaBelgi,
    required this.vaqti,
    required this.qancha,
    required this.qanday,
  });

  final bool kerakmi;
  final String qisqaBelgi;
  final String vaqti;
  final String qancha;
  final String qanday;

  factory KesishKarta.fromJson(Map<String, dynamic> json) {
    return KesishKarta(
      kerakmi: json['kerakmi'] == true,
      qisqaBelgi: (json['qisqa_belgi'] ?? 'Hozir shart emas').toString(),
      vaqti: (json['vaqti'] ?? 'Fevral oxiri – Mart boshi').toString(),
      qancha: (json['qancha'] ?? 'Shoxning 25% gacha').toString(),
      qanday: (json['qanday'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'kerakmi': kerakmi,
    'qisqa_belgi': qisqaBelgi,
    'vaqti': vaqti,
    'qancha': qancha,
    'qanday': qanday,
  };
}

class SuvKarta {
  const SuvKarta({required this.qisqaBelgi, required this.izoh});

  final String qisqaBelgi;
  final String izoh;

  factory SuvKarta.fromJson(Map<String, dynamic> json) {
    return SuvKarta(
      qisqaBelgi: (json['qisqa_belgi'] ?? 'Har 7 kunda 20 L').toString(),
      izoh: (json['izoh'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {'qisqa_belgi': qisqaBelgi, 'izoh': izoh};
}

class OgitKarta {
  const OgitKarta({required this.qisqaBelgi, required this.izoh});

  final String qisqaBelgi;
  final String izoh;

  factory OgitKarta.fromJson(Map<String, dynamic> json) {
    return OgitKarta(
      qisqaBelgi: (json['qisqa_belgi'] ?? 'Bahorda 100 g karbamid').toString(),
      izoh: (json['izoh'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {'qisqa_belgi': qisqaBelgi, 'izoh': izoh};
}

class DoriKarta {
  const DoriKarta({
    required this.kerakmi,
    required this.qisqaBelgi,
    required this.chora,
    required this.kutishKuni,
  });

  final bool kerakmi;
  final String qisqaBelgi;
  final String chora;
  final int kutishKuni;

  factory DoriKarta.fromJson(Map<String, dynamic> json) {
    return DoriKarta(
      kerakmi: json['kerakmi'] == true,
      qisqaBelgi: (json['qisqa_belgi'] ?? 'Hozir profilaktika yetarli')
          .toString(),
      chora: (json['chora'] ?? '').toString(),
      kutishKuni: (json['kutish_kuni'] is num)
          ? (json['kutish_kuni'] as num).round()
          : int.tryParse('${json['kutish_kuni']}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'kerakmi': kerakmi,
    'qisqa_belgi': qisqaBelgi,
    'chora': chora,
    'kutish_kuni': kutishKuni,
  };
}

class CareCards {
  const CareCards({
    required this.kesish,
    required this.suv,
    required this.ogit,
    required this.dori,
  });

  final KesishKarta kesish;
  final SuvKarta suv;
  final OgitKarta ogit;
  final DoriKarta dori;

  factory CareCards.fromJson(Map<String, dynamic> json) {
    return CareCards(
      kesish: KesishKarta.fromJson(
        (json['kesish'] as Map<String, dynamic>?) ?? const {},
      ),
      suv: SuvKarta.fromJson(
        (json['suv'] as Map<String, dynamic>?) ?? const {},
      ),
      ogit: OgitKarta.fromJson(
        (json['ogit'] as Map<String, dynamic>?) ?? const {},
      ),
      dori: DoriKarta.fromJson(
        (json['dori'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'kesish': kesish.toJson(),
    'suv': suv.toJson(),
    'ogit': ogit.toJson(),
    'dori': dori.toJson(),
  };
}

class VideoLesson {
  const VideoLesson({
    required this.sarlavha,
    required this.kategoriyaTegi,
    required this.davomiylikTavsiyasi,
    required this.youtubeQidiruvUz,
    required this.youtubeQidiruvRu,
    required this.videodaNimagaQarang,
  });

  final String sarlavha;
  final String kategoriyaTegi;
  final String davomiylikTavsiyasi;
  final String youtubeQidiruvUz;
  final String youtubeQidiruvRu;
  final String videodaNimagaQarang;

  String get youtubeSearchUrl =>
      'https://m.youtube.com/results?search_query=${Uri.encodeQueryComponent(youtubeQidiruvUz)}';

  String get youtubeSearchRuUrl =>
      'https://m.youtube.com/results?search_query=${Uri.encodeQueryComponent(youtubeQidiruvRu)}';

  factory VideoLesson.fromJson(Map<String, dynamic> json) {
    return VideoLesson(
      sarlavha: (json['sarlavha'] ?? 'Videodarslik').toString(),
      kategoriyaTegi: (json['kategoriya_tegi'] ?? 'umumiy').toString(),
      davomiylikTavsiyasi: (json['davomiylik_tavsiyasi'] ?? '3-5 daqiqa')
          .toString(),
      youtubeQidiruvUz: (json['youtube_qidiruv_uz'] ?? '').toString(),
      youtubeQidiruvRu: (json['youtube_qidiruv_ru'] ?? '').toString(),
      videodaNimagaQarang: (json['videoda_nimaga_qarang'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'sarlavha': sarlavha,
    'kategoriya_tegi': kategoriyaTegi,
    'davomiylik_tavsiyasi': davomiylikTavsiyasi,
    'youtube_qidiruv_uz': youtubeQidiruvUz,
    'youtube_qidiruv_ru': youtubeQidiruvRu,
    'videoda_nimaga_qarang': videodaNimagaQarang,
  };
}

class GuideStep {
  const GuideStep({
    required this.qadam,
    required this.sarlavha,
    required this.matn,
    required this.rasmTavsifi,
  });

  final int qadam;
  final String sarlavha;
  final String matn;
  final String rasmTavsifi;

  factory GuideStep.fromJson(Map<String, dynamic> json) {
    return GuideStep(
      qadam: (json['qadam'] is num)
          ? (json['qadam'] as num).round()
          : int.tryParse('${json['qadam']}') ?? 1,
      sarlavha: (json['sarlavha'] ?? '').toString(),
      matn: (json['matn'] ?? '').toString(),
      rasmTavsifi: (json['rasm_tavsifi'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'qadam': qadam,
    'sarlavha': sarlavha,
    'matn': matn,
    'rasm_tavsifi': rasmTavsifi,
  };
}

class StepGuide {
  const StepGuide({
    required this.id,
    required this.nomi,
    required this.oqishVaqti,
    required this.kerakliAsboblar,
    required this.qadamlar,
    required this.kengTarqalganXatolar,
    this.kategoriyaId = 'ekish',
  });

  final String id;
  final String nomi;
  final String oqishVaqti;
  final List<String> kerakliAsboblar;
  final List<GuideStep> qadamlar;
  final List<String> kengTarqalganXatolar;
  final String kategoriyaId;

  String get ttsFullText {
    final buffer = StringBuffer();
    buffer.writeln('$nomi.');
    if (kerakliAsboblar.isNotEmpty) {
      buffer.writeln('Kerakli asboblar: ${kerakliAsboblar.join(', ')}.');
    }
    for (final step in qadamlar) {
      buffer.writeln('${step.qadam}-qadam. ${step.sarlavha}. ${step.matn}');
    }
    if (kengTarqalganXatolar.isNotEmpty) {
      buffer.writeln(
        'Ehtiyot bo\'ling, quyidagi xatolarni qilmang: ${kengTarqalganXatolar.join('. ')}.',
      );
    }
    return buffer.toString();
  }

  factory StepGuide.fromJson(Map<String, dynamic> json) {
    final rawName = (json['nomi'] ?? "Qadamma-qadam qo'llanma").toString();
    final generatedId =
        (json['id'] ?? rawName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_'))
            .toString();
    return StepGuide(
      id: generatedId,
      nomi: rawName,
      oqishVaqti: (json['oqiish_vaqti'] ?? json['oqish_vaqti'] ?? '2 daqiqa')
          .toString(),
      kerakliAsboblar: _toStringList(json['kerakli_asboblar']),
      qadamlar: ((json['qadamlar'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(GuideStep.fromJson)
          .toList(),
      kengTarqalganXatolar: _toStringList(json['keng_tarqalgan_xatolar']),
      kategoriyaId: (json['kategoriya_id'] ?? 'ekish').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nomi': nomi,
    'oqiish_vaqti': oqishVaqti,
    'kerakli_asboblar': kerakliAsboblar,
    'qadamlar': qadamlar.map((e) => e.toJson()).toList(),
    'keng_tarqalgan_xatolar': kengTarqalganXatolar,
    'kategoriya_id': kategoriyaId,
  };
}

class NextReminder {
  const NextReminder({required this.kunSoni, required this.matn});

  final int kunSoni;
  final String matn;

  factory NextReminder.fromJson(Map<String, dynamic> json) {
    return NextReminder(
      kunSoni: (json['kun_soni'] is num)
          ? (json['kun_soni'] as num).round()
          : int.tryParse('${json['kun_soni']}') ?? 14,
      matn: (json['matn'] ?? "Daraxtingizni tekshirib suv berish vaqti keldi!")
          .toString(),
    );
  }

  Map<String, dynamic> toJson() => {'kun_soni': kunSoni, 'matn': matn};
}

class AnalysisResult {
  const AnalysisResult({
    required this.rasmYaxshimi,
    required this.qaytaRasmXabari,
    required this.svetofor,
    required this.sarlavha,
    required this.ovozliJavob,
    required this.asosiyMalumot,
    required this.bugunQilishKerak,
    required this.kartalar,
    required this.videodarsliklar,
    required this.qollanma,
    required this.kopHosilSiri,
    required this.qilmaslikKerak,
    required this.keyingiEslatma,
    this.isOfflineFallback = false,
  });

  final bool rasmYaxshimi;
  final String? qaytaRasmXabari;
  final SvetoforStatus svetofor;
  final String sarlavha;
  final String ovozliJavob;
  final AsosiyMalumot asosiyMalumot;
  final List<String> bugunQilishKerak;
  final CareCards kartalar;
  final List<VideoLesson> videodarsliklar;
  final StepGuide qollanma;
  final String kopHosilSiri;
  final List<String> qilmaslikKerak;
  final NextReminder keyingiEslatma;
  final bool isOfflineFallback;

  factory AnalysisResult.fromJson(
    Map<String, dynamic> json, {
    bool isOfflineFallback = false,
  }) {
    return AnalysisResult(
      rasmYaxshimi: json['rasm_yaxshimi'] != false,
      qaytaRasmXabari: json['qayta_rasm_xabari']?.toString(),
      svetofor: SvetoforStatus.fromString(json['svetofor']?.toString()),
      sarlavha: (json['sarlavha'] ?? "O'simlik tahlili").toString(),
      ovozliJavob: (json['ovozli_javob'] ?? '').toString(),
      asosiyMalumot: AsosiyMalumot.fromJson(
        (json['asosiy_malumot'] as Map<String, dynamic>?) ?? const {},
      ),
      bugunQilishKerak: _toStringList(json['bugun_qilish_kerak']),
      kartalar: CareCards.fromJson(
        (json['kartalar'] as Map<String, dynamic>?) ?? const {},
      ),
      videodarsliklar: ((json['videodarsliklar'] as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(VideoLesson.fromJson)
          .toList(),
      qollanma: StepGuide.fromJson(
        (json['qollanma'] as Map<String, dynamic>?) ?? const {},
      ),
      kopHosilSiri: (json['kop_hosil_siri'] ?? '').toString(),
      qilmaslikKerak: _toStringList(json['qilmaslik_kerak']),
      keyingiEslatma: NextReminder.fromJson(
        (json['keyingi_eslatma'] as Map<String, dynamic>?) ?? const {},
      ),
      isOfflineFallback: isOfflineFallback,
    );
  }

  Map<String, dynamic> toJson() => {
    'rasm_yaxshimi': rasmYaxshimi,
    'qayta_rasm_xabari': qaytaRasmXabari,
    'svetofor': svetofor.name,
    'sarlavha': sarlavha,
    'ovozli_javob': ovozliJavob,
    'asosiy_malumot': asosiyMalumot.toJson(),
    'bugun_qilish_kerak': bugunQilishKerak,
    'kartalar': kartalar.toJson(),
    'videodarsliklar': videodarsliklar.map((e) => e.toJson()).toList(),
    'qollanma': qollanma.toJson(),
    'kop_hosil_siri': kopHosilSiri,
    'qilmaslik_kerak': qilmaslikKerak,
    'keyingi_eslatma': keyingiEslatma.toJson(),
  };

  String toJsonString() => jsonEncode(toJson());
}

List<String> _toStringList(dynamic value) {
  if (value is List) {
    return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  }
  return const [];
}
