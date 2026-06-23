import 'package:flutter/material.dart';
import '../models/weather_entry.dart';
import '../utils/app_theme.dart';
import '../utils/weather_text_parser.dart';

class WeatherTextInput extends StatefulWidget {
  final List<WeatherEntry> entries;
  final VoidCallback onParsed; // 파싱 후 부모에게 setState 요청

  const WeatherTextInput({
    super.key,
    required this.entries,
    required this.onParsed,
  });

  @override
  State<WeatherTextInput> createState() => _WeatherTextInputState();
}

class _WeatherTextInputState extends State<WeatherTextInput> {
  final TextEditingController _ctrl = TextEditingController();
  bool _isExpanded = true; // 섹션 펼침/접힘

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _runParse() {
    final text = _ctrl.text;
    if (text.trim().isEmpty) {
      _showSnack(
        '텍스트를 먼저 입력해 주세요.',
        AppTheme.warning,
        Icons.info_outline,
      );
      return;
    }

    final changed = WeatherTextParser.parse(text, widget.entries);

    widget.onParsed(); // 부모 setState 호출 → 테이블 갱신

    if (changed == 0) {
      _showSnack(
        '인식된 날씨 키워드가 없습니다.\n기상청 예보 텍스트를 붙여넣어 주세요.',
        AppTheme.warning,
        Icons.search_off_rounded,
      );
    } else {
      _showSnack(
        '예보 7일치가 정확히 분석되었습니다.\n확인 후 틀린 부분만 수정해주세요.',
        AppTheme.good,
        Icons.check_circle_outline_rounded,
        duration: const Duration(seconds: 4),
      );
    }
  }

  void _showSnack(
    String message,
    Color color,
    IconData icon, {
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 15, height: 1.4),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: duration,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.teal.withValues(alpha: 0.25),
            AppTheme.oceanBlue.withValues(alpha: 0.6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTeal.withValues(alpha: 0.45),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.teal.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── 헤더 (탭으로 펼침/접힘) ──
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: AppTheme.teal.withValues(alpha: 0.35),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(15),
                  topRight: const Radius.circular(15),
                  bottomLeft: _isExpanded ? Radius.zero : const Radius.circular(15),
                  bottomRight: _isExpanded ? Radius.zero : const Radius.circular(15),
                ),
              ),
              child: Row(
                children: [
                  const Text('📋', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      '날씨 예보 텍스트 자동 분석',
                      style: TextStyle(
                        color: AppTheme.textWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // 배지
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.amber.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.amber.withValues(alpha: 0.6),
                        width: 1,
                      ),
                    ),
                    child: const Text(
                      '예보 자동채움',
                      style: TextStyle(
                        color: AppTheme.amber,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _isExpanded ? 0 : -0.5,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: AppTheme.lightTeal,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── 접힌 상태면 내용 숨김 ──
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _isExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: _buildBody(),
            secondChild: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── 안내 문구 ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.deepOcean.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTheme.lightTeal.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    '구글/네이버 날씨를 여기에 붙여넣으세요\n예보 7일치가 자동으로 채워집니다',
                    style: TextStyle(
                      color: AppTheme.lightTeal,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // ── 텍스트 입력창 ──
          Container(
            decoration: BoxDecoration(
              color: AppTheme.deepOcean.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.teal.withValues(alpha: 0.5),
                width: 1.2,
              ),
            ),
            child: TextField(
              controller: _ctrl,
              maxLines: 5,
              minLines: 5,
              style: const TextStyle(
                color: AppTheme.textWhite,
                fontSize: 15,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText:
                    '예) 내일 남서풍 5m/s, 흐리다가 오후부터 비\n'
                    '모레 맑음 서풍 3m/s\n'
                    '목요일 강풍 주의보, 파고 2m...',
                hintStyle: TextStyle(
                  color: AppTheme.textGray.withValues(alpha: 0.7),
                  fontSize: 13,
                  height: 1.5,
                ),
                contentPadding: const EdgeInsets.all(12),
                border: InputBorder.none,
                // 우측 상단 지우기 버튼
                suffixIcon: _ctrl.text.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(right: 4, top: 4),
                        child: IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: AppTheme.textGray,
                            size: 20,
                          ),
                          onPressed: () {
                            _ctrl.clear();
                            setState(() {});
                          },
                        ),
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}), // 지우기 버튼 표시/숨김 갱신
            ),
          ),
          const SizedBox(height: 10),

          // ── 자동 채우기 버튼 ──
          GestureDetector(
            onTap: _runParse,
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0E7490), Color(0xFF0891B2)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.teal.withValues(alpha: 0.45),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome_rounded,
                      color: AppTheme.textWhite, size: 20),
                  SizedBox(width: 8),
                  Text(
                    '텍스트 분석해서 자동 채우기',
                    style: TextStyle(
                      color: AppTheme.textWhite,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── 인식 가능 키워드 힌트 ──
          const SizedBox(height: 10),
          _buildKeywordHints(),
        ],
      ),
    );
  }

  Widget _buildKeywordHints() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: _kHints.map((h) => _HintChip(label: h.$1, color: h.$2)).toList(),
    );
  }

  static const List<(String, Color)> _kHints = [
    // 날씨
    ('☀️ 맑음·화창', AppTheme.warning),
    ('⛅ 흐림·구름많음', AppTheme.textGray),
    ('🌧️ 비·강수·소나기', AppTheme.info),
    ('⛈️ 뇌우·천둥·번개', AppTheme.danger),
    // 풍향
    ('← 서풍·서쪽', AppTheme.lightTeal),
    ('↙ 남서풍·남서', AppTheme.lightTeal),
    ('↓ 남풍·남쪽', AppTheme.lightTeal),
    ('→ 동풍·북동', AppTheme.lightTeal),
    ('↑ 북풍·북쪽', AppTheme.lightTeal),
    // 풍속
    ('🟢 잔잔·미풍·1~3m/s', AppTheme.good),
    ('🟡 보통·적당·4~7m/s', AppTheme.warning),
    ('🔴 강풍·풍랑·8m/s↑', AppTheme.danger),
  ];
}

class _HintChip extends StatelessWidget {
  final String label;
  final Color color;

  const _HintChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color.withValues(alpha: 0.9),
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
