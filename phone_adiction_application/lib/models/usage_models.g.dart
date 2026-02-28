// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'usage_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppUsageInfoAdapter extends TypeAdapter<AppUsageInfo> {
  @override
  final typeId = 0;

  @override
  AppUsageInfo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppUsageInfo(
      packageName: fields[0] as String?,
      totalTimeInForeground: (fields[1] as num?)?.toInt(),
      firstTimeStamp: (fields[2] as num?)?.toInt(),
      lastTimeStamp: (fields[3] as num?)?.toInt(),
      appName: fields[4] as String?,
      lastTimeUsed: (fields[5] as num?)?.toInt(),
      category: fields[6] as AppCategory?,
      isBlocked: fields[7] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, AppUsageInfo obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.packageName)
      ..writeByte(1)
      ..write(obj.totalTimeInForeground)
      ..writeByte(2)
      ..write(obj.firstTimeStamp)
      ..writeByte(3)
      ..write(obj.lastTimeStamp)
      ..writeByte(4)
      ..write(obj.appName)
      ..writeByte(5)
      ..write(obj.lastTimeUsed)
      ..writeByte(6)
      ..write(obj.category)
      ..writeByte(7)
      ..write(obj.isBlocked);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUsageInfoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyUsageAdapter extends TypeAdapter<DailyUsage> {
  @override
  final typeId = 1;

  @override
  DailyUsage read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyUsage(
      date: fields[0] as DateTime,
      totalScreenTime: fields[1] as Duration,
      appLaunches: (fields[2] as num).toInt(),
      appUsage: (fields[3] as Map).cast<String, Duration>(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyUsage obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.totalScreenTime)
      ..writeByte(2)
      ..write(obj.appLaunches)
      ..writeByte(3)
      ..write(obj.appUsage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyUsageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BlockedAppAdapter extends TypeAdapter<BlockedApp> {
  @override
  final typeId = 30;

  @override
  BlockedApp read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BlockedApp(packageName: fields[0] as String);
  }

  @override
  void write(BinaryWriter writer, BlockedApp obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.packageName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlockedAppAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
