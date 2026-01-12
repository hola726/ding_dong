import 'package:hive/hive.dart';
import 'package:flutter/material.dart';

part 'location_preset_hive_model.g.dart';

@HiveType(typeId: 4)
class LocationPresetHiveModel extends HiveObject {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final double latitude;

  @HiveField(2)
  final double longitude;

  @HiveField(3)
  final int iconCodePoint;

  LocationPresetHiveModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.iconCodePoint,
  });
}
