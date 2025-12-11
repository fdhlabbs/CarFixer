// lib/models/service.dart
class Service {
  final String id;              // e.g., SRV_0001
  final String name;
  final String serviceCategoryID; // FK -> service_category.serviceCategoryID
  final double price;           // MYR
  final int durationMinutes;    // minutes
  final String? description;

  const Service({
    required this.id,
    required this.name,
    required this.serviceCategoryID,
    required this.price,
    required this.durationMinutes,
    this.description,
  });

  factory Service.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Service(
      id: (map['serviceID'] ?? docId) as String,
      name: map['serviceName'] as String,
      serviceCategoryID: map['serviceCategoryID'] as String,
      price: (map['price'] as num).toDouble(),
      durationMinutes: (map['durationMinutes'] as num).toInt(),
      description: map['description'] as String?,
    );
    // Note: expects the same field names as in your seeder.
  }

  Map<String, dynamic> toMap() => {
    'serviceID': id,
    'serviceName': name,
    'serviceCategoryID': serviceCategoryID,
    'price': price,
    'durationMinutes': durationMinutes,
    'description': description,
  };

  Service copyWith({
    String? id,
    String? name,
    String? serviceCategoryID,
    double? price,
    int? durationMinutes,
    String? description,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      serviceCategoryID: serviceCategoryID ?? this.serviceCategoryID,
      price: price ?? this.price,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      description: description ?? this.description,
    );
  }

  @override
  String toString() =>
      'Service(id: $id, name: $name, cat: $serviceCategoryID, price: $price, duration: $durationMinutes)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Service &&
              other.id == id &&
              other.name == name &&
              other.serviceCategoryID == serviceCategoryID &&
              other.price == price &&
              other.durationMinutes == durationMinutes &&
              other.description == description;

  @override
  int get hashCode =>
      Object.hash(id, name, serviceCategoryID, price, durationMinutes, description);
}
