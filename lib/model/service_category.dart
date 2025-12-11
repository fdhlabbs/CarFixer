// lib/models/service_category.dart
class ServiceCategory {
  final String id;   // e.g., SCG_0001
  final String name;

  const ServiceCategory({
    required this.id,
    required this.name,
  });

  factory ServiceCategory.fromMap(Map<String, dynamic> map, {String? docId}) {
    return ServiceCategory(
      id: (map['serviceCategoryID'] ?? docId) as String,
      name: map['serviceCategoryName'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
    'serviceCategoryID': id,
    'serviceCategoryName': name,
  };

  ServiceCategory copyWith({String? id, String? name}) =>
      ServiceCategory(id: id ?? this.id, name: name ?? this.name);

  @override
  String toString() => 'ServiceCategory(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ServiceCategory && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
