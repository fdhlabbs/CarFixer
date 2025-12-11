// lib/repositories/appointment_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/appointment.dart';
import '../model/appointment_services.dart';
import '../services/firebase_service.dart';

class AppointmentRepository {
  // CREATE OPERATIONS

  /// Create a new appointment with its associated services
  static Future<String> createAppointmentWithServices({
    required String workshopId,
    required String carId,
    required String userId,
    required DateTime scheduledDate,
    required String startTime,
    required String endTime,
    required List<String> serviceIds,
    String appointmentStatus = 'pending',
  }) async {
    try {
      final appointmentData = {
        'workshopId': workshopId,
        'carId': carId,
        'userId': userId,
        'scheduledDate': scheduledDate.toIso8601String(),
        'appointmentStatus': appointmentStatus,
        'startTime': startTime,
        'endTime': endTime,
        'createdAt': DateTime.now().toIso8601String(),
      };

      return await FirebaseService.createAppointmentWithServices(
        appointmentData: appointmentData,
        serviceIds: serviceIds,
      );
    } catch (e) {
      throw Exception('Failed to create appointment with services: $e');
    }
  }

  /// Create a new appointment
  static Future<String> createAppointment(Appointment appointment) async {
    try {
      return await FirebaseService.addAppointment(appointment.toMap());
    } catch (e) {
      throw Exception('Failed to create appointment: $e');
    }
  }

  // READ OPERATIONS

