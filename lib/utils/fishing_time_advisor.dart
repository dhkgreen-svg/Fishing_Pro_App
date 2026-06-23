import '../models/analysis_result.dart';
import '../models/fishing_method.dart';
import '../models/weather_entry.dart';

// ── 시간대 등급 ──
enum TimeSlotGrade { superGolden, golden, good, normal, avoid, banned }

class TimeSlot {
  final String timeRange;   // "04:10~06:10"
  final TimeSlotGrade grade;
  final String gradeLabel;  // "🌟 초황금" 등

  const TimeSlot({
    required this.timeRange,
    required this.grade,
    required this.gradeLabel,
  });
}

class FishingTimeAdvice {
  final List<TimeSlot> slots;
  final String methodTiming;      // 어법별 실전 타이밍 문구
  final String? specialMessage;   // 특수 조건 메시지 (null이면 표시 안 함)
  final String? weatherMessage;   // 날씨별 메시지

  const FishingTimeAdvice({
    required this.slots,
    required this.methodTiming,
    this.specialMessage,
    this.weatherMessage,
  });
}

class FishingTimeAdvisor {
  // ── 6월 기준 고정값 ──
  static const String _sunrise = '05:10';
  static const String _sunset  = '19:50';

  // ── 기본 시간대 슬롯 정의 ──
  static const _baseSlots = [
    ('04:10~06:10', TimeSlotGrade.golden,     '⭐ 황금'),
    ('06:10~09:00', TimeSlotGrade.good,       '✅ 우수'),
    ('09:00~11:00', TimeSlotGrade.normal,     '🔵 보통'),
    ('11:00~15:00', TimeSlotGrade.avoid,      '😴 비추천'),
    ('15:00~17:00', TimeSlotGrade.normal,     '🔵 보통'),
    ('17:00~18:50', TimeSlotGrade.good,       '✅ 우수'),
    ('18:50~20:50', TimeSlotGrade.golden,     '⭐ 황금'),
  ];

  /// 핵심 공개 API: DayAnalysis + FishingMethod → FishingTimeAdvice
  static FishingTimeAdvice build(DayAnalysis analysis, FishingMethod method) {
    final entry   = analysis.entry;
    final weather = entry.weather;
    final pressure = entry.pressure;
    final score   = analysis.score;

    // ── 뇌우: 전면 조업금지 ──
    if (weather == WeatherCondition.stormy) {
      return FishingTimeAdvice(
        slots: _baseSlots
            .map((s) => TimeSlot(
                  timeRange: s.$1,
                  grade: TimeSlotGrade.banned,
                  gradeLabel: '❌ 조업금지',
                ))
            .toList(),
        methodTiming: _methodTiming(method),
        specialMessage: null,
        weatherMessage: '⚡ 안전상 전면 조업 중단 필수',
      );
    }

    // ── 기본 슬롯 생성 ──
    List<TimeSlot> slots = _baseSlots
        .map((s) => TimeSlot(
              timeRange: s.$1,
              grade: s.$2,
              gradeLabel: s.$3,
            ))
        .toList();

    // ── 초황금: 기압하강 + 매직아워 ──
    bool hasSuperGolden = false;
    if (pressure == PressureStatus.falling ||
        pressure == PressureStatus.sudden) {
      slots = slots.map((s) {
        if (s.grade == TimeSlotGrade.golden) {
          hasSuperGolden = true;
          return TimeSlot(
            timeRange: s.timeRange,
            grade: TimeSlotGrade.superGolden,
            gradeLabel: '🌟 초황금',
          );
        }
        return s;
      }).toList();
    }

    // ── 날씨별 보정 ──
    String? weatherMessage;

    if (weather == WeatherCondition.sunny) {
      weatherMessage = '🌅 맑은 날은 새벽·저녁 매직아워에만 집중하세요';
      // 한낮(11:00~15:00)은 비추천 유지 — 보정 없음
    } else if (weather == WeatherCondition.cloudy) {
      weatherMessage = '☁️ 흐린 날은 종일 고른 조업 가능, 매직아워 효과 연장';
      // 10:00~16:00 구간 한 단계 상향
      slots = slots.map((s) {
        // 슬롯 범위가 해당 구간에 포함되면 한 등급 상향
        if (_slotInRange(s.timeRange, '09:00', '17:00')) {
          return _upgradeSlot(s);
        }
        return s;
      }).toList();
    } else if (weather == WeatherCondition.rainy) {
      weatherMessage = '🌧️ 비 오기 직전이 탁도 상승으로 특급 타이밍';
      // "비 시작 직전 2시간" = 새벽 매직아워(04:10~06:10)를 황금→초황금 처리
      // (실제 비 시작 시각 미입력이므로 매직아워 구간을 직전으로 간주)
      slots = slots.map((s) {
        if (s.timeRange == '04:10~06:10') {
          return TimeSlot(
            timeRange: s.timeRange,
            grade: TimeSlotGrade.superGolden,
            gradeLabel: '🌟 초황금 (비 직전)',
          );
        }
        return s;
      }).toList();
    }

    // ── 특수 조건 메시지 ──
    String? specialMessage;
    if (hasSuperGolden) {
      specialMessage = '🎯 초대박 타이밍! 기압하강과 매직아워가 겹쳐 폭식 본능 극대화';
    } else if (score >= 80) {
      specialMessage = '💰 대박 예상! 최적 조건에서 매직아워까지 완벽 조합';
    } else if (score <= 40) {
      specialMessage = '⚠️ 악조건입니다. 매직아워에만 짧게 시도하세요';
    }

    return FishingTimeAdvice(
      slots: slots,
      methodTiming: _methodTiming(method),
      specialMessage: specialMessage,
      weatherMessage: weatherMessage,
    );
  }

