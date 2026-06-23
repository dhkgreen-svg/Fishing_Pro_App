import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/weather_entry.dart';
import '../models/fishing_method.dart';
import '../utils/app_theme.dart';
import '../utils/analysis_engine.dart';
import '../utils/lunar_calendar.dart';
import '../widgets/fishing_method_selector.dart';
import '../widgets/weather_table.dart';
import '../widgets/weather_text_input.dart';
import 'analysis_result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FishingMethod? _selectedMethod;
  late List<WeatherEntry> _entries;
  int _filledCount = 0;

  @override
  void initState() {
    super.initState();
    _entries = _generateEntries();
    _loadSaved();
  }

  List<WeatherEntry> _generateEntries() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entries = <WeatherEntry>[];

    for (int i = -3; i <= 7; i++) {
      final date = today.add(Duration(days: i));
      DayType type;
      if (i < 0) {
        type = DayType.past;
      } else if (i == 0) {
        type = DayType.today;
      } else {
        type = DayType.forecast;
      }
      // 🌙 음력 계산으로 달빛 자동 설정
      final autoMoon = LunarCalendar.getMoonPhaseFromDate(date);
      entries.add(WeatherEntry(date: date, dayType: type, moonPhase: autoMoon));
    }
    return entries;
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final methodIdx = prefs.getInt('method');
      if (methodIdx != null) {
        setState(() => _selectedMethod = FishingMethod.values[methodIdx]);
      }
      final entriesJson = prefs.getString('entries');
      if (entriesJson != null) {
        final list = jsonDecode(entriesJson) as List;
        final saved = list.map((e) => WeatherEntry.fromJson(e)).toList();
        // 날짜 기반으로 현재 entries에 저장값 매핑
        for (final s in saved) {
          final idx = _entries.indexWhere((e) =>
              e.date.year == s.date.year &&
              e.date.month == s.date.month &&
              e.date.day == s.date.day);
          if (idx != -1) {
            _entries[idx].pressure = s.pressure;
            _entries[idx].seaTemp = s.seaTemp;
            _entries[idx].windDirection = s.windDirection;
            _entries[idx].windSpeed = s.windSpeed;
            _entries[idx].weather = s.weather;
            // 🌙 저장된 moonPhase가 있으면 복원, 없으면 음력 자동값 유지
            if (s.moonPhase != null) {
              _entries[idx].moonPhase = s.moonPhase;
            }
            // 보수위는 저장값 복원
            _entries[idx].reservoirLevel = s.reservoirLevel;
          }
        }
        _updateFilledCount();
      }
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_selectedMethod != null) {
        await prefs.setInt('method', _selectedMethod!.index);
      }
      final json = jsonEncode(_entries.map((e) => e.toJson()).toList());
      await prefs.setString('entries', json);
    } catch (_) {}
  }

  void _updateFilledCount() {
    setState(() {
      _filledCount = _entries.where((e) => e.isComplete).length;
    });
  }

  void _onEntryChanged() {
    _updateFilledCount();
    _save();
  }

  void _resetAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.oceanBlue,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('초기화 확인',
            style: TextStyle(color: AppTheme.textWhite)),
        content: const Text('모든 입력 데이터를 초기화할까요?',
            style: TextStyle(color: AppTheme.textLight)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('취소',
                style: TextStyle(color: AppTheme.textGray)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _entries = _generateEntries();
                _selectedMethod = null;
                _filledCount = 0;
              });
              _save();
            },
            child:
                const Text('초기화', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );
  }

  void _analyze() {
    if (_selectedMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('먼저 어법을 선택해 주세요.',
                  style: TextStyle(fontSize: 16)),
            ],
          ),
          backgroundColor: AppTheme.teal,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    if (_filledCount < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text('최소 3일 이상 데이터를 입력해 주세요.',
                  style: TextStyle(fontSize: 16)),
            ],
          ),
          backgroundColor: AppTheme.warning,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final result = AnalysisEngine.analyze(_entries, _selectedMethod!);
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            AnalysisResultScreen(result: result),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeInOut)),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canAnalyze = _selectedMethod != null && _filledCount >= 3;
    final progress = _filledCount / 10.0;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.deepOcean, AppTheme.oceanBlue],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 어법 선택
                      FishingMethodSelector(
                        selected: _selectedMethod,
                        onSelected: (m) {
                          setState(() => _selectedMethod = m);
                          _save();
                        },
                      ),
                      const SizedBox(height: 12),
                      // 날씨 텍스트 자동 분석 영역
                      WeatherTextInput(
                        entries: _entries,
                        onParsed: () {
                          _onEntryChanged();
                        },
                      ),
                      const SizedBox(height: 12),
                      // 입력 진행률
                      _buildProgressBar(progress),
                      const SizedBox(height: 12),
                      // 10일 날씨 테이블
                      WeatherTable(
                        entries: _entries,
                        onChanged: _onEntryChanged,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              // 분석 버튼
              _buildAnalyzeButton(canAnalyze),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.oceanBlue, AppTheme.teal],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.teal.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('⚓', style: TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '스마트 조업 도우미',
                  style: TextStyle(
                    color: AppTheme.textWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '주간 조업 타이밍 분석',
                  style: TextStyle(
                    color: AppTheme.lightTeal,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // 현재 날짜 표시
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.deepOcean.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _getTodayString(),
              style: const TextStyle(
                color: AppTheme.textLight,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 초기화 버튼
          GestureDetector(
            onTap: _resetAll,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.deepOcean.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                color: AppTheme.textLight,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTodayString() {
    final now = DateTime.now();
    const months = ['1월', '2월', '3월', '4월', '5월', '6월',
        '7월', '8월', '9월', '10월', '11월', '12월'];
    const days = ['월', '화', '수', '목', '금', '토', '일'];
    return '${months[now.month - 1]} ${now.day}일 (${days[now.weekday - 1]})';
  }

  Widget _buildProgressBar(double progress) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.oceanBlue.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTeal.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Text('입력', style: TextStyle(color: AppTheme.textLight, fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppTheme.deepOcean,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.lightTeal, AppTheme.amber],
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$_filledCount / 10일',
            style: TextStyle(
              color: _filledCount >= 3 ? AppTheme.good : AppTheme.warning,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzeButton(bool canAnalyze) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: BoxDecoration(
        color: AppTheme.deepOcean.withValues(alpha: 0.9),
        border: const Border(
          top: BorderSide(color: AppTheme.teal, width: 1),
        ),
      ),
      child: GestureDetector(
        onTap: _analyze,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 60,
          decoration: BoxDecoration(
            gradient: canAnalyze
                ? const LinearGradient(
                    colors: [AppTheme.amber, AppTheme.amberDark],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : LinearGradient(
                    colors: [
                      AppTheme.textGray.withValues(alpha: 0.5),
                      AppTheme.textGray.withValues(alpha: 0.3),
                    ],
                  ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: canAnalyze
                ? [
                    BoxShadow(
                      color: AppTheme.amber.withValues(alpha: 0.5),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                canAnalyze ? '🔍' : '⏳',
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(width: 10),
              Text(
                canAnalyze
                    ? '주간 조업 분석하기'
                    : '어법 선택 + 3일 이상 입력 필요',
                style: TextStyle(
                  color: canAnalyze
                      ? AppTheme.textDark
                      : AppTheme.textGray,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
