import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String name;
  final int colorValue; // couleur au format ARGB (ex. 0xFF2196F3)
  final DateTime createdAt;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, name, colorValue, createdAt];
}
