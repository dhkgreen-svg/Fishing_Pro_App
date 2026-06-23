import 'weather_entry.dart';
import 'fishing_method.dart';

enum ConditionLevel { excellent, good, fair, poor, dangerous }

class DayAnalysis {
  final WeatherEntry entry;
  final ConditionLevel level;
  final int score; // 0~100
  final List<String> positives;
  final List<String> warnings;
  final String recommendation;

  const DayAnalysis({
    required this.entry,
    required this.level,
    required this.score,
    required this.positives,
    required this.warnings,
    required this.recommendation,
  });
}

class AnalysisResult {
  final FishingMethod method;
  final List<DayAnalysis> dayAnalyses;
  final List<WeatherEntry> bestDays;
  final List<WeatherEntry> avoidDays;
  final String overallSummary;
  final String pressureTrend;

  const AnalysisResult({
    required this.method,
    required this.dayAnalyses,
    required this.bestDays,
    required this.avoidDays,
    required this.overallSummary,
    required this.pressureTrend,
  });
}
