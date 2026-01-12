// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'location_preset_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LocationPresetHiveModelAdapter
    extends TypeAdapter<LocationPresetHiveModel> {
  @override
  final int typeId = 4;

  @override
  LocationPresetHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LocationPresetHiveModel(
      name: fields[0] as String,
      latitude: fields[1] as double,
      longitude: fields[2] as double,
      iconCodePoint: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, LocationPresetHiveModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.latitude)
      ..writeByte(2)
      ..write(obj.longitude)
      ..writeByte(3)
      ..write(obj.iconCodePoint);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationPresetHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
