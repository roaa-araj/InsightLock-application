import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';

part 'blocking_models.g.dart';

@HiveType(typeId: 20)
enum BlockReason {
  @HiveField(0)
  manual,
  @HiveField(1)
  timeRestriction,
  @HiveField(2)
  usageLimit,
  @HiveField(3)
  aiAddictionProtection,
}

@HiveType(typeId: 21)
enum RuleTargetType {
  @HiveField(0)
  specificApp,
  @HiveField(1)
  category,
}

@HiveType(typeId: 22)
enum BlockingPriority {
  @HiveField(0)
  aiAddiction(4),
  @HiveField(1)
  manual(3),
  @HiveField(2)
  timeBased(2),
  @HiveField(3)
  usageLimit(1);

  const BlockingPriority(this.priority);

  final int priority;
}

@HiveType(typeId: 4)
class BlockingRule {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String? packageName; // Null for category-based rules

  @HiveField(3)
  final TimeOfDay? timeStart;

  @HiveField(4)
  final TimeOfDay? timeEnd;

  @HiveField(5)
  final List<int> daysOfWeek; // 1 = Monday, 7 = Sunday

  @HiveField(6)
  final bool isEnabled;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final Duration? usageDurationLimit; // Max usage time per day

  @HiveField(9)
  final RuleTargetType targetType;

  @HiveField(10)
  final String? targetCategory; // For category-based rules

  @HiveField(11)
  final String createdByUserId;

  @HiveField(12)
  final DateTime? updatedAt;

  @HiveField(13)
  final BlockingPriority priority;

  @HiveField(14)
  final bool isAiGenerated; // True if created by AI addiction detection

  const BlockingRule({
    required this.id,
    required this.name,
    this.packageName,
    this.timeStart,
    this.timeEnd,
    required this.daysOfWeek,
    required this.isEnabled,
    required this.createdAt,
    this.usageDurationLimit,
    required this.targetType,
    this.targetCategory,
    required this.createdByUserId,
    this.updatedAt,
    required this.priority,
    this.isAiGenerated = false,
  }) : assert(
         (targetType == RuleTargetType.specificApp && packageName != null) ||
             (targetType == RuleTargetType.category && targetCategory != null),
         'Must specify packageName for app rules or targetCategory for category rules',
       );

  factory BlockingRule.createTimeBasedRule({
    required String name,
    required String packageName,
    required TimeOfDay timeStart,
    required TimeOfDay timeEnd,
    required List<int> daysOfWeek,
    required String createdByUserId,
  }) {
    return BlockingRule(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      packageName: packageName,
      timeStart: timeStart,
      timeEnd: timeEnd,
      daysOfWeek: daysOfWeek,
      isEnabled: true,
      createdAt: DateTime.now(),
      targetType: RuleTargetType.specificApp,
      createdByUserId: createdByUserId,
      priority: BlockingPriority.timeBased,
    );
  }

  factory BlockingRule.createUsageLimitRule({
    required String name,
    required String? packageName,
    required Duration usageDurationLimit,
    required List<int> daysOfWeek,
    required String createdByUserId,
    RuleTargetType targetType = RuleTargetType.specificApp,
    String? targetCategory,
  }) {
    return BlockingRule(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      packageName: packageName,
      daysOfWeek: daysOfWeek,
      isEnabled: true,
      createdAt: DateTime.now(),
      usageDurationLimit: usageDurationLimit,
      targetType: targetType,
      targetCategory: targetCategory,
      createdByUserId: createdByUserId,
      priority: BlockingPriority.usageLimit,
    );
  }

  factory BlockingRule.createCategoryRule({
    required String name,
    required String targetCategory,
    required Duration usageDurationLimit,
    required List<int> daysOfWeek,
    required String createdByUserId,
    TimeOfDay? timeStart,
    TimeOfDay? timeEnd,
  }) {
    return BlockingRule(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      timeStart: timeStart,
      timeEnd: timeEnd,
      daysOfWeek: daysOfWeek,
      isEnabled: true,
      createdAt: DateTime.now(),
      usageDurationLimit: usageDurationLimit,
      targetType: RuleTargetType.category,
      targetCategory: targetCategory,
      createdByUserId: createdByUserId,
      priority: timeStart != null
          ? BlockingPriority.timeBased
          : BlockingPriority.usageLimit,
    );
  }

