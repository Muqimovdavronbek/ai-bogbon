class UzbekistanRegion {
  const UzbekistanRegion({
    required this.nomi,
    required this.iqlimZonasi,
    required this.lat,
    required this.lon,
    required this.defaultTempC,
  });

  final String nomi;
  final String iqlimZonasi;
  final double lat;
  final double lon;
  final int defaultTempC;

  static const List<UzbekistanRegion> all = [
    UzbekistanRegion(
      nomi: "Farg'ona",
      iqlimZonasi: 'Vodiy (unumdor va namroq)',
      lat: 40.3864,
      lon: 71.7864,
      defaultTempC: 18,
    ),
    UzbekistanRegion(
      nomi: 'Andijon',
      iqlimZonasi: 'Vodiy (unumdor va namroq)',
      lat: 40.7821,
      lon: 72.3442,
      defaultTempC: 18,
    ),
    UzbekistanRegion(
      nomi: 'Namangan',
      iqlimZonasi: 'Vodiy (unumdor va namroq)',
      lat: 41.0011,
      lon: 71.6726,
      defaultTempC: 17,
    ),
    UzbekistanRegion(
      nomi: 'Toshkent',
      iqlimZonasi: 'Markaz (mo\'tadil)',
      lat: 41.2995,
      lon: 69.2401,
      defaultTempC: 17,
    ),
    UzbekistanRegion(
      nomi: 'Samarqand',
      iqlimZonasi: 'Markaz (mo\'tadil)',
      lat: 39.6542,
      lon: 66.9597,
      defaultTempC: 19,
    ),
    UzbekistanRegion(
      nomi: 'Surxondaryo',
      iqlimZonasi: 'Janub (erta bahor va issiq)',
      lat: 37.2242,
      lon: 67.2783,
      defaultTempC: 23,
    ),
    UzbekistanRegion(
      nomi: 'Qashqadaryo',
      iqlimZonasi: 'Janub (erta bahor va issiq)',
      lat: 38.8606,
      lon: 65.7891,
      defaultTempC: 22,
    ),
    UzbekistanRegion(
      nomi: 'Buxoro',
      iqlimZonasi: 'G\'arb (quruq va issiq)',
      lat: 39.7747,
      lon: 64.4286,
      defaultTempC: 20,
    ),
    UzbekistanRegion(
      nomi: 'Xorazm',
      iqlimZonasi: 'Shimol (sho\'rxok va sovuq qish)',
      lat: 41.5500,
      lon: 60.6333,
      defaultTempC: 15,
    ),
    UzbekistanRegion(
      nomi: "Qoraqalpog'iston",
      iqlimZonasi: 'Shimol (sho\'rxok va sovuq qish)',
      lat: 42.4619,
      lon: 59.6166,
      defaultTempC: 14,
    ),
  ];

  static UzbekistanRegion byName(String name) {
    return all.firstWhere(
      (r) => r.nomi.toLowerCase() == name.toLowerCase(),
      orElse: () => all.first,
    );
  }
}

class WeatherContext {
  const WeatherContext({
    required this.region,
    required this.temperatureC,
    required this.conditionUz,
    required this.date,
  });

  final UzbekistanRegion region;
  final int temperatureC;
  final String conditionUz;
  final DateTime date;

  String get formattedDateUz {
    const months = [
      'Yanvar',
      'Fevral',
      'Mart',
      'Aprel',
      'May',
      'Iyun',
      'Iyul',
      'Avgust',
      'Sentabr',
      'Oktabr',
      'Noyabr',
      'Dekabr',
    ];
    return '${date.day}-${months[date.month - 1]}, ${date.year}';
  }

  String headerSummary(int todayTaskCount) {
    final sign = temperatureC > 0 ? '+' : '';
    final taskPart = todayTaskCount > 0
        ? 'Bugun $todayTaskCount ta ish bor'
        : 'Bugun bog\' tinch';
    return '${region.nomi}, $sign$temperatureC°C • $taskPart';
  }
}
