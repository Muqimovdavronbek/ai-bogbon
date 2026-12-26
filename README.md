<p align="center">
  <img src="docs/images/app_icon.png" alt="AI Bog'bon ilova ikonasi" width="120" />
</p>

<h1 align="center">🌳 AI Bog'bon — O'zbekiston Bog'bonlari Uchun Aqlli Agronom Ilovasi</h1>

<p align="center">
  <b>Ko'chat aniqlash • Kasallik tashxisi • Ovozli agronom • Videodarslar • 100% Oflayn Qo'llanmalar</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47%2B-02569B?logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.13%2B-0175C2?logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Gemini_Vision_AI-3.8_Flash-14532D?logo=google&logoColor=white" alt="Gemini AI" />
  <img src="https://img.shields.io/badge/Offline_Ready-100%25-15803D" alt="Offline Ready" />
  <img src="https://img.shields.io/badge/A11y_Verified-1.5x_Scale-0C4A6E" alt="Accessibility Verified" />
</p>

<p align="center">
  <img src="docs/images/hero_banner.svg" alt="AI Bog'bon Pro Hero Banner" width="100%" />
</p>

---

## 🎯 Asosiy maqsad va dizayn falsafasi

**AI Bog'bon** — 50–60 yoshli, quyosh ostida qo'li tuproq bog'bon ham hech qanday menyuda adashmasdan **1–2 bosishda** foydalana oladigan maksimal darajada sodda Flutter mobil ilovasi.

- **Yon menyu (drawer), murakkab sozlamalar va uzun anketalar YO'Q** — bog'bon faqat rasmga oladi yoki ovoz bilan so'raydi.
- **Quyosh nurida aniq ko'rinadigan dizayn** — oq fon (`#FFFFFF`), to'q o'rmon yashili (`#14532D`), to'q ko'k (`#0C4A6E`) va qora matn.
- **Yirik tugmalar va katta shriftlar** — barcha asosiy tugmalar **60–74px**, shriftlar **18–26px**, 1.5x tizim masshtabida ham buzilmaydi.
- **Sodda xalqona til + aniq raqamlar** — *"ozroq"* yoki *"vaqtida"* emas, balki faqat aniq `litr`, `gramm`, `sm`, `%`, `°C`, `kun` bilan javob beradi.

---

## 📱 Ilova ekranlari (Faqat 4 ta sodda ekran)

<p align="center">
  <img src="docs/images/screens_overview.png" alt="AI Bog'bon 4 ta asosiy ekran ko'rinishi" width="100%" />
</p>

| № | Ekran nomi | Bog'bon nima qiladi? | Asosiy imkoniyatlar |
|---|---|---|---|
| **1** | **Bosh ekran** | 1 qarashda ob-havo va darhol harakat | Yuqorida hududiy ob-havo va bugungi ishlar (`Farg'ona, +18°C • Bugun 1 ta ish bor`), markazda 2 ta ulkan **📷 RASMGA OLISH** va **🎤 GAPIRIB SO'RASH** tugmasi, pastda **🌳 Mening bog'im** va **🎬 Darslik va Qo'llanmalar**. |
| **2** | **Natija ekrani** | Tashxis, ovozda eshitish va darhol yechim | **🟢/🟡/🔴 Svetofor**, o'simlik nomi (`UZ/RU/Lotin`), yirik **🔊 OVOZDA ESHITISH**, 3 ta raqamlangan kunlik qadam, 2×2 **✂️ Kesish / 💧 Suv / 🌱 O'g'it / 🛡️ Dori** kartalari (majburiy kutish kuni bilan), ilova ichidagi **🎥 Videodarslar**, chizmali **📖 Oflayn qo'llanma** va **➕ Bog'imga qo'shish**. |
| **3** | **Darslik va Qo'llanmalar** | Video ko'rish va bog' uchun oflayn saqlash | Tepada **🎤 Ovozli qidiruv**, 5 ta yirik kategoriya (*Ko'chat ekish, Butalash, Sug'orish/O'g'itlash, Kasalliklar, Ko'p hosil sirlari*), har birida **▶️ Videodarslar** va **📖 Oflayn qo'llanmalar** tablari + **💾 Oflayn saqlash**. |
| **4** | **Mening bog'im** | Saqlangan daraxtlar va eslatmalar | Daraxt rasmi, svetofor holati, keyingi ish vaqti, **📖 Shaxsiy qo'llanma** (internetsiz ochiladi) va **✅ Bugungi ishni bajardim** tugmasi. |

---

## 🌿 Oflayn Agronomik Chizmalar va O'zbekiston Iqlimi

Bog'da internet sust yoki umuman yo'q bo'lganda ham har bir qo'llanma maxsus **oflayn chizmalar** (`CustomPainter`), belgilanadigan **asboblar cheklisti** va **ovozda o'qib berish (TTS)** bilan to'liq ishlaydi:

