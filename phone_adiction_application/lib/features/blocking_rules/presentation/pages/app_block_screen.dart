import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../models/user_models.dart';
import '../../../authentication/services/auth_service.dart';
import '../../models/blocking_models.dart';
import '../../controllers/blocking_rules_controller.dart';

// import 'package:crypto/crypto.dart';
// import 'dart:convert';
import 'app_block_session_manager.dart';

class AppBlockScreen extends StatelessWidget {
  Future<bool> _showPinDialog(BuildContext context) async {
    final authService = Get.find<AuthService>();
    final user = authService.currentUser.value;
    if (user == null ||
        user.userType != UserType.child ||
        user.pinHash == null) {
      // No PIN required for non-child or unset PIN
      return true;
    }
    final TextEditingController pinController = TextEditingController();
    String? errorText;
    bool success = false;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Enter 6-digit PIN'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: pinController,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: 'PIN',
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    final pin = pinController.text.trim();
                    if (pin.length != 6) {
                      setState(() => errorText = 'PIN must be 6 digits');
                      return;
                    }
                    // Hash the PIN using SHA-256
                    // final hash = DataHelper.sha256Pin(pin);
                    if (pin == user.pinHash) {
                      // Store unlock state for this app session
                      _AppBlockSession.setUnlocked(packageName);
                      success = true;
                      Navigator.of(context).pop();
                    } else {
                      setState(() => errorText = 'Incorrect PIN');
                    }
                  },
                  child: const Text('Unlock'),
                ),
              ],
            );
          },
        );
      },
    );
    return success;
  }

  // Helper for session unlock state
  static final _AppBlockSession = AppBlockSessionManager();

  final String packageName;
  final String? appName;

  const AppBlockScreen({super.key, required this.packageName, this.appName});

  @override
  Widget build(BuildContext context) {
    final blockingController = Get.find<BlockingRulesController>();
    final blockReason = blockingController.getBlockReason(packageName);
    final blockMessage = blockingController.getBlockMessage(packageName);

    // Only show PIN overlay if not unlocked in this session
    if (!_AppBlockSession.isUnlocked(packageName)) {
      return FutureBuilder<bool>(
        future: _showPinDialog(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.data == false) {
            // PIN failed or cancelled
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock, size: 64, color: Colors.red),
                    const SizedBox(height: 24),
                    const Text(
                      'Access Denied',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Incorrect PIN or cancelled.'),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Get.back(),
                      child: const Text('Back'),
                    ),
                  ],
                ),
              ),
            );
          }
          // PIN correct or not required, show block screen as before
          return _buildBlockScreen(
            context,
            blockReason,
            blockMessage,
            blockingController,
          );
        },
      );
    }
    // If already unlocked, show block screen directly
    return _buildBlockScreen(
      context,
      blockReason,
      blockMessage,
      blockingController,
    );
  }

  Widget _buildBlockScreen(
    BuildContext context,
    BlockReason? blockReason,
    String blockMessage,
    BlockingRulesController blockingController,
  ) {
    final appName = this.appName;
    final packageName = this.packageName;
    // ...existing code...
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withOpacity(0.8),
              Theme.of(context).colorScheme.secondary.withOpacity(0.6),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // ...existing code...
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Access Blocked',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 40),
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.2),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          _getBlockIcon(blockReason),
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        appName ?? packageName,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _getReasonColor(blockReason).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          _getReasonDisplayName(blockReason),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 32,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          blockMessage,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(height: 1.5),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _getMotivationalMessage(blockReason),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontStyle: FontStyle.italic,
                                height: 1.4,
                              ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildActionButtons(context, blockReason, blockingController),
                const SizedBox(height: 16),
                Text(
                  'Your digital wellbeing matters. Take a break and do something amazing! 🌟',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildActionButtons(
  BuildContext context,
  BlockReason? blockReason,
  BlockingRulesController controller,
) {
  if (blockReason == BlockReason.manual) {
    // For manual blocks, only show alternative activities (no parent contact)
    return _buildAlternativeActivitiesButton(context);
  } else if (blockReason == BlockReason.timeRestriction) {
    return Column(
      children: [
        _buildTimeRemainingInfo(context, controller),
        const SizedBox(height: 12),
        _buildAlternativeActivitiesButton(context),
      ],
    );
  } else if (blockReason == BlockReason.usageLimit) {
    return Column(
      children: [
        _buildUsageStatsButton(context),
        const SizedBox(height: 12),
        _buildAlternativeActivitiesButton(context),
      ],
    );
  } else if (blockReason == BlockReason.aiAddictionProtection) {
    return Column(
      children: [
        _buildWellbeingTipsButton(context),
        const SizedBox(height: 12),
        _buildAlternativeActivitiesButton(context),
      ],
    );
  }

  return _buildAlternativeActivitiesButton(context);
}

Widget _buildTimeRemainingInfo(
  BuildContext context,
  BlockingRulesController controller,
) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.2),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
    ),
    child: Column(
      children: [
        Icon(Icons.access_time, color: Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          'This app will be available again during allowed hours',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.white),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

Widget _buildUsageStatsButton(BuildContext context) {
  return SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: () => _showUsageStats(context),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.analytics_outlined),
      label: const Text(
        'View Usage Statistics',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

Widget _buildWellbeingTipsButton(BuildContext context) {
  return SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: () => _showWellbeingTips(context),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.psychology_outlined),
      label: const Text(
        'Wellbeing Tips',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

Widget _buildAlternativeActivitiesButton(BuildContext context) {
  return SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      onPressed: () => _showAlternativeActivities(context),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: const Icon(Icons.lightbulb_outline),
      label: const Text(
        'Suggested Activities',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

// Helper methods for UI customization
IconData _getBlockIcon(BlockReason? reason) {
  switch (reason) {
    case BlockReason.manual:
      return Icons.block;
    case BlockReason.timeRestriction:
      return Icons.schedule;
    case BlockReason.usageLimit:
      return Icons.hourglass_empty;
    case BlockReason.aiAddictionProtection:
      return Icons.psychology;
    default:
      return Icons.block;
  }
}

Color _getReasonColor(BlockReason? reason) {
  switch (reason) {
    case BlockReason.manual:
      return Colors.red.shade600;
    case BlockReason.timeRestriction:
      return Colors.orange.shade600;
    case BlockReason.usageLimit:
      return Colors.amber.shade600;
    case BlockReason.aiAddictionProtection:
      return Colors.purple.shade600;
    default:
      return Colors.grey.shade600;
  }
}

String _getReasonDisplayName(BlockReason? reason) {
  switch (reason) {
    case BlockReason.manual:
      return 'Manually Blocked';
    case BlockReason.timeRestriction:
      return 'Time Restriction';
    case BlockReason.usageLimit:
      return 'Usage Limit Reached';
    case BlockReason.aiAddictionProtection:
      return 'AI Wellbeing Protection';
    default:
      return 'Blocked';
  }
}

String _getMotivationalMessage(BlockReason? reason) {
  switch (reason) {
    case BlockReason.manual:
      return 'This restriction was set to help you focus on more important things. Stay focused and take a break!';
    case BlockReason.timeRestriction:
      return 'Time boundaries help create a healthy balance between screen time and real-world activities.';
    case BlockReason.usageLimit:
      return 'You\'ve used this app quite a bit today! Taking breaks helps maintain a healthy relationship with technology.';
    case BlockReason.aiAddictionProtection:
      return 'Our AI detected patterns that might impact your wellbeing. This temporary block helps you regain control.';
    default:
      return 'Taking breaks from apps helps you stay focused and maintain healthy digital habits.';
  }
}

// ...existing code...

void _showUsageStats(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (context) => Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Usage Statistics',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          const Text(
            'Today you\'ve spent enough time on this app. Taking a break will help you:\n\n• Improve focus and concentration\n• Reduce eye strain\n• Engage in physical activities\n• Connect with family and friends',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    ),
  );
}

void _showWellbeingTips(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (context) => Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Digital Wellbeing Tips',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          const Text(
            '🧘 Take deep breaths and practice mindfulness\n\n🚶 Go for a walk or do some exercise\n\n📚 Read a book or learn something new\n\n👥 Spend quality time with family and friends\n\n🎨 Try a creative activity like drawing or music',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Thanks!'),
          ),
        ],
      ),
    ),
  );
}

void _showAlternativeActivities(BuildContext context) {
  final activities = [
    {
      'icon': Icons.book,
      'title': 'Read a book',
      'description': 'Explore new worlds and ideas',
    },
    {
      'icon': Icons.fitness_center,
      'title': 'Exercise',
      'description': 'Get your body moving',
    },
    {
      'icon': Icons.palette,
      'title': 'Be creative',
      'description': 'Draw, paint, or craft something',
    },
    {
      'icon': Icons.nature_people,
      'title': 'Go outside',
      'description': 'Fresh air and sunshine',
    },
    {
      'icon': Icons.people,
      'title': 'Socialize',
      'description': 'Connect with friends and family',
    },
    {
      'icon': Icons.music_note,
      'title': 'Listen to music',
      'description': 'Discover new songs or artists',
    },
  ];

  showModalBottomSheet(
    context: context,
    builder: (context) => Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Things You Could Do Instead',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final activity = activities[index];
                return ListTile(
                  leading: Icon(activity['icon'] as IconData),
                  title: Text(activity['title'] as String),
                  subtitle: Text(activity['description'] as String),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Choose Activity'),
          ),
        ],
      ),
    ),
  );
}
