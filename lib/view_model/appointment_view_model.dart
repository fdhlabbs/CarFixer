// lib/viewmodels/appointment_viewmodel.dart
import 'package:flutter/material.dart';

import '../model/appointment.dart';
import '../model/appointment_services.dart';
import '../repo/appointment_repository.dart';

class AppointmentViewModel extends ChangeNotifier {
  // State variables
  List<Appointment> _appointments = [];
  List<Map<String, dynamic>> _appointmentsWithDetails = [];
  Appointment? _selectedAppointment;
  Map<String, dynamic>? _selectedAppointmentWithDetails;
  List<AppointmentService> _appointmentServices = [];

  bool _isLoading = false;
  String? _error;

  // Getters
  List<Appointment> get appointments => _appointments;
  List<Map<String, dynamic>> get appointmentsWithDetails => _appointmentsWithDetails;
  Appointment? get selectedAppointment => _selectedAppointment;
  Map<String, dynamic>? get selectedAppointmentWithDetails => _selectedAppointmentWithDetails;
  List<AppointmentService> get appointmentServices => _appointmentServices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Helper getters
  List<Appointment> get upcomingAppointments => _appointments
      .where((appointment) =>
  appointment.scheduledDate.isAfter(DateTime.now()) &&
      appointment.appointmentStatus != 'cancelled')
      .toList();

  List<Appointment> get completedAppointments => _appointments
      .where((appointment) => appointment.appointmentStatus == 'completed')
      .toList();

  List<Appointment> get pendingAppointments => _appointments
      .where((appointment) => appointment.appointmentStatus == 'pending')
      .toList();

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // CREATE OPERATIONS

