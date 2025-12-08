import 'package:equatable/equatable.dart';

class LocationTrigger extends Equatable {
  final double latitude;
  final double longitude;
  final double radius; // meters
  final bool triggersOnEnter;
  final String? address;

  const LocationTrigger({
    required this.latitude,
    required this.longitude,
    this.radius = 100.0,
    this.triggersOnEnter = true,
    this.address,
  });

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    radius,
    triggersOnEnter,
    address,
  ];
}
