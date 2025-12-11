// lib/services/firebase_notification_listener.dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/firebase_service.dart';

class FirebaseNotificationListener {
  static StreamSubscription<QuerySnapshot>? _appointmentSubscription;
  static Map<String, String> _lastKnownStatus = {}; // Track previous status
  static Timer? _retryTimer;
  static bool _isInitialized = false;

  /// Start listening for appointment status changes
  static void startListening() {
    debugPrint('Starting Firebase appointment status listener...');

    _appointmentSubscription = FirebaseService.appointmentsCollection
        .snapshots()
        .listen(
          (snapshot) {
        _handleAppointmentChanges(snapshot);
      },
      onError: (error) {
        debugPrint('Error listening to appointment changes: $error');
        // Retry connection after error
        _scheduleRetry();
      },
    );
  }

  /// Stop listening to changes
  static void stopListening() {
    _appointmentSubscription?.cancel();
    _appointmentSubscription = null;
    debugPrint('Stopped Firebase appointment listener');
  }

  /// Handle appointment document changes
  static void _handleAppointmentChanges(QuerySnapshot snapshot) {
    debugPrint('Processing ${snapshot.docChanges.length} appointment changes...');

    for (var change in snapshot.docChanges) {
      // ✅ FIX: Remove the failing cast. change.doc is a DocumentSnapshot.
      final doc = change.doc;
      debugPrint('Change type: ${change.type}, Document ID: ${doc.id}');

      switch (change.type) {
        case DocumentChangeType.added:
          _handleNewAppointment(doc);
          break;
        case DocumentChangeType.modified:
          _handleModifiedAppointment(doc);
          break;
        case DocumentChangeType.removed:
          _handleRemovedAppointment(doc);
          break;
      }
    }
  }

  /// Handle new appointment creation
  static void _handleNewAppointment(DocumentSnapshot doc) {
    try {
      final data = doc.data() as Map<String, dynamic>;
      final appointmentId = doc.id;
      final status = data['appointmentStatus'] as String?;

      debugPrint('New appointment detected: $appointmentId');
      debugPrint('Initial status: $status');

      if (status != null) {
        _lastKnownStatus[appointmentId] = status;

        // Only send notification for meaningful initial statuses
        // Don't send for 'pending' status as it's handled by booking confirmation
        if (status != 'pending') {
          debugPrint('Sending notification for new appointment with status: $status');
          _sendStatusNotification(appointmentId, status, isNew: true);
        }
      }
    } catch (e) {
      debugPrint('Error handling new appointment: $e');
    }
  }

  /// Handle appointment modifications (status changes)
  static void _handleModifiedAppointment(DocumentSnapshot doc) {
    try {
      final data = doc.data() as Map<String, dynamic>;
      final appointmentId = doc.id;
      final currentStatus = data['appointmentStatus'] as String?;

      debugPrint('Modified appointment: $appointmentId');
      debugPrint('Current status: $currentStatus');

      if (currentStatus == null) {
        debugPrint('No status found in modified appointment');
        return;
      }

      // Get the previous status
      final previousStatus = _lastKnownStatus[appointmentId];
      debugPrint('Previous status: $previousStatus');

      // Only process if status actually changed
      if (previousStatus != null && previousStatus != currentStatus) {
        debugPrint('Status changed from $previousStatus to $currentStatus');

        // Update our tracking
        _lastKnownStatus[appointmentId] = currentStatus;

        // Send notification for status change
        _sendStatusNotification(appointmentId, currentStatus);
      } else if (previousStatus == null) {
        // First time seeing this appointment (app restart scenario)
        debugPrint('First time tracking appointment: $appointmentId with status: $currentStatus');
        _lastKnownStatus[appointmentId] = currentStatus;

        // Don't send notification for first-time tracking unless it's an important status
        if (['confirmed', 'ready_for_pickup', 'completed'].contains(currentStatus.toLowerCase())) {
          _sendStatusNotification(appointmentId, currentStatus);
        }
      } else {
        debugPrint('No status change detected for $appointmentId');
      }
    } catch (e) {
      debugPrint('Error handling modified appointment: $e');
    }
  }

  /// Handle appointment removal
  static void _handleRemovedAppointment(DocumentSnapshot doc) {
    try {
      final appointmentId = doc.id;
      _lastKnownStatus.remove(appointmentId);
      debugPrint('Appointment removed from tracking: $appointmentId');
    } catch (e) {
      debugPrint('Error handling removed appointment: $e');
    }
  }

  /// Send notification based on status change
  static void _sendStatusNotification(String appointmentId, String status, {bool isNew = false}) {
    debugPrint('Preparing to send notification for appointment: $appointmentId, status: $status, isNew: $isNew');

    // Send notification asynchronously to avoid blocking the listener
    Future.microtask(() async {
      try {
        await NotificationService.onAppointmentStatusChanged(
          appointmentId: appointmentId,
          newStatus: status,
        );
        debugPrint('✓ Notification sent successfully for appointment $appointmentId: $status');
      } catch (e) {
        debugPrint('✗ Failed to send notification for $appointmentId: $e');
        // Log the specific error for debugging
        debugPrint('Error details: ${e.runtimeType}: ${e.toString()}');
      }
    });
  }

  /// Initialize the status tracking from existing appointments
  static Future<void> _initializeStatusTracking() async {
    if (_isInitialized) return;

    try {
      debugPrint('Initializing status tracking from existing appointments...');

      final snapshot = await FirebaseService.appointmentsCollection.get();

      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final status = data['appointmentStatus'] as String?;

        if (status != null) {
          _lastKnownStatus[doc.id] = status;
        }
      }

      debugPrint('Initialized status tracking for ${_lastKnownStatus.length} appointments');
      _isInitialized = true;

    } catch (e) {
      debugPrint('Error initializing status tracking: $e');
    }
  }

  /// Initialize listener with error recovery
  static void initializeWithRetry() {
    _retryTimer?.cancel();

    // Initialize status tracking first
    _initializeStatusTracking().then((_) {
      // Then start listening
      startListening();
    });

    // Set up periodic retry mechanism
    _retryTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_appointmentSubscription == null) {
        debugPrint('Reconnecting Firebase listener...');
        startListening();
      }
    });
  }

  /// Schedule a retry after an error
  static void _scheduleRetry() {
    Timer(const Duration(seconds: 5), () {
      if (_appointmentSubscription == null) {
        debugPrint('Retrying Firebase listener connection...');
        startListening();
      }
    });
  }

  /// Stop retry mechanism
  static void stopRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  /// Complete cleanup
  static void cleanup() {
    stopListening();
    stopRetry();
    _lastKnownStatus.clear();
    _isInitialized = false;
    debugPrint('Firebase notification listener cleaned up');
  }

  /// Force refresh status tracking (useful for debugging)
  static Future<void> refreshStatusTracking() async {
    _lastKnownStatus.clear();
    _isInitialized = false;
    await _initializeStatusTracking();
  }

  /// Get current status tracking (for debugging)
  static Map<String, String> getStatusTracking() {
    return Map<String, String>.from(_lastKnownStatus);
  }
}

// Extension to integrate with your app lifecycle
extension FirebaseListenerIntegration on FirebaseNotificationListener {
  /// Initialize listener when app starts
  static void initializeForApp() {
    // Start listening when app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FirebaseNotificationListener.initializeWithRetry();
      debugPrint('🚀 Firebase notification listener system initialized');
    });
  }

  /// Clean up when app is disposed
  static void disposeForApp() {
    FirebaseNotificationListener.cleanup();
  }
}