import 'package:equatable/equatable.dart';

class Tag extends Equatable {
  final String id;
  final String name;
  final String colorHex;

  const Tag({required this.id, required this.name, required this.colorHex});

  @override
  List<Object> get props => [id, name, colorHex];
}
