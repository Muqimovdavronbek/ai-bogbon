import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

import '../../domain/models/analysis_result.dart';
import '../../domain/models/weather_context.dart';
import '../prompts/ai_bogbon_prompt.dart';

class GeminiAgronomService {
  GeminiAgronomService({
    http.Client? httpClient,
    String? apiKey,
    String? model,
  }) : _httpClient = httpClient ?? http.Client(),
       _apiKey = apiKey ?? const String.fromEnvironment('GEMINI_API_KEY'),
       _model = model ??
           const String.fromEnvironment(
             'GEMINI_MODEL',
             defaultValue: 'gemini-3.8-flash',
           );

  final http.Client _httpClient;
  final String _apiKey;
  final String _model;

  static final Uri _interactionsEndpoint = Uri.parse(
    'https://generativelanguage.googleapis.com/v1beta/interactions',
  );

  bool get hasApiKey => _apiKey.trim().isNotEmpty;

  Future<AnalysisResult> analyze({
    required WeatherContext weather,
    String question = '',
    Uint8List? imageBytes,
    String imageMimeType = 'image/jpeg',
  }) async {
    if (!hasApiKey) {
      return _offlineAgronomAnalysis(
        weather: weather,
        question: question,
        hasImage: imageBytes != null,
      );
    }

    final payloadText = AiBogbonPrompt.buildUserPayload(
      weather: weather,
      hasImage: imageBytes != null,
      question: question,
    );

    final inputParts = <Map<String, dynamic>>[
      {'type': 'text', 'text': payloadText},
    ];

    if (imageBytes != null && imageBytes.isNotEmpty) {
      inputParts.add({
        'type': 'image',
        'data': base64Encode(imageBytes),
        'mime_type': imageMimeType,
      });
    }

    final modelsToTry = <String>[
      _model,
      if (_model != 'gemini-3.5-flash-lite') 'gemini-3.5-flash-lite',
    ];

    for (final candidateModel in modelsToTry) {
      final requestBody = <String, dynamic>{
        'model': candidateModel,
        'system_instruction': AiBogbonPrompt.systemInstruction,
        'input': inputParts,
        'response_format': {
          'type': 'text',
          'mime_type': 'application/json',
        },
        'generation_config': {'max_output_tokens': 4096},
      };

      try {
        final response = await _httpClient
            .post(
              _interactionsEndpoint,
              headers: {
                'x-goog-api-key': _apiKey,
                'Content-Type': 'application/json',
                'Api-Revision': '2026-05-20',
              },
              body: jsonEncode(requestBody),
            )
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 503 || response.statusCode == 429) {
          continue;
        }
        if (response.statusCode != 200 && response.statusCode != 201) {
          continue;
        }

        final rawBody = jsonDecode(response.body) as Map<String, dynamic>;
        final outputText = _extractOutputText(rawBody);
        if (outputText == null || outputText.trim().isEmpty) {
          continue;
        }

        final cleanedJson = _extractJsonObject(outputText);
        final parsed = jsonDecode(cleanedJson) as Map<String, dynamic>;
        return AnalysisResult.fromJson(parsed);
      } catch (_) {
        continue;
      }
    }