  factory BlockingRule.createAiGeneratedRule({
    required String name,
    required String packageName,
    required String createdByUserId,
  }) {
    return BlockingRule(
      id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      packageName: packageName,
      daysOfWeek: [1, 2, 3, 4, 5, 6, 7],
      // All days
      isEnabled: true,
      createdAt: DateTime.now(),
      targetType: RuleTargetType.specificApp,
      createdByUserId: createdByUserId,
      priority: BlockingPriority.aiAddiction,
      isAiGenerated: true,
    );
  }

  factory BlockingRule.fromMap(Map<String, dynamic> map) {
    return BlockingRule(
      id: map['id'] as String,
      name: map['name'] as String,
      packageName: map['packageName'] as String?,
      timeStart: map['timeStartHour'] != null
          ? TimeOfDay(
              hour: map['timeStartHour'] as int,
              minute: map['timeStartMinute'] as int,
            )
          : null,
      timeEnd: map['timeEndHour'] != null
          ? TimeOfDay(
              hour: map['timeEndHour'] as int,
              minute: map['timeEndMinute'] as int,
            )
          : null,
      daysOfWeek: List<int>.from(map['daysOfWeek'] as List),
      isEnabled: map['isEnabled'] as bool,
      createdAt: DateTime.parse(map['createdAt'] as String),
      usageDurationLimit: map['usageDurationLimit'] != null
          ? Duration(milliseconds: map['usageDurationLimit'] as int)
          : null,
      targetType: RuleTargetType.values[map['targetType'] as int],
      targetCategory: map['targetCategory'] != null
          ? map['targetCategory'] as String
          : null,
      // targetCategory: map['targetCategory'] != null
      //     ? AppCategory.values[map['targetCategory'] as int]
      //     : null,
      createdByUserId: map['createdByUserId'] as String,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
      priority: BlockingPriority.values[map['priority'] as int],
      isAiGenerated: map['isAiGenerated'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'packageName': packageName,
      'timeStartHour': timeStart?.hour,
      'timeStartMinute': timeStart?.minute,
      'timeEndHour': timeEnd?.hour,
      'timeEndMinute': timeEnd?.minute,
      'daysOfWeek': daysOfWeek,
      'isEnabled': isEnabled,
      'createdAt': createdAt.toIso8601String(),
      'usageDurationLimit': usageDurationLimit?.inMilliseconds,
      'targetType': targetType.index,
      'targetCategory': targetCategory,
      'createdByUserId': createdByUserId,
      'updatedAt': updatedAt?.toIso8601String(),
      'priority': priority.index,
      'isAiGenerated': isAiGenerated,
    };
  }

  bool appliesToPackage(String packageName) {
    if (targetType == RuleTargetType.specificApp) {
      return this.packageName == packageName;
    }
    // For category-based rules, matching will be done by the service
    return false;
  }

  bool isActiveNow() {
    if (!isEnabled) return false;

    final now = DateTime.now();
    final currentDay = now.weekday;

    if (!daysOfWeek.contains(currentDay)) return false;

    // If it's a time-based rule, check the time range
    if (timeStart != null && timeEnd != null) {
      final currentTime = TimeOfDay(hour: now.hour, minute: now.minute);
      return _isTimeInRange(currentTime, timeStart!, timeEnd!);
    }

    // If it's a usage-based rule without time constraints, it's always active
    return true;
  }

  bool _isTimeInRange(TimeOfDay current, TimeOfDay start, TimeOfDay end) {
    final currentMinutes = current.hour * 60 + current.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;

    if (startMinutes <= endMinutes) {
      // Same day range (e.g., 9 AM to 5 PM)
      return currentMinutes >= startMinutes && currentMinutes <= endMinutes;
    } else {
      // Overnight range (e.g., 10 PM to 6 AM)
      return currentMinutes >= startMinutes || currentMinutes <= endMinutes;
    }
  }

  BlockingRule copyWith({
    String? id,
    String? name,
    String? packageName,
    TimeOfDay? timeStart,
    TimeOfDay? timeEnd,
    List<int>? daysOfWeek,
    bool? isEnabled,
    DateTime? createdAt,
    Duration? usageDurationLimit,
    RuleTargetType? targetType,
    String? targetCategory,
    String? createdByUserId,
    DateTime? updatedAt,
    BlockingPriority? priority,
    bool? isAiGenerated,
  }) {
    return BlockingRule(
      id: id ?? this.id,
      name: name ?? this.name,
      packageName: packageName ?? this.packageName,
      timeStart: timeStart ?? this.timeStart,
      timeEnd: timeEnd ?? this.timeEnd,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      usageDurationLimit: usageDurationLimit ?? this.usageDurationLimit,
      targetType: targetType ?? this.targetType,
      targetCategory: targetCategory ?? this.targetCategory,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      updatedAt: updatedAt ?? DateTime.now(),
      priority: priority ?? this.priority,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
    );
  }
}

@HiveType(typeId: 23)
class ManualBlock {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String packageName;

