import 'package:flutter/foundation.dart';

import '../../domain/models/analysis_result.dart';
import '../../domain/models/library_content.dart';
import '../services/local_storage_service.dart';

class LibraryRepository extends ChangeNotifier {
  LibraryRepository({required this._storageService});

  final LocalStorageService _storageService;

  Map<String, StepGuide> _savedOfflineGuides = {};
  Map<String, StepGuide> get savedOfflineGuides =>
      Map.unmodifiable(_savedOfflineGuides);

  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _savedOfflineGuides = await _storageService.loadOfflineGuides();
    _loaded = true;
    notifyListeners();
  }

  bool isGuideSavedOffline(String guideId) =>
      _savedOfflineGuides.containsKey(guideId);

  Future<void> toggleOfflineGuide(StepGuide guide) async {
    final updated = Map<String, StepGuide>.from(_savedOfflineGuides);
    if (updated.containsKey(guide.id)) {
      updated.remove(guide.id);
    } else {
      updated[guide.id] = guide;
    }
    _savedOfflineGuides = updated;
    await _storageService.saveOfflineGuides(_savedOfflineGuides);
    notifyListeners();
  }

  Future<void> saveOfflineGuide(StepGuide guide) async {
    final updated = Map<String, StepGuide>.from(_savedOfflineGuides);
    updated[guide.id] = guide;
    _savedOfflineGuides = updated;
    await _storageService.saveOfflineGuides(_savedOfflineGuides);
    notifyListeners();
  }

  List<LibraryCategory> get categories => _categories;

  static const List<LibraryCategory> _categories = [
    LibraryCategory(
      id: 'ekish',
      emoji: '🌱',
      nomi: "Ko'chat tanlash va ekish",
      qisqaIzoh: "Sifatli ko'chat, 60x60 sm chuqur va payvand qoidasi",
      accentHex: 0xFF1B5E20,
      videodarslar: [
        VideoLesson(
          sarlavha: "Bozorda sog'lom ko'chatni 30 soniyada qanday tanlash",
          kategoriyaTegi: 'ekish',
          davomiylikTavsiyasi: '3 daqiqa',
          youtubeQidiruvUz: "bozorda sifatli mevali kochat tanlash ildiz payvand",
          youtubeQidiruvRu: "как выбрать качественный саженец яблони и груши",
          videodaNimagaQarang:
              "Ildizning namligi, po'stloqni tirnaganda yashil chiqishi va payvand joyi tekisligiga qarang.",
        ),
        VideoLesson(
          sarlavha: "1 yillik olma va o'rik ko'chatini to'g'ri ekish",
          kategoriyaTegi: 'ekish',
          davomiylikTavsiyasi: '4 daqiqa',
          youtubeQidiruvUz: "olma orik kochatini togri ekish payvand joyi",
          youtubeQidiruvRu: "правильная посадка саженца яблони место прививки",
          videodaNimagaQarang:
              "Payvand joyi yerdan 5-10 sm tepada qoldirilishi va 20-30 L suv quyish jarayonini ko'ring.",
        ),
      ],
      qollanmalar: [
        StepGuide(
          id: 'ekish_oltin_qoida',
          nomi: "Ko'chat ekishning 4 oltin qoidasi",
          oqishVaqti: '2 daqiqa',
          kategoriyaId: 'ekish',
          kerakliAsboblar: [
            'Belkurak',
            '2 chelak suv (20-30 L)',
            "1 chelak chirigan go'ng",
            '1.5 m yog\'och tirgak va yumshoq ip',
            "O'tkir sekator va bog' mumi",
          ],
          qadamlar: [
            GuideStep(
              qadam: 1,
              sarlavha: 'Chuqur 60x60 sm (kuchli daraxtda 80x80 sm)',
              matn:
                  "Chuqurni ekishdan 3-5 kun oldin qazing. Ustki unumdor tuproqni 1 chelak chirigan go'ng bilan aralashtiring.",
              rasmTavsifi: "60x60 sm chuqur va tuproq qatlamlari chizmasi",
            ),
            GuideStep(
              qadam: 2,
              sarlavha: 'Ildizni 4-12 soat suvga botirish',
              matn:
                  "Ekishdan oldin ko'chat ildizini 6 soat toza suvga yoki loyli atalaga botirib qo'ying. Singan ildiz uchlarini tekis kesing.",
              rasmTavsifi: "Chelakda 6 soat suvga solingan ildiz sxemasi",
            ),
            GuideStep(
              qadam: 3,
              sarlavha: 'Payvand joyi yerdan 5-10 sm tepada!',
              matn:
                  "Ko'chatni tik qo'yib, payvand qilingan bo'rtma joyini yer sathidan 5-10 sm yuqorida qoldiring. Bo'shliq qolmasligi uchun oyoq bilan yengil bosing.",
              rasmTavsifi: "Payvand joyi yer chizig'idan 5-10 sm tepada chizmasi",
            ),
            GuideStep(
              qadam: 4,
              sarlavha: '20-30 L suv, mulcha va tirgak',
              matn:
                  "20-30 litr suv quying, ustiga somon yoki quruq barg yoping. 1 yillik ko'chat uchini 80 sm dan kesib, tirgakka 8 shaklida bog'lang.",
              rasmTavsifi: "Tirgakka 8 shaklida bog'langan va 80 sm dan kesilgan ko'chat",
            ),
          ],
          kengTarqalganXatolar: [
            "Payvand joyini tuproq tagiga ko'mib qo'yish (daraxt yovvoyilashadi)",
            "Chuqurga chirimagan yangi go'ng solish (ildizni kuydiradi)",
          ],
        ),
      ],
    ),
    LibraryCategory(
      id: 'butalash',
      emoji: '✂️',
      nomi: "To'g'ri butalash",
      qisqaIzoh: "Qachon, qancha va qaysi shoxlarni 45° kesish",
      accentHex: 0xFF2E7D32,
      videodarslar: [
        VideoLesson(
          sarlavha: "Olma va nok daraxtini bahorda to'g'ri butalash (25-30% qoidasi)",
          kategoriyaTegi: 'butalash',
          davomiylikTavsiyasi: '5 daqiqa',
          youtubeQidiruvUz: "olma nok daraxtini bahorda butalash qoidalari",
          youtubeQidiruvRu: "весенняя обрезка яблони и груши для начинающих",
          videodaNimagaQarang:
              "Qaysi 5 turdagi shox birinchi olinishi va tashqi kurtak ustidan 45° kesish burchagiga qarang.",
        ),
        VideoLesson(
          sarlavha: "Shaftoli (40-50%) va uzum (6-12 kurtak) kesish sirlari",
          kategoriyaTegi: 'butalash',
          davomiylikTavsiyasi: '4 daqiqa',
          youtubeQidiruvUz: "shaftoli va uzum tokini bahorda butalash",
          youtubeQidiruvRu: "обрезка персика и винограда весной пошагово",
          videodaNimagaQarang:
              "Uzumda 2-3 kurtakli o'rinbosar novda qanday qoldirilishini kuzating.",
        ),
      ],
      qollanmalar: [
        StepGuide(
          id: 'butalash_qoida',
          nomi: "Professional butalash: Qachon, Qancha, Qanday",
          oqishVaqti: '3 daqiqa',
          kategoriyaId: 'butalash',
          kerakliAsboblar: [
            "O'tkir sekator",
            "Bog' arrasi",
            'Spirt va toza latta',
            "1% mis kuporosi + bog' mumi",
          ],
          qadamlar: [
            GuideStep(
              qadam: 1,
              sarlavha: 'Vaqti: Fevral oxiri – Mart boshi (+5°C dan yuqori)',
              matn:
                  "Tinchlik davrida, qattiq sovuq o'tib harorat +5°C dan oshganda kesing. Kuzda faqat quruq, kasal va singan shoxlar olinadi.",
              rasmTavsifi: "Harorat +5°C va tinchlik davri taqvim sxemasi",
            ),
            GuideStep(
              qadam: 2,
              sarlavha: 'Me\'yor: 25-30% dan oshirmang',
              matn:
                  "Bir mavsumda shox massasining 25-30% dan ko'pini kesmang (shaftolida 40-50%, uzumda 6-12 kurtak + 2-3 kurtak o'rinbosar).",
              rasmTavsifi: "Daraxt shoxining 25-30% kesish ulushi sxemasi",
            ),
            GuideStep(
              qadam: 3,
              sarlavha: 'Kesiladigan 5 xil shox',
              matn:
                  "1) Quruq/kasal/singan; 2) Ichkariga va pastga o'sgan; 3) Bir-biriga ishqalangan; 4) O'tkir burchakli ayri; 5) Tik o'sgan mevasiz suv novdalari.",
              rasmTavsifi: "5 ta keraksiz shox qizil belgi bilan ajratilgan chizma",
            ),
            GuideStep(
              qadam: 4,
              sarlavha: '45° qiyalik, 3 bosqichda arralash va spirt',
              matn:
                  "Tashqi kurtakdan 0.5-1 sm tepadan 45° kesing. 2 sm dan yo'g'on shoxni halqa ustidan 3 bosqichda arralab, 1% mis kuporosi va bog' mumi surting. Har daraxtdan keyin sekatorni spirtda arting.",
              rasmTavsifi: "Tashqi kurtakdan 45° qiyalikda kesish chizmasi",
            ),
          ],
          kengTarqalganXatolar: [
            "Sekatorni spirtda artmasdan kasal daraxtdan sog'lom daraxtga o'tish",
            "Yo'g'on shoxni bitta arralab po'stloqni shilib tushirish",
          ],
        ),
      ],
    ),
    LibraryCategory(
      id: 'sugorish',
      emoji: '💧',
      nomi: "Sug'orish va o'g'itlash",
      qisqaIzoh: "Fasl bo'yicha aniq litr, gramm va kuzgi qoidalar",
      accentHex: 0xFF0277BD,
      videodarslar: [
        VideoLesson(
          sarlavha: "Bahordan kuzgacha bog'ni oziqlantirish jadvali (Azot, Bor, Kaliy)",
          kategoriyaTegi: 'sugorish',
          davomiylikTavsiyasi: '4 daqiqa',
          youtubeQidiruvUz: "mevali daraxtlarni bahor yoz kuzda ogitlash karbamid bor",
          youtubeQidiruvRu: "подкормка плодовых деревьев весной летом и осенью",
          videodaNimagaQarang:
              "Nima uchun kuzda azot (karbamid/selitra) berish mutlaqo mumkin emasligiga e'tibor bering.",
        ),
        VideoLesson(
          sarlavha: "Meva shirin bo'lishi va yorilmasligi uchun to'g'ri sug'orish",
          kategoriyaTegi: 'sugorish',
          davomiylikTavsiyasi: '3 daqiqa',
          youtubeQidiruvUz: "bog daraxtlarini togri sugorish va kuzgi yaxob suvi",
          youtubeQidiruvRu: "правильный полив сада и влагозарядковый полив осенью",
          videodaNimagaQarang:
              "Pishishdan 10-14 kun oldin suvni kamaytirish va kuzgi yaxob suvi me'yorini ko'ring.",
        ),
      ],
      qollanmalar: [
        StepGuide(
          id: 'sugorish_ogit_jadval',
          nomi: "Fasl bo'yicha suv va o'g'it berish jadvali",
          oqishVaqti: '2 daqiqa',
          kategoriyaId: 'sugorish',
          kerakliAsboblar: [
            'Karbamid (erta bahor uchun)',
            'Bor + Rux (gullash oldi/orti)',
            'Superfosfat va Kaliy (yoz va kuz)',
            "Chirigan go'ng (kuzda)",
          ],
          qadamlar: [
            GuideStep(
              qadam: 1,
              sarlavha: 'Erta bahor: Azot (Karbamid 100-150 g)',
              matn:
                  "Mart oyida yosh daraxtga 100 g, katta daraxtga 150-200 g karbamid yoki selitra berib 30 L suv quying.",
              rasmTavsifi: "Poyadan 40 sm aylanada o'g'it sepish sxemasi",
            ),
            GuideStep(
              qadam: 2,
              sarlavha: 'Gullash oldi va orti: Bor + Rux',
              matn:
                  "10 L suvga 5 g bor kislotasi va ruxli oziqa purkang — bu meva tugishini 15-20% ga oshiradi.",
              rasmTavsifi: "Gullashdan oldin bargdan borli oziqa purkash",
            ),
            GuideStep(
              qadam: 3,
              sarlavha: 'Yozda meva kattalashishi: Fosfor + Kaliy + Kalsiy',
              matn:
                  "Har 7-10 kunda 30-50 L suv (yoshiga qarab). Meva pishishidan 10-14 kun oldin suvni kamaytiring — shirin bo'ladi va yorilmaydi!",
              rasmTavsifi: "Pishishdan 14 kun oldin suvni kamaytirish belgisi",
            ),
            GuideStep(
              qadam: 4,
              sarlavha: "Kuz: Faqat Fosfor + Kaliy + Go'ng + Yaxob suvi",
              matn:
                  "KUZDA AZOT TAQIQLANADI! Oktabr-noyabrda 10 kg chirigan go'ng + 200 g superfosfat + 100 g kaliy berib, daraxtga 80-100 L yaxob suvi quying.",
              rasmTavsifi: "Kuzgi yaxob suvi va azotga taqiq belgisi",
            ),
          ],
          kengTarqalganXatolar: [
            "Kuzda karbamid/selitra berish (yangi novda chiqib qishda sovuq uradi)",
            "Suvni to'g'ridan-to'g'ri daraxt tanasiga quyish (ildiz bo'g'zi chiriydi)",
          ],
        ),
      ],
    ),
    LibraryCategory(
      id: 'kasallik',
      emoji: '🛡️',
      nomi: "Kasallik va zararkunandalar",
      qisqaIzoh: "Biologik himoya, aniq doza va xavfsizlik qonunlari",
      accentHex: 0xFFB71C1C,
      videodarslar: [
        VideoLesson(
          sarlavha: "3% Bordo suyuqligini uyda xatosiz tayyorlash",
          kategoriyaTegi: 'kasallik',
          davomiylikTavsiyasi: '3 daqiqa',
          youtubeQidiruvUz: "bordo suyuqligi 3 foizli tayyorlash mis kuporosi ohak",
          youtubeQidiruvRu: "как правильно приготовить 3 процентную бордоскую жидкость",
          videodaNimagaQarang:
              "Mis kuporosini ohak sutiga quyish tartibi (aksincha emas!) va temir mix bilan tekshirishga qarang.",
        ),
        VideoLesson(
          sarlavha: "Shira, qurt va un-shudringga qarshi zararsiz biologik dorilar",
          kategoriyaTegi: 'kasallik',
          davomiylikTavsiyasi: '4 daqiqa',
          youtubeQidiruvUz: "fitosporin fitoverm ishlatish bog kasalliklari",
          youtubeQidiruvRu: "фитоспорин и фитоверм защита сада без химии",
          videodaNimagaQarang:
              "Ertalab yoki kechqurun shamolsiz havoda sepish va kutish kunlariga diqqat qiling.",
        ),
      ],
      qollanmalar: [
        StepGuide(
          id: 'xavfsiz_himoya_qoida',
          nomi: "Bog'ni dori sepishda 4 ta xavfsizlik qonuni",
          oqishVaqti: '2 daqiqa',
          kategoriyaId: 'kasallik',
          kerakliAsboblar: [
            '10 L purkagich',
            'Fitosporin / Fitoverm (biologik)',
            "O'lchov qoshig'i yoki shprits",
            "Qo'lqop va himoya niqobi",
          ],
          qadamlar: [
            GuideStep(
              qadam: 1,
              sarlavha: 'Avval biologik chora: Fitosporin va Fitoverm',
              matn:
                  "Zamburug' kasalligiga 10 L suvga 15 ml Fitosporin, hasharot (shira, kana) ga 40 ml Fitoverm seping — meva 2-3 kunda yeyishga yaroqli bo'ladi.",
              rasmTavsifi: "10 L suvga aniq ml o'lchash sxemasi",
            ),
            GuideStep(
              qadam: 2,
              sarlavha: 'Gullash paytida hasharot dorisi TAQIQLANADI!',
              matn:
                  "Daraxt gullab turganda hech qanday hasharot dorisi sepmang! Aks holda asalarilar nobud bo'ladi va bog'da hosil tugmaydi.",
              rasmTavsifi: "Gul va asalari ustida qizil taqiq ogohlantirishi",
            ),
            GuideStep(
              qadam: 3,
              sarlavha: 'Faqat erta tong (06:00-08:00) yoki kechqurun (18:00+)',
              matn:
                  "Shamol yo'q paytda, harorat +25°C dan pastda purkang. Issiq quyoshda sepilgan dori bargni kuydiradi va tez uchib ketadi.",
              rasmTavsifi: "Tong va kechqurun shamolsiz purkash vaqti sxemasi",
            ),
            GuideStep(
              qadam: 4,
              sarlavha: 'Majburiy kutish kuniga amal qiling',
              matn:
                  "Kimyoviy dori sepgandan keyin meva uzishdan oldin kamida 14-21 kun (preparat qutisidagi muddat) kuting. Oila salomatligi birinchi o'rinda!",
              rasmTavsifi: "14-21 kun kutish muddati taqvim belgisi",
            ),
          ],
          kengTarqalganXatolar: [
            "Ko'z chamasi bilan dorini me'yoridan ko'p solish",
            "Gullab turgan daraxtga insektitsid sepish",
          ],
        ),
      ],
    ),
    LibraryCategory(
      id: 'hosil',
      emoji: '🏆',
      nomi: "Ko'p va shirin hosil sirlari",
      qisqaIzoh: "Changlatish, iyunda siyraklashtirish va yirik meva",
      accentHex: 0xFFE65100,
      videodarslar: [
        VideoLesson(
          sarlavha: "Iyun oyida mevani siyraklashtirish — hosilni 2 baravar yiriklashtirish",
          kategoriyaTegi: 'hosil',
          davomiylikTavsiyasi: '3 daqiqa',
          youtubeQidiruvUz: "iyun oyida olma shaftoli mevasini siyraklashtirish",
          youtubeQidiruvRu: "нормирование завязей яблони и персика в июне",
          videodaNimagaQarang:
              "Har 10-15 sm da faqat 1 ta eng yirik va sog'lom meva qoldirish usulini ko'ring.",
        ),
        VideoLesson(
          sarlavha: "Meva tugishini 20% oshirish: Bor sepish va changlatuvchi navlar",
          kategoriyaTegi: 'hosil',
          davomiylikTavsiyasi: '3 daqiqa',
          youtubeQidiruvUz: "olma gilos changlatuvchi navlar va bor sepish",
          youtubeQidiruvRu: "борная кислота для завязи и сорта опылители",
          videodaNimagaQarang:
              "Gilos va olma bog'ida yonma-yon qaysi navlar ekilishi kerakligiga e'tibor bering.",
        ),
      ],
      qollanmalar: [
        StepGuide(
          id: 'kop_hosil_siri_qollanma',
          nomi: "Har yili yirik va shirin hosil olishning 3 siri",
          oqishVaqti: '2 daqiqa',
          kategoriyaId: 'hosil',
          kerakliAsboblar: [
            'Bor kislotasi (5 g / 10 L suv)',
            'Kaliy sulfat (20 g / 10 L suv)',
            'Kichik qaychi (meva siyraklashtirish uchun)',
          ],
          qadamlar: [
            GuideStep(
              qadam: 1,
              sarlavha: 'Changlatuvchi navlar yonma-yon bo\'lsin',
              matn:
                  "Gilos, olma va nokning ko'p navlari o'zini o'zi changlatmaydi. Bog'da kamida 2-3 xil navni 5-15 metr oraliqda eking.",
              rasmTavsifi: "2 xil nav daraxti va asalarilar changlatish sxemasi",
            ),
            GuideStep(
              qadam: 2,
              sarlavha: 'Iyun oyida mevalarni siyraklashtiring (10-15 sm)',
              matn:
                  "Mevalar yong'oqdek bo'lganda mayda, qiyshiq va ortiqchasini olib, har 10-15 sm da 1 ta eng sog'lom meva qoldiring. Shunda daraxt kelasi yili ham dam olmasdan hosil beradi!",
              rasmTavsifi: "Shoxda har 10-15 sm da 1 ta yirik meva qoldirish chizmasi",
            ),
            GuideStep(
              qadam: 3,
              sarlavha: 'Shirinlik siri: Kaliy va suvni to\'xtatish',
              matn:
                  "Pishishdan 20 kun oldin 10 L suvga 20 g kaliy bering, pishishdan 10-14 kun oldin esa sug'orishni kamaytiring — meva asaldek shirin va saqlashga chidamli bo'ladi.",
              rasmTavsifi: "Kaliy berish va pishishdan 14 kun oldin suvni kamaytirish",
            ),
          ],
          kengTarqalganXatolar: [
            "Meva ko'p tugdi deb siyraklashtirmaslik (mayda qoladi, shox sinadi va kelasi yil hosil bermaydi)",
            "Pishish arafasida ko'p suv quyish (gilos va shaftoli yorilib ketadi, ta'mi bemaza bo'ladi)",
          ],
        ),
      ],
    ),
  ];
}
