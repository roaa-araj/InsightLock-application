// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_goals.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyGoalsAdapter extends TypeAdapter<DailyGoals> {
  @override
  final typeId = 13;

  @override
  DailyGoals read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyGoals(
      userId: fields[0] as String,
      screenTimeGoal: fields[1] as Duration,
      focusTimeGoal: fields[2] as Duration,
      breakFrequency: fields[3] as Duration,
      updatedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DailyGoals obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.userId)
      ..writeByte(1)
      ..write(obj.screenTimeGoal)
      ..writeByte(2)
      ..write(obj.focusTimeGoal)
      ..writeByte(3)
      ..write(obj.breakFrequency)
      ..writeByte(4)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyGoalsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
