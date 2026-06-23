import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'utils/app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 웹에서는 세로 고정 불필요 (오류 방지)
  if (!kIsWeb) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
  }
  runApp(const FishingProApp());
}

class FishingProApp extends StatelessWidget {
  const FishingProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '스마트 조업 도우미',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      // 웹: 모바일 크기로 중앙 표시
      builder: kIsWeb
          ? (context, child) => _WebWrapper(child: child!)
          : null,
      home: const HomeScreen(),
    );
  }
}

// ── 웹 전용 래퍼: 모바일 앱처럼 중앙 배치 ──
class _WebWrapper extends StatelessWidget {
  final Widget child;
  const _WebWrapper({required this.child});

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    // 모바일 너비(430px) 기준으로 중앙 배치
    // 데스크탑에서는 양쪽에 오션 배경
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.deepOcean, AppTheme.oceanBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.deepOcean,
              boxShadow: screenW > 500
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ]
                  : [],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