  /// Create a new appointment with services
  Future<String?> createAppointmentWithServices({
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
      _setLoading(true);
      _clearError();

      final appointmentId = await AppointmentRepository.createAppointmentWithServices(
        workshopId: workshopId,
        carId: carId,
        userId: userId,
        scheduledDate: scheduledDate,
        startTime: startTime,
        endTime: endTime,
        serviceIds: serviceIds,
        appointmentStatus: appointmentStatus,
      );

      // Refresh the appointments list
      await loadUserAppointments(userId);

      return appointmentId;
    } catch (e) {
      _setError('Failed to create appointment: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Create a new appointment
  Future<String?> createAppointment(Appointment appointment) async {
    try {
      _setLoading(true);
      _clearError();

      final appointmentId = await AppointmentRepository.createAppointment(appointment);

      // Add to local list
      final newAppointment = appointment.copyWith(appointmentId: appointmentId);
      _appointments.add(newAppointment);
      notifyListeners();

      return appointmentId;
    } catch (e) {
      _setError('Failed to create appointment: ${e.toString()}');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // READ OPERATIONS

  /// Load all appointments
  Future<void> loadAllAppointments() async {
    try {
      _setLoading(true);
      _clearError();

      _appointments = await AppointmentRepository.getAllAppointments();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load appointments: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load appointments by user ID
  Future<void> loadUserAppointments(String userId) async {
    try {
      _setLoading(true);
      _clearError();

      _appointments = await AppointmentRepository.getAppointmentsByUserId(userId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load user appointments: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load user appointments with full details
  Future<void> loadUserAppointmentsWithDetails(String userId) async {
    try {
      _setLoading(true);
      _clearError();

      _appointmentsWithDetails = await AppointmentRepository.getUserAppointmentsWithDetails(userId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load appointments with details: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load upcoming appointments for a user
  Future<void> loadUpcomingAppointments(String userId) async {
    try {
      _setLoading(true);
      _clearError();

      _appointments = await AppointmentRepository.getUpcomingAppointmentsByUserId(userId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load upcoming appointments: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load appointments by workshop ID
  Future<void> loadWorkshopAppointments(String workshopId) async {
    try {
      _setLoading(true);
      _clearError();

      _appointments = await AppointmentRepository.getAppointmentsByWorkshopId(workshopId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load workshop appointments: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load appointments by status
  Future<void> loadAppointmentsByStatus(String status) async {
    try {
      _setLoading(true);
      _clearError();

      _appointments = await AppointmentRepository.getAppointmentsByStatus(status);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load appointments by status: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load appointments by date range
  Future<void> loadAppointmentsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
    String? userId,
    String? workshopId,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      _appointments = await AppointmentRepository.getAppointmentsByDateRange(
        startDate: startDate,
        endDate: endDate,
        userId: userId,
        workshopId: workshopId,
      );
      notifyListeners();
    } catch (e) {
      _setError('Failed to load appointments by date range: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Get appointment by ID
  Future<void> loadAppointmentById(String appointmentId) async {
    try {
      _setLoading(true);
      _clearError();

      _selectedAppointment = await AppointmentRepository.getAppointmentById(appointmentId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load appointment: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Get appointment with full details
  Future<void> loadAppointmentWithDetails(String appointmentId) async {
    try {
      _setLoading(true);
      _clearError();

      _selectedAppointmentWithDetails = await AppointmentRepository.getAppointmentWithDetails(appointmentId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load appointment details: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  // UPDATE OPERATIONS

  /// Update appointment
  Future<bool> updateAppointment(Appointment appointment) async {
    try {
      _setLoading(true);
      _clearError();

      await AppointmentRepository.updateAppointment(appointment);

      // Update local list
      final index = _appointments.indexWhere((a) => a.appointmentId == appointment.appointmentId);
      if (index != -1) {
        _appointments[index] = appointment;
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update appointment: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update appointment status
  Future<bool> updateAppointmentStatus(String appointmentId, String status) async {
    try {
      _setLoading(true);
      _clearError();

      await AppointmentRepository.updateAppointmentStatus(appointmentId, status);

      // Update local list
      final index = _appointments.indexWhere((a) => a.appointmentId == appointmentId);
      if (index != -1) {
        _appointments[index] = _appointments[index].copyWith(appointmentStatus: status);
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update appointment status: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // DELETE OPERATIONS

  /// Delete appointment
  Future<bool> deleteAppointment(String appointmentId) async {
    try {
      _setLoading(true);
      _clearError();

      await AppointmentRepository.deleteAppointment(appointmentId);

      // Remove from local list
      _appointments.removeWhere((a) => a.appointmentId == appointmentId);
      notifyListeners();

      return true;
    } catch (e) {
      _setError('Failed to delete appointment: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Cancel appointment (update status to cancelled)
  Future<bool> cancelAppointment(String appointmentId) async {
    return await updateAppointmentStatus(appointmentId, 'cancelled');
  }

  /// Confirm appointment (update status to confirmed)
  Future<bool> confirmAppointment(String appointmentId) async {
    return await updateAppointmentStatus(appointmentId, 'confirmed');
  }

  /// Complete appointment (update status to completed)
  Future<bool> completeAppointment(String appointmentId) async {
    return await updateAppointmentStatus(appointmentId, 'completed');
  }

  // APPOINTMENT SERVICES OPERATIONS

  /// Load services for an appointment
  Future<void> loadAppointmentServices(String appointmentId) async {
    try {
      _setLoading(true);
      _clearError();

      _appointmentServices = await AppointmentRepository.getAppointmentServices(appointmentId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load appointment services: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Add service to appointment
  Future<bool> addServiceToAppointment({
    required String appointmentId,
    required String serviceId,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      await AppointmentRepository.addServiceToAppointment(
        appointmentId: appointmentId,
        serviceId: serviceId,
      );

      // Refresh appointment services
      await loadAppointmentServices(appointmentId);

      return true;
    } catch (e) {
      _setError('Failed to add service to appointment: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Remove service from appointment
  Future<bool> removeServiceFromAppointment(String appointmentServiceId) async {
    try {
      _setLoading(true);
      _clearError();

      await AppointmentRepository.removeServiceFromAppointment(appointmentServiceId);

      // Remove from local list
      _appointmentServices.removeWhere((service) => service.id == appointmentServiceId);
      notifyListeners();

      return true;
    } catch (e) {
      _setError('Failed to remove service from appointment: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // UTILITY METHODS

  /// Clear all data
  void clearData() {
    _appointments.clear();
    _appointmentsWithDetails.clear();
    _selectedAppointment = null;
    _selectedAppointmentWithDetails = null;
    _appointmentServices.clear();
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _clearError();
  }

  /// Refresh appointments for a user
  Future<void> refreshUserAppointments(String userId) async {
    await loadUserAppointments(userId);
  }

  /// Get appointment count by status
  int getAppointmentCountByStatus(String status) {
    return _appointments.where((appointment) => appointment.appointmentStatus == status).length;
  }

  /// Get appointments for today
  List<Appointment> getTodaysAppointments() {
    final today = DateTime.now();
    return _appointments.where((appointment) {
      return appointment.scheduledDate.year == today.year &&
          appointment.scheduledDate.month == today.month &&
          appointment.scheduledDate.day == today.day;
    }).toList();
  }

  /// Get appointments for this week
  List<Appointment> getThisWeeksAppointments() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return _appointments.where((appointment) {
      return appointment.scheduledDate.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
          appointment.scheduledDate.isBefore(endOfWeek.add(const Duration(days: 1)));
    }).toList();
  }

  /// Check if user has any pending appointments
  bool hasPendingAppointments() {
    return _appointments.any((appointment) => appointment.appointmentStatus == 'pending');
  }

  /// Get next upcoming appointment
  Appointment? getNextUpcomingAppointment() {
    final upcoming = upcomingAppointments;
    if (upcoming.isEmpty) return null;

    upcoming.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    return upcoming.first;
  }

  // STREAM SUBSCRIPTIONS (if needed for real-time updates)

  /// Subscribe to appointment updates
  Stream<List<Appointment>> subscribeToUserAppointments(String userId) {
    return AppointmentRepository.getAppointmentsByUserStream(userId);
  }

  /// Subscribe to upcoming appointments
  Stream<List<Appointment>> subscribeToUpcomingAppointments(String userId) {
    return AppointmentRepository.getUpcomingAppointmentsByUserStream(userId);
  }

  /// Subscribe to appointment services
  Stream<List<AppointmentService>> subscribeToAppointmentServices(String appointmentId) {
    return AppointmentRepository.getAppointmentServicesStream(appointmentId);
  }
}
