import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../model/car.dart';
import '../model/workshop.dart';
import '../utils/app_color.dart';
import '../utils/progress_step.dart';
import '../utils/text_style.dart';
import 'booking_summary.dart';

/// —— Time helper ——
class TimeRange {
  final TimeOfDay start;
  final TimeOfDay end;
  const TimeRange(this.start, this.end);

  String label() => '${_fmt(start)} - ${_fmt(end)}';

  // Add string getters for Firebase compatibility
  String get startTime => _fmt(start);
  String get endTime => _fmt(end);

  // basic overlap check (hour granularity)
  bool clashes(TimeRange other) {
    final aStart = start.hour * 60 + start.minute;
    final aEnd   = end.hour   * 60 + end.minute;
    final bStart = other.start.hour * 60 + other.start.minute;
    final bEnd   = other.end.hour   * 60 + other.end.minute;
    return aStart < bEnd && bStart < aEnd;
  }

  // Check if this time slot is in the past compared to current Malaysia time
  bool isPastTime(DateTime currentDate, TimeOfDay currentTime) {
    final slotMinutes = start.hour * 60 + start.minute;
    final currentMinutes = currentTime.hour * 60 + currentTime.minute;
    return slotMinutes <= currentMinutes;
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
  static String _fmt(TimeOfDay t) => '${_two(t.hour)}:${_two(t.minute)}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is TimeRange &&
              runtimeType == other.runtimeType &&
              start == other.start &&
              end == other.end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;
}

String _fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

/// ========== TIME SLOT PAGE ==========
class TimeSlotPage extends StatefulWidget {
  final Workshop workshop;
  final Car car;
  final List<Map<String, dynamic>> selectedServices;

  const TimeSlotPage({
    super.key,
    required this.workshop,
    required this.car,
    required this.selectedServices,
  });

  @override
  State<TimeSlotPage> createState() => _TimeSlotPageState();
}

class _TimeSlotPageState extends State<TimeSlotPage> {
  /// Calendar state
  late DateTime _month; // first day of the month being viewed
  DateTime? _selectedDate;

  /// AM / PM
  bool _isPm = true;

  /// Selected slot
  TimeRange? _selectedSlot;

  /// Example "booked" map to avoid clashes (replace with your backend)
  /// Keys use year-month-day (no padding) for simplicity.
  final Map<String, List<TimeRange>> _booked = {
    // Example: on 20 July 2025, the 15—16 and 17—18 slots are taken
    '2025-7-20': [
      TimeRange(const TimeOfDay(hour: 15, minute: 0), const TimeOfDay(hour: 16, minute: 0)),
      TimeRange(const TimeOfDay(hour: 17, minute: 0), const TimeOfDay(hour: 18, minute: 0)),
    ],
  };

  @override
  void initState() {
    super.initState();
    final today = _getMalaysiaTime();
    _month = DateTime(today.year, today.month, 1);
    _selectedDate = DateTime(today.year, today.month, today.day);
  }

  // Get current time in Malaysia timezone (UTC+8)
  DateTime _getMalaysiaTime() {
    final utcNow = DateTime.now().toUtc();
    return utcNow.add(const Duration(hours: 8));
  }

