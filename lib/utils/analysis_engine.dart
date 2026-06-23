import '../models/weather_entry.dart';
import '../models/fishing_method.dart';
import '../models/analysis_result.dart';

class AnalysisEngine {
  static AnalysisResult analyze(
      List<WeatherEntry> entries, FishingMethod method) {
    final forecasts =
        entries.where((e) => e.dayType != DayType.past).toList();
    final List<DayAnalysis> analyses = [];

    for (final entry in forecasts) {
      final analysis = _analyzeDay(entry, method, entries);
      analyses.add(analysis);
    }

    final bestDays = analyses
        .where((a) =>
            a.level == ConditionLevel.excellent ||
            a.level == ConditionLevel.good)
        .map((a) => a.entry)
        .toList();

    final avoidDays = analyses
        .where((a) =>
            a.level == ConditionLevel.dangerous ||
            a.level == ConditionLevel.poor)
        .map((a) => a.entry)
        .toList();

    final pressureTrend = _analyzePressureTrend(entries);
    final overallSummary =
        _generateSummary(analyses, method, bestDays, pressureTrend);

    return AnalysisResult(
      method: method,
      dayAnalyses: analyses,
      bestDays: bestDays,
      avoidDays: avoidDays,
      overallSummary: overallSummary,
      pressureTrend: pressureTrend,
    );
  }

  static DayAnalysis _analyzeDay(
      WeatherEntry entry, FishingMethod method, List<WeatherEntry> allEntries) {
    if (!entry.isComplete) {
      return DayAnalysis(
        entry: entry,
        level: ConditionLevel.fair,
        score: 50,
        positives: [],
        warnings: ['데이터 미입력'],
        recommendation: '날씨 데이터를 모두 입력해 주세요.',
      );
    }

    int score = 60;
    final positives = <String>[];
    final warnings = <String>[];

    // 기압 평가
    switch (entry.pressure!) {
      case PressureStatus.stable:
        score += 15;
        positives.add('기압 안정 — 조업 환경 양호');
        break;
      case PressureStatus.rising:
        score += 10;
        positives.add('기압 상승 — 날씨 개선 중');
        break;
      case PressureStatus.falling:
        score -= 15;
        warnings.add('기압 하강 — 날씨 악화 가능성');
        break;
      case PressureStatus.sudden:
        score -= 25;
        warnings.add('⚠️ 기압 급변 — 조업 위험 주의');
        break;
    }

    // 수온 평가
    switch (entry.seaTemp!) {
      case SeaTempStatus.optimal:
        score += 20;
        positives.add('수온 최적 — 어군 활성도 높음');
        break;
      case SeaTempStatus.adequate:
        score += 5;
        positives.add('수온 적정 — 조업 가능');
        break;
      case SeaTempStatus.unsuitable:
        score -= 20;
        warnings.add('수온 부적합 — 어군 이동 가능성');
        break;
    }

    // 풍속 평가
    switch (entry.windSpeed!) {
      case WindSpeed.calm:
        score += 15;
        positives.add('미풍 — 출항·조업 최적');
        break;
      case WindSpeed.moderate:
        score += 5;
        positives.add('바람 적당 — 조업 가능');
        break;
      case WindSpeed.strong:
        score -= 20;
        warnings.add('강풍 — 출항 자제 검토 필요');
        break;
    }

    // 날씨 평가
    switch (entry.weather!) {
      case WeatherCondition.sunny:
        score += 10;
        positives.add('맑음 — 시야 확보 양호');
        break;
      case WeatherCondition.cloudy:
        score += 0;
        break;
      case WeatherCondition.rainy:
        score -= 10;
        warnings.add('비 — 작업 주의 필요');
        break;
      case WeatherCondition.stormy:
        score -= 30;
        warnings.add('⛈️ 뇌우 — 출항 금지 권고');
        break;
    }

    // 어법별 보정
    score += _methodBonus(entry, method);

    score = score.clamp(0, 100);

    ConditionLevel level;
    String recommendation;

    if (score >= 80) {
      level = ConditionLevel.excellent;
      recommendation = '✅ 최적 조업일 — 출항을 강력 권장합니다';
    } else if (score >= 65) {
      level = ConditionLevel.good;
      recommendation = '👍 양호한 조업일 — 출항 권장합니다';
    } else if (score >= 45) {
      level = ConditionLevel.fair;
      recommendation = '⚡ 보통 조업일 — 상황 모니터링 후 결정하세요';
    } else if (score >= 25) {
      level = ConditionLevel.poor;
      recommendation = '⚠️ 불량 조업일 — 출항 자제를 권장합니다';
    } else {
      level = ConditionLevel.dangerous;
      recommendation = '🚫 위험 — 출항을 삼가세요';
    }

    return DayAnalysis(
      entry: entry,
      level: level,
      score: score,
      positives: positives,
      warnings: warnings,
      recommendation: recommendation,
    );
  }

