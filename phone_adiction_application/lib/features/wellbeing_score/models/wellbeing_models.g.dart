// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wellbeing_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WellbeingScoreAdapter extends TypeAdapter<WellbeingScore> {
  @override
  final typeId = 8;

  @override
  WellbeingScore read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WellbeingScore(
      id: fields[0] as String,
      score: (fields[1] as num).toInt(),
      date: fields[2] as DateTime,
      breakdown: (fields[3] as Map).cast<String, double>(),
      insights: (fields[4] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, WellbeingScore obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.score)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.breakdown)
      ..writeByte(4)
      ..write(obj.insights);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WellbeingScoreAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WellbeingInsightAdapter extends TypeAdapter<WellbeingInsight> {
  @override
  final typeId = 26;

  @override
  WellbeingInsight read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WellbeingInsight(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      category: fields[3] as String,
      priority: (fields[4] as num).toInt(),
      generatedAt: fields[5] as DateTime,
      wasRead: fields[6] == null ? false : fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, WellbeingInsight obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.generatedAt)
      ..writeByte(6)
      ..write(obj.wasRead);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WellbeingInsightAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AgeGroupAdapter extends TypeAdapter<AgeGroup> {
  @override
  final typeId = 9;

  @override
  AgeGroup read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return AgeGroup.child;
      case 1:
        return AgeGroup.teen;
      case 2:
        return AgeGroup.youngAdult;
      case 3:
        return AgeGroup.adult;
      case 4:
        return AgeGroup.middleAge;
      case 5:
        return AgeGroup.senior;
      default:
        return AgeGroup.child;
    }
  }

  @override
  void write(BinaryWriter writer, AgeGroup obj) {
    switch (obj) {
      case AgeGroup.child:
        writer.writeByte(0);
      case AgeGroup.teen:
        writer.writeByte(1);
      case AgeGroup.youngAdult:
        writer.writeByte(2);
      case AgeGroup.adult:
        writer.writeByte(3);
      case AgeGroup.middleAge:
        writer.writeByte(4);
      case AgeGroup.senior:
        writer.writeByte(5);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgeGroupAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
