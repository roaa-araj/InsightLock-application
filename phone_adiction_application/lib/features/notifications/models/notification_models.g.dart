// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NotificationSettingsAdapter extends TypeAdapter<NotificationSettings> {
  @override
  final typeId = 6;

  @override
  NotificationSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NotificationSettings(
      usageRemindersEnabled: fields[0] == null ? true : fields[0] as bool,
      breakRemindersEnabled: fields[1] == null ? true : fields[1] as bool,
      parentalAlertsEnabled: fields[2] == null ? true : fields[2] as bool,
      dailyReportsEnabled: fields[3] == null ? true : fields[3] as bool,
      breakReminderInterval: fields[4] == null
          ? 60
          : (fields[4] as num).toInt(),
      dailyReportTime: fields[5] == null ? 20 : (fields[5] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, NotificationSettings obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.usageRemindersEnabled)
      ..writeByte(1)
      ..write(obj.breakRemindersEnabled)
      ..writeByte(2)
      ..write(obj.parentalAlertsEnabled)
      ..writeByte(3)
      ..write(obj.dailyReportsEnabled)
      ..writeByte(4)
      ..write(obj.breakReminderInterval)
      ..writeByte(5)
      ..write(obj.dailyReportTime);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class NotificationHistoryAdapter extends TypeAdapter<NotificationHistory> {
  @override
  final typeId = 7;

  @override
  NotificationHistory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NotificationHistory(
      id: fields[0] as String,
      title: fields[1] as String,
      body: fields[2] as String,
      sentAt: fields[3] as DateTime,
      type: fields[4] as String,
      wasRead: fields[5] == null ? false : fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationHistory obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.body)
      ..writeByte(3)
      ..write(obj.sentAt)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.wasRead);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationHistoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
