import '../models/weather_entry.dart';

/// 날씨 예보 텍스트를 날짜 블록 단위로 분할하여
/// 각 예보 행에 개별 적용하는 파서
class WeatherTextParser {
  // ─────────────────────────────────────────────
  // 공개 API
  // ─────────────────────────────────────────────

  /// [text]를 날짜 블록으로 분할 → 각 예보 entry에 개별 적용
  /// 반환값: 실제로 값이 변경된 셀 수
  static int parse(String text, List<WeatherEntry> entries) {
    if (text.trim().isEmpty) return 0;

    // 예보 구간(미래 7일)만 대상 — 과거·오늘은 절대 건드리지 않음
    final forecasts =
        entries.where((e) => e.dayType == DayType.forecast).toList();
    if (forecasts.isEmpty) return 0;

    // ── 1. 텍스트를 날짜 블록으로 분할 ──
    final blocks = _splitByDate(text);

    int changed = 0;

    if (blocks.isEmpty) {
      // 날짜 구분자가 없으면 전체 텍스트를 모든 예보 행에 균등 적용
      for (final entry in forecasts) {
        changed += _applyBlock(text, entry);
      }
    } else {
      // 각 날짜 블록을 해당 날짜의 예보 행에만 적용
      for (final block in blocks) {
        final target = _findMatchingEntry(block.date, forecasts);
        if (target != null) {
          changed += _applyBlock(block.text, target);
        }
      }
    }

    return changed;
  }

  // ─────────────────────────────────────────────
  // 날짜 블록 분할
  // ─────────────────────────────────────────────

  /// "6월 12일", "12일(목)", "6/12" 등 날짜 패턴으로 텍스트를 블록 단위로 자름
  static List<_DateBlock> _splitByDate(String text) {
    // 지원 패턴
    //  (A) "6월 12일" / "6월12일"
    //  (B) "12일(목)" / "12일" 단독
    //  (C) "6/12" / "06/12"
    //  (D) "내일", "모레", "글피" 등 상대 표현
    final datePattern = RegExp(
      r'(?:(\d{1,2})월\s*(\d{1,2})일)'   // (A)
      r'|(?:(\d{1,2})일(?:[(\s]\S+)?)'   // (B)
      r'|(?:(\d{1,2})/(\d{1,2}))'        // (C)
      r'|(?:(내일|모레|글피|이틀후|사흘후|나흘후|닷새후|엿새후|이레후))', // (D)
    );

    final matches = datePattern.allMatches(text).toList();
    if (matches.isEmpty) return [];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final List<_DateBlock> blocks = [];

    for (int i = 0; i < matches.length; i++) {
      final m = matches[i];
      final start = m.start;
      final end = (i + 1 < matches.length) ? matches[i + 1].start : text.length;
      final blockText = text.substring(start, end);

      DateTime? date;

      if (m.group(1) != null && m.group(2) != null) {
        // (A) 월/일 명시
        final month = int.parse(m.group(1)!);
        final day = int.parse(m.group(2)!);
        date = _guessYear(now, month, day);
      } else if (m.group(3) != null) {
        // (B) 일 단독 → 이번 달 또는 다음 달로 추정
        final day = int.parse(m.group(3)!);
        date = _guessDayOnly(now, day);
      } else if (m.group(4) != null && m.group(5) != null) {
        // (C) MM/DD
        final month = int.parse(m.group(4)!);
        final day = int.parse(m.group(5)!);
        date = _guessYear(now, month, day);
      } else if (m.group(6) != null) {
        // (D) 상대 표현
        final rel = m.group(6)!;
        final offset = _relativeOffset(rel);
        if (offset != null) date = today.add(Duration(days: offset));
      }

      if (date != null) {
        blocks.add(_DateBlock(date: date, text: blockText));
      }
    }

    return blocks;
  }

  /// 예보 목록에서 날짜가 일치하는 항목 반환
  static WeatherEntry? _findMatchingEntry(
      DateTime date, List<WeatherEntry> forecasts) {
    for (final e in forecasts) {
      if (e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day) {
        return e;
      }
    }
    return null;
  }

  // ─────────────────────────────────────────────
  // 블록 → entry 적용
  // ─────────────────────────────────────────────

  /// 블록 텍스트에서 각 항목을 추출하여 entry에 적용
  /// 반환값: 변경된 셀 수
  static int _applyBlock(String block, WeatherEntry entry) {
    int changed = 0;

    final pressure = _detectPressure(block);
    final seaTemp = _detectSeaTemp(block);
    final windDir = _detectWindDirection(block);
    final windSpeed = _detectWindSpeed(block);
    final weather = _detectWeather(block);

    if (pressure != null && entry.pressure != pressure) {
      entry.pressure = pressure;
      changed++;
    }
    if (seaTemp != null && entry.seaTemp != seaTemp) {
      entry.seaTemp = seaTemp;
      changed++;
    }
    if (windDir != null && entry.windDirection != windDir) {
      entry.windDirection = windDir;
      changed++;
    }
    if (windSpeed != null && entry.windSpeed != windSpeed) {
      entry.windSpeed = windSpeed;
      changed++;
    }
    if (weather != null && entry.weather != weather) {
      entry.weather = weather;
      changed++;
    }

    return changed;
  }