  static int _methodBonus(WeatherEntry entry, FishingMethod method) {
    int bonus = 0;
    switch (method) {
      case FishingMethod.trap:
        // 통발: 미풍·안정 기압에서 효과적
        if (entry.windSpeed == WindSpeed.calm) bonus += 5;
        if (entry.pressure == PressureStatus.stable) bonus += 5;
        break;
      case FishingMethod.gillNet:
        // 자망: 남서풍·남풍에서 어군 이동 활발
        if (entry.windDirection == WindDirection.southwest ||
            entry.windDirection == WindDirection.south) { bonus += 8; }
        if (entry.seaTemp == SeaTempStatus.optimal) bonus += 5;
        break;
      case FishingMethod.longLine:
        // 연승: 수온 최적 + 기압 안정에서 최고
        if (entry.seaTemp == SeaTempStatus.optimal) bonus += 8;
        if (entry.pressure == PressureStatus.stable ||
            entry.pressure == PressureStatus.rising) { bonus += 5; }
        break;
    }
    return bonus;
  }

  static String _analyzePressureTrend(List<WeatherEntry> entries) {
    final pastEntries = entries
        .where((e) => e.dayType == DayType.past && e.pressure != null)
        .toList();

    if (pastEntries.isEmpty) return '과거 데이터 없음';

    int fallingCount =
        pastEntries.where((e) => e.pressure == PressureStatus.falling).length;
    int risingCount =
        pastEntries.where((e) => e.pressure == PressureStatus.rising).length;
    int suddenCount =
        pastEntries.where((e) => e.pressure == PressureStatus.sudden).length;

    if (suddenCount > 0) return '⚠️ 최근 기압 급변 감지 — 기상 불안정 상태';
    if (fallingCount >= 2) return '📉 기압 지속 하강 — 저기압 접근 중';
    if (risingCount >= 2) return '📈 기압 꾸준히 상승 — 날씨 개선 중';
    return '➡️ 기압 비교적 안정 유지';
  }

  static String _generateSummary(List<DayAnalysis> analyses,
      FishingMethod method, List<WeatherEntry> bestDays, String trend) {
    final excellentCount =
        analyses.where((a) => a.level == ConditionLevel.excellent).length;
    final goodCount =
        analyses.where((a) => a.level == ConditionLevel.good).length;
    final dangerCount =
        analyses.where((a) => a.level == ConditionLevel.dangerous).length;

    final buf = StringBuffer();
    buf.writeln('${method.emoji} ${method.label} 주간 분석 결과');
    buf.writeln(trend);
    if (excellentCount + goodCount > 0) {
      buf.writeln('✅ 최적·양호 조업일 ${excellentCount + goodCount}일 확인됨');
    }
    if (dangerCount > 0) {
      buf.writeln('🚫 위험 조업일 $dangerCount일 — 출항 자제 요망');
    }
    if (bestDays.isNotEmpty) {
      final labels = bestDays.map((d) => d.dateLabel).join(', ');
      buf.writeln('📅 추천 조업일: $labels');
    }
    return buf.toString().trim();
  }
}
