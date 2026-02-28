// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocking_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BlockingRuleAdapter extends TypeAdapter<BlockingRule> {
  @override
  final typeId = 4;

  @override
  BlockingRule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BlockingRule(
      id: fields[0] as String,
      name: fields[1] as String,
      packageName: fields[2] as String?,
      timeStart: fields[3] as TimeOfDay?,
      timeEnd: fields[4] as TimeOfDay?,
      daysOfWeek: (fields[5] as List).cast<int>(),
      isEnabled: fields[6] as bool,
      createdAt: fields[7] as DateTime,
      usageDurationLimit: fields[8] as Duration?,
      targetType: fields[9] as RuleTargetType,
      targetCategory: fields[10] as String?,
      createdByUserId: fields[11] as String,
      updatedAt: fields[12] as DateTime?,
      priority: fields[13] as BlockingPriority,
      isAiGenerated: fields[14] == null ? false : fields[14] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, BlockingRule obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.packageName)
      ..writeByte(3)
      ..write(obj.timeStart)
      ..writeByte(4)
      ..write(obj.timeEnd)
      ..writeByte(5)
      ..write(obj.daysOfWeek)
      ..writeByte(6)
      ..write(obj.isEnabled)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.usageDurationLimit)
      ..writeByte(9)
      ..write(obj.targetType)
      ..writeByte(10)
      ..write(obj.targetCategory)
      ..writeByte(11)
      ..write(obj.createdByUserId)
      ..writeByte(12)
      ..write(obj.updatedAt)
      ..writeByte(13)
      ..write(obj.priority)
      ..writeByte(14)
      ..write(obj.isAiGenerated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlockingRuleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ManualBlockAdapter extends TypeAdapter<ManualBlock> {
  @override
  final typeId = 23;

  @override
  ManualBlock read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ManualBlock(
      id: fields[0] as String,
      packageName: fields[1] as String,
      blockedByUserId: fields[2] as String,
      blockedAt: fields[3] as DateTime,
      isActive: fields[4] == null ? true : fields[4] as bool,
      reason: fields[5] as String?,
      unblockedAt: fields[6] as DateTime?,
      unblockedByUserId: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ManualBlock obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.packageName)
      ..writeByte(2)
      ..write(obj.blockedByUserId)
      ..writeByte(3)
      ..write(obj.blockedAt)
      ..writeByte(4)
      ..write(obj.isActive)
      ..writeByte(5)
      ..write(obj.reason)
      ..writeByte(6)
      ..write(obj.unblockedAt)
      ..writeByte(7)
      ..write(obj.unblockedByUserId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ManualBlockAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AppBlockEventAdapter extends TypeAdapter<AppBlockEvent> {
  @override
  final typeId = 5;

  @override
  AppBlockEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppBlockEvent(
      id: fields[0] as String,
      packageName: fields[1] as String,
      ruleId: fields[2] as String?,
      blockedAt: fields[3] as DateTime,
      blockReason: fields[4] as BlockReason,
      wasOverridden: fields[5] == null ? false : fields[5] as bool,
      unblockedAt: fields[6] as DateTime?,
      blockMessage: fields[7] as String?,
      appName: fields[8] as String?,
      priority: fields[9] as BlockingPriority,
    );
  }

  @override
  void write(BinaryWriter writer, AppBlockEvent obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.packageName)
      ..writeByte(2)
      ..write(obj.ruleId)
      ..writeByte(3)
      ..write(obj.blockedAt)
      ..writeByte(4)
      ..write(obj.blockReason)
      ..writeByte(5)
      ..write(obj.wasOverridden)
      ..writeByte(6)
      ..write(obj.unblockedAt)
      ..writeByte(7)
      ..write(obj.blockMessage)
      ..writeByte(8)
      ..write(obj.appName)
      ..writeByte(9)
      ..write(obj.priority);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppBlockEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class UsageSessionAdapter extends TypeAdapter<UsageSession> {
  @override
  final typeId = 24;

  @override
  UsageSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UsageSession(
      id: fields[0] as String,
      packageName: fields[1] as String,
      startTime: fields[2] as DateTime,
      endTime: fields[3] as DateTime?,
      duration: fields[4] as Duration,
      userId: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, UsageSession obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.packageName)
      ..writeByte(2)
      ..write(obj.startTime)
      ..writeByte(3)
      ..write(obj.endTime)
      ..writeByte(4)
      ..write(obj.duration)
      ..writeByte(5)
      ..write(obj.userId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UsageSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BlockingStatisticsAdapter extends TypeAdapter<BlockingStatistics> {
  @override
  final typeId = 25;

  @override
  BlockingStatistics read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BlockingStatistics(
      userId: fields[0] as String,
      date: fields[1] as DateTime,
      totalBlockedApps: (fields[2] as num).toInt(),
      manualBlocks: (fields[3] as num).toInt(),
      timeBasedBlocks: (fields[4] as num).toInt(),
      usageLimitBlocks: (fields[5] as num).toInt(),
      aiBlocks: (fields[6] as num).toInt(),
      totalBlockedTime: fields[7] as Duration,
    );
  }

  @override
  void write(BinaryWriter writer, BlockingStatistics obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.userId)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.totalBlockedApps)
      ..writeByte(3)
      ..write(obj.manualBlocks)
      ..writeByte(4)
      ..write(obj.timeBasedBlocks)
      ..writeByte(5)
      ..write(obj.usageLimitBlocks)
      ..writeByte(6)
      ..write(obj.aiBlocks)
      ..writeByte(7)
      ..write(obj.totalBlockedTime);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlockingStatisticsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BlockReasonAdapter extends TypeAdapter<BlockReason> {
  @override
  final typeId = 20;

  @override
  BlockReason read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return BlockReason.manual;
      case 1:
        return BlockReason.timeRestriction;
      case 2:
        return BlockReason.usageLimit;
      case 3:
        return BlockReason.aiAddictionProtection;
      default:
        return BlockReason.manual;
    }
  }

  @override
  void write(BinaryWriter writer, BlockReason obj) {
    switch (obj) {
      case BlockReason.manual:
        writer.writeByte(0);
      case BlockReason.timeRestriction:
        writer.writeByte(1);
      case BlockReason.usageLimit:
        writer.writeByte(2);
      case BlockReason.aiAddictionProtection:
        writer.writeByte(3);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlockReasonAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RuleTargetTypeAdapter extends TypeAdapter<RuleTargetType> {
  @override
  final typeId = 21;

  @override
  RuleTargetType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RuleTargetType.specificApp;
      case 1:
        return RuleTargetType.category;
      default:
        return RuleTargetType.specificApp;
    }
  }

  @override
  void write(BinaryWriter writer, RuleTargetType obj) {
    switch (obj) {
      case RuleTargetType.specificApp:
        writer.writeByte(0);
      case RuleTargetType.category:
        writer.writeByte(1);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RuleTargetTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BlockingPriorityAdapter extends TypeAdapter<BlockingPriority> {
  @override
  final typeId = 22;

  @override
  BlockingPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return BlockingPriority.aiAddiction;
      case 1:
        return BlockingPriority.manual;
      case 2:
        return BlockingPriority.timeBased;
      case 3:
        return BlockingPriority.usageLimit;
      default:
        return BlockingPriority.aiAddiction;
    }
  }

  @override
  void write(BinaryWriter writer, BlockingPriority obj) {
    switch (obj) {
      case BlockingPriority.aiAddiction:
        writer.writeByte(0);
      case BlockingPriority.manual:
        writer.writeByte(1);
      case BlockingPriority.timeBased:
        writer.writeByte(2);
      case BlockingPriority.usageLimit:
        writer.writeByte(3);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlockingPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