  @HiveField(2)
  final String blockedByUserId;

  @HiveField(3)
  final DateTime blockedAt;

  @HiveField(4)
  final bool isActive;

  @HiveField(5)
  final String? reason; // Optional reason for blocking

  @HiveField(6)
  final DateTime? unblockedAt;

  @HiveField(7)
  final String? unblockedByUserId;

  const ManualBlock({
    required this.id,
    required this.packageName,
    required this.blockedByUserId,
    required this.blockedAt,
    this.isActive = true,
    this.reason,
    this.unblockedAt,
    this.unblockedByUserId,
  });

  factory ManualBlock.create({
    required String packageName,
    required String blockedByUserId,
    String? reason,
  }) {
    return ManualBlock(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      packageName: packageName,
      blockedByUserId: blockedByUserId,
      blockedAt: DateTime.now(),
      reason: reason,
    );
  }

  ManualBlock unblock(String unblockedByUserId) {
    return ManualBlock(
      id: id,
      packageName: packageName,
      blockedByUserId: blockedByUserId,
      blockedAt: blockedAt,
      isActive: false,
      reason: reason,
      unblockedAt: DateTime.now(),
      unblockedByUserId: unblockedByUserId,
    );
  }

  factory ManualBlock.fromMap(Map<String, dynamic> map) {
    return ManualBlock(
      id: map['id'] as String,
      packageName: map['packageName'] as String,
      blockedByUserId: map['blockedByUserId'] as String,
      blockedAt: DateTime.parse(map['blockedAt'] as String),
      isActive: map['isActive'] as bool? ?? true,
      reason: map['reason'] as String?,
      unblockedAt: map['unblockedAt'] != null
          ? DateTime.parse(map['unblockedAt'] as String)
          : null,
      unblockedByUserId: map['unblockedByUserId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'packageName': packageName,
      'blockedByUserId': blockedByUserId,
      'blockedAt': blockedAt.toIso8601String(),
      'isActive': isActive,
      'reason': reason,
      'unblockedAt': unblockedAt?.toIso8601String(),
      'unblockedByUserId': unblockedByUserId,
    };
  }
}

@HiveType(typeId: 5)
class AppBlockEvent {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String packageName;

  @HiveField(2)
  final String? ruleId; // Null for manual blocks

  @HiveField(3)
  final DateTime blockedAt;

  @HiveField(4)
  final BlockReason blockReason;

  @HiveField(5)
  final bool wasOverridden;

  @HiveField(6)
  final DateTime? unblockedAt;

  @HiveField(7)
  final String? blockMessage; // Custom message explaining the block

  @HiveField(8)
  final String? appName; // Human readable app name

  @HiveField(9)
  final BlockingPriority priority;

  const AppBlockEvent({
    required this.id,
    required this.packageName,
    this.ruleId,
    required this.blockedAt,
    required this.blockReason,
    this.wasOverridden = false,
    this.unblockedAt,
    this.blockMessage,
    this.appName,
    required this.priority,
  });

  factory AppBlockEvent.create({
    required String packageName,
    String? ruleId,
    required BlockReason blockReason,
    String? blockMessage,
    String? appName,
    required BlockingPriority priority,
  }) {
    return AppBlockEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      packageName: packageName,
      ruleId: ruleId,
      blockedAt: DateTime.now(),
      blockReason: blockReason,
      blockMessage: blockMessage,
      appName: appName,
      priority: priority,
    );
  }

