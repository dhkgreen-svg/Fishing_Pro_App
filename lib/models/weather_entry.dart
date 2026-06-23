// 날씨 데이터 모델
enum PressureStatus {
  stable('안정', '🔵'),
  falling('하강중', '🔴'),
  rising('상승중', '🟢'),
  sudden('급변', '⚠️');

  final String label;
  final String emoji;
  const PressureStatus(this.label, this.emoji);
}

enum SeaTempStatus {
  optimal('최적', '🟢'),
  adequate('적정', '🟡'),
  unsuitable('부적합', '🔴');

  final String label;
  final String emoji;
  const SeaTempStatus(this.label, this.emoji);
}

enum WindDirection {
  west('서풍', '←'),
  southwest('남서풍', '↙'),
  south('남풍', '↓'),
  east('동풍', '→'),
  north('북풍', '↑');

  final String label;
  final String arrow;
  const WindDirection(this.label, this.arrow);
}

enum WindSpeed {
  calm('미풍', '🟢'),
  moderate('적당', '🟡'),
  strong('강풍', '🔴');

  final String label;
  final String emoji;
  const WindSpeed(this.label, this.emoji);
}

enum WeatherCondition {
  sunny('맑음', '☀️'),
  cloudy('흐림', '⛅'),
  rainy('비', '🌧️'),
  stormy('뇌우', '⛈️');

  final String label;
  final String emoji;
  const WeatherCondition(this.label, this.emoji);
}

enum DayType { past, today, forecast }

// ── 달빛 (추가) ──
enum MoonPhase {
  full('보름달', '🌕'),
  half('반달', '🌓'),
  dark('그믐달', '🌑');

  final String label;
  final String emoji;
  const MoonPhase(this.label, this.emoji);
}

// ── 보수위 (추가) ──
enum ReservoirLevel {
  stable('안정', '🔵'),
  releasing('방류중', '🔴'),
  full('만수위', '🟢'),
  low('저수위', '🟡');

  final String label;
  final String emoji;
  const ReservoirLevel(this.label, this.emoji);
}

class WeatherEntry {
  final DateTime date;
  final DayType dayType;
  PressureStatus? pressure;
  SeaTempStatus? seaTemp;
  WindDirection? windDirection;
  WindSpeed? windSpeed;
  WeatherCondition? weather;
  MoonPhase? moonPhase;       // 달빛 (추가)
  ReservoirLevel? reservoirLevel; // 보수위 (추가)

  WeatherEntry({
    required this.date,
    required this.dayType,
    this.pressure,
    this.seaTemp,
    this.windDirection,
    this.windSpeed,
    this.weather,
    this.moonPhase,
    this.reservoirLevel,
  });

  bool get isComplete =>
      pressure != null &&
      seaTemp != null &&
      windDirection != null &&
      windSpeed != null &&
      weather != null;

  String get dateLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = d.difference(today).inDays;
    if (diff == 0) return '오늘';
    if (diff == -1) return '어제';
    if (diff == -2) return '2일전';
    if (diff == -3) return '3일전';
    if (diff == 1) return '내일';
    return '+$diff일';
  }

  String get weekdayLabel {
    const days = ['월', '화', '수', '목', '금', '토', '일'];
    return days[date.weekday - 1];
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'dayType': dayType.index,
        'pressure': pressure?.index,
        'seaTemp': seaTemp?.index,
        'windDirection': windDirection?.index,
        'windSpeed': windSpeed?.index,
        'weather': weather?.index,
        'moonPhase': moonPhase?.index,
        'reservoirLevel': reservoirLevel?.index,
      };

  factory WeatherEntry.fromJson(Map<String, dynamic> json) {
    return WeatherEntry(
      date: DateTime.parse(json['date']),
      dayType: DayType.values[json['dayType']],
      pressure: json['pressure'] != null
          ? PressureStatus.values[json['pressure']]
          : null,
      seaTemp: json['seaTemp'] != null
          ? SeaTempStatus.values[json['seaTemp']]
          : null,
      windDirection: json['windDirection'] != null
          ? WindDirection.values[json['windDirection']]
          : null,
      windSpeed:
          json['windSpeed'] != null ? WindSpeed.values[json['windSpeed']] : null,
      weather: json['weather'] != null
          ? WeatherCondition.values[json['weather']]
          : null,
      moonPhase: json['moonPhase'] != null
          ? MoonPhase.values[json['moonPhase']]
          : null,
      reservoirLevel: json['reservoirLevel'] != null
          ? ReservoirLevel.values[json['reservoirLevel']]
          : null,
    );
  }
}
