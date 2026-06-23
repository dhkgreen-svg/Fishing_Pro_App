import '../models/weather_entry.dart';
import '../models/fishing_method.dart';

// ════════════════════════════════════════════════════
// 🎯 구미보 정밀 공략 분석 결과 데이터 클래스
// ════════════════════════════════════════════════════
class GumiboPrecisionResult {
  final String moonEffect;          // 🌙 달 영향
  final String depthRecommend;      // 📏 추천 수심
  final String goldenPoint;         // 📍 황금 포인트
  final String? specialSynergy;     // 💡 특수 조건 (해당시만)

  const GumiboPrecisionResult({
    required this.moonEffect,
    required this.depthRecommend,
    required this.goldenPoint,
    this.specialSynergy,
  });
}

// ════════════════════════════════════════════════════
// 🎯 구미보 정밀 공략 분석 엔진
// ════════════════════════════════════════════════════
class GumiboPrecisionAdvisor {
  /// 핵심 공개 API: WeatherEntry + FishingMethod → GumiboPrecisionResult
  static GumiboPrecisionResult analyze(
      WeatherEntry entry, FishingMethod method) {
    final moonEffect = _analyzeMoon(entry.moonPhase, method);
    final depthRecommend = _analyzeDepth(entry.pressure, entry.seaTemp);
    final goldenPoint = _analyzeReservoir(entry.reservoirLevel, method);
    final specialSynergy = _analyzeWindSynergy(
        entry.windDirection, entry.reservoirLevel);

    return GumiboPrecisionResult(
      moonEffect: moonEffect,
      depthRecommend: depthRecommend,
      goldenPoint: goldenPoint,
      specialSynergy: specialSynergy,
    );
  }

  // ────────────────────────────────────────────────
  // 🌙 달빛별 야간 보정 분석
  // ────────────────────────────────────────────────
  static String _analyzeMoon(MoonPhase? moon, FishingMethod method) {
    if (moon == null) return '달빛 정보 없음 — 입력 후 분석 가능';

    switch (moon) {
      case MoonPhase.full:
        switch (method) {
          case FishingMethod.gillNet:
            return '${moon.emoji} 보름달: 야간 자망 비효율 (-30점), '
                '수심 3m+ 깊은 곳 공략 — 빛 회피 어군은 심층으로 이동';
          case FishingMethod.trap:
          case FishingMethod.longLine:
            return '${moon.emoji} 보름달: 통발/연승 야간 효율 소폭 상승 (+10점), '
                '수심 3m+ 깊은 곳 공략';
        }

      case MoonPhase.dark:
        switch (method) {
          case FishingMethod.gillNet:
            return '${moon.emoji} 그믐달: 야간 자망 최적! (+25점) '
                '연안 1~2m 얕은 곳까지 적극 공략 — 어군 표층 활성 극대화';
          case FishingMethod.trap:
            return '${moon.emoji} 그믐달: 야간 통발 유리 (+15점) '
                '연안 얕은 수심까지 확장 가능';
          case FishingMethod.longLine:
            return '${moon.emoji} 그믐달: 야간 자망 최적! 야간 통발도 유리 '
                '— 연안 1~2m 얕은 곳까지 적극 공략';
        }

      case MoonPhase.half:
        return '${moon.emoji} 반달: 야간 영향 중립 (±0점) '
            '— 매직아워(새벽·저녁) 전후 시간대에 집중';
    }
  }

  // ────────────────────────────────────────────────
  // 📏 수심층 추천 (기압 + 수온 로직)
  // ────────────────────────────────────────────────
  static String _analyzeDepth(
      PressureStatus? pressure, SeaTempStatus? seaTemp) {
    if (pressure == null) return '기압 정보 없음 — 입력 후 분석 가능';

    switch (pressure) {
      case PressureStatus.stable:
        final tempOk = seaTemp == SeaTempStatus.optimal;
        if (tempOk) {
          return '📏 추천 수심: 중층 (수면에서 50~70%)\n'
              '정상 유영층에서 안정적 먹이 활동 — 중층 집중 공략';
        }
        return '📏 추천 수심: 중층 (수면에서 50~70%)\n'
            '기압 안정, 정상 유영층 유지 — 수온 조건 확인 권장';

      case PressureStatus.rising:
        return '📏 추천 수심: 중층~하층 (수면에서 50~80%)\n'
            '기압 상승 시 부레 수축으로 하강 경향 — 채비를 0.5~1m 아래로 조정';

      case PressureStatus.falling:
        return '📏 추천 수심: 상층~중층 (수면에서 20~50%)\n'
            '기압 하강 → 부레 팽창으로 위로 떠오름 — 채비를 1~2m 위로 조정';

      case PressureStatus.sudden:
        return '📏 추천 수심: 바닥층 (수면에서 80~100%)\n'
            '기압 급변 스트레스로 바닥 은신 — 조업 효율 제한적, 바닥 집중';
    }
  }

