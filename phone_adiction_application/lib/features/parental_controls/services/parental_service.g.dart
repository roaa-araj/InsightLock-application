// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parental_service.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ChildProfileAdapter extends TypeAdapter<ChildProfile> {
  @override
  final typeId = 3;

  @override
  ChildProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChildProfile(
      id: fields[0] as String,
      name: fields[1] as String,
      dateOfBirth: fields[2] as DateTime,
      profilePicture: fields[3] as String?,
      restrictedApps: fields[4] == null
          ? const []
          : (fields[4] as List).cast<String>(),
      appLimits: fields[5] == null
          ? const {}
          : (fields[5] as Map).cast<String, Duration>(),
      dailyScreenTimeLimit: fields[6] == null
          ? const Duration(hours: 2)
          : fields[6] as Duration,
      allowedTimes: fields[7] == null
          ? const []
          : (fields[7] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, ChildProfile obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.dateOfBirth)
      ..writeByte(3)
      ..write(obj.profilePicture)
      ..writeByte(4)
      ..write(obj.restrictedApps)
      ..writeByte(5)
      ..write(obj.appLimits)
      ..writeByte(6)
      ..write(obj.dailyScreenTimeLimit)
      ..writeByte(7)
      ..write(obj.allowedTimes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChildProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
