// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'diagnostic_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DiagnosticRecordAdapter extends TypeAdapter<DiagnosticRecord> {
  @override
  final int typeId = 0;

  @override
  DiagnosticRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DiagnosticRecord(
      id: fields[0] as String,
      date: fields[1] as String,
      imagePath: fields[2] as String,
      aiResult: fields[3] as String,
      cultureName: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DiagnosticRecord obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.imagePath)
      ..writeByte(3)
      ..write(obj.aiResult)
      ..writeByte(4)
      ..write(obj.cultureName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DiagnosticRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
