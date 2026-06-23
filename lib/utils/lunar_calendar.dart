import '../models/weather_entry.dart';

// ════════════════════════════════════════════════════
// 🌙 음력 날짜 계산기 (외부 패키지 없이 순수 계산)
//
// 원리: 기준 신월(New Moon) 날짜 기반으로 음력 날짜 계산
// 삭망 주기(Synodic Month) = 29.53058867일 사용
// ════════════════════════════════════════════════════
class LunarCalendar {
  // ── 삭망 주기 (일) ──
  static const double _synodicMonth = 29.53058867;

  // ── 기준 신월(New Moon) : 2000년 1월 6일 18:14 UTC
  // 이 날이 음력 1일 (그믐 → 초하루 전환점)
  static final DateTime _referenceNewMoon =
      DateTime.utc(2000, 1, 6, 18, 14);

  /// 양력 날짜 → 음력 날짜 계산 (1~30일)
  /// 반환값: 음력 일(1~30)
  static int getLunarDay(DateTime date) {
    final utcDate = DateTime.utc(date.year, date.month, date.day, 12, 0);
    final diff = utcDate.difference(_referenceNewMoon).inSeconds /
        Duration.secondsPerDay;

    // 신월로부터 경과 일수 (0~29.53...)
    final daysSinceNewMoon = diff % _synodicMonth;
    // 음력 일: 1일이 신월
    final lunarDay = (daysSinceNewMoon.floor() % 30) + 1;
    return lunarDay.clamp(1, 30);
  }

  /// 음력 일 → 달 위상(MoonPhase)
  /// 
  /// 음력 기준:
  ///   1~4일   : 그믐달 (신월 직후, 거의 안 보임)
  ///   5~9일   : 초승달 (그믐 → 반달 전환)
  ///   10~13일 : 상현달 (반달)
  ///   14~16일 : 보름달 (망)
  ///   17~20일 : 하현 전 (보름 지나 줄어드는 중)
  ///   21~24일 : 하현달 (반달)
  ///   25~29일 : 그믐달 (어두운 달)
  ///   30일    : 그믐달 (신월 직전)
  static MoonPhase getMoonPhase(int lunarDay) {
    if (lunarDay >= 14 && lunarDay <= 16) {
      return MoonPhase.full;       // 🌕 보름달 (망: 14~16일)
    } else if ((lunarDay >= 10 && lunarDay <= 13) ||
               (lunarDay >= 21 && lunarDay <= 24)) {
      return MoonPhase.half;       // 🌓 반달 (상현 10~13 / 하현 21~24)
    } else {
      return MoonPhase.dark;       // 🌑 그믐달 (신월 전후 / 초승달 구간)
    }
  }

  /// 양력 날짜 → MoonPhase 한 번에 반환
  static MoonPhase getMoonPhaseFromDate(DateTime date) {
    final lunarDay = getLunarDay(date);
    return getMoonPhase(lunarDay);
  }

  /// 음력 날짜 문자열 반환 (디버그/표시용)
  /// 예: "음 15일 (보름달)"
  static String getLunarDayLabel(DateTime date) {
    final lunarDay = getLunarDay(date);
    final phase = getMoonPhase(lunarDay);
    return '음 $lunarDay일 ${phase.emoji}';
  }
}