  // Generate hourly slots for AM or PM; then filter by booked and past times.
  List<TimeRange> _availableSlots(DateTime date, {required bool isPm}) {
    final List<TimeRange> all = [];
    final malaysiaNow = _getMalaysiaTime();
    final isToday = date.year == malaysiaNow.year &&
        date.month == malaysiaNow.month &&
        date.day == malaysiaNow.day;
    final currentTime = TimeOfDay.fromDateTime(malaysiaNow);

    // Get workshop hours
    final workshopStart = widget.workshop.startMinutes;
    final workshopEnd = widget.workshop.endMinutes;

    // Convert workshop hours to TimeOfDay
    final startHour = workshopStart ~/ 60;
    final startMinute = workshopStart % 60;
    final endHour = workshopEnd ~/ 60;
    final endMinute = workshopEnd % 60;

    final TimeOfDay workshopStartTime = TimeOfDay(hour: startHour, minute: startMinute);
    final TimeOfDay workshopEndTime = TimeOfDay(hour: endHour, minute: endMinute);
    final TimeOfDay noonTime = const TimeOfDay(hour: 12, minute: 0);

    TimeOfDay slotStart;
    TimeOfDay slotEnd;

    if (isPm) {
      // PM slots: from max(noon, workshop start) to workshop end
      if (workshopStartTime.hour >= 12) {
        // Workshop starts after noon
        slotStart = workshopStartTime;
      } else if (workshopEndTime.hour > 12 || (workshopEndTime.hour == 12 && workshopEndTime.minute > 0)) {
        // Workshop spans across noon
        slotStart = noonTime;
      } else {
        // Workshop ends before or at noon - no PM slots
        return [];
      }
      slotEnd = workshopEndTime;
    } else {
      // AM slots: from workshop start to min(noon, workshop end)
      slotStart = workshopStartTime;
      if (workshopEndTime.hour < 12) {
        // Workshop ends before noon
        slotEnd = workshopEndTime;
      } else if (workshopStartTime.hour >= 12) {
        // Workshop starts after noon - no AM slots
        return [];
      } else {
        // Workshop spans across noon
        slotEnd = noonTime;
      }
    }

    // If it's today, adjust start time based on current time
    if (isToday) {
      final currentMinutes = currentTime.hour * 60 + currentTime.minute;
      final slotStartMinutes = slotStart.hour * 60 + slotStart.minute;

      if (currentMinutes >= slotStartMinutes) {
        // Current time is past the slot start time
        final nextHour = currentTime.hour + 1;
        final nextSlotStart = TimeOfDay(hour: nextHour, minute: 0);
        final nextSlotStartMinutes = nextSlotStart.hour * 60 + nextSlotStart.minute;
        final slotEndMinutes = slotEnd.hour * 60 + slotEnd.minute;

        if (nextSlotStartMinutes < slotEndMinutes) {
          slotStart = nextSlotStart;
        } else {
          // No more slots available for this period today
          return [];
        }
      }
    }

    // Generate hourly slots
    TimeOfDay cursor = slotStart;
    final slotEndMinutes = slotEnd.hour * 60 + slotEnd.minute;

    while (true) {
      final cursorMinutes = cursor.hour * 60 + cursor.minute;
      final nextHour = cursor.hour + 1;
      final nextCursorMinutes = nextHour * 60 + cursor.minute;

      // Check if we can fit a complete 1-hour slot
      if (nextCursorMinutes <= slotEndMinutes) {
        final next = TimeOfDay(hour: nextHour, minute: cursor.minute);
        final timeRange = TimeRange(cursor, next);

        // Skip this slot if it's in the past for today
        if (!isToday || !timeRange.isPastTime(date, currentTime)) {
          all.add(timeRange);
        }

        cursor = next;
      } else {
        break;
      }
    }

    // Filter out booked slots
    final booked = _booked[_dateKey(date)] ?? const <TimeRange>[];
    return all.where((slot) => booked.every((b) => !slot.clashes(b))).toList();
  }

  void _prevMonth() => setState(() {
    _month = DateTime(_month.year, _month.month - 1, 1);
    _selectedSlot = null;
  });

  void _nextMonth() => setState(() {
    _month = DateTime(_month.year, _month.month + 1, 1);
    _selectedSlot = null;
  });