  String getBlockMessage() {
    if (blockMessage != null) return blockMessage!;

    final appDisplayName = appName ?? packageName;

    switch (blockReason) {
      case BlockReason.manual:
        return '$appDisplayName has been manually blocked by a parent or admin.';
      case BlockReason.timeRestriction:
        return '$appDisplayName is blocked during this time period according to your schedule.';
      case BlockReason.usageLimit:
        return 'You\'ve reached your daily usage limit for $appDisplayName.';
      case BlockReason.aiAddictionProtection:
        return '$appDisplayName has been automatically blocked due to excessive usage patterns. This helps protect your digital wellbeing.';
    }
  }

  factory AppBlockEvent.fromMap(Map<String, dynamic> map) {
    return AppBlockEvent(
      id: map['id'] as String,
      packageName: map['packageName'] as String,
      ruleId: map['ruleId'] as String?,
      blockedAt: DateTime.parse(map['blockedAt'] as String),
      blockReason: BlockReason.values[map['blockReason'] as int],
      wasOverridden: map['wasOverridden'] as bool? ?? false,
      unblockedAt: map['unblockedAt'] != null
          ? DateTime.parse(map['unblockedAt'] as String)
          : null,
      blockMessage: map['blockMessage'] as String?,
      appName: map['appName'] as String?,
      priority: BlockingPriority.values[map['priority'] as int],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'packageName': packageName,
      'ruleId': ruleId,
      'blockedAt': blockedAt.toIso8601String(),
      'blockReason': blockReason.index,
      'wasOverridden': wasOverridden,
      'unblockedAt': unblockedAt?.toIso8601String(),
      'blockMessage': blockMessage,
      'appName': appName,
      'priority': priority.index,
    };
  }
}

@HiveType(typeId: 24)
class UsageSession {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String packageName;

  @HiveField(2)
  final DateTime startTime;

  @HiveField(3)
  final DateTime? endTime;

  @HiveField(4)
  final Duration duration;

  @HiveField(5)
  final String userId;

  const UsageSession({
    required this.id,
    required this.packageName,
    required this.startTime,
    this.endTime,
    required this.duration,
    required this.userId,
  });

  factory UsageSession.fromMap(Map<String, dynamic> map) {
    return UsageSession(
      id: map['id'] as String,
      packageName: map['packageName'] as String,
      startTime: DateTime.parse(map['startTime'] as String),
      endTime: map['endTime'] != null
          ? DateTime.parse(map['endTime'] as String)
          : null,
      duration: Duration(milliseconds: map['duration'] as int),
      userId: map['userId'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'packageName': packageName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'duration': duration.inMilliseconds,
      'userId': userId,
    };
  }
}

@HiveType(typeId: 25)
class BlockingStatistics {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final int totalBlockedApps;

  @HiveField(3)
  final int manualBlocks;

  @HiveField(4)
  final int timeBasedBlocks;

  @HiveField(5)
  final int usageLimitBlocks;

  @HiveField(6)
  final int aiBlocks;

  @HiveField(7)
  final Duration totalBlockedTime;

  const BlockingStatistics({
    required this.userId,
    required this.date,
    required this.totalBlockedApps,
    required this.manualBlocks,
    required this.timeBasedBlocks,
    required this.usageLimitBlocks,
    required this.aiBlocks,
    required this.totalBlockedTime,
  });

  factory BlockingStatistics.fromMap(Map<String, dynamic> map) {
    return BlockingStatistics(
      userId: map['userId'] as String,
      date: DateTime.parse(map['date'] as String),
      totalBlockedApps: map['totalBlockedApps'] as int,
      manualBlocks: map['manualBlocks'] as int,
      timeBasedBlocks: map['timeBasedBlocks'] as int,
      usageLimitBlocks: map['usageLimitBlocks'] as int,
      aiBlocks: map['aiBlocks'] as int,
      totalBlockedTime: Duration(milliseconds: map['totalBlockedTime'] as int),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': date.toIso8601String(),
      'totalBlockedApps': totalBlockedApps,
      'manualBlocks': manualBlocks,
      'timeBasedBlocks': timeBasedBlocks,
      'usageLimitBlocks': usageLimitBlocks,
      'aiBlocks': aiBlocks,
      'totalBlockedTime': totalBlockedTime.inMilliseconds,
    };
  }
}
