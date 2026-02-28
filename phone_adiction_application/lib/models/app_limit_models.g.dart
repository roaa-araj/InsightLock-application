// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_limit_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppLimitAdapter extends TypeAdapter<AppLimit> {
  @override
  final typeId = 60;

  @override
  AppLimit read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppLimit(
      id: fields[0] as String,
      packageName: fields[1] as String,
      appName: fields[2] as String,
      dailyLimit: fields[3] as Duration,
      isEnabled: fields[4] as bool,
      createdAt: fields[5] as DateTime,
      updatedAt: fields[6] as DateTime?,
      createdByUserId: fields[7] as String,
      notifyWhenBlocked: fields[8] == null ? true : fields[8] as bool,
      autoBlock: fields[9] == null ? true : fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AppLimit obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.packageName)
      ..writeByte(2)
      ..write(obj.appName)
      ..writeByte(3)
      ..write(obj.dailyLimit)
      ..writeByte(4)
      ..write(obj.isEnabled)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt)
      ..writeByte(7)
      ..write(obj.createdByUserId)
      ..writeByte(8)
      ..write(obj.notifyWhenBlocked)
      ..writeByte(9)
      ..write(obj.autoBlock);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppLimitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