  // ─────────────────────────────────────────────
  // 항목별 감지 로직
  // ─────────────────────────────────────────────

  /// 기압 판단: "NNNhPa" 숫자 추출
  /// 1013↑ → 안정 / 1009~1012 → 하강중 / 1008↓ → 급변
  /// "급변", "8hPa 이상 변화" 키워드도 체크
  static PressureStatus? _detectPressure(String text) {
    // 키워드 우선
    if (_containsAny(text, ['기압 급변', '기압급변', '급격한 기압'])) {
      return PressureStatus.sudden;
    }

    // hPa 수치 추출 — 복수 등장 시 평균
    final hpaPattern = RegExp(r'(\d{3,4})\s*hPa', caseSensitive: false);
    final matches = hpaPattern.allMatches(text).toList();
    if (matches.isNotEmpty) {
      final values = matches
          .map((m) => int.tryParse(m.group(1) ?? ''))
          .whereType<int>()
          .toList();
      if (values.isNotEmpty) {
        // 하루 내 최대-최소 변화가 8 이상 → 급변
        if (values.length >= 2) {
          final diff = values.reduce((a, b) => a > b ? a : b) -
              values.reduce((a, b) => a < b ? a : b);
          if (diff >= 8) return PressureStatus.sudden;
        }
        final avg = values.reduce((a, b) => a + b) / values.length;
        if (avg >= 1013) return PressureStatus.stable;
        if (avg >= 1009) return PressureStatus.falling;
        return PressureStatus.sudden; // 1008 이하
      }
    }

    // 텍스트 키워드 fallback
    if (_containsAny(text, ['고기압', '기압 안정', '기압안정'])) {
      return PressureStatus.stable;
    }
    if (_containsAny(text, ['기압 하강', '기압하강', '저기압 접근'])) {
      return PressureStatus.falling;
    }
    if (_containsAny(text, ['기압 상승', '기압상승', '고기압 접근'])) {
      return PressureStatus.rising;
    }
    return null;
  }

  /// 수온 판단: "NN℃" / "NN°C" 숫자 추출
  /// 20↑ → 최적 / 15~19 → 적정 / 15↓ → 부적합
  static SeaTempStatus? _detectSeaTemp(String text) {
    final tempPattern = RegExp(r'(\d+(?:\.\d+)?)\s*(?:℃|°C|도)');
    final matches = tempPattern.allMatches(text).toList();
    if (matches.isEmpty) return null;

    // 수온이라고 명시된 값 우선, 없으면 첫 번째 값 사용
    double? seaTempVal;
    for (final m in matches) {
      final idx = m.start;
      // "수온", "해수온" 앞뒤 20자 이내에 있으면 수온 수치로 인식
      final context = text.substring(
          (idx - 20).clamp(0, text.length), (idx + 20).clamp(0, text.length));
      if (context.contains('수온') || context.contains('해수')) {
        seaTempVal = double.tryParse(m.group(1) ?? '');
        break;
      }
    }
    seaTempVal ??= double.tryParse(matches.first.group(1) ?? '');

    if (seaTempVal == null) return null;
    if (seaTempVal >= 20) return SeaTempStatus.optimal;
    if (seaTempVal >= 15) return SeaTempStatus.adequate;
    return SeaTempStatus.unsuitable;
  }

  /// 풍향 판단: 복합 방향어 우선 처리
  static WindDirection? _detectWindDirection(String text) {
    // 복합 방향 먼저 (남서풍, 남남서, 서북서 등)
    if (_containsAny(text, ['남서풍', '남남서', '남서쪽', '남서'])) {
      return WindDirection.southwest;
    }
    if (_containsAny(text, ['남동풍', '남남동', '남동쪽', '남동'])) {
      return WindDirection.east; // 남동 → 동풍 매핑
    }
    if (_containsAny(text, ['북동풍', '북북동', '북동쪽', '북동'])) {
      return WindDirection.east;
    }
    if (_containsAny(text, ['서북서풍', '북서풍', '북북서', '북서쪽', '북서'])) {
      return WindDirection.west; // 북서 → 서풍 매핑
    }
    // 단순 방향
    if (_containsAny(text, ['남풍', '남쪽 바람', '남쪽바람', '남쪽에서'])) {
      return WindDirection.south;
    }
    if (_containsAny(text, ['서풍', '서쪽 바람', '서쪽바람', '서쪽에서'])) {
      return WindDirection.west;
    }
    if (_containsAny(text, ['동풍', '동쪽 바람', '동쪽바람', '동쪽에서'])) {
      return WindDirection.east;
    }
    if (_containsAny(text, ['북풍', '북쪽 바람', '북쪽바람', '북쪽에서'])) {
      return WindDirection.north;
    }
    return null;
  }

