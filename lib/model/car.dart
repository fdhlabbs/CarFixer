class Car {
  final String carId;
  final String plateNumber;
  final String brand;
  final String model;
  final int? year;
  final String? color;
  final String userId;
  final bool isDefault;

  const Car({
    required this.carId,
    required this.plateNumber,
    required this.userId,
    required this.brand,
    required this.model,
    this.year,
    this.color,
    this.isDefault = false,
  });

  factory Car.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Car(
      carId: docId ?? map['carID'] ?? '',
      plateNumber: map['plateNumber'] ?? '',
      userId: map['userId'] ?? '',
      brand: map['brand'] ?? '',
      model: map['model'] ?? '',
      year: map['year'] as int?,
      color: map['color'] as String?,
      isDefault: map['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'carID': carId,
    'plateNumber': plateNumber,
    'userId': userId,
    'brand': brand,
    'model': model,
    'year': year,
    'color': color,
    'isDefault': isDefault,
  };

  Car copyWith({
    String? carId,
    String? plateNumber,
    String? userId,
    String? brand,
    String? model,
    int? year,
    String? color,
    bool? isDefault,
  }) {
    return Car(
      carId: carId ?? this.carId,
      plateNumber: plateNumber ?? this.plateNumber,
      userId: userId ?? this.userId,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      color: color ?? this.color,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  String toString() => 'Car(carId: $carId, plate: $plateNumber, isDefault: $isDefault)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Car &&
              other.carId == carId &&
              other.plateNumber == plateNumber;

  @override
  int get hashCode => Object.hash(carId, plateNumber);
}