// lib/view_model/notification_view_model.dart
import 'package:flutter/material.dart' hide Notification;
import 'dart:async';
import '../model/notification.dart';
import '../model/appointment.dart';
import '../repo/appointment_repository.dart';
import '../repo/notification_repository.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class NotificationViewModel extends ChangeNotifier {
  // State variables
  List<Notification> _notifications = [];
  List<Notification> _unreadNotifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;

  // Stream subscriptions
  StreamSubscription<List<Notification>>? _notificationsSubscription;
  StreamSubscription<int>? _unreadCountSubscription;
  Timer? _schedulerTimer;
  Set<String> _processedReminders = {}; // Track sent reminders
  Set<String> _processedOverdueChecks = {}; // Track overdue checks

  // Getters
  List<Notification> get notifications => _notifications;
  List<Notification> get unreadNotifications => _unreadNotifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Helper getters
  List<Notification> get appointmentNotifications =>
      _notifications.where((n) => n.type == 'appointment').toList();

  List<Notification> get reminderNotifications =>
      _notifications.where((n) => n.type == 'reminder').toList();

  List<Notification> get systemNotifications =>
      _notifications.where((n) => n.type == 'system').toList();

  List<Notification> get highPriorityNotifications =>
      _notifications.where((n) => n.priority == 'high').toList();

  List<Notification> get todaysNotifications {
    final today = DateTime.now();
    return _notifications.where((notification) {
      return notification.createdAt.year == today.year &&
          notification.createdAt.month == today.month &&
          notification.createdAt.day == today.day;
    }).toList();
  }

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

  // INITIALIZATION AND CLEANUP

  /// Initialize notification system for a user
  Future<void> initializeForUser(String userId) async {
    try {
      _clearError();

      // Validate userId
      if (userId.isEmpty) {
        throw Exception('Invalid user ID');
      }

      // Load initial data with error handling
      await loadNotifications(userId);

      // Only set up streams if loading was successful
      if (_error == null) {
        _setupNotificationStreams(userId);
        _startAutomatedScheduler(userId);
      }
    } catch (e) {
      _setError('Failed to initialize notifications: ${e.toString()}');
    }
  }

  /// Clean up resources
  void dispose() {
    _notificationsSubscription?.cancel();
    _unreadCountSubscription?.cancel();
    _schedulerTimer?.cancel();
    super.dispose();
  }

  /// Set up real-time streams
  void _setupNotificationStreams(String userId) {
    // Listen to notifications
    _notificationsSubscription =
        NotificationRepository.getNotificationsStream(userId).listen(
              (notifications) {
            _notifications = notifications;
            _unreadNotifications =
                notifications.where((n) => n.isUnread).toList();
            notifyListeners();
          },
          onError: (error) {
            _setError('Failed to listen to notifications: ${error.toString()}');
          },
        );

    // Listen to unread count
    _unreadCountSubscription =
        NotificationRepository.getUnreadCountStream(userId).listen(
              (count) {
            _unreadCount = count;
            notifyListeners();
          },
          onError: (error) {
            _setError('Failed to listen to unread count: ${error.toString()}');
          },
        );
  }

  // AUTOMATED SCHEDULING SYSTEM

  /// Start the automated scheduler that checks appointments every 5 minutes
  void _startAutomatedScheduler(String userId) {
    _schedulerTimer?.cancel();
    _schedulerTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _runScheduledTasks(userId);
    });

    // Run immediately on startup
    Future.microtask(() => _runScheduledTasks(userId));
  }

  /// Main scheduler that runs all appointment-related tasks
  Future<void> _runScheduledTasks(String userId) async {
    try {
      debugPrint('Running automated scheduler tasks for user: $userId');

      // Get all upcoming and confirmed appointments
      final appointments = await AppointmentRepository.getAppointmentsByUserId(userId);
      final now = DateTime.now();

      for (final appointment in appointments) {
        await _processAppointmentScheduling(appointment, now);
      }

    } catch (e) {
      debugPrint('Error in automated scheduler: $e');
    }
  }

  /// Process individual appointment for reminders and status updates
  Future<void> _processAppointmentScheduling(Appointment appointment, DateTime now) async {
    try {
      final appointmentDateTime = _getAppointmentDateTime(appointment);
      final endDateTime = _getAppointmentEndDateTime(appointment);

      // 1. Check for overdue appointments (past end time and not completed/cancelled)
      await _checkAndUpdateOverdueStatus(appointment, endDateTime, now);

      // 2. Send day-of reminders (morning of appointment)
      await _sendDayOfReminder(appointment, appointmentDateTime, now);

      // 3. Send 30-minute reminders
      await _send30MinuteReminder(appointment, appointmentDateTime, now);

    } catch (e) {
      debugPrint('Error processing appointment ${appointment.appointmentId}: $e');
    }
  }

  /// Check and update appointment status to overdue if needed
  Future<void> _checkAndUpdateOverdueStatus(Appointment appointment, DateTime endDateTime, DateTime now) async {
    // Only check appointments that are confirmed or pending
    if (!['confirmed', 'pending'].contains(appointment.appointmentStatus.toLowerCase())) {
      return;
    }

    // Check if appointment end time has passed
    if (now.isAfter(endDateTime)) {
      final overdueKey = '${appointment.appointmentId}_overdue';

      // Avoid duplicate overdue processing
      if (_processedOverdueChecks.contains(overdueKey)) {
        return;
      }

      debugPrint('Marking appointment ${appointment.appointmentId} as overdue');

      // Update appointment status to overdue
      await AppointmentRepository.updateAppointmentStatus(appointment.appointmentId, 'overdue');

      // Send overdue notification
      await NotificationService.handleAppointmentOverdue(appointmentId: appointment.appointmentId);

      // Mark as processed
      _processedOverdueChecks.add(overdueKey);

      debugPrint('Successfully marked appointment ${appointment.appointmentId} as overdue');
    }
  }

  /// Send day-of appointment reminder (8 AM on appointment day)
  Future<void> _sendDayOfReminder(Appointment appointment, DateTime appointmentDateTime, DateTime now) async {
    final appointmentDate = DateTime(
      appointmentDateTime.year,
      appointmentDateTime.month,
      appointmentDateTime.day,
    );

    final today = DateTime(now.year, now.month, now.day);
    final morningTime = DateTime(now.year, now.month, now.day, 8, 0); // 8 AM

    // Check if it's the day of the appointment and after 8 AM
    if (appointmentDate.isAtSameMomentAs(today) && now.isAfter(morningTime)) {
      final dayReminderKey = '${appointment.appointmentId}_day_reminder';

      // Avoid duplicate day reminders
      if (_processedReminders.contains(dayReminderKey)) {
        return;
      }

      // Only send for confirmed appointments
      if (appointment.appointmentStatus.toLowerCase() != 'confirmed') {
        return;
      }

      debugPrint('Sending day-of reminder for appointment ${appointment.appointmentId}');

      try {
        // Get workshop details
        final appointmentDetails = await AppointmentRepository.getAppointmentWithDetails(appointment.appointmentId);
        final workshopName = appointmentDetails?['workshop']?['workshopName'] as String? ?? 'the workshop';

        await NotificationService.createDayOfAppointmentReminder(
          userId: appointment.userId,
          appointmentId: appointment.appointmentId,
          workshopName: workshopName,
          appointmentDate: appointment.scheduledDate,
          timeSlot: '${appointment.startTime} - ${appointment.endTime}',
        );

        // Mark as processed
        _processedReminders.add(dayReminderKey);

        debugPrint('Successfully sent day-of reminder for appointment ${appointment.appointmentId}');
      } catch (e) {
        debugPrint('Error sending day-of reminder: $e');
      }
    }
  }

  /// Send 30-minute reminder before appointment
  Future<void> _send30MinuteReminder(Appointment appointment, DateTime appointmentDateTime, DateTime now) async {
    final timeDifference = appointmentDateTime.difference(now);
    final minutesUntilAppointment = timeDifference.inMinutes;

    // Send reminder if appointment is within 25-35 minutes (buffer for timer intervals)
    if (minutesUntilAppointment <= 35 && minutesUntilAppointment >= 25) {
      final reminderKey = '${appointment.appointmentId}_30min_reminder';

      // Avoid duplicate reminders
      if (_processedReminders.contains(reminderKey)) {
        return;
      }

      // Only send for confirmed appointments
      if (appointment.appointmentStatus.toLowerCase() != 'confirmed') {
        return;
      }

      debugPrint('Sending 30-minute reminder for appointment ${appointment.appointmentId}');

      try {
        // Get workshop details
        final appointmentDetails = await AppointmentRepository.getAppointmentWithDetails(appointment.appointmentId);
        final workshopName = appointmentDetails?['workshop']?['workshopName'] as String? ?? 'the workshop';

        await NotificationService.createAppointmentReminder(
          userId: appointment.userId,
          appointmentId: appointment.appointmentId,
          workshopName: workshopName,
          appointmentDate: appointment.scheduledDate,
          timeSlot: '${appointment.startTime} - ${appointment.endTime}',
          minutesUntilAppointment: minutesUntilAppointment,
        );

        // Mark as processed
        _processedReminders.add(reminderKey);

        debugPrint('Successfully sent 30-minute reminder for appointment ${appointment.appointmentId}');
      } catch (e) {
        debugPrint('Error sending 30-minute reminder: $e');
      }
    }
  }

  /// Helper method to get appointment start DateTime
  DateTime _getAppointmentDateTime(Appointment appointment) {
    final timeParts = appointment.startTime.split(':');
    return DateTime(
      appointment.scheduledDate.year,
      appointment.scheduledDate.month,
      appointment.scheduledDate.day,
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );
  }

  /// Helper method to get appointment end DateTime
  DateTime _getAppointmentEndDateTime(Appointment appointment) {
    final timeParts = appointment.endTime.split(':');
    return DateTime(
      appointment.scheduledDate.year,
      appointment.scheduledDate.month,
      appointment.scheduledDate.day,
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );
  }

  /// Clear processed reminders (call this periodically to prevent memory buildup)
  void clearProcessedReminders() {
    _processedReminders.clear();
    _processedOverdueChecks.clear();
    debugPrint('Cleared processed reminders cache');
  }

  // CREATE OPERATIONS

  /// Create appointment status notification
  Future<bool> createAppointmentStatusNotification({
    required String userId,
    required String appointmentId,
    required String status,
    required String workshopName,
    required DateTime appointmentDate,
    required String timeSlot,
  }) async {
    try {
      _clearError();

      // Check if notification already exists to prevent duplicates
      final exists = await NotificationRepository.appointmentNotificationExists(
          userId,
          appointmentId,
          status
      );

      if (exists) {
        return true; // Already exists, no need to create
      }

      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: status,
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      return true;
    } catch (e) {
      _setError('Failed to create appointment notification: ${e.toString()}');
      return false;
    }
  }

  /// Create reminder notification
  Future<bool> createReminderNotification({
    required String userId,
    required String appointmentId,
    required String workshopName,
    required DateTime appointmentDate,
    required String timeSlot,
    required int minutesUntilAppointment,
  }) async {
    try {
      _clearError();

      await NotificationRepository.createReminderNotification(
        userId: userId,
        appointmentId: appointmentId,
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
        minutesUntilAppointment: minutesUntilAppointment,
      );

      return true;
    } catch (e) {
      _setError('Failed to create reminder notification: ${e.toString()}');
      return false;
    }
  }

  /// Create custom notification
  Future<bool> createCustomNotification({
    required String userId,
    required String title,
    required String message,
    String type = 'system',
    String priority = 'medium',
    Map<String, dynamic>? data,
  }) async {
    try {
      _clearError();

      final notification = Notification(
        id: '',
        userId: userId,
        title: title,
        message: message,
        type: type,
        priority: priority,
        data: data,
        createdAt: DateTime.now(),
      );

      await NotificationRepository.createNotification(notification);
      return true;
    } catch (e) {
      _setError('Failed to create notification: ${e.toString()}');
      return false;
    }
  }

  // READ OPERATIONS

  /// Load notifications for a user
  Future<void> loadNotifications(String userId) async {
    try {
      _setLoading(true);
      _clearError();

      // Validate userId before making the query
      if (userId.isEmpty) {
        throw Exception('User ID is required');
      }

      // Check if user exists in Firestore first
      final userExists = await _checkUserExists(userId);
      if (!userExists) {
        throw Exception('User not found. Please log in again.');
      }

      _notifications = await NotificationRepository.getNotificationsByUserId(userId);
      _unreadNotifications = _notifications.where((n) => n.isUnread).toList();
      _unreadCount = _unreadNotifications.length;

      notifyListeners();
    } catch (e) {
      // Handle specific Firestore errors
      String errorMessage = 'Failed to load notifications';

      if (e.toString().contains('failed-precondition')) {
        errorMessage = 'Database index is being created. Please wait a moment and try again.';
      } else if (e.toString().contains('permission-denied')) {
        errorMessage = 'Permission denied. Please log in again.';
      } else if (e.toString().contains('unavailable')) {
        errorMessage = 'Service temporarily unavailable. Please check your connection.';
      } else {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }

      _setError(errorMessage);
    } finally {
      _setLoading(false);
    }
  }

  /// Check if user exists in Firestore
  Future<bool> _checkUserExists(String userId) async {
    try {
      final userDoc = await FirebaseService.getUser(userId);
      return userDoc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Load notifications by type
  Future<void> loadNotificationsByType(String userId, String type) async {
    try {
      _setLoading(true);
      _clearError();

      final typeNotifications = await NotificationRepository
          .getNotificationsByType(userId, type);
      // Update only the notifications of this type
      _notifications.removeWhere((n) => n.type == type);
      _notifications.addAll(typeNotifications);
      _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      _unreadNotifications = _notifications.where((n) => n.isUnread).toList();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load notifications by type: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load more notifications (pagination)
  Future<void> loadMoreNotifications(String userId) async {
    try {
      _clearError();

      if (_notifications.isEmpty) return;

      // Get last notification for pagination
      final lastDoc = await NotificationRepository.getNotificationById(
          _notifications.last.id);

      final moreNotifications = await NotificationRepository
          .getNotificationsPaginated(
        userId: userId,
        limit: 20,
      );

      if (moreNotifications.isNotEmpty) {
        _notifications.addAll(moreNotifications);
        _unreadNotifications = _notifications.where((n) => n.isUnread).toList();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to load more notifications: ${e.toString()}');
    }
  }

  // UPDATE OPERATIONS

  /// Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      _clearError();

      await NotificationRepository.markAsRead(notificationId);

      // Update local state
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(
          status: 'read',
          readAt: DateTime.now(),
        );
        _unreadNotifications = _notifications.where((n) => n.isUnread).toList();
        _unreadCount = _unreadNotifications.length;
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to mark notification as read: ${e.toString()}');
      return false;
    }
  }

  /// Mark all notifications as read
  Future<bool> markAllAsRead(String userId) async {
    try {
      _clearError();

      await NotificationRepository.markAllAsRead(userId);

      // Update local state
      _notifications = _notifications.map((n) =>
          n.copyWith(
            status: 'read',
            readAt: DateTime.now(),
          )).toList();
      _unreadNotifications.clear();
      _unreadCount = 0;
      notifyListeners();

      return true;
    } catch (e) {
      _setError('Failed to mark all notifications as read: ${e.toString()}');
      return false;
    }
  }

  // DELETE OPERATIONS

  /// Delete notification
  Future<bool> deleteNotification(String notificationId) async {
    try {
      _clearError();

      await NotificationRepository.deleteNotification(notificationId);

      // Update local state
      _notifications.removeWhere((n) => n.id == notificationId);
      _unreadNotifications = _notifications.where((n) => n.isUnread).toList();
      _unreadCount = _unreadNotifications.length;
      notifyListeners();

      return true;
    } catch (e) {
      _setError('Failed to delete notification: ${e.toString()}');
      return false;
    }
  }

  /// Clear old notifications (older than specified days)
  Future<bool> clearOldNotifications(String userId, {int daysOld = 30}) async {
    try {
      _clearError();

      await NotificationRepository.deleteOldNotifications(userId, daysOld);
      await loadNotifications(userId); // Refresh the list

      return true;
    } catch (e) {
      _setError('Failed to clear old notifications: ${e.toString()}');
      return false;
    }
  }

  // APPOINTMENT STATUS CHANGE HANDLERS

  /// Handle appointment status change - creates appropriate notifications (ONLY FROM ADMIN PANEL)
  Future<void> handleAppointmentStatusChange({
    required String userId,
    required String appointmentId,
    required String newStatus,
    required String workshopName,
    required DateTime appointmentDate,
    required String timeSlot,
  }) async {
    // Check if this status notification already exists to prevent duplicates
    final existingNotifications = await NotificationRepository.getNotificationsByUserId(userId);
    final hasExistingStatusNotification = existingNotifications.any((notification) =>
    notification.type == 'appointment' &&
        notification.data?['appointmentId'] == appointmentId &&
        notification.data?['status'] == newStatus);

    if (hasExistingStatusNotification) {
      debugPrint('Status notification already exists for appointment $appointmentId with status $newStatus');
      return;
    }

    await createAppointmentStatusNotification(
      userId: userId,
      appointmentId: appointmentId,
      status: newStatus,
      workshopName: workshopName,
      appointmentDate: appointmentDate,
      timeSlot: timeSlot,
    );
  }

  /// Handle status changes from Firebase listener (admin actions)
  Future<void> handleFirebaseStatusChange({
    required String appointmentId,
    required String newStatus,
  }) async {
    try {
      debugPrint('🔄 Handling Firebase status change for appointment: $appointmentId to $newStatus');

      // Get appointment details
      final appointmentDetails = await AppointmentRepository.getAppointmentWithDetails(appointmentId);
      if (appointmentDetails == null) return;

      final appointment = appointmentDetails['appointment'] as Map<String, dynamic>?;
      final workshop = appointmentDetails['workshop'] as Map<String, dynamic>?;

      if (appointment == null) return;

      final userId = appointment['userId'] as String?;
      if (userId == null) return;

      final workshopName = workshop?['workshopName'] as String? ?? 'the workshop';
      final appointmentDate = DateTime.parse(appointment['scheduledDate'] as String);
      final timeSlot = '${appointment['startTime']} - ${appointment['endTime']}';

      // Handle the status change (creates notification only if it doesn't exist)
      await handleAppointmentStatusChange(
        userId: userId,
        appointmentId: appointmentId,
        newStatus: newStatus,
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

    } catch (e) {
      debugPrint('Error handling Firebase status change: $e');
    }
  }

  // UTILITY METHODS

  /// Clear all data
  void clearData() {
    _notifications.clear();
    _unreadNotifications.clear();
    _unreadCount = 0;
    _error = null;
    _isLoading = false;
    _processedReminders.clear();
    _processedOverdueChecks.clear();
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _clearError();
  }

  /// Refresh notifications
  Future<void> refreshNotifications(String userId) async {
    await loadNotifications(userId);
  }

  /// Get notifications count by type
  int getNotificationCountByType(String type) {
    return _notifications
        .where((n) => n.type == type)
        .length;
  }

  /// Check if there are any high priority unread notifications
  bool hasHighPriorityUnread() {
    return _unreadNotifications.any((n) => n.priority == 'high');
  }

  /// Get notification by appointment ID
  Notification? getNotificationByAppointmentId(String appointmentId) {
    try {
      return _notifications.firstWhere(
            (n) => n.data?['appointmentId'] == appointmentId,
      );
    } catch (e) {
      return null;
    }
  }

  /// Format notification time for display
  String formatNotificationTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1
          ? ''
          : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1
          ? ''
          : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  /// Get appropriate icon for notification type
  IconData getNotificationIcon(Notification notification) {
    switch (notification.type) {
      case 'appointment':
        final status = notification.data?['status']?.toString().toLowerCase();
        switch (status) {
          case 'confirmed':
            return Icons.check_circle;
          case 'in_progress':
          case 'inprogress':
            return Icons.build_circle;
          case 'ready_for_pickup':
          case 'readyforpickup':
            return Icons.directions_car;
          case 'completed':
            return Icons.task_alt;
          case 'cancelled':
            return Icons.cancel;
          case 'overdue':
            return Icons.schedule;
          default:
            return Icons.event;
        }
      case 'reminder':
        return Icons.access_time;
      case 'system':
        return Icons.notifications;
      default:
        return Icons.info;
    }
  }

  /// Get appropriate color for notification priority
  Color getNotificationColor(Notification notification) {
    switch (notification.priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  /// Get status color for appointment notifications
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green;
      case 'in_progress':
      case 'inprogress':
        return Colors.blue;
      case 'ready_for_pickup':
      case 'readyforpickup':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'overdue':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Get status label for display
  String getStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return 'CONFIRMED';
      case 'in_progress':
      case 'inprogress':
        return 'IN PROGRESS';
      case 'ready_for_pickup':
      case 'readyforpickup':
        return 'READY FOR PICKUP';
      case 'completed':
        return 'COMPLETED';
      case 'cancelled':
        return 'CANCELLED';
      case 'overdue':
        return 'OVERDUE';
      case 'reminder':
        return 'REMINDER';
      default:
        return status.toUpperCase();
    }
  }
}