  // ── 어법별 실전 타이밍 문구 ──
  static String _methodTiming(FishingMethod method) {
    switch (method) {
      case FishingMethod.trap:
        return '📦 통발 실전 타이밍: 전날 19:00 투망 → 당일 06:30 양망 권장';
      case FishingMethod.gillNet:
        return '🕸️ 자망 실전 타이밍: 전날 19:30 투망 → 당일 05:00 양망 권장';
      case FishingMethod.longLine:
        return '🎣 연승 실전 타이밍: 04:30 출항 → 05:00~09:00 집중 조업';
    }
  }

  // ── 슬롯 시간 범위 포함 여부 ──
  static bool _slotInRange(String slotRange, String from, String to) {
    final parts = slotRange.split('~');
    if (parts.length != 2) return false;
    final slotStart = _timeToMinutes(parts[0]);
    final rangeFrom = _timeToMinutes(from);
    final rangeTo   = _timeToMinutes(to);
    // 슬롯 시작이 범위 안에 있으면 해당
    return slotStart >= rangeFrom && slotStart < rangeTo;
  }

  static int _timeToMinutes(String t) {
    final p = t.split(':');
    if (p.length != 2) return 0;
    return (int.tryParse(p[0]) ?? 0) * 60 + (int.tryParse(p[1]) ?? 0);
  }

  // ── 등급 한 단계 상향 ──
  static TimeSlot _upgradeSlot(TimeSlot s) {
    TimeSlotGrade newGrade;
    String newLabel;
    switch (s.grade) {
      case TimeSlotGrade.avoid:
        newGrade = TimeSlotGrade.normal;
        newLabel = '🔵 보통 (흐림↑)';
        break;
      case TimeSlotGrade.normal:
        newGrade = TimeSlotGrade.good;
        newLabel = '✅ 우수 (흐림↑)';
        break;
      case TimeSlotGrade.good:
        newGrade = TimeSlotGrade.golden;
        newLabel = '⭐ 황금 (흐림↑)';
        break;
      default:
        return s; // 이미 황금 이상은 유지
    }
    return TimeSlot(timeRange: s.timeRange, grade: newGrade, gradeLabel: newLabel);
  }

  // 외부 참조용 상수
  static String get sunrise => _sunrise;
  static String get sunset  => _sunset;
}
