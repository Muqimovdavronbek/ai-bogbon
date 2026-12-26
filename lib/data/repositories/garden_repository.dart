import 'package:flutter/foundation.dart';

import '../../domain/models/analysis_result.dart';
import '../../domain/models/garden_tree.dart';
import '../services/local_storage_service.dart';

class GardenRepository extends ChangeNotifier {
  GardenRepository({required this._storageService});

  final LocalStorageService _storageService;

  List<GardenTree> _trees = const [];
  List<GardenTree> get trees => List.unmodifiable(_trees);

  bool _loaded = false;
  bool get isLoaded => _loaded;

  int get todayTaskCount =>
      _trees.where((tree) => tree.isDueTodayOrOverdue).length;

  Future<void> load() async {
    if (_loaded) return;
    final stored = await _storageService.loadGardenTrees();
    if (stored.isEmpty) {
      _trees = [_seedInitialTree()];
      await _storageService.saveGardenTrees(_trees);
    } else {
      _trees = stored;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<GardenTree> addFromResult({
    required AnalysisResult result,
    required String regionName,
    String? imagePath,
  }) async {
    final now = DateTime.now();
    final days = result.keyingiEslatma.kunSoni <= 0
        ? 14
        : result.keyingiEslatma.kunSoni;
    final tree = GardenTree(
      id: 'tree_${now.millisecondsSinceEpoch}',
      nomi: result.asosiyMalumot.uzbekchaNomi,
      hudud: regionName,
      svetofor: result.svetofor,
      qoshilganSana: now,
      keyingiIshSana: now.add(Duration(days: days)),
      keyingiIshMatni: result.keyingiEslatma.matn,
      eslatmaKunSoni: days,
      shaxsiyNatija: result,
      rasmYoli: imagePath,
    );
    _trees = [tree, ..._trees];
    await _storageService.saveGardenTrees(_trees);
    notifyListeners();
    return tree;
  }

  Future<void> markTaskDone(String treeId) async {
    _trees = _trees
        .map((tree) => tree.id == treeId ? tree.markTaskCompleted() : tree)
        .toList();
    await _storageService.saveGardenTrees(_trees);
    notifyListeners();
  }

  Future<void> removeTree(String treeId) async {
    _trees = _trees.where((tree) => tree.id != treeId).toList();
    await _storageService.saveGardenTrees(_trees);
    notifyListeners();
  }

  GardenTree _seedInitialTree() {
    final now = DateTime.now();
    const sampleResult = AnalysisResult(
      rasmYaxshimi: true,
      qaytaRasmXabari: null,
      svetofor: SvetoforStatus.yashil,
      sarlavha: "Olma ko'chati (92% aniq)",
      ovozliJavob:
          "Bu 1 yillik sog'lom olma ko'chati. Payvand joyi yer sathidan 5-10 sm tepada tursin, har 5-7 kunda 15-20 litr suv quying.",
      asosiyMalumot: AsosiyMalumot(
        uzbekchaNomi: "Olma ko'chati",
        lotinchaNomi: 'Malus domestica',
        ruschaNomi: 'Яблоня',
        ishonchlilikFoiz: 92,
        boshqaEhtimol: "Nok ko'chati (6%)",
        taxminiyYoshi: '1 yillik',
        kochatSifati: 'Sifatli — ekishga yaroqli',
        holati: "Sog'lom, kasallik alomati yo'q",
      ),
      bugunQilishKerak: [
        "Daraxt tagini 10 sm yumshatib, begona o'tlarni tozalang",
        "Poyadan 30 sm chetga 20 litr suv quying",
        "Payvand joyi tuproq bilan ko'milmaganini tekshiring",
      ],
      kartalar: CareCards(
        kesish: KesishKarta(
          kerakmi: true,
          qisqaBelgi: '80 sm dan qisqartiring',
          vaqti: 'Fevral oxiri – Mart boshi (+5°C dan yuqori)',
          qancha: 'Umumiy shoxning 25% gacha qismi',
          qanday: "Tashqi kurtakdan 1 sm tepadan 45° qiyalikda kesing.",
        ),
        suv: SuvKarta(
          qisqaBelgi: 'Har 5-7 kunda 15-20 L',
          izoh: "Ertalab yoki kechqurun, poyadan 30 sm chetga quying.",
        ),
        ogit: OgitKarta(
          qisqaBelgi: 'Bahorda 100 g karbamid',
          izoh: "Yoki 5 kg chirigan go'ng. Kuzda azot bermang.",
        ),
        dori: DoriKarta(
          kerakmi: false,
          qisqaBelgi: 'Hozir profilaktika yetarli',
          chora: "Kurtak uyg'onmasdan 3% Bordo suyuqligi purkang.",
          kutishKuni: 0,
        ),
      ),
      videodarsliklar: [
        VideoLesson(
          sarlavha: "1 yillik olma ko'chatini to'g'ri ekish va birinchi butalash",
          kategoriyaTegi: 'ekish_va_butalash',
          davomiylikTavsiyasi: '2-4 daqiqa',
          youtubeQidiruvUz: "olma kochatini togri ekish va butalash 1 yillik",
          youtubeQidiruvRu: "посадка и первая обрезка однолетней яблони",
          videodaNimagaQarang:
              "Payvand joyi yerda qanday qoldirilishi va sekatorni 45 gradus ushlash texnikasiga e'tibor bering.",
        ),
      ],
      qollanma: StepGuide(
        id: 'olma_kochat_ekish',
        nomi: "Olma ko'chatini ekish va birinchi butalash qo'llanmasi",
        oqishVaqti: '2 daqiqa',
        kategoriyaId: 'ekish',
        kerakliAsboblar: [
          "O'tkir sekator",
          'Spirt (sekatorni artish uchun)',
          "Bog' mumi",
          'Belkurak va 2 chelak suv',
        ],
        qadamlar: [
          GuideStep(
            qadam: 1,
            sarlavha: 'Chuqur va ildizni tayyorlash',
            matn:
                "60x60 sm chuqur qazing. Ko'chat ildizini 6 soat suvga soling.",
            rasmTavsifi: "60x60 sm chuqur va chetda aralashtirilgan tuproq sxemasi",
          ),
          GuideStep(
            qadam: 2,
            sarlavha: "Payvand joyini to'g'ri qo'yish",
            matn:
                "Payvand joyi yer sathidan 5-10 sm tepada tursin. Tuproq tortib oyoq bilan yengil bosing.",
            rasmTavsifi: "Payvand joyi yer chizig'idan 5-10 sm yuqorida ko'rsatilgan sxema",
          ),
        ],
        kengTarqalganXatolar: [
          "Chuqurga chirimagan yangi go'ng solish (ildizni kuydiradi)",
        ],
      ),
      kopHosilSiri:
          "Gullashdan oldin borli oziqa purkasangiz, meva tugishi 20% gacha oshadi.",
      qilmaslikKerak: [
        "Payvand joyini tuproqqa ko'mmang",
        "Gullab turganda hasharot dorisi sepmang",
      ],
      keyingiEslatma: NextReminder(
        kunSoni: 7,
        matn: "Olma ko'chatingizga 20 litr suv quyib, tagini yumshating!",
      ),
      isOfflineFallback: true,
    );

    return GardenTree(
      id: 'seed_olma_1',
      nomi: "Olma ko'chati (Semerenko)",
      hudud: "Farg'ona",
      svetofor: SvetoforStatus.yashil,
      qoshilganSana: now.subtract(const Duration(days: 7)),
      keyingiIshSana: now,
      keyingiIshMatni: "Bugun: 20 litr suv quyib, tagini 10 sm yumshating",
      eslatmaKunSoni: 7,
      shaxsiyNatija: sampleResult,
    );
  }
}