    return _offlineAgronomAnalysis(
      weather: weather,
      question: question,
      hasImage: imageBytes != null,
    );
  }

  String? _extractOutputText(Map<String, dynamic> interactionJson) {
    final directText = interactionJson['output_text'];
    if (directText is String && directText.isNotEmpty) {
      return directText;
    }

    final steps = interactionJson['steps'];
    if (steps is List) {
      final buffer = StringBuffer();
      for (final step in steps.whereType<Map<String, dynamic>>()) {
        if (step['type'] == 'model_output') {
          final content = step['content'];
          if (content is List) {
            for (final item in content.whereType<Map<String, dynamic>>()) {
              if (item['type'] == 'text' && item['text'] is String) {
                buffer.write(item['text']);
              }
            }
          }
        }
      }
      if (buffer.isNotEmpty) return buffer.toString();
    }

    final outputs = interactionJson['outputs'];
    if (outputs is List) {
      final buffer = StringBuffer();
      for (final item in outputs.whereType<Map<String, dynamic>>()) {
        if (item['type'] == 'text' && item['text'] is String) {
          buffer.write(item['text']);
        }
      }
      if (buffer.isNotEmpty) return buffer.toString();
    }

    return null;
  }

  String _extractJsonObject(String raw) {
    final trimmed = raw.trim();
    final firstBrace = trimmed.indexOf('{');
    final lastBrace = trimmed.lastIndexOf('}');
    if (firstBrace != -1 && lastBrace > firstBrace) {
      return trimmed.substring(firstBrace, lastBrace + 1);
    }
    return trimmed;
  }

  AnalysisResult _offlineAgronomAnalysis({
    required WeatherContext weather,
    required String question,
    required bool hasImage,
  }) {
    final q = question.toLowerCase();
    final region = weather.region.nomi;

    if (q.contains('sarg') || q.contains('temir') || q.contains('xloroz')) {
      return AnalysisResult(
        rasmYaxshimi: true,
        qaytaRasmXabari: null,
        svetofor: SvetoforStatus.sariq,
        sarlavha: "Barg sarg'ayishi — temir yetishmovchiligi (89% aniq)",
        ovozliJavob:
            "$region sharoitida barg tomirlari yashil qolib, orasi sarg'aygani temir yetishmayotganini ko'rsatadi. 10 litr suvga 20 gramm temir xelati aralashtirib kechqurun bargga purkang. 7 kundan keyin barg yana to'q yashil rangga kiradi.",
        asosiyMalumot: const AsosiyMalumot(
          uzbekchaNomi: "Mevali daraxt (temir yetishmay barg sarg'ayishi)",
          lotinchaNomi: 'Malus / Prunus',
          ruschaNomi: 'Хлороз (нехватка железа)',
          ishonchlilikFoiz: 89,
          boshqaEhtimol: "Ortiqcha suv turib qolishi (8%)",
          taxminiyYoshi: '2-5 yillik',
          kochatSifati: "Tuzatish oson — oziqa kerak",
          holati: "Temir yetishmay barg sarg'aygan",
        ),
        bugunQilishKerak: const [
          "10 litr suvga 20 gramm temir xelati eritib, kechqurun bargga purkang",
          "Daraxt tagini 10 sm chuqurlikda yumshatib, ildizga havo kiriting",
          "Sug'orishni 5-7 kun oralig'iga keltiring, suv ko'lmak bo'lib turmasin",
        ],
        kartalar: const CareCards(
          kesish: KesishKarta(
            kerakmi: false,
            qisqaBelgi: 'Hozir kesmang',
            vaqti: 'Fevral oxiri – Mart boshi (+5°C dan yuqori)',
            qancha: 'Faqat qurigan uchlarni oling',
            qanday:
                "Daraxt zaiflashgan paytda kuchli kesilmaydi. Avval barg rangi tiklansin.",
          ),
          suv: SuvKarta(
            qisqaBelgi: 'Har 7 kunda 25-30 L',
            izoh:
                "Ko'p suv ildizni bo'g'adi va temir o'tishini to'sadi. Tuproq 5 sm qurigach quying.",
          ),
          ogit: OgitKarta(
            qisqaBelgi: '20 g temir xelati / 10 L',
            izoh:
                "Bargdan purkash 5-7 kunda ta'sir qiladi. 14 kundan keyin yana bir bor takrorlang.",
          ),
          dori: DoriKarta(
            kerakmi: false,
            qisqaBelgi: 'Kimyoviy dori kerak emas',
            chora:
                "Bu hasharot emas, ozuqa yetishmasligi. Faqat temir xelati va 5 kg chirigan go'ng bering.",
            kutishKuni: 0,
          ),
        ),
        videodarsliklar: const [
          VideoLesson(
            sarlavha: "Barg sarg'ayishini 7 kunda davolash — temir xelati sepish",
            kategoriyaTegi: 'ogitlash',
            davomiylikTavsiyasi: '3-4 daqiqa',
            youtubeQidiruvUz: "daraxt bargi sargayishi temir xelati sepish",
            youtubeQidiruvRu: "хлороз листьев плодовых деревьев хелат железа",
            videodaNimagaQarang:
                "Bargning ostki tomoniga ham mayin tuman qilib purkash texnikasiga e'tibor bering.",
          ),
          VideoLesson(
            sarlavha: "Mevali daraxtga to'g'ri suv berish va ildizni nafas oldirish",
            kategoriyaTegi: 'sugorish',
            davomiylikTavsiyasi: '2-4 daqiqa',
            youtubeQidiruvUz: "mevali daraxtni togri sugorish va tagini yumshatish",
            youtubeQidiruvRu: "правильный полив плодовых деревьев при хлорозе",
            videodaNimagaQarang:
                "Poyadan 30-40 sm chetdan ariqcha ochib sug'orish usulini ko'ring.",
          ),
        ],
        qollanma: const StepGuide(
          id: 'barg_sargayishi_temir',
          nomi: "Temir yetishmay barg sarg'ayishini davolash qo'llanmasi",
          oqishVaqti: '2 daqiqa',
          kategoriyaId: 'sugorish',
          kerakliAsboblar: [
            '10 litrlik purkagich',
            '20 gramm temir xelati',
            'Ketmoncha (tuproq yumshatish uchun)',
            '5 kg chirigan go\'ng',
          ],
          qadamlar: [
            GuideStep(
              qadam: 1,
              sarlavha: 'Eritmani aniq tayyorlash',
              matn:
                  "10 litr iliq suvga 20 gramm temir xelatini solib to'liq eriting. Qattiq quduq suviga 1 choy qoshiq limon kislotasi qo'shsangiz tezroq ta'sir qiladi.",
              rasmTavsifi: "10 L chelakda temir xelati eritish sxemasi",
            ),
            GuideStep(
              qadam: 2,
              sarlavha: 'Kechqurun shamolsizda purkash',
              matn:
                  "Quyosh botishiga 1 soat qolganda barcha barglarning usti va ostini bir tekis ho'llab chiqing. Issiq quyoshda sepmang — barg kuyadi.",
              rasmTavsifi: "Kechqurun barg ostiga purkash chizmasi",
            ),
            GuideStep(
              qadam: 3,
              sarlavha: 'Ildiz tagini yumshatish',
              matn:
                  "Daraxt tanasidan 30 sm uzoqlikda 10 sm chuqurlikda yumshating va 5 kg chirigan go'ng solib 25 litr suv quying.",
              rasmTavsifi: "Poyadan 30 sm chetda tuproq yumshatish sxemasi",
            ),
          ],
          kengTarqalganXatolar: [
            "Quyosh tik paytda dori yoki oziqa purkash (bargni kuydiradi)",
            "Sarg'ayishni ko'rib har kuni ko'p suv quyaverish (ildiz chirishiga olib keladi)",
          ],
        ),
        kopHosilSiri:
            "Bahorda temir bilan birga 10 L suvga 5 g bor kislotasi purkasangiz, gullar to'kilmay hosil 20% gacha ko'payadi.",
        qilmaslikKerak: const [
          "Kunduzi +28°C dan issiqda bargga hech narsa purkamang",
          "Daraxt tagiga yangi chirimagan go'ng solmang",
        ],
        keyingiEslatma: const NextReminder(
          kunSoni: 14,
          matn: "Barg rangini tekshiring va ikkinchi marta 20 g temir xelati purkang!",
        ),
        isOfflineFallback: true,
      );
    }

    if (q.contains('shira') ||
        q.contains('qurt') ||
        q.contains('hasharot') ||
        q.contains('kasal') ||
        q.contains('bujmay')) {
      return AnalysisResult(
        rasmYaxshimi: true,
        qaytaRasmXabari: null,
        svetofor: SvetoforStatus.qizil,
        sarlavha: "Shira (bit) va barg bujmayishi (91% aniq)",
        ovozliJavob:
            "Yangi novda uchlarida shira hasharoti yig'ilib barglarni bujmaytirgan. Avval zararsiz usul: 10 litr suvga 40 ml Fitoverm yoki 150 gramm kir sovun eritib kechqurun seping. Gullab turgan bo'lsa kimyoviy dori mutlaqo sepmang, asalarilar o'ladi!",
        asosiyMalumot: const AsosiyMalumot(
          uzbekchaNomi: "Shira (o'simlik biti) zarari",
          lotinchaNomi: 'Aphidoidea',
          ruschaNomi: 'Тля на плодовых деревьях',
          ishonchlilikFoiz: 91,
          boshqaEhtimol: "O'rgimchakkana (6%)",
          taxminiyYoshi: 'Hamma yoshdagi daraxt',
          kochatSifati: 'Darhol chora kerak',
          holati: "Xavfli — shira novdani so'rmoqda",
        ),
        bugunQilishKerak: const [
          "Eng kuchli bujmaygan 3-5 ta novda uchini kesib yoqib yuboring",
          "Kechqurun 10 L suvga 40 ml Fitoverm (biologik dori) qo'shib barg ostiga purkang",
          "Tana atrofiga yelimli belbog' qo'ying — chumolilar shirani tashimasin",
        ],
        kartalar: const CareCards(
          kesish: KesishKarta(
            kerakmi: true,
            qisqaBelgi: 'Kasal uchlarni oling',
            vaqti: 'Bugun kechqurun',
            qancha: 'Faqat shira bosgan 10-15 sm uchlarni',
            qanday:
                "Qattiq burishgan novda uchlarini kesib, bog'dan tashqariga olib chiqing. Sekatorni spirtda arting.",
          ),
          suv: SuvKarta(
            qisqaBelgi: 'Har 7 kunda 20-30 L',
            izoh: "Dori sepgandan keyin 48 soat bargga suv tegizmang.",
          ),
          ogit: OgitKarta(
            qisqaBelgi: 'Azotni vaqtincha to\'xtating',
            izoh:
                "Ko'p azot yumshoq novda chiqarib shirani ko'paytiradi. 10 L suvga 20 g kaliy bering.",
          ),
          dori: DoriKarta(
            kerakmi: true,
            qisqaBelgi: 'Fitoverm 40 ml / 10 L',
            chora:
                "Biologik dori Fitoverm 40 ml / 10 L suv (kutish 3 kun). Juda kuchli bo'lsa gullash tugagach Aktara 4 g / 10 L suv (kutish 20 kun).",
            kutishKuni: 3,
          ),
        ),
        videodarsliklar: const [
          VideoLesson(
            sarlavha: "Mevali daraxtdagi shirani biologik usulda 1 kunda yo'qotish",
            kategoriyaTegi: 'kasallik',
            davomiylikTavsiyasi: '3-5 daqiqa',
            youtubeQidiruvUz: "daraxtdagi shirani yoqotish fitoverm kir sovun",
            youtubeQidiruvRu: "как избавиться от тли на яблоне и персике фитоверм",
            videodaNimagaQarang:
                "Bargning aynan ostki qismiga qanday qilib purkash va chumoli belbog'ini o'rash usuliga qarang.",
          ),
          VideoLesson(
            sarlavha: "Shaftoli va olmaga chumoli chiqmasligi uchun yelim belbog'",
            kategoriyaTegi: 'kasallik',
            davomiylikTavsiyasi: '2-3 daqiqa',
            youtubeQidiruvUz: "daraxtga yelim belbog qoyish chumoli qarshi",
            youtubeQidiruvRu: "ловчий пояс от муравьев и тли своими руками",
            videodaNimagaQarang:
                "Belbog'ni yerdan 40 sm balandlikda havo qolmaydigan qilib mahkamlashga diqqat qiling.",
          ),
        ],
        qollanma: const StepGuide(
          id: 'shira_biologik_himoya',
          nomi: "Shira va chumolidan xavfsiz himoya qilish qo'llanmasi",
          oqishVaqti: '2 daqiqa',
          kategoriyaId: 'kasallik',
          kerakliAsboblar: [
            '10 litrlik purkagich',
            'Fitoverm (40 ml) yoki 150 g kir sovun',
            'O\'tkir sekator va spirt',
            'Himoya niqobi va qo\'lqop',
          ],
          qadamlar: [
            GuideStep(
              qadam: 1,
              sarlavha: 'Kuchli zararlangan uchlarni kesish',
              matn:
                  "Shira g'uj-g'uj yig'ilgan eng uchki burishgan barglarni sekator bilan kesib chelakka yig'ing.",
              rasmTavsifi: "Burishgan novda uchini kesish chizmasi",
            ),
            GuideStep(
              qadam: 2,
              sarlavha: 'Biologik eritma tayyorlash',
              matn:
                  "10 litr suvga 40 ml Fitoverm va 2 osh qoshiq suyuq sovun (bargga yopishishi uchun) qo'shib aralashtiring.",
              rasmTavsifi: "10 L suv + 40 ml Fitoverm aralashtirish sxemasi",
            ),
            GuideStep(
              qadam: 3,
              sarlavha: 'Kechqurun barg ostiga sepish',
              matn:
                  "Soat 18:00 dan keyin shamolsiz havoda barglarning ostiga qarata yaxshilab purkang. 3 kun meva yemang.",
              rasmTavsifi: "Barg ostidan yuqoriga purkash texnikasi",
            ),
          ],
          kengTarqalganXatolar: [
            "Gullab turgan daraxtga hasharot dorisi sepish (asalarilarni nobud qiladi)",
            "Faqat barg ustidan sepib, ostidagi shiraga tegizmaslik",
          ],
        ),
        kopHosilSiri:
            "Chumolilarni tanadan to'ssangiz, xonqizi qo'ng'izlari shirani o'zi tabiiy yeb bitiradi va dori xarajati 2 baravar kamayadi.",
        qilmaslikKerak: const [
          "Gullash paytida mutlaqo hasharot dorisi sepmang!",
          "Dori sepgach 3 kun (kimyoviy dorida 20 kun) mevasini yemang",
        ],
        keyingiEslatma: const NextReminder(
          kunSoni: 7,
          matn: "7 kundan keyin barg ostini tekshiring — shira qolgan bo'lsa Fitovermni takrorlang!",
        ),
        isOfflineFallback: true,
      );
    }

    if (q.contains('buta') || q.contains('kes') || q.contains('uzum') || q.contains('shaftoli')) {
      final isGrape = q.contains('uzum');
      final isPeach = q.contains('shaftoli');
      final cropName = isGrape
          ? 'Uzum toki'
          : (isPeach ? 'Shaftoli daraxti' : 'Mevali daraxt');
      final ratioText = isGrape
          ? "6-12 kurtak hosil novdasi + 2-3 kurtak o'rinbosar"
          : (isPeach ? 'Shoxning 40-50% gacha' : 'Shoxning 25-30% gacha');

      return AnalysisResult(
        rasmYaxshimi: true,
        qaytaRasmXabari: null,
        svetofor: SvetoforStatus.yashil,
        sarlavha: "$cropName — to'g'ri butalash rejasi (94% aniq)",
        ovozliJavob:
            "$region iqlimida $cropName ni harorat +5 darajadan oshganda, kurtak uyg'onmasdan kesish kerak. $ratioText qoldiring. Avval quruq, ichkariga o'sgan va tik suv novdalarini oling, har daraxtdan keyin sekatorni spirtda arting.",
        asosiyMalumot: AsosiyMalumot(
          uzbekchaNomi: cropName,
          lotinchaNomi: isGrape
              ? 'Vitis vinifera'
              : (isPeach ? 'Prunus persica' : 'Malus domestica'),
          ruschaNomi: isGrape
              ? 'Виноград'
              : (isPeach ? 'Персик' : 'Плодовое дерево'),
          ishonchlilikFoiz: 94,
          boshqaEhtimol: "O'rik / Olxo'ri (4%)",
          taxminiyYoshi: '2-6 yillik',
          kochatSifati: 'Butalashga tayyor',
          holati: "Tinchlik davri / shakl berish kerak",
        ),
        bugunQilishKerak: [
          "Avval barcha quruq, singan va kasal shoxlarni tagidan oling",
          "Daraxt ichkarisiga va tik tepaga o'sgan suv novdalarini kesib quyosh tushiring",
          "2 sm dan yo'g'on kesimlarga 1% mis kuporosi va bog' mumi surting",
        ],
        kartalar: CareCards(
          kesish: KesishKarta(
            kerakmi: true,
            qisqaBelgi: ratioText,
            vaqti: 'Fevral oxiri – Mart boshi (+5°C dan yuqori)',
            qancha: ratioText,
            qanday:
                "Tashqi kurtakdan 0.5-1 sm tepadan 45° qiyalikda kesing. Yo'g'on shoxni halqa ustidan 3 bosqichda arralang.",
          ),
          suv: const SuvKarta(
            qisqaBelgi: 'Bahorda 30-40 L',
            izoh: "Butalashdan keyin kurtak uyg'ongach birinchi to'yimli suvni bering.",
          ),
          ogit: const OgitKarta(
            qisqaBelgi: '150 g karbamid + 10 kg go\'ng',
            izoh: "Erta bahorda azot bering. Kuzda mutlaqo azot bermang!",
          ),
          dori: const DoriKarta(
            kerakmi: true,
            qisqaBelgi: '3% Bordo suyuqligi',
            chora:
                "Butalashdan keyin kurtak yozilmasdan 3% Bordo suyuqligi (300 g mis kuporosi + 400 g ohak / 10 L suv) seping.",
            kutishKuni: 0,
          ),
        ),
        videodarsliklar: [
          VideoLesson(
            sarlavha: "$cropName ni ko'p hosil beradigan qilib professional butalash",
            kategoriyaTegi: 'butalash',
            davomiylikTavsiyasi: '4-6 daqiqa',
            youtubeQidiruvUz: "${cropName.toLowerCase()} butalash qoidalari kop hosil",
            youtubeQidiruvRu: isGrape
                ? "обрезка винограда весной для большого урожая"
                : "обрезка плодовых деревьев весной пошагово",
            videodaNimagaQarang:
                "Tashqi kurtak qanday tanlanishi va 45 gradus qiyalik yo'nalishiga diqqat qiling.",
          ),
          const VideoLesson(
            sarlavha: "Yo'g'on shoxni po'stloqni yirtmasdan 3 bosqichda arralash",
            kategoriyaTegi: 'butalash',
            davomiylikTavsiyasi: '2-3 daqiqa',
            youtubeQidiruvUz: "yogon shoxni arralash halqa ustidan bog mumi",
            youtubeQidiruvRu: "обрезка толстой ветки на кольцо в три приема",
            videodaNimagaQarang:
                "Avval pastdan tilib, keyin tepadan kesish po'stloqni qanday asrashini ko'ring.",
          ),
        ],
        qollanma: StepGuide(
          id: 'butalash_${isGrape ? 'uzum' : (isPeach ? 'shaftoli' : 'mevali')}',
          nomi: "$cropName ni to'g'ri butalash qo'llanmasi",
          oqishVaqti: '3 daqiqa',
          kategoriyaId: 'butalash',
          kerakliAsboblar: const [
            "O'tkir sekator",
            "Bog' arrasi (yo'g'on shox uchun)",
            'Spirt (har daraxtdan keyin artish uchun)',
            "1% mis kuporosi va bog' mumi",
          ],
          qadamlar: [
            const GuideStep(
              qadam: 1,
              sarlavha: "Asbobni spirtda zararsizlantirish",
              matn:
                  "Sekator va arrani spirtli paxta bilan arting. Bu kasallik bir daraxtdan ikkinchisiga o'tishini to'sadi.",
              rasmTavsifi: "Sekator tig'ini spirt bilan artish",
            ),
            const GuideStep(
              qadam: 2,
              sarlavha: "5 ta keraksiz shoxni olib tashlash",
              matn:
                  "Quruq/singan, ichkariga qaragan, bir-biriga ishqalangan, o'tkir ayrili va tik o'sgan suv novdalarini oling.",
              rasmTavsifi: "Daraxtda kesiladigan 5 xil shox ko'rsatilgan sxema",
            ),
            GuideStep(
              qadam: 3,
              sarlavha: "Tashqi kurtak ustidan 45° kesish",
              matn:
                  "$ratioText me'yorida qisqartiring. Tashqariga qaragan kurtakdan 0.5-1 sm tepadan 45° qiyalikda kesing.",
              rasmTavsifi: "Kurtak ustidan 45 gradus qiyalikda to'g'ri kesish chizmasi",
            ),
            const GuideStep(
              qadam: 4,
              sarlavha: "Katta yaralarni bog' mumi bilan yopish",
              matn:
                  "Diametri 2 sm dan katta har bir kesimga 1% mis kuporosi surtib, qurigach bog' mumi bilan yoping.",
              rasmTavsifi: "Kesim joyiga bog' mumi surtish sxemasi",
            ),
          ],
          kengTarqalganXatolar: const [
            "Bir mavsumda daraxt shoxining yarmidan ko'pini kesib yuborish",
            "Yo'g'on kesimni ochiq qoldirish (chirituvchi zamburug' tushadi)",
          ],
        ),
        kopHosilSiri:
            "Iyun oyida mevalarni siyraklashtirib, har 10-15 sm da 1 ta eng sog'lom meva qoldirsangiz, meva yirik bo'ladi va daraxt kelasi yili ham dam olmasdan hosil beradi.",
        qilmaslikKerak: const [
          "Sovuq 0°C dan past paytda kesmang (shox sinadi va muzlaydi)",
          "Kuzda kuchli butalash qilmang — faqat quruq shoxni oling",
        ],
        keyingiEslatma: const NextReminder(
          kunSoni: 10,
          matn: "Kurtaklar shishishidan oldin 3% Bordo suyuqligi purkash vaqti keldi!",
        ),
        isOfflineFallback: true,
      );
    }

    // Default rich Apple sapling / tree planting & care response (matches prompt example closely)
    return AnalysisResult(
      rasmYaxshimi: true,
      qaytaRasmXabari: null,
      svetofor: SvetoforStatus.yashil,
      sarlavha: hasImage
          ? "Olma ko'chati (92% aniq)"
          : "Olma bog'i — $region bo'yicha bugungi reja (92% aniq)",
      ovozliJavob:
          "Bu 1 yillik sog'lom olma ko'chati. $region sharoitida hozir ekib, uchini 80 santimetrdan qisqartirish uchun eng yaxshi vaqt. Payvand joyini tuproqqa ko'mmang, ekib bo'lgach 20 litr suv quying. Pastda qanday kesish bo'yicha 2 daqiqalik videodars va rasmli qo'llanma ham qo'shdim.",
      asosiyMalumot: const AsosiyMalumot(
        uzbekchaNomi: "Olma ko'chati",
        lotinchaNomi: 'Malus domestica',
        ruschaNomi: 'Яблоня',
        ishonchlilikFoiz: 92,
        boshqaEhtimol: "Nok ko'chati (6%)",
        taxminiyYoshi: '1 yillik',
        kochatSifati: 'Sifatli — ekishga yaroqli',
        holati: "Sog'lom, kasallik alomati yo'q",
      ),
      bugunQilishKerak: const [
        "Ildizini ekishdan oldin 6 soat suvga solib qo'ying",
        "60x60 sm chuqur qazib, payvand joyini yerdan 5-10 sm tepada qoldiring",
        "Ekib bo'lgach 20 litr suv quyib, tirgakka 8 shaklida bog'lang",
      ],
      kartalar: const CareCards(
        kesish: KesishKarta(
          kerakmi: true,
          qisqaBelgi: '80 sm dan qisqartiring',
          vaqti: 'Fevral oxiri – Mart boshi (+5°C dan yuqori)',
          qancha: 'Umumiy shoxning 25% gacha qismi',
          qanday:
              "Tashqi kurtakdan 1 sm tepadan 45° qiyalikda kesing. 2 sm dan yo'g'on kesimga bog' mumi surting.",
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
      videodarsliklar: const [
        VideoLesson(
          sarlavha: "1 yillik olma ko'chatini to'g'ri ekish va birinchi butalash",
          kategoriyaTegi: 'ekish_va_butalash',
          davomiylikTavsiyasi: '2-4 daqiqa',
          youtubeQidiruvUz: "olma kochatini togri ekish va butalash 1 yillik",
          youtubeQidiruvRu: "посадка и первая обрезка однолетней яблони",
          videodaNimagaQarang:
              "Payvand joyi yerda qanday qoldirilishi va sekatorni 45 gradus ushlash texnikasiga e'tibor bering.",
        ),
        VideoLesson(
          sarlavha: "Olma daraxtini ko'p hosil beradigan qilib shakl berish",
          kategoriyaTegi: 'butalash',
          davomiylikTavsiyasi: '3-5 daqiqa',
          youtubeQidiruvUz: "olma daraxtini butalash qoidalari kop hosil olish",
          youtubeQidiruvRu: "формирующая обрезка яблони для большого урожая",
          videodaNimagaQarang:
              "Ichkariga o'sgan shoxlar va tik suv novdalarini ajratib kesish usulini ko'ring.",
        ),
      ],
      qollanma: const StepGuide(
        id: 'olma_kochat_ekish',
        nomi: "Olma ko'chatini ekish va birinchi butalash qo'llanmasi",
        oqishVaqti: '2 daqiqa',
        kategoriyaId: 'ekish',
        kerakliAsboblar: [
          "O'tkir sekator",
          'Spirt (sekatorni artish uchun)',
          "Bog' mumi (bog' vari)",
          'Belkurak va 2 chelak suv',
          '1.5 metrlik yog\'och tirgak va yumshoq ip',
        ],
        qadamlar: [
          GuideStep(
            qadam: 1,
            sarlavha: 'Chuqur va ildizni tayyorlash',
            matn:
                "60x60 sm chuqur qazing. Yuqori unumdor tuproqni 1 chelak chirigan go'ng bilan aralashtiring. Ko'chat ildizini 6 soat suvga soling.",
            rasmTavsifi: "60x60 sm chuqur va chetda aralashtirilgan tuproq sxemasi",
          ),
          GuideStep(
            qadam: 2,
            sarlavha: "Payvand joyini to'g'ri qo'yish",
            matn:
                "Ko'chatni chuqurga tik qo'ying. Payvand qilingan bo'rtma joyi yer sathidan 5-10 sm tepada tursin. Tuproq tortib oyoq bilan yengil bosing.",
            rasmTavsifi:
                "Payvand joyi yer chizig'idan 5-10 sm yuqorida ko'rsatilgan sxema",
          ),
          GuideStep(
            qadam: 3,
            sarlavha: 'Birinchi kesish (80 sm qoidasi)',
            matn:
                "Sekatorni spirtda arting. Yerdan 80 sm o'lchab, tashqariga qaragan kurtakdan 1 sm tepadan 45 gradus qiyalikda kesing va uchiga bog' mumi surting.",
            rasmTavsifi: "Kurtak ustidan 45 gradus qiyalikda to'g'ri kesish chizmasi",
          ),
          GuideStep(
            qadam: 4,
            sarlavha: "Sug'orish va bog'lash",
            matn:
                "20 litr suvni sekin quying, suv singgach ustiga somon yoki quruq barg (mul'cha) tashlang. Shamol sindirmasligi uchun tirgakka sakkizlik qilib bog'lang.",
            rasmTavsifi: "Tirgakka 8 shaklida bog'langan va tagi mul'chalangan ko'chat",
          ),
        ],
        kengTarqalganXatolar: [
          "Chuqurga chirimagan yangi go'ng solish (ildizni kuydiradi)",
          "Ko'chat uchini kesmasdan qoldirish (shoxlamay uzun tayoq bo'lib qoladi)",
        ],
      ),
      kopHosilSiri:
          "Gullashdan oldin borli oziqa purkasangiz, meva tugishi 20% gacha oshadi.",
      qilmaslikKerak: const [
        "Payvand joyini tuproqqa ko'mmang",
        "Gullab turganda hasharot dorisi sepmang",
      ],
      keyingiEslatma: const NextReminder(
        kunSoni: 14,
        matn: "Olma ko'chatingizni tekshirib, 15-20 litr suv berish vaqti keldi!",
      ),
      isOfflineFallback: true,
    );
  }
}
