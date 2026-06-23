import 'package:flutter/material.dart';
import '../models/analysis_result.dart';
import '../models/fishing_method.dart';
import '../models/weather_entry.dart';
import '../utils/app_theme.dart';
import '../utils/fishing_time_advisor.dart';
import '../utils/gumibo_precision_advisor.dart';

class AnalysisResultScreen extends StatelessWidget {
  final AnalysisResult result;

  const AnalysisResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.deepOcean, AppTheme.oceanBlue, AppTheme.teal],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSummaryCard(),
                      const SizedBox(height: 16),
                      _buildPressureTrendCard(),
                      const SizedBox(height: 16),
                      _buildBestDaysCard(),
                      const SizedBox(height: 16),
                      _buildDailyCalendar(),
                      const SizedBox(height: 16),
                      _buildAvoidDaysCard(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.oceanBlue.withValues(alpha: 0.8),
        border: const Border(
          bottom: BorderSide(color: AppTheme.teal, width: 1),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.teal.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  color: AppTheme.textWhite, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${result.method.emoji} ${result.method.label} 조업 분석 결과',
            style: const TextStyle(
              color: AppTheme.textWhite,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final excellentCount = result.dayAnalyses
        .where((a) => a.level == ConditionLevel.excellent)
        .length;
    final goodCount =
        result.dayAnalyses.where((a) => a.level == ConditionLevel.good).length;
    final fairCount =
        result.dayAnalyses.where((a) => a.level == ConditionLevel.fair).length;
    final poorCount =
        result.dayAnalyses.where((a) => a.level == ConditionLevel.poor).length;
    final dangerCount = result.dayAnalyses
        .where((a) => a.level == ConditionLevel.dangerous)
        .length;

    return _Card(
      title: '📊 주간 종합 요약',
      titleColor: AppTheme.amber,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.overallSummary,
            style: const TextStyle(
              color: AppTheme.textWhite,
              fontSize: 15,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatChip('최적', excellentCount, AppTheme.good),
              _StatChip('양호', goodCount, AppTheme.lightTeal),
              _StatChip('보통', fairCount, AppTheme.warning),
              _StatChip('불량', poorCount, Colors.orange),
              _StatChip('위험', dangerCount, AppTheme.danger),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPressureTrendCard() {
    return _Card(
      title: '📉 과거 3일 기압 흐름',
      titleColor: AppTheme.lightTeal,
      child: Text(
        result.pressureTrend,
        style: const TextStyle(
          color: AppTheme.textWhite,
          fontSize: 16,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildBestDaysCard() {
    if (result.bestDays.isEmpty) {
      return _Card(
        title: '✅ 추천 조업일',
        titleColor: AppTheme.good,
        child: const Text(
          '이번 주 추천 조업일이 없습니다.\n날씨 조건 개선 후 재분석해 주세요.',
          style: TextStyle(color: AppTheme.textLight, fontSize: 15),
        ),
      );
    }

    return _Card(
      title: '✅ 추천 조업일 (${result.bestDays.length}일)',
      titleColor: AppTheme.good,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: result.bestDays.map((entry) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.good, Color(0xFF276749)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.good.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  entry.dateLabel,
                  style: const TextStyle(
                    color: AppTheme.textWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${entry.date.month}/${entry.date.day}(${entry.weekdayLabel})',
                  style: const TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDailyCalendar() {
    return _Card(
      title: '📅 일별 조업 조건',
      titleColor: AppTheme.amber,
      child: Column(
        children: result.dayAnalyses
            .map((analysis) => _DayAnalysisRow(
                  analysis: analysis,
                  method: result.method,
                ))
            .toList(),
      ),
    );
  }

  Widget _buildAvoidDaysCard() {
    if (result.avoidDays.isEmpty) return const SizedBox.shrink();

    return _Card(
      title: '🚫 출항 자제 권고일 (${result.avoidDays.length}일)',
      titleColor: AppTheme.danger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: result.avoidDays.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppTheme.danger, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${entry.dateLabel}  ${entry.date.month}/${entry.date.day}(${entry.weekdayLabel})',
                  style: const TextStyle(
                    color: AppTheme.textWhite,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Color titleColor;
  final Widget child;

  const _Card({
    required this.title,
    required this.titleColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.oceanBlue.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: titleColor.withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: titleColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatChip(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppTheme.textLight, fontSize: 12)),
      ],
    );
  }
}

class _DayAnalysisRow extends StatelessWidget {
  final DayAnalysis analysis;
  final FishingMethod method;

  const _DayAnalysisRow({
    required this.analysis,
    required this.method,
  });

  Color get _levelColor {
    switch (analysis.level) {
      case ConditionLevel.excellent:
        return AppTheme.good;
      case ConditionLevel.good:
        return AppTheme.lightTeal;
      case ConditionLevel.fair:
        return AppTheme.warning;
      case ConditionLevel.poor:
        return Colors.orange;
      case ConditionLevel.dangerous:
        return AppTheme.danger;
    }
  }

  String get _levelEmoji {
    switch (analysis.level) {
      case ConditionLevel.excellent:
        return '🌟';
      case ConditionLevel.good:
        return '✅';
      case ConditionLevel.fair:
        return '⚡';
      case ConditionLevel.poor:
        return '⚠️';
      case ConditionLevel.dangerous:
        return '🚫';
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = analysis.entry;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _levelColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _levelColor.withValues(alpha: 0.4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(_levelEmoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                '${entry.dateLabel}  ${entry.date.month}/${entry.date.day}(${entry.weekdayLabel})',
                style: const TextStyle(
                  color: AppTheme.textWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _levelColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${analysis.score}점',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            analysis.recommendation,
            style: TextStyle(
              color: _levelColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (analysis.positives.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...analysis.positives.map((p) => Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      const Text('  ✔ ',
                          style: TextStyle(
                              color: AppTheme.good, fontSize: 12)),
                      Expanded(
                        child: Text(p,
                            style: const TextStyle(
                                color: AppTheme.textLight, fontSize: 12)),
                      ),
                    ],
                  ),
                )),
          ],
          if (analysis.warnings.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...analysis.warnings.map((w) => Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    children: [
                      const Text('  ▲ ',
                          style: TextStyle(
                              color: AppTheme.warning, fontSize: 12)),
                      Expanded(
                        child: Text(w,
                            style: const TextStyle(
                                color: AppTheme.warning, fontSize: 12)),
                      ),
                    ],
                  ),
                )),
          ],
          // ── ⏰ 당일 추천 조업 시간대 ──
          const SizedBox(height: 10),
          _TimeAdviceBox(analysis: analysis, method: method),
          // ── 🎯 구미보 정밀 공략 (추가) ──
          const SizedBox(height: 10),
          _GumiboPrecisionBox(entry: analysis.entry, method: method),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════
// ⏰ 당일 추천 조업 시간대 박스
// ════════════════════════════════════════════════════
class _TimeAdviceBox extends StatelessWidget {
  final DayAnalysis analysis;
  final FishingMethod method;

  const _TimeAdviceBox({required this.analysis, required this.method});

  @override
  Widget build(BuildContext context) {
    final advice = FishingTimeAdvisor.build(analysis, method);
    final isBanned = advice.slots.every((s) => s.grade == TimeSlotGrade.banned);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDE7), // 연한 노란색 배경
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isBanned
              ? const Color(0xFFE53E3E)
              : const Color(0xFFF6AD55),
          width: 1.2,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 헤더 ──
          Row(
            children: [
              const Text('⏰', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                '당일 추천 조업 시간대',
                style: TextStyle(
                  color: isBanned
                      ? const Color(0xFFE53E3E)
                      : const Color(0xFF744210),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '일출 ${FishingTimeAdvisor.sunrise}  일몰 ${FishingTimeAdvisor.sunset}',
                style: const TextStyle(
                  color: Color(0xFF975A16),
                  fontSize: 10,
                ),
              ),
            ],
          ),

          // ── 특수 조건 메시지 (있을 때만) ──
          if (advice.specialMessage != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFED8936).withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: const Color(0xFFED8936).withValues(alpha: 0.5)),
              ),
              child: Text(
                advice.specialMessage!,
                style: const TextStyle(
                  color: Color(0xFF744210),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
            ),
          ],

          const SizedBox(height: 8),

          // ── 시간대 슬롯 목록 ──
          ...advice.slots.map((slot) => _TimeSlotRow(slot: slot)),

          const SizedBox(height: 8),

          // ── 날씨별 메시지 (있을 때만) ──
          if (advice.weatherMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF2B6CB0).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: const Color(0xFF2B6CB0).withValues(alpha: 0.3)),
              ),
              child: Text(
                advice.weatherMessage!,
                style: const TextStyle(
                  color: Color(0xFF2C5282),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),

          const SizedBox(height: 8),

          // ── 어법별 실전 타이밍 ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF276749).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: const Color(0xFF276749).withValues(alpha: 0.4)),
            ),
            child: Text(
              advice.methodTiming,
              style: const TextStyle(
                color: Color(0xFF22543D),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════
// 🎯 구미보 정밀 공략 박스
// ════════════════════════════════════════════════════
class _GumiboPrecisionBox extends StatelessWidget {
  final WeatherEntry entry;
  final FishingMethod method;

  const _GumiboPrecisionBox({
    required this.entry,
    required this.method,
  });

  @override
  Widget build(BuildContext context) {
    final r = GumiboPrecisionAdvisor.analyze(entry, method);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9), // 연한 초록 배경
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFF388E3C).withValues(alpha: 0.55),
          width: 1.2,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 헤더 ──
          Row(
            children: const [
              Text('🎯', style: TextStyle(fontSize: 14)),
              SizedBox(width: 6),
              Text(
                '구미보 정밀 공략',
                style: TextStyle(
                  color: Color(0xFF1B5E20),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── 달 영향 ──
          _PrecisionRow(
            icon: '🌙',
            label: '달 영향',
            content: r.moonEffect,
            bgColor: const Color(0xFFEDE7F6),
            borderColor: const Color(0xFF7B1FA2),
            textColor: const Color(0xFF4A148C),
          ),
          const SizedBox(height: 6),

          // ── 추천 수심 ──
          _PrecisionRow(
            icon: '📏',
            label: '추천 수심',
            content: r.depthRecommend,
            bgColor: const Color(0xFFE3F2FD),
            borderColor: const Color(0xFF1565C0),
            textColor: const Color(0xFF0D47A1),
          ),
          const SizedBox(height: 6),

          // ── 황금 포인트 ──
          _PrecisionRow(
            icon: '📍',
            label: '황금 포인트',
            content: r.goldenPoint,
            bgColor: const Color(0xFFFFF8E1),
            borderColor: const Color(0xFFF57F17),
            textColor: const Color(0xFF7B4F00),
          ),

          // ── 특수 조건 (해당시만 표시) ──
          if (r.specialSynergy != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFFF6F00).withValues(alpha: 0.15),
                    const Color(0xFFFF8F00).withValues(alpha: 0.10),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFFF6F00).withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('💡', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      r.specialSynergy!,
                      style: const TextStyle(
                        color: Color(0xFF7B3B00),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── 정밀 공략 항목 1행 ──
class _PrecisionRow extends StatelessWidget {
  final String icon;
  final String label;
  final String content;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  const _PrecisionRow({
    required this.icon,
    required this.label,
    required this.content,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: borderColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  content,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── 시간대 행 1줄 ──
class _TimeSlotRow extends StatelessWidget {
  final TimeSlot slot;
  const _TimeSlotRow({required this.slot});

  Color get _bgColor {
    switch (slot.grade) {
      case TimeSlotGrade.superGolden:
        return const Color(0xFFFFD700).withValues(alpha: 0.25);
      case TimeSlotGrade.golden:
        return const Color(0xFFF6AD55).withValues(alpha: 0.2);
      case TimeSlotGrade.good:
        return const Color(0xFF38A169).withValues(alpha: 0.12);
      case TimeSlotGrade.normal:
        return const Color(0xFF3182CE).withValues(alpha: 0.1);
      case TimeSlotGrade.avoid:
        return const Color(0xFF718096).withValues(alpha: 0.1);
      case TimeSlotGrade.banned:
        return const Color(0xFFE53E3E).withValues(alpha: 0.1);
    }
  }

  Color get _textColor {
    switch (slot.grade) {
      case TimeSlotGrade.superGolden:
        return const Color(0xFF744210);
      case TimeSlotGrade.golden:
        return const Color(0xFF975A16);
      case TimeSlotGrade.good:
        return const Color(0xFF22543D);
      case TimeSlotGrade.normal:
        return const Color(0xFF2C5282);
      case TimeSlotGrade.avoid:
        return const Color(0xFF4A5568);
      case TimeSlotGrade.banned:
        return const Color(0xFF9B2C2C);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Text(
            slot.gradeLabel,
            style: TextStyle(
              color: _textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            slot.timeRange,
            style: TextStyle(
              color: _textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