  /// 풍속 판단: "N.Nm/s" 최댓값 기준
  /// < 4.0 → 미풍 / 4.0~7.9 → 적당 / 8.0↑ → 강풍
  /// 키워드("강풍", "풍랑") 있으면 강풍 우선
  static WindSpeed? _detectWindSpeed(String text) {
    // 키워드 강풍 먼저
    if (_containsAny(text, ['강풍', '풍랑', '폭풍', '태풍', '강한 바람', '강한바람'])) {
      return WindSpeed.strong;
    }

    // m/s 수치 추출 — 소수점 포함, 범위 표현("3~5m/s")의 최댓값 사용
    final speedPattern = RegExp(r'(\d+(?:\.\d+)?)\s*m/s', caseSensitive: false);
    final matches = speedPattern.allMatches(text).toList();
    if (matches.isEmpty) {
      // 키워드 fallback
      if (_containsAny(text, ['잔잔', '미풍', '약풍', '산들바람', '약한 바람'])) {
        return WindSpeed.calm;
      }
      if (_containsAny(text, ['보통 바람', '보통바람', '적당한 바람'])) {
        return WindSpeed.moderate;
      }
      return null;
    }

    // 여러 수치 중 최댓값으로 판단 (예: "3~5m/s" → 5 사용)
    double maxSpeed = 0;
    for (final m in matches) {
      final val = double.tryParse(m.group(1) ?? '');
      if (val != null && val > maxSpeed) maxSpeed = val;
    }

    if (maxSpeed >= 8.0) return WindSpeed.strong;
    if (maxSpeed >= 4.0) return WindSpeed.moderate;
    if (maxSpeed > 0) return WindSpeed.calm;
    return null;
  }

  /// 날씨 판단: 뇌우 > 비 > 흐림 > 맑음 순 우선순위
  static WeatherCondition? _detectWeather(String text) {
    if (_containsAny(text, ['뇌우', '천둥', '번개'])) {
      return WeatherCondition.stormy;
    }
    if (_containsAny(text, ['비', '강수', '소나기', '강우', '우천'])) {
      return WeatherCondition.rainy;
    }
    if (_containsAny(text, [
      '흐림', '흐린', '흐리고', '흐리겠', '구름많음', '구름 많음',
      '대체로 흐림', '대체로흐림', '구름'
    ])) {
      return WeatherCondition.cloudy;
    }
    if (_containsAny(text, ['맑음', '맑은', '화창', '쾌청', '맑겠', '청명'])) {
      return WeatherCondition.sunny;
    }
    return null;
  }

  // ─────────────────────────────────────────────
  // 날짜 헬퍼
  // ─────────────────────────────────────────────

  /// 월/일로 연도 추정 (현재 기준 ±6개월 이내)
  static DateTime _guessYear(DateTime now, int month, int day) {
    DateTime candidate = DateTime(now.year, month, day);
    // 과거 6개월 이전이면 내년으로
    if (candidate.isBefore(now.subtract(const Duration(days: 180)))) {
      candidate = DateTime(now.year + 1, month, day);
    }
    return candidate;
  }

  /// 일(day)만 있을 때 이번 달 또는 다음 달로 추정
  static DateTime _guessDayOnly(DateTime now, int day) {
    try {
      DateTime candidate = DateTime(now.year, now.month, day);
      // 오늘보다 5일 이상 과거면 다음 달로
      if (candidate.isBefore(now.subtract(const Duration(days: 5)))) {
        final nextMonth = now.month == 12 ? 1 : now.month + 1;
        final nextYear = now.month == 12 ? now.year + 1 : now.year;
        candidate = DateTime(nextYear, nextMonth, day);
      }
      return candidate;
    } catch (_) {
      return now; // 날짜 오류 시 오늘로 fallback
    }
  }

  /// 상대 표현 → 오늘로부터 며칠 후
  static int? _relativeOffset(String rel) {
    const map = {
      '내일': 1,
      '모레': 2,
      '글피': 3,
      '이틀후': 2,
      '사흘후': 3,
      '나흘후': 4,
      '닷새후': 5,
      '엿새후': 6,
      '이레후': 7,
    };
    return map[rel];
  }

  // ─────────────────────────────────────────────
  // 공통 유틸
  // ─────────────────────────────────────────────

  static bool _containsAny(String text, List<String> keywords) {
    for (final kw in keywords) {
      if (text.contains(kw)) return true;
    }
    return false;
  }
}

/// 날짜 블록 데이터 클래스
class _DateBlock {
  final DateTime date;
  final String text;
  const _DateBlock({required this.date, required this.text});
}
