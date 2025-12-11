// lib/services/notification_service.dart
import 'package:flutter/material.dart' hide Notification;
import '../model/notification.dart';
import '../repo/appointment_repository.dart';
import '../repo/notification_repository.dart';
import '../services/firebase_service.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  // Status change notification handlers

  /// Handle appointment status change from booking creation
  static Future<void> handleAppointmentCreated({
    required String userId,
    required String appointmentId,
    required String workshopName,
    required DateTime appointmentDate,
    required String timeSlot,
  }) async {
    try {
      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: 'pending',
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      debugPrint('✓ Created appointment notification for user: $userId');
    } catch (e) {
      debugPrint('✗ Failed to create appointment notification: $e');
    }
  }

  /// Handle appointment confirmation by admin
  static Future<void> handleAppointmentConfirmed({
    required String appointmentId,
  }) async {
    try {
      final appointmentDetails = await AppointmentRepository.getAppointmentWithDetails(appointmentId);
      if (appointmentDetails == null) {
        debugPrint('✗ No appointment details found for: $appointmentId');
        return;
      }

      // appointmentDetails is a Map<String, dynamic>, not a List
      final appointment = appointmentDetails['appointment'] as Map<String, dynamic>?;
      final workshop = appointmentDetails['workshop'] as Map<String, dynamic>?;

      if (appointment == null) {
        debugPrint('✗ No appointment data found in details for: $appointmentId');
        return;
      }

      final userId = appointment['userId'] as String?;
      if (userId == null) {
        debugPrint('✗ No userId found in appointment data for: $appointmentId');
        return;
      }

      final workshopName = workshop?['workshopName'] as String? ?? 'the workshop';
      final appointmentDate = DateTime.parse(appointment['scheduledDate'] as String);
      final timeSlot = '${appointment['startTime']} - ${appointment['endTime']}';

      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: 'confirmed',
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      debugPrint('✓ Created confirmation notification for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create confirmation notification: $e');
    }
  }

  /// Handle appointment in progress status
  static Future<void> handleAppointmentInProgress({
    required String appointmentId,
  }) async {
    try {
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

      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: 'in_progress',
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      debugPrint('✓ Created in-progress notification for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create in-progress notification: $e');
    }
  }

  /// Handle appointment ready for pickup
  static Future<void> handleAppointmentReadyForPickup({
    required String appointmentId,
  }) async {
    try {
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

      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: 'ready_for_pickup',
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      debugPrint('✓ Created ready-for-pickup notification for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create ready-for-pickup notification: $e');
    }
  }

  /// Handle appointment completion
  static Future<void> handleAppointmentCompleted({
    required String appointmentId,
  }) async {
    try {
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

      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: 'completed',
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      // Also create a follow-up notification for review
      await _createReviewReminderNotification(
        userId: userId,
        workshopName: workshopName,
        appointmentId: appointmentId,
      );

      debugPrint('✓ Created completion notification for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create completion notification: $e');
    }
  }

  /// Handle appointment cancellation
  static Future<void> handleAppointmentCancelled({
    required String appointmentId,
  }) async {
    try {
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

      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: 'cancelled',
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      debugPrint('✓ Created cancellation notification for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create cancellation notification: $e');
    }
  }

  /// Handle appointment marked as overdue (no-show)
  static Future<void> handleAppointmentOverdue({
    required String appointmentId,
  }) async {
    try {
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

      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: 'overdue',
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      debugPrint('✓ Created overdue notification for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create overdue notification: $e');
    }
  }

  // Reminder notifications

  /// Create 30-minute reminder notification
  static Future<void> createAppointmentReminder({
    required String userId,
    required String appointmentId,
    required String workshopName,
    required DateTime appointmentDate,
    required String timeSlot,
    required int minutesUntilAppointment,
  }) async {
    try {
      await NotificationRepository.createReminderNotification(
        userId: userId,
        appointmentId: appointmentId,
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
        minutesUntilAppointment: minutesUntilAppointment,
      );

      debugPrint('✓ Created reminder notification for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create reminder notification: $e');
    }
  }

  /// Create appointment day reminder (morning of appointment)
  static Future<void> createDayOfAppointmentReminder({
    required String userId,
    required String appointmentId,
    required String workshopName,
    required DateTime appointmentDate,
    required String timeSlot,
  }) async {
    try {
      final notification = Notification(
        id: '',
        userId: userId,
        title: 'Appointment Today',
        message: 'Don\'t forget about your appointment at $workshopName today at $timeSlot. Make sure to bring your car and arrive on time.',
        type: 'reminder',
        priority: 'high',
        data: {
          'appointmentId': appointmentId,
          'workshopName': workshopName,
          'appointmentDate': appointmentDate.toIso8601String(),
          'timeSlot': timeSlot,
          'reminderType': 'day_of',
        },
        createdAt: DateTime.now(),
      );

      await NotificationRepository.createNotification(notification);
      debugPrint('✓ Created day-of reminder for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create day-of reminder: $e');
    }
  }

  // System and promotional notifications

  /// Create welcome notification for new users
  static Future<void> createWelcomeNotification({
    required String userId,
    required String userName,
  }) async {
    try {
      final notification = Notification(
        id: '',
        userId: userId,
        title: 'Welcome to CarFixer!',
        message: 'Hi $userName! Welcome to CarFixer. Book your first service appointment and keep your car in perfect condition.',
        type: 'system',
        priority: 'medium',
        data: {
          'notificationType': 'welcome',
          'userName': userName,
        },
        createdAt: DateTime.now(),
      );

      await NotificationRepository.createNotification(notification);
      debugPrint('✓ Created welcome notification for user: $userId');
    } catch (e) {
      debugPrint('✗ Failed to create welcome notification: $e');
    }
  }

  /// Create service due reminder based on car maintenance schedule
  static Future<void> createServiceDueReminder({
    required String userId,
    required String carBrand,
    required String carModel,
    required String plateNumber,
    required String serviceType,
    int daysUntilDue = 7,
  }) async {
    try {
      final notification = Notification(
        id: '',
        userId: userId,
        title: 'Service Due Soon',
        message: 'Your $carBrand $carModel ($plateNumber) is due for $serviceType in $daysUntilDue days. Book your appointment now to keep your car running smoothly.',
        type: 'reminder',
        priority: 'medium',
        data: {
          'notificationType': 'service_due',
          'carBrand': carBrand,
          'carModel': carModel,
          'plateNumber': plateNumber,
          'serviceType': serviceType,
          'daysUntilDue': daysUntilDue,
        },
        createdAt: DateTime.now(),
      );

      await NotificationRepository.createNotification(notification);
      debugPrint('✓ Created service due reminder for user: $userId');
    } catch (e) {
      debugPrint('✗ Failed to create service due reminder: $e');
    }
  }

  /// Create promotional notification
  static Future<void> createPromotionalNotification({
    required String userId,
    required String title,
    required String message,
    Map<String, dynamic>? promotionData,
  }) async {
    try {
      final notification = Notification(
        id: '',
        userId: userId,
        title: title,
        message: message,
        type: 'system',
        priority: 'low',
        data: {
          'notificationType': 'promotion',
          ...?promotionData,
        },
        createdAt: DateTime.now(),
      );

      await NotificationRepository.createNotification(notification);
      debugPrint('✓ Created promotional notification for user: $userId');
    } catch (e) {
      debugPrint('✗ Failed to create promotional notification: $e');
    }
  }

  // Private helper methods

  /// Create review reminder notification after service completion
  static Future<void> _createReviewReminderNotification({
    required String userId,
    required String workshopName,
    required String appointmentId,
  }) async {
    try {
      // Schedule review reminder for 1 day after completion
      final notification = Notification(
        id: '',
        userId: userId,
        title: 'How was your service?',
        message: 'We hope you had a great experience at $workshopName! Please take a moment to leave a review and help other car owners.',
        type: 'system',
        priority: 'low',
        data: {
          'notificationType': 'review_reminder',
          'workshopName': workshopName,
          'appointmentId': appointmentId,
        },
        createdAt: DateTime.now(),
      );

      await NotificationRepository.createNotification(notification);
      debugPrint('✓ Created review reminder for appointment: $appointmentId');
    } catch (e) {
      debugPrint('✗ Failed to create review reminder: $e');
    }
  }

  // Batch operations for admin/system use

  /// Send notification to all users (admin only)
  static Future<void> broadcastNotification({
    required String title,
    required String message,
    String type = 'system',
    String priority = 'medium',
    Map<String, dynamic>? data,
  }) async {
    try {
      // Get all users
      final allUsers = await FirebaseService.getAllUsers();

      final batch = FirebaseService.createBatch();
      const maxBatchSize = 500; // Firestore batch limit

      for (int i = 0; i < allUsers.docs.length; i += maxBatchSize) {
        final batchUsers = allUsers.docs.skip(i).take(maxBatchSize);

        for (final userDoc in batchUsers) {
          final notification = Notification(
            id: '',
            userId: userDoc.id,
            title: title,
            message: message,
            type: type,
            priority: priority,
            data: data,
            createdAt: DateTime.now(),
          );

          final docRef = FirebaseService.db
              .collection('notifications')
              .doc();

          batch.set(docRef, notification.toMap());
        }

        await FirebaseService.commitBatch(batch);
        debugPrint('✓ Broadcasted notifications to batch ${i ~/ maxBatchSize + 1}');
      }

      debugPrint('✓ Successfully broadcasted notification to all users');
    } catch (e) {
      debugPrint('✗ Failed to broadcast notification: $e');
      rethrow;
    }
  }

  /// Clean up old notifications (run periodically)
  static Future<void> cleanupOldNotifications({int daysOld = 90}) async {
    try {
      // This would typically be run as a cloud function or scheduled task
      final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));

      final oldNotifications = await FirebaseService.getCollectionWithQuery(
        'notifications',
            (collection) => collection
            .where('createdAt', isLessThan: cutoffDate.toIso8601String())
            .where('status', isEqualTo: 'read'),
      );

      final batch = FirebaseService.createBatch();
      for (final doc in oldNotifications.docs) {
        batch.delete(doc.reference);
      }

      await FirebaseService.commitBatch(batch);
      debugPrint('✓ Cleaned up ${oldNotifications.docs.length} old notifications');
    } catch (e) {
      debugPrint('✗ Failed to cleanup old notifications: $e');
    }
  }

  // Integration methods for existing booking flow

  /// Integration method to be called from booking_summary.dart
  static Future<void> onAppointmentBookingConfirmed({
    required String userId,
    required String appointmentId,
    required String workshopName,
    required DateTime appointmentDate,
    required String timeSlot,
  }) async {
    await handleAppointmentCreated(
      userId: userId,
      appointmentId: appointmentId,
      workshopName: workshopName,
      appointmentDate: appointmentDate,
      timeSlot: timeSlot,
    );
  }

  /// Integration method for status changes from admin panel (Firebase listener)
  static Future<void> onAppointmentStatusChanged({
    required String appointmentId,
    required String newStatus,
  }) async {
    try {
      debugPrint('🔄 Processing Firebase status change for appointment: $appointmentId to $newStatus');

      // Get appointment details first
      final appointmentDetails = await AppointmentRepository.getAppointmentWithDetails(appointmentId);
      if (appointmentDetails == null) {
        debugPrint('✗ No appointment details found for: $appointmentId');
        return;
      }

      final appointment = appointmentDetails['appointment'] as Map<String, dynamic>?;
      final workshop = appointmentDetails['workshop'] as Map<String, dynamic>?;

      if (appointment == null) {
        debugPrint('✗ No appointment data found in details for: $appointmentId');
        return;
      }

      final userId = appointment['userId'] as String?;
      if (userId == null) {
        debugPrint('✗ No userId found in appointment data for: $appointmentId');
        return;
      }

      // Check if notification already exists to prevent duplicates
      final existingNotifications = await NotificationRepository.getNotificationsByUserId(userId);
      final hasExistingStatusNotification = existingNotifications.any((notification) =>
      notification.type == 'appointment' &&
          notification.data?['appointmentId'] == appointmentId &&
          notification.data?['status'] == newStatus);

      if (hasExistingStatusNotification) {
        debugPrint('Status notification already exists for appointment $appointmentId with status $newStatus');
        return;
      }

      // Create the status notification directly
      final workshopName = workshop?['workshopName'] as String? ?? 'the workshop';
      final appointmentDate = DateTime.parse(appointment['scheduledDate'] as String);
      final timeSlot = '${appointment['startTime']} - ${appointment['endTime']}';

      await NotificationRepository.createAppointmentStatusNotification(
        userId: userId,
        appointmentId: appointmentId,
        status: newStatus,
        workshopName: workshopName,
        appointmentDate: appointmentDate,
        timeSlot: timeSlot,
      );

      debugPrint('✓ Successfully created $newStatus notification for appointment $appointmentId');

    } catch (e) {
      debugPrint('✗ Error in onAppointmentStatusChanged: $e');
      rethrow;
    }
  }
}