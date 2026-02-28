import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:installed_apps/app_category.dart';

import '../../models/blocking_models.dart';
import '../../controllers/blocking_rules_controller.dart';
import '../widgets/rule_card.dart';
import '../widgets/add_rule_bottom_sheet.dart';
import '../widgets/manual_block_section.dart';

class BlockingRulesPage extends StatelessWidget {
  const BlockingRulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BlockingRulesController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Blocking Rules'),
        elevation: 0,
        actions: [
          Obx(() => Switch(
                value: controller.blockingEnabled.value,
                onChanged: (enabled) {
                  if (enabled) {
                    controller.enableBlocking();
                  } else {
                    controller.disableBlocking();
                  }
                },
              )),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Status message
          Obx(() => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: controller.statusMessage.isEmpty ? 0 : 50,
                child: controller.statusMessage.isNotEmpty
                    ? Container(
                        width: double.infinity,
                        color: Theme.of(context).colorScheme.primaryContainer,
                        alignment: Alignment.center,
                        child: Text(
                          controller.statusMessage,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    : const SizedBox(),
              )),

          // Tab bar
          Container(
            color: Theme.of(context).colorScheme.surface,
            child: TabBar(
              controller: TabController(
                length: 4,
                vsync: Scaffold.of(context),
                initialIndex: controller.selectedTabIndex,
              ),
              onTap: controller.setSelectedTab,
              tabs: const [
                Tab(text: 'All Rules'),
                Tab(text: 'Manual'),
                Tab(text: 'Time Based'),
                Tab(text: 'Usage Limits'),
              ],
            ),
          ),

          // Content
          Expanded(
            child: Obx(() => TabBarView(
                  children: [
                    _buildAllRulesTab(controller),
                    _buildManualBlocksTab(controller),
                    _buildTimeBasedTab(controller),
                    _buildUsageLimitsTab(controller),
                  ],
                )),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRuleBottomSheet(context, controller),
        icon: const Icon(Icons.add),
        label: const Text('Add Rule'),
      ),
    );
  }

  Widget _buildAllRulesTab(BlockingRulesController controller) {
    return RefreshIndicator(
      onRefresh: () async {
        // Refresh rules from service
      },
      child: Obx(() {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.rules.isEmpty) {
          return _buildEmptyState(
            icon: Icons.rule,
            title: 'No Blocking Rules',
            subtitle: 'Create your first rule to start managing app usage',
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Statistics cards
            _buildStatisticsSection(controller),
            const SizedBox(height: 24),

            // AI Generated Rules Section
            if (controller.aiGeneratedRules.isNotEmpty) ...[
              _buildSectionHeader('AI Protection Rules', Icons.psychology),
              ...controller.aiGeneratedRules.map((rule) => RuleCard(
                    rule: rule,
                    onToggle: () => controller.toggleRule(rule.id),
                    onEdit: () => _showEditRuleDialog(rule, controller),
                    onDelete: () => _showDeleteConfirmation(rule, controller),
                  )),
              const SizedBox(height: 16),
            ],

            // User Created Rules Section
            _buildSectionHeader('Your Rules', Icons.rule),
            ...controller.rules
                .where((rule) => !rule.isAiGenerated)
                .map((rule) => RuleCard(
                      rule: rule,
                      onToggle: () => controller.toggleRule(rule.id),
                      onEdit: () => _showEditRuleDialog(rule, controller),
                      onDelete: () => _showDeleteConfirmation(rule, controller),
                    )),
          ],
        );
      }),
    );
  }

  Widget _buildManualBlocksTab(BlockingRulesController controller) {
    return ManualBlockSection(controller: controller);
  }

  Widget _buildTimeBasedTab(BlockingRulesController controller) {
    return Obx(() {
      final timeBasedRules = controller.timeBasedRules;

      if (timeBasedRules.isEmpty) {
        return _buildEmptyState(
          icon: Icons.schedule,
          title: 'No Time-Based Rules',
          subtitle: 'Create rules to block apps during specific times',
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: timeBasedRules.length,
        itemBuilder: (context, index) {
          final rule = timeBasedRules[index];
          return RuleCard(
            rule: rule,
            onToggle: () => controller.toggleRule(rule.id),
            onEdit: () => _showEditRuleDialog(rule, controller),
            onDelete: () => _showDeleteConfirmation(rule, controller),
          );
        },
      );
    });
  }

  Widget _buildUsageLimitsTab(BlockingRulesController controller) {
    return Obx(() {
      final usageRules = controller.usageBasedRules;

      if (usageRules.isEmpty) {
        return _buildEmptyState(
          icon: Icons.hourglass_empty,
          title: 'No Usage Limit Rules',
          subtitle: 'Create rules to limit daily app usage time',
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: usageRules.length,
        itemBuilder: (context, index) {
          final rule = usageRules[index];
          return RuleCard(
            rule: rule,
            onToggle: () => controller.toggleRule(rule.id),
            onEdit: () => _showEditRuleDialog(rule, controller),
            onDelete: () => _showDeleteConfirmation(rule, controller),
          );
        },
      );
    });
  }

  Widget _buildStatisticsSection(BlockingRulesController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: Get.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Active Rules',
                controller.totalActiveRules.toString(),
                Icons.rule,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Manual Blocks',
                controller.totalManualBlocks.toString(),
                Icons.block,
                Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Blocked Now',
                controller.totalCurrentlyBlockedApps.toString(),
                Icons.shield,
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Get.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: Get.textTheme.bodySmall?.copyWith(
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: Get.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Get.textTheme.titleLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Get.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddRuleBottomSheet(BuildContext context, BlockingRulesController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AddRuleBottomSheet(controller: controller),
    );
  }

  void _showEditRuleDialog(BlockingRule rule, BlockingRulesController controller) {
    // Implementation for editing rule
    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        title: Text('Edit ${rule.name}'),
        content: const Text('Rule editing feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BlockingRule rule, BlockingRulesController controller) {
    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        title: const Text('Delete Rule'),
        content: Text('Are you sure you want to delete "${rule.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              controller.removeRule(rule.id);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}