<p align="center">
  <img src="docs/images/agronom_guide_diagram.svg" alt="Oflayn agronomik chizmalar: ekish, 45 gradus butalash va sug'orish" width="100%" />
</p>

### 🇺🇿 O'zbekiston hududiy iqlim moslashuvi
Ilova tanlangan viloyatga qarab jonli ob-havo (Open-Meteo) va hududiy iqlim tavsiyalarini avtomatik hisobga oladi:

- **Vodiy** *(Farg'ona, Andijon, Namangan)* — unumdor va namroq iqlim
- **Janub** *(Surxondaryo, Qashqadaryo)* — erta bahor va issiq yoz
- **Markaz / G'arb** *(Toshkent, Samarqand, Buxoro)* — mo'tadil va quruq issiq
- **Shimol** *(Xorazm, Qoraqalpog'iston)* — sho'rxok tuproq va sovuq qish

---

## 🧠 "AI Bog'bon Pro" Aqlli Zaxira Arxitekturasi

```mermaid
flowchart LR
    U["Bog'bon (Rasm yoki Ovoz)"] --> UI["Flutter MVVM UI (4 Ekran)"]
    UI --> Repo["AgronomRepository"]
    Repo --> G1["Gemini 3.8 Flash (Interactions API)"]
    G1 -- "503 / 429 band bo'lsa" --> G2["Gemini 3.5 Flash-Lite (Avto-zaxira)"]
    G2 -- "Internet yo'q bo'lsa" --> OFF["Oflayn O'zbekiston Agronom Bazasi"]
    G1 --> JSON["Qat'iy JSON Natija + Video + Qo'llanma"]
    G2 --> JSON
    OFF --> JSON
    JSON --> TTS["Ovozda O'qish (TTS) + Mening Bog'im"]
```

### Loyiha tuzilmasi (MVVM + Repository)
```text
lib/
├── main.dart
├── domain/models/          # AnalysisResult, GardenTree, LibraryCategory, WeatherContext
├── data/
│   ├── prompts/            # "AI BOG'BON PRO" to'liq agronomik yadro prompti
│   ├── services/           # GeminiAgronomService, WeatherService, VoiceService, LocalStorageService
│   └── repositories/       # AgronomRepository, GardenRepository, LibraryRepository
└── ui/
    ├── core/               # Quyosh kontrasti mavzusi, BigActionButton, StepDiagramCard, VideoPlayerSheet
    └── features/
        ├── home/           # 1. Bosh ekran
        ├── result/         # 2. Natija ekrani
        ├── library/        # 3. Darslik va Qo'llanmalar
        └── my_garden/      # 4. Mening bog'im
```

---

## 🚀 O'rnatish va Ishga Tushirish

### 1. Repozitoriyni yuklab olish
```bash
git clone https://github.com/Muqimovdavronbek/ai-bogbon.git
cd ai-bogbon
flutter pub get
```

### 2. Gemini API kalitini ulash (ixtiyoriy — kalitsiz ham oflayn ishlaydi)
`dart_defines.example.json` faylidan nusxa olib `dart_defines.json` yarating (bu fayl `.gitignore` da himoyalangan, GitHub'ga yuklanmaydi):

```bash
cp dart_defines.example.json dart_defines.json
```

`dart_defines.json` ichiga Google AI Studio'dan olingan kalitingizni qo'ying:
```json
{
  "GEMINI_API_KEY": "SIZNING_GEMINI_API_KALITINGIZ",
  "GEMINI_MODEL": "gemini-3.8-flash"
}
```

### 3. Ishga tushirish va Android APK yig'ish
```bash
# Telefonda yoki emulyatorda ishga tushirish:
./run_app.sh

# Tayyor Android Release APK yig'ish:
./build_apk.sh
```
Tayyor APK: `build/app/outputs/flutter-apk/app-release.apk`

---

## 🧪 Sifat va Qulaylik (Accessibility) Tekshiruvi

```bash
flutter analyze
flutter test
```

- ✅ `flutter analyze` — **0 ta xato va ogohlantirish**
- ✅ `flutter test` — **6/6 test muvaffaqiyatli**, jumladan:
  - AI Bog'bon Pro JSON sxema tahlili
  - Barcha 4 ekranning to'liq oqimi va oflayn saqlash
  - **1.5x tizim shrift masshtabida** `androidTapTargetGuideline` va `labeledTapTargetGuideline` qulaylik tekshiruvlari

---

## 🔐 Xavfsizlik

- Maxfiy API kalitlar saqlanadigan `dart_defines.json` va `.env` fayllari `.gitignore` orqali Git'dan to'liq chetlatilgan.
- Kimyoviy dorilar bo'yicha qat'iy agronomik xavfsizlik qoidalari o'rnatilgan (gullashda insektitsid taqiqi va majburiy kutish kunlari).

---

<p align="center">
  <b>O'zbekiston bog'bonlari uchun mehr bilan yaratildi 🌱</b>
</p>
