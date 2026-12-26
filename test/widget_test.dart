import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ai_bogbon/domain/models/analysis_result.dart';
import 'package:ai_bogbon/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AnalysisResult parses AI Bogbon Pro JSON schema accurately', () {
    const sampleJson = '''
    {
      "rasm_yaxshimi": true,
      "qayta_rasm_xabari": null,
      "svetofor": "yashil",
      "sarlavha": "Olma ko'chati (92% aniq)",
      "ovozli_javob": "Bu 1 yillik sog'lom olma ko'chati.",
      "asosiy_malumot": {
        "uzbekcha_nomi": "Olma ko'chati",
        "lotincha_nomi": "Malus domestica",
        "ruscha_nomi": "Яблоня",
        "ishonchlilik_foiz": 92,
        "boshqa_ehtimol": "Nok ko'chati (6%)",
        "taxminiy_yoshi": "1 yillik",
        "kochat_sifati": "Sifatli — ekishga yaroqli",
        "holati": "Sog'lom, kasallik alomati yo'q"
      },
      "bugun_qilish_kerak": [
        "Ildizini ekishdan oldin 6 soat suvga solib qo'ying",
        "60x60 sm chuqur qazib, payvand joyini yerdan 5-10 sm tepada qoldiring",
        "Ekib bo'lgach 20 litr suv quyib, tirgakka bog'lang"
      ],
      "kartalar": {
        "kesish": {
          "kerakmi": true,
          "qisqa_belgi": "80 sm dan qisqartiring",
          "vaqti": "Fevral oxiri – Mart boshi",
          "qancha": "25% gacha",
          "qanday": "45° qiyalikda kesing"
        },
        "suv": {
          "qisqa_belgi": "Har 5-7 kunda 15-20 L",
          "izoh": "Ertalab yoki kechqurun"
        },
        "ogit": {
          "qisqa_belgi": "Bahorda 100 g karbamid",
          "izoh": "Kuzda azot bermang"
        },
        "dori": {
          "kerakmi": false,
          "qisqa_belgi": "Hozir profilaktika yetarli",
          "chora": "3% Bordo suyuqligi",
          "kutish_kuni": 0
        }
      },
      "videodarsliklar": [
        {
          "sarlavha": "1 yillik olma ko'chatini to'g'ri ekish",
          "kategoriya_tegi": "ekish_va_butalash",
          "davomiylik_tavsiyasi": "2-4 daqiqa",
          "youtube_qidiruv_uz": "olma kochatini togri ekish",
          "youtube_qidiruv_ru": "посадка однолетней яблони",
          "videoda_nimaga_qarang": "Payvand joyi qanday qoldirilishiga qarang."
        }
      ],
      "qollanma": {
        "nomi": "Olma ko'chatini ekish qo'llanmasi",
        "oqiish_vaqti": "2 daqiqa",
        "kerakli_asboblar": ["O'tkir sekator", "Spirt"],
        "qadamlar": [
          {
            "qadam": 1,
            "sarlavha": "Chuqur tayyorlash",
            "matn": "60x60 sm chuqur qazing.",
            "rasm_tavsifi": "60x60 sm chuqur sxemasi"
          }
        ],
        "keng_tarqalgan_xatolar": ["Chirimagan go'ng solish"]
      },
      "kop_hosil_siri": "Gullashdan oldin borli oziqa purkang.",
      "qilmaslik_kerak": ["Payvand joyini ko'mmang"],
      "keyingi_eslatma": {
        "kun_soni": 14,
        "matn": "15-20 litr suv berish vaqti keldi!"
      }
    }
    ''';

    final result = AnalysisResult.fromJson(
      jsonDecode(sampleJson) as Map<String, dynamic>,
    );

    expect(result.rasmYaxshimi, isTrue);
    expect(result.svetofor, SvetoforStatus.yashil);
    expect(result.asosiyMalumot.ishonchlilikFoiz, 92);
    expect(result.bugunQilishKerak.length, 3);
    expect(result.kartalar.kesish.qisqaBelgi, '80 sm dan qisqartiring');
    expect(result.videodarsliklar.length, 1);
    expect(result.qollanma.qadamlar.length, 1);
    expect(result.keyingiEslatma.kunSoni, 14);
  });

  testWidgets('Home screen shows 4 core actions without drawer', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const AiBogbonApp(enablePlatformVoicePlugins: false),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.text('RASMGA OLISH'), findsOneWidget);
    expect(find.text("GAPIRIB SO'RASH"), findsOneWidget);
    expect(find.text("Mening bog'im"), findsOneWidget);
    expect(find.text("Darslik va Qo'llanmalar"), findsOneWidget);
  });

  testWidgets('Voice quick question opens Result screen and adds to My Garden', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const AiBogbonApp(enablePlatformVoicePlugins: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_voice_ask')));
    await tester.pumpAndSettle();

    await tester.tap(find.text("Barglar sarg'ayyapti"));
    await tester.pumpAndSettle();

    expect(find.text('Natija va Tavsiya'), findsOneWidget);
    expect(find.text('🔊 OVOZDA ESHITISH'), findsOneWidget);

    final resultScrollable = find.descendant(
      of: find.byKey(const Key('result_scroll_list')),
      matching: find.byType(Scrollable),
    );

    await tester.scrollUntilVisible(
      find.text('Kesish'),
      150,
      scrollable: resultScrollable,
    );
    expect(find.text('Kesish'), findsOneWidget);
    expect(find.text('Suv'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text("O'g'it"),
      150,
      scrollable: resultScrollable,
    );
    expect(find.text("O'g'it"), findsOneWidget);
    expect(find.text('Dori'), findsOneWidget);

    final addButton = find.byKey(const Key('btn_add_to_garden'));
    await tester.scrollUntilVisible(
      addButton,
      250,
      scrollable: resultScrollable,
    );
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(find.text("✅ Bog'ingizga qo'shildi"), findsOneWidget);
  });

  testWidgets('Home and Library meet Flutter accessibility guidelines at 1.5x text scale', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(
            size: Size(412, 915),
            textScaler: TextScaler.linear(1.5),
          ),
          child: AiBogbonApp(enablePlatformVoicePlugins: false),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.scrollUntilVisible(
        find.byKey(const Key('btn_library')),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byKey(const Key('btn_library')));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      handle.dispose();
    }
  });

  testWidgets('Library screen shows 5 categories and saves offline guides', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const AiBogbonApp(enablePlatformVoicePlugins: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_library')));
    await tester.pumpAndSettle();

    expect(find.text("Ko'chat tanlash va ekish"), findsOneWidget);
    expect(find.text("To'g'ri butalash"), findsOneWidget);
    expect(find.text("Sug'orish va o'g'itlash"), findsOneWidget);
    expect(find.text('Kasallik va zararkunandalar'), findsOneWidget);

    await tester.tap(find.text("Ko'chat tanlash va ekish"));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('tab_videos')), findsOneWidget);
    expect(find.byKey(const Key('tab_guides')), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab_guides')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('💾 Oflayn saqlash'));
    await tester.pumpAndSettle();

    expect(find.text('✅ Oflayn saqlangan'), findsOneWidget);
  });

  testWidgets('My Garden screen displays saved tree and opens personal guide', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const AiBogbonApp(enablePlatformVoicePlugins: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('btn_my_garden')));
    await tester.pumpAndSettle();

    expect(find.text("🌳 Mening bog'im"), findsOneWidget);
    expect(find.text("Olma ko'chati (Semerenko)"), findsOneWidget);
    expect(find.text("📖 Shaxsiy qo'llanma"), findsOneWidget);

    await tester.tap(find.text("📖 Shaxsiy qo'llanma"));
    await tester.pumpAndSettle();

    expect(find.text('Natija va Tavsiya'), findsOneWidget);
  });
}
