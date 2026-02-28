import 'package:get/get.dart';

class WellbeingService extends GetxService {
  final RxInt _currentScore = 78.obs;
  final RxDouble _scoreTrend = 0.05.obs; // 5% improvement

  int get currentScore => _currentScore.value;
  double get scoreTrend => _scoreTrend.value;

  Future<int> calculateWeeklyScore() async {
    // Mock calculation based on usage patterns
    // In real implementation, this would analyze:
    // - Total screen time
    // - Night usage
    // - App switching frequency
    // - Focus duration
    // - Category balance

    // For now, return a mock score
    return 78;
  }

  Future<Map<String, double>> getScoreBreakdown() async {
    return {
      'Screen Time': 75.0,
      'Night Usage': 85.0,
      'App Switching': 70.0,
      'Focus Duration': 80.0,
      'Category Balance': 90.0,
    };
  }

  Future<List<int>> getWeeklyScores() async {
    // Mock weekly data
    return [72, 75, 78, 76, 80, 78, 78];
  }

  Future<List<String>> getImprovementTips() async {
    return [
      'Reduce social media usage after 9 PM to improve sleep quality.',
      'Try the Pomodoro technique: 25 minutes focused work, 5 minutes break.',
      'Set app limits for gaming apps during weekdays.',
      'Take regular breaks every hour to maintain focus.',
      'Replace scrolling with reading or outdoor activities.',
    ];
  }

  void updateScore(int newScore) {
    _currentScore.value = newScore.clamp(0, 100);
  }
}
