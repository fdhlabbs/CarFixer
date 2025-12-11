import 'package:flutter/material.dart';
import '../model/appointment.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'appointment_list_screen.dart';
import 'dart:async';

class ServiceProgressScreen extends StatefulWidget {
  final Appointment appointment;
  final Map<String, dynamic> extendedData;

  const ServiceProgressScreen({
    Key? key, 
    required this.appointment, 
    required this.extendedData
  }) : super(key: key);

  @override
  _ServiceProgressScreenState createState() => _ServiceProgressScreenState();
}

class _ServiceProgressScreenState extends State<ServiceProgressScreen> {
  List<Map<String, dynamic>> progressSteps = [];
  int currentStep = 0;
  Timer? _refreshTimer;
  StreamSubscription<DocumentSnapshot>? _appointmentSubscription;
  String _currentStatus = '';

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.appointment.appointmentStatus;
    _initializeProgressSteps();
    _startRealTimeUpdates();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _appointmentSubscription?.cancel();
    super.dispose();
  }

  void _startRealTimeUpdates() {
    // Option 1: Periodic refresh every 30 seconds
    _refreshTimer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (mounted) {
        setState(() {
          _initializeProgressSteps();
        });
      }
    });
    
    // Option 2: Firebase real-time listener (more efficient)
    _appointmentSubscription = FirebaseFirestore.instance
        .collection('appointments')
        .doc(widget.appointment.appointmentId)
        .snapshots()
        .listen((snapshot) {
      if (mounted && snapshot.exists) {
        // Update appointment status if changed
        String newStatus = snapshot.data()?['appointmentStatus'] ?? _currentStatus;
        if (newStatus != _currentStatus) {
          setState(() {
            // Update the local status variable
            _currentStatus = newStatus;
            _initializeProgressSteps();
          });
        }
      }
    });
  }

  void _initializeProgressSteps() {
    String status = _currentStatus.toLowerCase();
    DateTime now = DateTime.now();
    DateTime appointmentDate = widget.appointment.scheduledDate;
    DateTime appointmentStart = DateTime(
      appointmentDate.year, 
      appointmentDate.month, 
      appointmentDate.day,
      int.parse(widget.appointment.startTime.split(':')[0]),
      int.parse(widget.appointment.startTime.split(':')[1])
    );
    
    // 創建動態進度步驟基於實際服務內容
    List<String> serviceNames = [];
    if (widget.extendedData['serviceNames'] != null) {
      serviceNames = List<String>.from(widget.extendedData['serviceNames']);
    }
    
    // 如果預約已取消，只顯示取消狀態
    if (status == 'cancelled') {
      progressSteps = [
        {
          'title': 'Appointment Cancelled',
          'subtitle': 'This appointment has been cancelled',
          'time': _formatTime(widget.appointment.createdAt),
          'date': _formatDate(widget.appointment.createdAt),
          'completed': true,
          'icon': Icons.cancel,
          'color': Colors.red,
        },
      ];
      currentStep = 0;
      return;
    }

    // 如果是逾期狀態
    if (status == 'overdue') {
      progressSteps = [
        {
          'title': 'Booking Confirmed',
          'subtitle': 'Your appointment was confirmed',
          'time': _formatTime(widget.appointment.createdAt),
          'date': _formatDate(widget.appointment.createdAt),
          'completed': true,
          'icon': Icons.check_circle,
          'color': Colors.green,
        },
        {
          'title': 'Appointment Overdue',
          'subtitle': 'Please contact the workshop to reschedule',
          'time': widget.appointment.startTime,
          'date': _formatDate(widget.appointment.scheduledDate),
          'completed': true,
          'icon': Icons.warning,
          'color': Colors.red[800]!,
        },
      ];
      currentStep = 1;
      return;
    }
    
    // 正常預約的進度步驟
    progressSteps = [
      {
        'title': 'Booking Confirmed',
        'subtitle': 'Your appointment has been confirmed',
        'time': _formatTime(widget.appointment.createdAt),
        'date': _formatDate(widget.appointment.createdAt),
        'completed': true,
        'icon': Icons.check_circle,
        'color': Colors.green,
      },
      {
        'title': 'Appointment Scheduled',
        'subtitle': 'Workshop is preparing for your visit',
        'time': widget.appointment.startTime,
        'date': _formatDate(widget.appointment.scheduledDate),
        'completed': _shouldStepBeCompleted(status, 1, now, appointmentStart),
        'icon': Icons.schedule,
        'color': Colors.green,
      },
      {
        'title': 'Vehicle Received',
        'subtitle': 'Your car has arrived at the workshop',
        'time': widget.appointment.startTime,
        'date': _formatDate(widget.appointment.scheduledDate),
        'completed': _shouldStepBeCompleted(status, 2, now, appointmentStart),
        'icon': Icons.directions_car,
        'color': Colors.green,
      },
      {
        'title': 'Service Started',
        'subtitle': _getServiceDescription(serviceNames),
        'time': _calculateServiceTime(widget.appointment.startTime, 30),
        'date': _formatDate(widget.appointment.scheduledDate),
        'completed': _shouldStepBeCompleted(status, 3, now, appointmentStart),
        'icon': Icons.build,
        'color': Colors.green,
      },
      {
        'title': 'Service In Progress',
        'subtitle': 'Our technicians are working on your vehicle',
        'time': _calculateServiceTime(widget.appointment.startTime, 90),
        'date': _formatDate(widget.appointment.scheduledDate),
        'completed': _shouldStepBeCompleted(status, 4, now, appointmentStart),
        'icon': Icons.engineering,
        'color': Colors.green,
      },
      {
        'title': 'Quality Check',
        'subtitle': 'Final inspection and testing',
        'time': _calculateServiceTime(widget.appointment.startTime, 150),
        'date': _formatDate(widget.appointment.scheduledDate),
        'completed': _shouldStepBeCompleted(status, 5, now, appointmentStart),
        'icon': Icons.verified,
        'color': Colors.green,
      },
      {
        'title': 'Ready for Pickup',
        'subtitle': 'Your vehicle is ready for collection',
        'time': widget.appointment.endTime,
        'date': _formatDate(widget.appointment.scheduledDate),
        'completed': _shouldStepBeCompleted(status, 6, now, appointmentStart),
        'icon': Icons.done_all,
        'color': Colors.green,
      },
    ];

    // 如果狀態已完成，添加完成步驟
    if (status == 'completed') {
      progressSteps.add({
        'title': 'Service Completed',
        'subtitle': 'Thank you for choosing our service',
        'time': widget.appointment.endTime,
        'date': _formatDate(widget.appointment.scheduledDate),
        'completed': true,
        'icon': Icons.celebration,
        'color': Colors.green,
      });
    }

    // 找到當前步驟
    currentStep = 0;
    for (int i = 0; i < progressSteps.length; i++) {
      if (progressSteps[i]['completed']) {
        currentStep = i;
      }
    }
  }

  bool _shouldStepBeCompleted(String status, int stepIndex, DateTime now, DateTime appointmentStart) {
    switch (status.toLowerCase()) {
      case 'pending':
        return stepIndex <= 0;
      case 'confirmed':
        return stepIndex <= 1;
      case 'in_progress':
        return stepIndex <= 4;
      case 'ready_for_pickup':
        return stepIndex <= 6;
      case 'completed':
        return true;
      case 'overdue':
        return stepIndex <= 1;
      default:
        return false;
    }
  }

  String _getServiceDescription(List<String> serviceNames) {
    if (serviceNames.isEmpty) return 'Service in progress';
    if (serviceNames.length == 1) return serviceNames.first;
    return '${serviceNames.first} and ${serviceNames.length - 1} more service${serviceNames.length > 2 ? 's' : ''}';
  }

  String _calculateServiceTime(String startTime, int minutesToAdd) {
    try {
      List<String> timeParts = startTime.split(':');
      int hour = int.parse(timeParts[0]);
      int minute = int.parse(timeParts[1]);
      
      DateTime startDateTime = DateTime(2024, 1, 1, hour, minute);
      DateTime newDateTime = startDateTime.add(Duration(minutes: minutesToAdd));
      
      return "${newDateTime.hour.toString().padLeft(2, '0')}:${newDateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return startTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    String workshopName = widget.extendedData['workshopName'] ?? 'Workshop';
    String carModel = widget.extendedData['carModel'] ?? 'Your Car';
    String plateNumber = widget.extendedData['plateNumber'] ?? 'N/A';
    String status = _currentStatus;
    
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Service Progress',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.black),
            onPressed: () {
              setState(() {
                _initializeProgressSteps();
              });
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _initializeProgressSteps();
          });
        },
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // Status Overview Card
              Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: status.toLowerCase() == 'overdue' 
                        ? [Colors.red[600]!, Colors.red[800]!]
                        : status.toLowerCase() == 'cancelled'
                        ? [Colors.red[600]!, Colors.red[800]!]
                        : [Colors.blue[600]!, Colors.blue[800]!],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: status.toLowerCase() == 'overdue' 
                          ? Colors.red.withOpacity(0.3)
                          : status.toLowerCase() == 'cancelled'
                          ? Colors.red.withOpacity(0.3)
                          : Colors.blue.withOpacity(0.3),
                      blurRadius: 15,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.directions_car, 
                                     color: Colors.white, size: 20),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plateNumber,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                carModel,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildStatusChip(status),
                      ],
                    ),
                    
                    SizedBox(height: 16),
                    
                    Text(
                      workshopName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    // Progress Bar
                    if (status.toLowerCase() != 'cancelled')
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Progress',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${((currentStep + 1) / progressSteps.length * 100).round()}%',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: currentStep + 1,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: progressSteps.length - currentStep - 1,
                                  child: Container(),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),

              // Vehicle Details Card
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Service Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    _buildInfoRow('Appointment ID', widget.appointment.appointmentId),
                    _buildInfoRow('Date', _formatDate(widget.appointment.scheduledDate)),
                    _buildInfoRow('Time', '${widget.appointment.startTime} - ${widget.appointment.endTime}'),
                    _buildInfoRow('Services', _getServiceDescription(
                      widget.extendedData['serviceNames'] != null 
                        ? List<String>.from(widget.extendedData['serviceNames']) 
                        : []
                    )),
                  ],
                ),
              ),

              SizedBox(height: 16),

              // Progress Timeline
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20),
                    ...progressSteps.map((step) {
                      int index = progressSteps.indexOf(step);
                      bool isLast = index == progressSteps.length - 1;
                      
                      return _buildTimelineItem(
                        step['title'],
                        step['subtitle'],
                        step['time'],
                        step['date'],
                        step['completed'],
                        step['icon'],
                        step['color'],
                        !isLast,
                        index == currentStep,
                      );
                    }).toList(),
                  ],
                ),
              ),

              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String text;
    IconData icon;
    
    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        text = 'PENDING';
        icon = Icons.schedule;
        break;
      case 'confirmed':
        color = Colors.blue;
        text = 'CONFIRMED';
        icon = Icons.check_circle_outline;
        break;
      case 'in_progress':
        color = Colors.purple;
        text = 'IN PROGRESS';
        icon = Icons.build_circle;
        break;
      case 'ready_for_pickup':
        color = Colors.green;
        text = 'READY';
        icon = Icons.done_all;
        break;
      case 'completed':
        color = Colors.green;
        text = 'COMPLETED';
        icon = Icons.celebration;
        break;
      case 'overdue':
        color = Colors.red[800]!;
        text = 'OVERDUE';
        icon = Icons.warning;
        break;
      case 'cancelled':
        color = Colors.red;
        text = 'CANCELLED';
        icon = Icons.cancel;
        break;
      default:
        color = Colors.grey;
        text = status.toUpperCase();
        icon = Icons.help_outline;
    }
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12),
          SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    String subtitle,
    String time,
    String date,
    bool completed,
    IconData icon,
    Color color,
    bool showLine,
    bool isActive,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: completed ? color : (isActive ? color.withOpacity(0.3) : Colors.grey[200]),
                shape: BoxShape.circle,
                border: Border.all(
                  color: completed ? color : (isActive ? color : Colors.grey[300]!),
                  width: 2,
                ),
              ),
              child: Icon(
                completed ? Icons.check : icon,
                color: completed ? Colors.white : (isActive ? color : Colors.grey[500]),
                size: 18,
              ),
            ),
            if (showLine)
              Container(
                width: 2,
                height: 50,
                color: completed ? color.withOpacity(0.3) : Colors.grey[300],
                margin: EdgeInsets.symmetric(vertical: 4),
              ),
          ],
        ),
        SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: showLine ? 24 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: completed ? Colors.black : (isActive ? Colors.black87 : Colors.grey[600]),
                        ),
                      ),
                    ),
                    if (completed)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color == Colors.red || color == Colors.red[800] 
                              ? Colors.red[50] 
                              : Colors.green[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          color == Colors.red || color == Colors.red[800] ? 'Alert' : 'Done',
                          style: TextStyle(
                            fontSize: 10,
                            color: color == Colors.red || color == Colors.red[800] 
                                ? Colors.red[700] 
                                : Colors.green[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else if (isActive)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Active',
                          style: TextStyle(
                            fontSize: 10,
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 14, color: Colors.grey[500]),
                    SizedBox(width: 4),
                    Text(
                      '$date $time',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return "${weekdays[date.weekday % 7]} ${date.day} ${months[date.month - 1]}";
  }

  String _formatTime(DateTime dateTime) {
    String hour = dateTime.hour.toString().padLeft(2, '0');
    String minute = dateTime.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }
}