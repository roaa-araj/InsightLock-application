import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WellbeingScorePage extends StatelessWidget {
  const WellbeingScorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Wellbeing Score'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Score Display
            _buildScoreCard(),
            const SizedBox(height: 24),

            // Score Breakdown
            const Text(
              'Score Breakdown',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildScoreBreakdown(),

            const SizedBox(height: 24),

            // Weekly Trend
            const Text(
              'Weekly Trend',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildWeeklyTrend(),

            const SizedBox(height: 24),

            // Improvement Tips
            const Text(
              'Improvement Tips',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildImprovementTips(),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard() {
    // Mock score - in real app, this would come from a service
    const int score = 78;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: score >= 80
                ? [Colors.green[400]!, Colors.green[600]!]
                : score >= 60
                    ? [Colors.orange[400]!, Colors.orange[600]!]
                    : [Colors.red[400]!, Colors.red[600]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.favorite,
              size: 48,
              color: Colors.white,
            ),
            const SizedBox(height: 16),
            Text(
              score.toString(),
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              score >= 80
                  ? 'Excellent!'
                  : score >= 60
                      ? 'Good Progress'
                      : 'Needs Improvement',
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Digital Wellbeing Score',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreBreakdown() {
    final breakdown = {
      'Screen Time': {'score': 75, 'weight': 30},
      'Night Usage': {'score': 85, 'weight': 25},
      'App Switching': {'score': 70, 'weight': 20},
      'Focus Duration': {'score': 80, 'weight': 15},
      'Category Balance': {'score': 90, 'weight': 10},
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: breakdown.entries.map((entry) {
            final score = entry.value['score'] as int;
            final weight = entry.value['weight'] as int;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        entry.key,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        '$score/100 (${weight}%)',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: score / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      score >= 80 ? Colors.green : score >= 60 ? Colors.orange : Colors.red,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildWeeklyTrend() {
    // Mock weekly data
    final weeklyScores = [72, 75, 78, 76, 80, 78, 78];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: weeklyScores.length,
            itemBuilder: (context, index) {
              final score = weeklyScores[index];
              final day = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index];

              return Container(
                width: 50,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  children: [
                    Text(
                      day,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Container(
                        width: 30,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: score / 100,
                          child: Container(
                            decoration: BoxDecoration(
                              color: score >= 80 ? Colors.green : score >= 60 ? Colors.orange : Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      score.toString(),
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildImprovementTips() {
    final tips = [
      'Reduce social media usage after 9 PM to improve sleep quality.',
      'Try the Pomodoro technique: 25 minutes focused work, 5 minutes break.',
      'Set app limits for gaming apps during weekdays.',
      'Take regular breaks every hour to maintain focus.',
      'Replace scrolling with reading or outdoor activities.',
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: tips.map((tip) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(tip),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
