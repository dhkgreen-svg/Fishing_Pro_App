import 'package:flutter/material.dart';
import '../models/weather_entry.dart';
import '../utils/app_theme.dart';
import '../utils/lunar_calendar.dart';
import 'bottom_sheet_picker.dart';

// ── StatefulWidget으로 변경 ──
// StatelessWidget에서는 entry 값 변경 후 setState 불가 → 셀이 갱신 안 됨
class WeatherTable extends StatefulWidget {
  final List<WeatherEntry> entries;
  final VoidCallback onChanged;

  const WeatherTable({
    super.key,
    required this.entries,
    required this.onChanged,
  });

  @override
  State<WeatherTable> createState() => _WeatherTableState();
}

class _WeatherTableState extends State<WeatherTable> {
  // ── 값 변경: setState + 부모 콜백 동시 호출 ──
  void _update(VoidCallback mutate) {
    setState(mutate);      // 테이블 셀 즉시 갱신
    widget.onChanged();    // 카운터·저장 등 부모 처리
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.oceanBlue.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTeal.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            _buildHeader(),
            ...widget.entries.asMap().entries.map(
                  (e) => _buildRow(context, e.value, e.key),
                ),
          ],
        ),
      ),
    );
  }

  // ── 헤더 (달빛/보수위 2열 추가) ──
  Widget _buildHeader() {
    const headers = ['날짜', '기압', '수온', '풍향', '풍속', '날씨', '달빛', '보수위'];
    const flex = [3, 2, 2, 2, 2, 2, 2, 2];
    return Container(
      color: AppTheme.teal,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: List.generate(headers.length, (i) {
          return Expanded(
            flex: flex[i],
            child: Text(
              headers[i],
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textWhite,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── 행 (기존 디자인 그대로) ──
  Widget _buildRow(BuildContext context, WeatherEntry entry, int index) {
    final isToday = entry.dayType == DayType.today;
    Color rowBg;
    Color borderColor;

    switch (entry.dayType) {
      case DayType.past:
        rowBg = index.isEven ? AppTheme.pastBg : AppTheme.pastBgLight;
        borderColor = AppTheme.textGray.withValues(alpha: 0.3);
        break;
      case DayType.today:
        rowBg = AppTheme.todayBg;
        borderColor = AppTheme.amber;
        break;
      case DayType.forecast:
        rowBg = index.isEven ? AppTheme.forecastBg : AppTheme.forecastBg2;
        borderColor = AppTheme.lightTeal.withValues(alpha: 0.3);
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: rowBg,
        border: Border(
          top: BorderSide(color: borderColor, width: isToday ? 2 : 0.5),
          bottom: BorderSide(color: borderColor, width: isToday ? 2 : 0.5),
          left: isToday
              ? BorderSide(color: AppTheme.amber, width: 4)
              : BorderSide.none,
        ),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: _buildDateCell(entry, isToday)),
          Expanded(
            flex: 2,
            child: _buildPickerCell(
              context: context,
              entry: entry,
              field: 'pressure',
              emoji: entry.pressure?.emoji,
              displayText: entry.pressure?.label,
            ),
          ),
          Expanded(
            flex: 2,
            child: _buildPickerCell(
              context: context,
              entry: entry,
              field: 'seaTemp',
              emoji: entry.seaTemp?.emoji,
              displayText: entry.seaTemp?.label,
            ),
          ),
          Expanded(
            flex: 2,
            child: _buildPickerCell(
              context: context,
              entry: entry,
              field: 'windDirection',
              emoji: entry.windDirection?.arrow,
              displayText: entry.windDirection?.label,
              isArrow: true,
            ),
          ),
          Expanded(
            flex: 2,
            child: _buildPickerCell(
              context: context,
              entry: entry,
              field: 'windSpeed',
              emoji: entry.windSpeed?.emoji,
              displayText: entry.windSpeed?.label,
            ),
          ),
          Expanded(
            flex: 2,
            child: _buildPickerCell(
              context: context,
              entry: entry,
              field: 'weather',
              emoji: entry.weather?.emoji,
              displayText: entry.weather?.label,
            ),
          ),
          // ── 달빛 열 (음력 자동 계산) ──
          Expanded(
            flex: 2,
            child: _buildMoonCell(context, entry),
          ),
          // ── 보수위 열 (추가) ──
          Expanded(
            flex: 2,
            child: _buildPickerCell(
              context: context,
              entry: entry,
              field: 'reservoirLevel',
              emoji: entry.reservoirLevel?.emoji,
              displayText: entry.reservoirLevel?.label,
            ),
          ),
        ],
      ),
    );
  }

  // ── 날짜 셀 (기존 디자인 그대로) ──
  Widget _buildDateCell(WeatherEntry entry, bool isToday) {
    Color badgeColor;
    Color badgeText;
    String badgeLabel;
    Color textColor;

    switch (entry.dayType) {
      case DayType.past:
        badgeColor = AppTheme.textGray;
        badgeText = AppTheme.textWhite;
        badgeLabel = '실제';
        textColor = AppTheme.textLight;
        break;
      case DayType.today:
        badgeColor = AppTheme.amber;
        badgeText = AppTheme.textDark;
        badgeLabel = '현재';
        textColor = AppTheme.textDark;
        break;
      case DayType.forecast:
        badgeColor = AppTheme.lightTeal;
        badgeText = AppTheme.textDark;
        badgeLabel = '예보';
        textColor = AppTheme.textDark;
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badgeLabel,
              style: TextStyle(
                color: badgeText,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${entry.date.month}/${entry.date.day}',
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '(${entry.weekdayLabel}) ${entry.dateLabel}',
            style: TextStyle(
              color: textColor.withValues(alpha: 0.8),
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── 달빛 셀: 음력 자동 계산 + 수동 변경 가능 ──
  Widget _buildMoonCell(BuildContext context, WeatherEntry entry) {
    final lunarDay = LunarCalendar.getLunarDay(entry.date);
    final autoPhase = LunarCalendar.getMoonPhase(lunarDay);
    // 사용자가 수동으로 변경했는지 여부
    final isManual = entry.moonPhase != null && entry.moonPhase != autoPhase;
    final phase = entry.moonPhase ?? autoPhase;

    final isToday = entry.dayType == DayType.today;
    final Color textColor = isToday
        ? AppTheme.textDark
        : (entry.dayType == DayType.past
            ? AppTheme.textLight
            : AppTheme.textDark);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        splashColor: AppTheme.amber.withValues(alpha: 0.3),
        highlightColor: AppTheme.amber.withValues(alpha: 0.15),
        onTap: () => _showPicker(context, entry, 'moonPhase'),
        child: Container(
          height: 60,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isManual
                ? AppTheme.amber.withValues(alpha: 0.12)
                : Colors.purple.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isManual
                  ? AppTheme.amber                              // 수동: 주황
                  : Colors.purple.withValues(alpha: 0.5),     // 자동: 보라
              width: isManual ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                phase.emoji,
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                phase.label,
                style: TextStyle(
                  color: textColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
              // 음력 일 + 자동/수동 배지
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                decoration: BoxDecoration(
                  color: isManual
                      ? AppTheme.amber.withValues(alpha: 0.25)
                      : Colors.purple.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isManual ? '수동' : '음 $lunarDay일',
                  style: TextStyle(
                    color: isManual
                        ? AppTheme.amberDark
                        : Colors.purple.shade700,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── 입력 셀: InkWell로 터치 피드백 보장, 선택값 주황 테두리 ──
  Widget _buildPickerCell({
    required BuildContext context,
    required WeatherEntry entry,
    required String field,
    required String? emoji,       // 이모지 or 화살표 문자
    required String? displayText, // 셀에 표시할 텍스트
    bool isArrow = false,
  }) {
    final hasValue = displayText != null;
    final isToday = entry.dayType == DayType.today;
    final Color textColor = isToday
        ? AppTheme.textDark
        : (entry.dayType == DayType.past
            ? AppTheme.textLight
            : AppTheme.textDark);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        splashColor: AppTheme.amber.withValues(alpha: 0.3),
        highlightColor: AppTheme.amber.withValues(alpha: 0.15),
        onTap: () => _showPicker(context, entry, field),
        child: Container(
          height: 60,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            // 값이 있으면 주황 테두리, 없으면 점선 스타일 유지
            color: hasValue
                ? (isToday
                    ? AppTheme.lightTeal.withValues(alpha: 0.15)
                    : Colors.white.withValues(alpha: 0.1))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: hasValue
                ? Border.all(color: AppTheme.amber, width: 1.5)
                : Border.all(
                    color: AppTheme.amber.withValues(alpha: 0.5),
                    width: 1,
                    strokeAlign: BorderSide.strokeAlignInside,
                  ),
          ),
          child: hasValue
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 이모지 or 화살표
                    if (emoji != null)
                      Text(
                        emoji,
                        style: TextStyle(
                          color: isArrow ? textColor : null,
                          fontSize: isArrow ? 18 : 16,
                          fontWeight: isArrow ? FontWeight.bold : FontWeight.normal,
                        ),
                      )
                    else
                      const SizedBox(height: 2),
                    // 라벨
                    Text(
                      displayText,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.touch_app_rounded,
                        color: AppTheme.amber.withValues(alpha: 0.55),
                        size: 18,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '탭',
                        style: TextStyle(
                          color: AppTheme.amber.withValues(alpha: 0.6),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // ── Bottom Sheet 팝업 (기존 BottomSheetPicker 그대로 사용) ──
  void _showPicker(BuildContext context, WeatherEntry entry, String field) {
    switch (field) {
      case 'pressure':
        BottomSheetPicker.showEnum<PressureStatus>(
          context: context,
          title: '기압상태 선택',
          values: PressureStatus.values,
          current: entry.pressure,
          labelOf: (v) => '${v.emoji}  ${v.label}',
          onSelected: (v) => _update(() => entry.pressure = v),
        );
        break;

      case 'seaTemp':
        BottomSheetPicker.showEnum<SeaTempStatus>(
          context: context,
          title: '수온조건 선택',
          values: SeaTempStatus.values,
          current: entry.seaTemp,
          labelOf: (v) => '${v.emoji}  ${v.label}',
          onSelected: (v) => _update(() => entry.seaTemp = v),
        );
        break;

      case 'windDirection':
        BottomSheetPicker.showEnum<WindDirection>(
          context: context,
          title: '풍향 선택',
          values: WindDirection.values,
          current: entry.windDirection,
          labelOf: (v) => '${v.arrow}  ${v.label}',
          onSelected: (v) => _update(() => entry.windDirection = v),
        );
        break;

      case 'windSpeed':
        BottomSheetPicker.showEnum<WindSpeed>(
          context: context,
          title: '풍속 선택',
          values: WindSpeed.values,
          current: entry.windSpeed,
          labelOf: (v) => '${v.emoji}  ${v.label}',
          onSelected: (v) => _update(() => entry.windSpeed = v),
        );
        break;

      case 'weather':
        BottomSheetPicker.showEnum<WeatherCondition>(
          context: context,
          title: '날씨 선택',
          values: WeatherCondition.values,
          current: entry.weather,
          labelOf: (v) => '${v.emoji}  ${v.label}',
          onSelected: (v) => _update(() => entry.weather = v),
        );
        break;

      // ── 달빛: 음력 자동값 표시, 수동 변경 가능 ──
      case 'moonPhase':
        final autoPhase = LunarCalendar.getMoonPhaseFromDate(entry.date);
        final lunarDay = LunarCalendar.getLunarDay(entry.date);
        BottomSheetPicker.showEnum<MoonPhase>(
          context: context,
          title: '달빛 선택  (음 $lunarDay일 · 자동: ${autoPhase.emoji}${autoPhase.label})',
          values: MoonPhase.values,
          current: entry.moonPhase ?? autoPhase,
          labelOf: (v) {
            final isAuto = v == autoPhase;
            return '${v.emoji}  ${v.label}${isAuto ? '  ← 음력 자동' : ''}';
          },
          onSelected: (v) => _update(() => entry.moonPhase = v),
        );
        break;

      // ── 보수위 (추가) ──
      case 'reservoirLevel':
        BottomSheetPicker.showEnum<ReservoirLevel>(
          context: context,
          title: '보수위 선택',
          values: ReservoirLevel.values,
          current: entry.reservoirLevel,
          labelOf: (v) => '${v.emoji}  ${v.label}',
          onSelected: (v) => _update(() => entry.reservoirLevel = v),
        );
        break;
    }
  }
}
