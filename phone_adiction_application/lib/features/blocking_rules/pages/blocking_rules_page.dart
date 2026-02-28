import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phone_adiction_application/features/blocking_rules/services/blocking_rules_service.dart';
import 'package:phone_adiction_application/services/ai_behavior_service.dart';
import 'package:phone_adiction_application/features/authentication/services/auth_service.dart';
import 'package:phone_adiction_application/features/blocking_rules/models/blocking_models.dart';
import 'package:installed_apps/app_category.dart';

class BlockingRulesPage extends StatefulWidget {
  const BlockingRulesPage({super.key});

  @override
  State<BlockingRulesPage> createState() => _BlockingRulesPageState();
}

class _BlockingRulesPageState extends State<BlockingRulesPage> {
  late final BlockingRulesService _blockingService;
  late final AIBehaviorService _aiService;
  late final AuthService _authService;

  @override
  void initState() {
    super.initState();
    _blockingService = Get.find<BlockingRulesService>();
    _aiService = Get.find<AIBehaviorService>();
    _authService = Get.find<AuthService>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Blocking Rules'),
        elevation: 0,
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAIProtectionSection(),
            const SizedBox(height: 24),
            _buildCategoryBlockingSection(),
            const SizedBox(height: 24),
            _buildActiveRulesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildAIProtectionSection() {
    return Obx(() {
      final behaviorPattern = _aiService.currentBehaviorPattern.value;
      final riskScore = _aiService.addictionRiskScore.value;
      final isHighRisk = behaviorPattern == 'Heavy User' || riskScore > 60;

      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: isHighRisk
                  ? [Colors.red[400]!, Colors.red[600]!]
                  : behaviorPattern == 'Moderate User'
                      ? [Colors.orange[400]!, Colors.orange[600]!]
                      : [Colors.green[400]!, Colors.green[600]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isHighRisk ? Icons.warning : Icons.psychology,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'AI Addiction Protection',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Based on usage patterns',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'User Classification:',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          behaviorPattern,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Addiction Risk:',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${riskScore.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (isHighRisk) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.red[700], size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'High usage detected. AI will automatically block problematic apps.',
                          style: TextStyle(
                            color: Colors.red[700],
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _blockHighUsageApps(),
                    icon: const Icon(Icons.block),
                    label: const Text('Block High Usage Apps'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.red[700],
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green[700],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Your usage patterns look healthy!',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCategoryBlockingSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, color: Colors.blue[700], size: 28),
                const SizedBox(width: 12),
                const Text(
                  'Category-Based Blocking',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Automatically block all apps in specific categories',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            _buildCategoryOption(
              'Gaming Apps',
              'Block all gaming applications',
              Icons.sports_esports,
              Colors.purple,
              'game',
            ),
            const SizedBox(height: 12),
            _buildCategoryOption(
              'Social Media',
              'Block social networking apps',
              Icons.people,
              Colors.blue,
              'social',
            ),
            const SizedBox(height: 12),
            _buildCategoryOption(
              'Entertainment',
              'Block video and music streaming',
              Icons.play_circle,
              Colors.red,
              'video',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryOption(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    String category,
  ) {
    final hasRule = _blockingService.rules.any(
      (rule) =>
          rule.targetType == RuleTargetType.category &&
          rule.targetCategory == category &&
          rule.isEnabled,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: ElevatedButton(
          onPressed: () => _toggleCategoryBlock(category, title, !hasRule),
          style: ElevatedButton.styleFrom(
            backgroundColor: hasRule ? Colors.red : Colors.blue[600],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: Text(hasRule ? 'Unblock' : 'Block'),
        ),
      ),
    );
  }

  Widget _buildActiveRulesSection() {
    return Obx(() {
      final user = _authService.currentUser.value;
      if (user == null) return const SizedBox.shrink();

      final userRules = _blockingService.rules
          .where((rule) => rule.createdByUserId == user.id)
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Active Rules',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${userRules.where((r) => r.isEnabled).length} active',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (userRules.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.rule, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'No blocking rules yet',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...userRules.map((rule) => _buildRuleCard(rule)).toList(),
        ],
      );
    });
  }

  Widget _buildRuleCard(BlockingRule rule) {
    IconData icon;
    Color color;
    String subtitle;

    if (rule.isAiGenerated) {
      icon = Icons.psychology;
      color = Colors.red;
      subtitle = 'AI-Generated Protection';
    } else if (rule.targetType == RuleTargetType.category) {
      icon = Icons.category;
      color = Colors.blue;
      subtitle = 'Category: ${rule.targetCategory}';
    } else {
      icon = Icons.apps;
      color = Colors.orange;
      subtitle = rule.packageName ?? 'Unknown App';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          rule.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(subtitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (rule.isEnabled)
              Chip(
                label: const Text(
                  'Active',
                  style: TextStyle(fontSize: 11),
                ),
                backgroundColor: Colors.green[100],
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            const SizedBox(width: 8),
            if (!rule.isAiGenerated)
              IconButton(
                icon: const Icon(Icons.delete, size: 20),
                color: Colors.red,
                onPressed: () => _deleteRule(rule),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _blockHighUsageApps() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Block High Usage Apps?'),
        content: const Text(
          'This will automatically block apps with high usage from problematic categories (Gaming, Social Media, etc.).',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Block Apps'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Trigger AI blocking
      await _blockingService.applyAIGeneratedBlocks();

      Get.snackbar(
        'Success',
        'High usage apps have been blocked',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to apply AI blocking: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
      );
    }
  }

  Future<void> _toggleCategoryBlock(
    String category,
    String categoryName,
    bool shouldBlock,
  ) async {
    final user = _authService.currentUser.value;
    if (user == null) return;

    if (shouldBlock) {
      // Create category blocking rule
      final confirmed = await Get.dialog<bool>(
        AlertDialog(
          title: Text('Block $categoryName?'),
          content: Text(
            'This will block all apps in the $categoryName category.',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Block Category'),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      try {
        final rule = BlockingRule.createCategoryRule(
          name: 'Block $categoryName',
          targetCategory: category,
          createdByUserId: user.id,
          daysOfWeek: [1, 2, 3, 4, 5, 6, 7], // All days
          usageDurationLimit: const Duration(hours: 24), // Block all day
        );

        await _blockingService.addRule(rule);

        Get.snackbar(
          'Blocked',
          '$categoryName apps are now blocked',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          icon: const Icon(Icons.block, color: Colors.white),
        );
      } catch (e) {
        Get.snackbar(
          'Error',
          'Failed to block category: $e',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } else {
      // Remove category blocking rule
      final rule = _blockingService.rules.firstWhereOrNull(
        (r) =>
            r.targetType == RuleTargetType.category &&
            r.targetCategory == category &&
            r.createdByUserId == user.id,
      );

      if (rule != null) {
        await _blockingService.removeRule(rule.id);
        
        Get.snackbar(
          'Unblocked',
          '$categoryName apps are now unblocked',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      }
    }
  }

  Future<void> _deleteRule(BlockingRule rule) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Rule?'),
        content: Text('Are you sure you want to delete "${rule.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _blockingService.removeRule(rule.id);
      
      Get.snackbar(
        'Deleted',
        'Blocking rule removed',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }
}
