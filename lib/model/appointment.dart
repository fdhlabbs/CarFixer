// lib/models/appointment.dart
class Appointment {
  final String appointmentId;
  final String workshopId;
  final String carId;
  final String userId;
  final DateTime scheduledDate;
  final String appointmentStatus;
  final String startTime;
  final String endTime;
  final DateTime createdAt;

  const Appointment({
    required this.appointmentId,
    required this.workshopId,
    required this.carId,
    required this.userId,
    required this.scheduledDate,
    required this.appointmentStatus,
    required this.startTime,
    required this.endTime,
    required this.createdAt,
  });

  factory Appointment.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Appointment(
      // Fix: Handle null values properly with explicit null checks
      appointmentId: docId ?? (map['appointmentId'] as String?) ?? '',
      workshopId: (map['workshopId'] as String?) ?? '',
      carId: (map['carId'] as String?) ?? '',
      userId: (map['userId'] as String?) ?? '',
      // Fix: Handle potential null DateTime parsing
      scheduledDate: DateTime.parse((map['scheduledDate'] as String?) ?? DateTime.now().toIso8601String()),
      appointmentStatus: (map['appointmentStatus'] as String?) ?? 'pending',
      startTime: (map['startTime'] as String?) ?? '',
      endTime: (map['endTime'] as String?) ?? '',
      // Fix: Handle potential null DateTime parsing
      createdAt: DateTime.parse((map['createdAt'] as String?) ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() => {
    'appointmentId': appointmentId,
    'workshopId': workshopId,
    'carId': carId,
    'userId': userId,
    'scheduledDate': scheduledDate.toIso8601String(),
    'appointmentStatus': appointmentStatus,
    'startTime': startTime,
    'endTime': endTime,
    'createdAt': createdAt.toIso8601String(),
  };

  Appointment copyWith({
    String? appointmentId,
    String? workshopId,
    String? carId,
    String? userId,
    DateTime? scheduledDate,
    String? appointmentStatus,
    String? startTime,
    String? endTime,
    DateTime? createdAt,
  }) {
    return Appointment(
      appointmentId: appointmentId ?? this.appointmentId,
      workshopId: workshopId ?? this.workshopId,
      carId: carId ?? this.carId,
      userId: userId ?? this.userId,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      appointmentStatus: appointmentStatus ?? this.appointmentStatus,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'Appointment(id: $appointmentId, workshop: $workshopId, status: $appointmentStatus, date: $scheduledDate)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Appointment &&
              other.appointmentId == appointmentId;

  @override
  int get hashCode => appointmentId.hashCode;
}