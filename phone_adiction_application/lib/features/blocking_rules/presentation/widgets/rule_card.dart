import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/blocking_models.dart';

class RuleCard extends StatelessWidget {
  final BlockingRule rule;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RuleCard({
    super.key,
    required this.rule,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: rule.isEnabled ? 2 : 1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: rule.isAiGenerated
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  width: 2,
                )
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Rule Type Icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getRuleTypeColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getRuleTypeIcon(),
                      size: 20,
                      color: _getRuleTypeColor(),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Rule Name and Status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                rule.name,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: rule.isEnabled
                                          ? null
                                          : Colors.grey,
                                    ),
                              ),
                            ),
                            if (rule.isAiGenerated)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.psychology,
                                      size: 12,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'AI',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getRuleDescription(),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: rule.isEnabled
                                    ? Colors.grey[600]
                                    : Colors.grey[400],
                              ),
                        ),
                      ],
                    ),
                  ),

                  // Enable/Disable Switch
                  Switch(
                    value: rule.isEnabled,
                    onChanged: (value) => onToggle(),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Rule Details
              _buildRuleDetails(),

              const SizedBox(height: 12),

              // Action Buttons Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Priority Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getPriorityColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _getPriorityColor().withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _getPriorityText(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: _getPriorityColor(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  // Action Buttons
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit),
                        iconSize: 20,
                        padding: const EdgeInsets.all(8),
                      ),
                      if (!rule.isAiGenerated)
                        IconButton(
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete),
                          iconSize: 20,
                          color: Colors.red,
                          padding: const EdgeInsets.all(8),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRuleDetails() {
    return Column(
      children: [
        // Target Information
        _buildDetailRow(Icons.apps, 'Target', _getTargetDescription()),

        // Time Information
        if (rule.timeStart != null && rule.timeEnd != null)
          _buildDetailRow(Icons.schedule, 'Time', _getTimeDescription()),

        // Usage Limit Information
        if (rule.usageDurationLimit != null)
          _buildDetailRow(
            Icons.hourglass_empty,
            'Usage Limit',
            _getDurationDescription(),
          ),

        // Days Information
        _buildDetailRow(Icons.calendar_today, 'Days', _getDaysDescription()),
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: Get.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Get.textTheme.bodySmall?.copyWith(
                color: rule.isEnabled ? Colors.grey[800] : Colors.grey[400],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for rule information
  IconData _getRuleTypeIcon() {
    if (rule.isAiGenerated) return Icons.psychology;
    if (rule.timeStart != null && rule.timeEnd != null) return Icons.schedule;
    if (rule.usageDurationLimit != null) return Icons.hourglass_empty;
    if (rule.targetType == RuleTargetType.category) return Icons.category;
    return Icons.apps;
  }

  Color _getRuleTypeColor() {
    if (rule.isAiGenerated) return Colors.purple;
    if (rule.timeStart != null && rule.timeEnd != null) return Colors.orange;
    if (rule.usageDurationLimit != null) return Colors.blue;
    if (rule.targetType == RuleTargetType.category) return Colors.green;
    return Colors.grey;
  }

  String _getRuleDescription() {
    if (rule.isAiGenerated) {
      return 'Automatically created by AI for digital wellbeing';
    }

    if (rule.targetType == RuleTargetType.category) {
      return 'Applies to all ${rule.targetCategory ?? 'category'} apps';
    }

    return rule.packageName ?? 'Specific app';
  }

  String _getTargetDescription() {
    if (rule.targetType == RuleTargetType.category) {
      return '${rule.targetCategory ?? 'Unknown'} category';
    }
    return rule.packageName ?? 'Unknown app';
  }

  String _getTimeDescription() {
    if (rule.timeStart == null || rule.timeEnd == null)
      return 'No time restriction';

    final start = rule.timeStart!.format(Get.context!);
    final end = rule.timeEnd!.format(Get.context!);
    return '$start - $end';
  }

  String _getDurationDescription() {
    if (rule.usageDurationLimit == null) return 'No usage limit';

    final limit = rule.usageDurationLimit!;
    final hours = limit.inHours;
    final minutes = limit.inMinutes.remainder(60);

    if (hours == 0) {
      return '${minutes}m per day';
    } else if (minutes == 0) {
      return '${hours}h per day';
    } else {
      return '${hours}h ${minutes}m per day';
    }
  }

  String _getDaysDescription() {
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    if (rule.daysOfWeek.length == 7) return 'Every day';
    if (rule.daysOfWeek.toSet().containsAll([1, 2, 3, 4, 5]) &&
        !rule.daysOfWeek.contains(6) &&
        !rule.daysOfWeek.contains(7)) {
      return 'Weekdays';
    }
    if (rule.daysOfWeek.toSet().containsAll([6, 7]) &&
        rule.daysOfWeek.length == 2) {
      return 'Weekends';
    }

    return rule.daysOfWeek.map((day) => dayNames[day - 1]).join(', ');
  }

  Color _getPriorityColor() {
    switch (rule.priority) {
      case BlockingPriority.aiAddiction:
        return Colors.purple;
      case BlockingPriority.manual:
        return Colors.red;
      case BlockingPriority.timeBased:
        return Colors.orange;
      case BlockingPriority.usageLimit:
        return Colors.blue;
    }
  }

  String _getPriorityText() {
    switch (rule.priority) {
      case BlockingPriority.aiAddiction:
        return 'AI Protection';
      case BlockingPriority.manual:
        return 'Manual';
      case BlockingPriority.timeBased:
        return 'Time Based';
      case BlockingPriority.usageLimit:
        return 'Usage Limit';
    }
  }
}