  /// Get appointment by ID
  static Future<Appointment?> getAppointmentById(String appointmentId) async {
    try {
      final doc = await FirebaseService.getAppointment(appointmentId);
      if (doc.exists) {
        return Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get appointment: $e');
    }
  }

  /// Get all appointments
  static Future<List<Appointment>> getAllAppointments() async {
    try {
      final snapshot = await FirebaseService.getAllAppointments();
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get all appointments: $e');
    }
  }

  /// Get appointments by user ID
  static Future<List<Appointment>> getAppointmentsByUserId(String userId) async {
    try {
      final snapshot = await FirebaseService.getAppointmentsByUser(userId);
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get appointments by user: $e');
    }
  }

  /// Get appointments by workshop ID
  static Future<List<Appointment>> getAppointmentsByWorkshopId(String workshopId) async {
    try {
      final snapshot = await FirebaseService.getAppointmentsByWorkshop(workshopId);
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get appointments by workshop: $e');
    }
  }

  /// Get appointments by status
  static Future<List<Appointment>> getAppointmentsByStatus(String status) async {
    try {
      final snapshot = await FirebaseService.getAppointmentsByStatus(status);
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get appointments by status: $e');
    }
  }

  /// Get upcoming appointments for a user
  static Future<List<Appointment>> getUpcomingAppointmentsByUserId(String userId) async {
    try {
      final snapshot = await FirebaseService.getUpcomingAppointmentsByUser(userId);
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get upcoming appointments: $e');
    }
  }

  /// Get appointments by date range
  static Future<List<Appointment>> getAppointmentsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
    String? userId,
    String? workshopId,
  }) async {
    try {
      final snapshot = await FirebaseService.getAppointmentsByDateRange(
        startDate,
        endDate,
        userId: userId,
        workshopId: workshopId,
      );
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get appointments by date range: $e');
    }
  }

  /// Get appointment with full details (workshop, car, user, services)
  static Future<Map<String, dynamic>?> getAppointmentWithDetails(String appointmentId) async {
    try {
      final result = await FirebaseService.getAppointmentWithDetails(appointmentId);
      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      throw Exception('Failed to get appointment with details: $e');
    }
  }

  /// Get user appointments with full details
  static Future<List<Map<String, dynamic>>> getUserAppointmentsWithDetails(String userId) async {
    try {
      return await FirebaseService.getUserAppointmentsWithDetails(userId);
    } catch (e) {
      throw Exception('Failed to get user appointments with details: $e');
    }
  }

  // UPDATE OPERATIONS

  /// Update appointment
  static Future<void> updateAppointment(Appointment appointment) async {
    try {
      await FirebaseService.updateAppointment(
        appointment.appointmentId,
        appointment.toMap(),
      );
    } catch (e) {
      throw Exception('Failed to update appointment: $e');
    }
  }

  /// Update appointment status
  static Future<void> updateAppointmentStatus(String appointmentId, String status) async {
    try {
      await FirebaseService.updateAppointmentStatus(appointmentId, status);
    } catch (e) {
      throw Exception('Failed to update appointment status: $e');
    }
  }

  // DELETE OPERATIONS

  /// Delete appointment (also deletes associated services)
  static Future<void> deleteAppointment(String appointmentId) async {
    try {
      await FirebaseService.deleteAppointment(appointmentId);
    } catch (e) {
      throw Exception('Failed to delete appointment: $e');
    }
  }

  // STREAM OPERATIONS

  /// Stream appointment by ID
  static Stream<Appointment?> getAppointmentStream(String appointmentId) {
    return FirebaseService.getAppointmentStream(appointmentId).map((snapshot) {
      if (snapshot.exists) {
        return Appointment.fromMap(snapshot.data() as Map<String, dynamic>, docId: snapshot.id);
      }
      return null;
    });
  }

  /// Stream appointments by user ID
  static Stream<List<Appointment>> getAppointmentsByUserStream(String userId) {
    return FirebaseService.getAppointmentsByUserStream(userId).map((snapshot) {
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    });
  }

  /// Stream upcoming appointments by user ID
  static Stream<List<Appointment>> getUpcomingAppointmentsByUserStream(String userId) {
    return FirebaseService.getUpcomingAppointmentsByUserStream(userId).map((snapshot) {
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    });
  }

  /// Stream appointments by status
  static Stream<List<Appointment>> getAppointmentsByStatusStream(String status) {
    return FirebaseService.getAppointmentsByStatusStream(status).map((snapshot) {
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    });
  }

  // UTILITY OPERATIONS

  /// Check if appointment exists
  static Future<bool> appointmentExists(String appointmentId) async {
    try {
      return await FirebaseService.appointmentExists(appointmentId);
    } catch (e) {
      throw Exception('Failed to check if appointment exists: $e');
    }
  }

  /// Get total appointment count
  static Future<int> getAppointmentCount() async {
    try {
      return await FirebaseService.getAppointmentCount();
    } catch (e) {
      throw Exception('Failed to get appointment count: $e');
    }
  }

  // APPOINTMENT SERVICE OPERATIONS

  /// Get services for an appointment
  static Future<List<AppointmentService>> getAppointmentServices(String appointmentId) async {
    try {
      final snapshot = await FirebaseService.getAppointmentServicesByAppointment(appointmentId);
      return snapshot.docs
          .map((doc) => AppointmentService.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get appointment services: $e');
    }
  }

  /// Add service to appointment
  static Future<String> addServiceToAppointment({
    required String appointmentId,
    required String serviceId,
  }) async {
    try {
      final appointmentServiceData = {
        'appointmentId': appointmentId,
        'serviceId': serviceId,
      };
      return await FirebaseService.addAppointmentService(appointmentServiceData);
    } catch (e) {
      throw Exception('Failed to add service to appointment: $e');
    }
  }

  /// Remove service from appointment
  static Future<void> removeServiceFromAppointment(String appointmentServiceId) async {
    try {
      await FirebaseService.deleteAppointmentService(appointmentServiceId);
    } catch (e) {
      throw Exception('Failed to remove service from appointment: $e');
    }
  }

  /// Get appointment services stream
  static Stream<List<AppointmentService>> getAppointmentServicesStream(String appointmentId) {
    return FirebaseService.getAppointmentServicesByAppointmentStream(appointmentId).map((snapshot) {
      return snapshot.docs
          .map((doc) => AppointmentService.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id))
          .toList();
    });
  }
}