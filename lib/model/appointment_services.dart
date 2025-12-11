// lib/models/appointment_service.dart
class AppointmentService {
  final String id;
  final String appointmentId;
  final String serviceId;

  const AppointmentService({
    required this.id,
    required this.appointmentId,
    required this.serviceId,
  });

  factory AppointmentService.fromMap(Map<String, dynamic> map, {String? docId}) {
    return AppointmentService(
      id: docId ?? (map['id'] as String?) ?? '',
      appointmentId: (map['appointmentId'] as String?) ?? '',
      serviceId: (map['serviceId'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'appointmentId': appointmentId,
    'serviceId': serviceId,
  };

  AppointmentService copyWith({
    String? id,
    String? appointmentId,
    String? serviceId,
  }) {
    return AppointmentService(
      id: id ?? this.id,
      appointmentId: appointmentId ?? this.appointmentId,
      serviceId: serviceId ?? this.serviceId,
    );
  }

  @override
  String toString() =>
      'AppointmentService(id: $id, appointmentId: $appointmentId, serviceId: $serviceId)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is AppointmentService &&
              other.id == id &&
              other.appointmentId == appointmentId &&
              other.serviceId == serviceId;

  @override
  int get hashCode => Object.hash(id, appointmentId, serviceId);
}