  // ────────────────────────────────────────────────
  // 📍 구미보 수위별 전략
  // ────────────────────────────────────────────────
  static String _analyzeReservoir(
      ReservoirLevel? level, FishingMethod method) {
    if (level == null) return '보수위 정보 없음 — 입력 후 포인트 안내 가능';

    switch (level) {
      case ReservoirLevel.stable:
        switch (method) {
          case FishingMethod.trap:
            return '📍 황금 포인트: 연안 수초 경계선 / 교각 주변\n'
                '수위 안정 — 통발 연안 구조물 근처 정상 운영';
          case FishingMethod.gillNet:
            return '📍 황금 포인트: 본류-연안 경계부 / 수심 변화 지점\n'
                '수위 안정 — 자망 정상 구도 운영';
          case FishingMethod.longLine:
            return '📍 황금 포인트: 본류 중심부 / 수심 2~4m 구간\n'
                '수위 안정 — 연승 정상 포인트 집중';
        }

      case ReservoirLevel.releasing:
        switch (method) {
          case FishingMethod.trap:
            return '📍 황금 포인트: 수문 하류 50~200m 와류 지점\n'
                '⚠️ 본류대 조업 금지 (어구 유실 위험) — 연안 가장자리 와류에 통발 집중';
          case FishingMethod.gillNet:
            return '📍 황금 포인트: 수문 하류 100~200m 연안 가장자리\n'
                '⚠️ 본류대 조업 금지 — 연안 저속 구간에 자망 설치';
          case FishingMethod.longLine:
            return '📍 황금 포인트: 지류-본류 합류부 / 와류 경계\n'
                '⚠️ 본류대 조업 금지 — 합류부 수류 완화 구간에 연승';
        }

      case ReservoirLevel.low:
        switch (method) {
          case FishingMethod.trap:
            return '📍 황금 포인트: 본류 깊은 수심 집결 지점\n'
                '어군 고밀도 집결 — 통발 본류 중심부 집중 운영 (대박 기회!)';
          case FishingMethod.gillNet:
            return '📍 황금 포인트: 본류-연안 경계 (수심 편차 최대 지점)\n'
                '어군 이동 경로 집중 — 자망 본류-연안 경계선 포진';
          case FishingMethod.longLine:
            return '📍 황금 포인트: 본류 중심부 깊은 수심\n'
                '어군 집결 고밀도 — 연승 본류 중심부 집중 (고효율 기회)';
        }

      case ReservoirLevel.full:
        switch (method) {
          case FishingMethod.trap:
            return '📍 황금 포인트: 수몰 수초지대 / 연안 수초 경계선\n'
                '만수위 — 통발 수초 경계선 및 수몰 구조물 주변';
          case FishingMethod.gillNet:
            return '📍 황금 포인트: 연안 분산 이동 경로\n'
                '만수위 — 자망 연안 이동 경로 다수 설치';
          case FishingMethod.longLine:
            return '📍 황금 포인트: 수몰 구조물 주변 / 수초 경계\n'
                '만수위 — 연승 수몰 지형 활용 다점 포인트';
        }
    }
  }

  // ────────────────────────────────────────────────
  // 💡 바람 + 유속 시너지 (구미보 남북 흐름 기준)
  // 남풍/남서풍 + 방류중 조합에만 특수효과 발생
  // ────────────────────────────────────────────────
  static String? _analyzeWindSynergy(
      WindDirection? wind, ReservoirLevel? level) {
    if (wind == null || level == null) return null;

    // 방류중 + 남풍/남서풍 → 물흐름(북향) vs 바람(남→북) 반대 교란
    final isSouthWind = wind == WindDirection.south ||
        wind == WindDirection.southwest;
    final isReleasing = level == ReservoirLevel.releasing;

    if (isSouthWind && isReleasing) {
      return '🌊 물흐름 vs 바람 반대! 수면교란으로 용존산소 급증\n'
          '💡 초대박 조건! 표층~중층 활성도 폭발적 상승 (+15점 추가)';
    }

    return null; // 해당 없으면 표시 안 함
  }
}