  @override
  Widget build(BuildContext context) {
    final slots = _availableSlots(_selectedDate!, isPm: _isPm);
    final hasPick = _selectedSlot != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text('Select Slot',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _plateChip(widget.car.plateNumber),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stepsRow(),
            const SizedBox(height: 16),

            _workshopMini(widget.workshop),
            const SizedBox(height: 16),

            _selectedServicesCard(),
            const SizedBox(height: 16),

            Text('Select a TimeSlot', style: AppTextStyles.subheading.copyWith(fontSize: 18)),
            const SizedBox(height: 8),

            _monthPicker(),
            const SizedBox(height: 8),
            _weekHeader(),
            const SizedBox(height: 8),
            _daysGrid(),

            _amPmToggle(),

            const SizedBox(height: 8),
            Text('Available Time slots', style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            _slotsWrap(slots),

            const SizedBox(height: 16),
            _summaryPill(
              enabled: hasPick,
              text: hasPick
                  ? 'Timeslot ${_selectedSlot!.label()}, ${_fmtDate(_selectedDate!)}'
                  : 'Choose a date & time',
              onTap: hasPick
                  ? () {
                final total = widget.selectedServices.fold<double>(
                    0.0, (s, m) => s + (m['price'] as double));
                final currentUserId = FirebaseAuth.instance.currentUser!.uid;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BookingSummaryPage(
                      workshop: widget.workshop,
                      car: widget.car,
                      selectedServices: widget.selectedServices,
                      date: _selectedDate!,
                      timeRange: _selectedSlot!,
                      labourCost: 50.0, // example fixed labour cost
                      totalFromServices: total,
                      userId: currentUserId, // Add the userId parameter
                    ),
                  ),
                );
              }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // —— UI Pieces ——

  Widget _workshopMini(Workshop w) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.35), width: 1.2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            w.imageUrl,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 50,
                height: 50,
                color: Colors.grey[300],
                child: const Icon(Icons.image_not_supported, color: Colors.grey),
              );
            },
          ),
        ),
        title: Text(w.name, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              w.location,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Icon(Icons.star, size: 14, color: Colors.amber[600]),
                const SizedBox(width: 4),
                Text('${w.rating}', style: AppTextStyles.caption),
                const SizedBox(width: 8),
                Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                const SizedBox(width: 2),
                Text('${w.startTime}-${w.endTime}', style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _selectedServicesCard() {
    if (widget.selectedServices.isEmpty) return const SizedBox.shrink();

    final total = widget.selectedServices.fold<double>(
        0.0, (s, m) => s + (m['price'] as double));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.build_circle, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Selected Services (${widget.selectedServices.length})',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              Text(
                'RM ${total.toStringAsFixed(2)}',
                style: AppTextStyles.body.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...widget.selectedServices.map((service) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(right: 8, top: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      service['title'] as String,
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.grey[700],
                        height: 1.3,
                      ),
                    ),
                  ),
                  Text(
                    'RM ${(service['price'] as double).toStringAsFixed(2)}',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _plateChip(String plate) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.directions_car, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            plate,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepsRow() {
    return Row(
      children: [
        ProgressStep(icon: Icons.home_repair_service,
            isActive: true,
            isCompleted: true),
        Expanded(child: Container(height: 3, color: AppColors.primary)),
        ProgressStep(
            icon: Icons.build,
            isActive: true,
            isCompleted: true),
        Expanded(child: Container(height: 3, color: AppColors.primary)),
        ProgressStep(
            icon: Icons.access_time,
            isActive: true,
            isCompleted: false),
        Expanded(child: Container(height: 3, color: Colors.grey[300]!)),
        ProgressStep(
            icon: Icons.description,
            isActive: false,
            isCompleted: false),
      ],
    );
  }

  Widget _monthPicker() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(onPressed: _prevMonth, icon: const Icon(Icons.chevron_left)),
        Text(
          '${_monthName(_month.month)} ${_month.year}',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        IconButton(onPressed: _nextMonth, icon: const Icon(Icons.chevron_right)),
      ],
    );
  }

  String _monthName(int m) {
    const names = [
      'January','February','March','April','May','June',
      'July','August','September','October','November','December'
    ];
    return names[m - 1];
  }

  Widget _weekHeader() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: days.map((e) => Expanded(
        child: Center(child: Text(e, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w700))),
      )).toList(),
    );
  }

  Widget _daysGrid() {
    final firstWeekday = (_month.weekday + 6) % 7; // make Monday index 0
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final today = _getMalaysiaTime(); // Use Malaysia time instead of local time

    final cells = <Widget>[];
    final totalCells = 42; // 6 weeks
    for (int i = 0; i < totalCells; i++) {
      final dayNum = i - firstWeekday + 1;
      final isCurrentMonthDay = dayNum >= 1 && dayNum <= daysInMonth;
      DateTime? cellDate;
      if (isCurrentMonthDay) {
        cellDate = DateTime(_month.year, _month.month, dayNum);
      }
      final isSelected = cellDate != null &&
          _selectedDate != null &&
          cellDate.year == _selectedDate!.year &&
          cellDate.month == _selectedDate!.month &&
          cellDate.day == _selectedDate!.day;

      final isToday = cellDate != null &&
          cellDate.year == today.year &&
          cellDate.month == today.month &&
          cellDate.day == today.day;

      final isPast = cellDate != null && cellDate.isBefore(DateTime(today.year, today.month, today.day));
      final enabled = isCurrentMonthDay && !isPast;

      cells.add(GestureDetector(
        onTap: enabled
            ? () => setState(() {
          _selectedDate = cellDate;
          _selectedSlot = null; // reset selection when day changes
        })
            : null,
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : isToday
                ? AppColors.primary.withOpacity(0.2)
                : isPast
                ? Colors.grey[200]
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isToday && !isSelected
                ? Border.all(color: AppColors.primary, width: 1.5)
                : null,
          ),
          height: 36,
          child: Center(
            child: Text(
              isCurrentMonthDay ? '$dayNum' : '',
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : isPast
                    ? Colors.grey[400]
                    : AppColors.textPrimary,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ));
    }

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 7,
      physics: const NeverScrollableScrollPhysics(),
      children: cells,
    );
  }

  Widget _amPmToggle() {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black12.withOpacity(0.08), blurRadius: 8)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _segBtn('AM', !_isPm, () => setState(() { _isPm = false; _selectedSlot = null; })),
            _segBtn('PM', _isPm,  () => setState(() { _isPm = true;  _selectedSlot = null; })),
          ],
        ),
      ),
    );
  }

  Widget _segBtn(String label, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _slotsWrap(List<TimeRange> slots) {
    if (slots.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.schedule, size: 32, color: Colors.grey[400]),
              const SizedBox(height: 8),
              Text(
                'No available slots',
                style: AppTextStyles.body.copyWith(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Try selecting a different time period',
                style: AppTextStyles.caption.copyWith(color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        // Pick how many columns you want (make it responsive if you like)
        final columns = constraints.maxWidth > 520 ? 5 : 3;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: slots.map((slot) {
            final active = _selectedSlot == slot;
            return SizedBox(
              width: itemWidth,               // <-- fills available space per column
              height: 44,                     // consistent pill height
              child: InkWell(
                onTap: () => setState(() => _selectedSlot = slot),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  alignment: Alignment.center, // center text in the pill
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : Colors.white,
                    border: Border.all(
                      color: active ? AppColors.primary : Colors.grey[300]!,
                      width: active ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: active
                        ? [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 8, offset: Offset(0, 2))]
                        : null,
                  ),
                  child: Text(
                    slot.label(),
                    style: TextStyle(
                      color: active ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _summaryPill({
    required bool enabled,
    required String text,
    VoidCallback? onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: enabled ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          disabledBackgroundColor: Colors.grey[300],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: enabled ? 2 : 0,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: enabled ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: enabled ? Colors.white : Colors.grey[600],
            ),
          ],
        ),
      ),
    );
  }
}