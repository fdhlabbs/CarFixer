// lib/models/workshop.dart
class Workshop {
  final String id;            // e.g., WKS_0001
  final String name;
  final String location;
  final String? phone;
  final String? email;
  /// 'HH:mm' 24h format
  final String startTime;
  final String endTime;
  /// e.g., 'Mon–Sat', 'Daily'
  final String operatingDay;
  /// 1.0–5.0 (store as double)
  final double rating;
  final String imageUrl;

  const Workshop({
    required this.id,
    required this.name,
    required this.location,
    this.phone,
    this.email,
    required this.startTime,
    required this.endTime,
    required this.operatingDay,
    required this.rating,
    required this.imageUrl,
  });

  factory Workshop.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Workshop(
      id: (map['workshopID'] ?? docId) as String,
      name: map['workshopName'] as String,
      location: map['location'] as String,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      startTime: map['startTime'] as String,
      endTime: map['endTime'] as String,
      operatingDay: map['operatingDay'] as String,
      rating: (map['rating'] as num).toDouble(),
      imageUrl: map['imageUrl'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
    'workshopID': id,
    'workshopName': name,
    'location': location,
    'phone': phone,
    'email': email,
    'startTime': startTime,
    'endTime': endTime,
    'operatingDay': operatingDay,
    'rating': rating,
    'imageUrl': imageUrl,
  };

  int get startMinutes => _hhmmToMinutes(startTime);
  int get endMinutes => _hhmmToMinutes(endTime);

  static int _hhmmToMinutes(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    return h * 60 + m;
  }

  Workshop copyWith({
    String? id,
    String? name,
    String? location,
    String? phone,
    String? email,
    String? startTime,
    String? endTime,
    String? operatingDay,
    double? rating,
    String? imageUrl,
  }) {
    return Workshop(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      operatingDay: operatingDay ?? this.operatingDay,
      rating: rating ?? this.rating,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  String toString() =>
      'Workshop(id: $id, name: $name, rating: $rating, start: $startTime, end: $endTime, days: $operatingDay)';
}
