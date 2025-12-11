import 'package:intl/intl.dart';

class AppointmentUtils {
  // Date formatting utilities
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatTime(String timeString) {
    // If already in HH:mm format, return as is
    if (timeString.contains(':')) {
      return timeString;
    }

    // If in other format, try to parse and format
    try {
      final time = DateTime.parse('2023-01-01 $timeString');
      return DateFormat('HH:mm').format(time);
    } catch (e) {
      return timeString; // Return original if parsing fails
    }
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  static String formatDateTimeWithDay(DateTime dateTime) {
    return DateFormat('EEEE, dd MMM yyyy').format(dateTime);
  }

  // Status utilities
  static String getStatusDisplayName(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      case 'no_show':
        return 'No Show';
      default:
        return status;
    }
  }

  static bool isActiveStatus(String status) {
    return ['pending', 'confirmed', 'in_progress'].contains(status.toLowerCase());
  }

  static bool isCompletedStatus(String status) {
    return ['completed'].contains(status.toLowerCase());
  }

  static bool isCancelledStatus(String status) {
    return ['cancelled', 'no_show'].contains(status.toLowerCase());
  }

  // Time utilities
  static bool isUpcoming(DateTime scheduledDate) {
    return scheduledDate.isAfter(DateTime.now());
  }

  static bool isPast(DateTime scheduledDate) {
    return scheduledDate.isBefore(DateTime.now());
  }

  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  static bool isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    return date.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
        date.isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  static Duration getTimeUntilAppointment(DateTime scheduledDate) {
    return scheduledDate.difference(DateTime.now());
  }

  static String getTimeUntilAppointmentString(DateTime scheduledDate) {
    if (!isUpcoming(scheduledDate)) {
      return 'Past';
    }

    final duration = getTimeUntilAppointment(scheduledDate);

    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays > 1 ? 's' : ''} left';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours > 1 ? 's' : ''} left';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes > 1 ? 's' : ''} left';
    } else {
      return 'Starting soon';
    }
  }

  // Validation utilities
  static bool isValidAppointmentTime(String startTime, String endTime) {
    try {
      final start = _parseTime(startTime);
      final end = _parseTime(endTime);
      return end.isAfter(start);
    } catch (e) {
      return false;
    }
  }

  static bool isValidAppointmentDate(DateTime date) {
    return date.isAfter(DateTime.now());
  }

  static bool isBusinessHours(String time, String businessStart, String businessEnd) {
    try {
      final appointmentTime = _parseTime(time);
      final startTime = _parseTime(businessStart);
      final endTime = _parseTime(businessEnd);

      return appointmentTime.isAfter(startTime.subtract(const Duration(minutes: 1))) &&
          appointmentTime.isBefore(endTime.add(const Duration(minutes: 1)));
    } catch (e) {
      return false;
    }
  }

  // Helper method to parse time string to DateTime
  static DateTime _parseTime(String timeString) {
    final parts = timeString.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  // Duration calculations
  static int calculateAppointmentDuration(String startTime, String endTime) {
    try {
      final start = _parseTime(startTime);
      final end = _parseTime(endTime);
      return end.difference(start).inMinutes;
    } catch (e) {
      return 0;
    }
  }

  static String formatDuration(int minutes) {
    if (minutes < 60) {
      return '${minutes}min';
    } else {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      if (remainingMinutes == 0) {
        return '${hours}h';
      } else {
        return '${hours}h ${remainingMinutes}min';
      }
    }
  }

  // Appointment ID generation
  static String generateAppointmentId() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch.toString();
    return 'APT_$timestamp';
  }

  // Sort utilities
  static int compareByDate(Map<String, dynamic> a, Map<String, dynamic> b) {
    final dateA = DateTime.parse(a['appointment']['scheduledDate']);
    final dateB = DateTime.parse(b['appointment']['scheduledDate']);
    return dateA.compareTo(dateB);
  }

  static int compareByStatus(Map<String, dynamic> a, Map<String, dynamic> b) {
    final statusOrder = {
      'pending': 1,
      'confirmed': 2,
      'in_progress': 3,
      'completed': 4,
      'cancelled': 5,
      'no_show': 6,
    };

    final statusA = statusOrder[a['appointment']['appointmentStatus']] ?? 99;
    final statusB = statusOrder[b['appointment']['appointmentStatus']] ?? 99;

    return statusA.compareTo(statusB);
  }

  // Filter utilities
  static List<Map<String, dynamic>> filterByStatus(
      List<Map<String, dynamic>> appointments,
      String status
      ) {
    return appointments
        .where((appointment) => appointment['appointment']['appointmentStatus'] == status)
        .toList();
  }

  static List<Map<String, dynamic>> filterByDateRange(
      List<Map<String, dynamic>> appointments,
      DateTime startDate,
      DateTime endDate
      ) {
    return appointments.where((appointment) {
      final appointmentDate = DateTime.parse(appointment['appointment']['scheduledDate']);
      return appointmentDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
          appointmentDate.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  static List<Map<String, dynamic>> filterUpcoming(
      List<Map<String, dynamic>> appointments
      ) {
    return appointments.where((appointment) {
      final appointmentDate = DateTime.parse(appointment['appointment']['scheduledDate']);
      return isUpcoming(appointmentDate);
    }).toList();
  }

  // Price calculation utilities
  static double calculateTotalServicePrice(List<Map<String, dynamic>> services) {
    double total = 0;
    for (final service in services) {
      total += (service['price'] as num).toDouble();
    }
    return total;
  }

  static String formatPrice(double price) {
    return 'RM ${price.toStringAsFixed(2)}';
  }

  // Notification utilities
  static bool shouldShowReminder(DateTime appointmentDate) {
    final now = DateTime.now();
    final difference = appointmentDate.difference(now);

    // Show reminder if appointment is within 24 hours
    return difference.inHours > 0 && difference.inHours <= 24;
  }

  static String getReminderMessage(DateTime appointmentDate, String workshopName) {
    final timeUntil = getTimeUntilAppointmentString(appointmentDate);
    return 'Reminder: Your appointment at $workshopName is coming up. $timeUntil';
  }

  // Search and group utilities
  static List<Map<String, dynamic>> searchAppointments(
      List<Map<String, dynamic>> appointments,
      String query
      ) {
    if (query.isEmpty) return appointments;

    final lowerQuery = query.toLowerCase();
    return appointments.where((appointment) {
      final workshop = appointment['workshop'];
      final car = appointment['car'];
      final appointmentData = appointment['appointment'];

      return (workshop?['workshopName']?.toLowerCase().contains(lowerQuery) ?? false) ||
          (car?['plateNumber']?.toLowerCase().contains(lowerQuery) ?? false) ||
          (car?['brand']?.toLowerCase().contains(lowerQuery) ?? false) ||
          (appointmentData['appointmentStatus']?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  static Map<String, List<Map<String, dynamic>>> groupAppointmentsByDate(
      List<Map<String, dynamic>> appointments
      ) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final appointment in appointments) {
      final date = DateTime.parse(appointment['appointment']['scheduledDate']);
      final dateKey = formatDate(date);

      grouped.putIfAbsent(dateKey, () => []).add(appointment);
    }

    return grouped;
  }

  static Map<String, List<Map<String, dynamic>>> groupAppointmentsByStatus(
      List<Map<String, dynamic>> appointments
      ) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final appointment in appointments) {
      final status = appointment['appointment']['appointmentStatus'] as String;

      grouped.putIfAbsent(status, () => []).add(appointment);
    }

    return grouped;
  }
}