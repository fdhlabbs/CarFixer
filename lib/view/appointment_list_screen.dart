import 'package:car_fixer/utils/cus_bottom_nav.dart';
import 'package:flutter/material.dart';
import '../repo/appointment_repository.dart';
import '../model/appointment.dart';
import '../model/appointment_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../view/serviceProgressTracking.dart';
import 'package:url_launcher/url_launcher.dart';
import '../view/payment.dart';


class AppointmentListScreen extends StatefulWidget {
  final String? userId;
  
  const AppointmentListScreen({Key? key, this.userId}) : super(key: key);

  @override
  _AppointmentListScreenState createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen> {
  int _selectedTab = 0;
  Map<String, bool> _expandedCards = {};
  Map<String, Map<String, dynamic>> _cachedExtendedData = {};
  
  // Filter variable
  String _selectedFilter = 'All';
  
  // Available filters based on current tab
  List<String> get _availableFilters {
    if (_selectedTab == 0) {
      // ONGOING filters
      return ['All', 'Pending', 'Confirmed', 'In Progress'];
    } else {
      // PAST filters
      return ['All', 'Ready for Pickup', 'Completed', 'Overdue', 'Cancelled'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Container(
          height: 40, 
          child: Image.asset(
            'assets/images/carFixer_logo.png', 
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Modern Tab Design with Filter
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                // Tab selector
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedTab = 0;
                            _selectedFilter = 'All';
                          }),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _selectedTab == 0 ? Colors.blue : Colors.transparent,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Text(
                              "ONGOING",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _selectedTab == 0 ? Colors.white : Colors.grey[600],
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedTab = 1;
                            _selectedFilter = 'All';
                          }),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _selectedTab == 1 ? Colors.blue : Colors.transparent,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Text(
                              "PAST",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _selectedTab == 1 ? Colors.white : Colors.grey[600],
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Filter dropdown
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.filter_list, color: Colors.grey[600], size: 20),
                    SizedBox(width: 8),
                    Text(
                      "Filter:",
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedFilter,
                            isDense: true,
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedFilter = newValue ?? 'All';
                              });
                            },
                            items: _availableFilters.map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(
                                  value,
                                  style: TextStyle(fontSize: 14),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: _buildAppointmentList(),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(currentIndex: 0),
    );
  }

  Widget _buildAppointmentList() {
    if (widget.userId != null) {
      return StreamBuilder<List<Appointment>>(
        stream: AppointmentRepository.getAppointmentsByUserStream(widget.userId!),
        builder: (context, snapshot) {
          return _buildStreamContent(snapshot);
        },
      );
    } else {
      return FutureBuilder<List<Appointment>>(
        future: _getFilteredAppointments(),
        builder: (context, snapshot) {
          return _buildFutureContent(snapshot);
        },
      );
    }
  }

  Widget _buildStreamContent(AsyncSnapshot<List<Appointment>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return Center(child: CircularProgressIndicator(color: Colors.blue));
    }

    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              "Error loading appointments",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => setState(() {}),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (!snapshot.hasData || snapshot.data!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              "No appointments found",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    List<Appointment> filteredAppointments = _filterAppointmentsByTab(snapshot.data!);
    
    // Apply status filter
    if (_selectedFilter != 'All') {
      filteredAppointments = filteredAppointments.where((appointment) {
        String status = appointment.appointmentStatus.toLowerCase();
        String filterStatus = _selectedFilter.toLowerCase().replaceAll(' ', '_');
        return status == filterStatus;
      }).toList();
    }

    if (filteredAppointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              _selectedFilter == 'All' 
                ? "No ${_selectedTab == 0 ? 'ongoing' : 'past'} appointments"
                : "No $_selectedFilter appointments found",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: filteredAppointments.length,
      itemBuilder: (context, index) {
        final appointment = filteredAppointments[index];
        return _buildAppointmentCard(appointment);
      },
    );
  }

  Widget _buildFutureContent(AsyncSnapshot<List<Appointment>> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return Center(child: CircularProgressIndicator(color: Colors.blue));
    }

    if (snapshot.hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              "Error loading appointments",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => setState(() {}),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (!snapshot.hasData || snapshot.data!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
            SizedBox(height: 16),
            Text(
              "No appointments found",
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: snapshot.data!.length,
      itemBuilder: (context, index) {
        final appointment = snapshot.data![index];
        return _buildAppointmentCard(appointment);
      },
    );
  }

  Widget _buildAppointmentCard(Appointment appointment) {
    // Check if data is already cached
    if (_cachedExtendedData.containsKey(appointment.appointmentId)) {
      return AppointmentCardWidget(
        appointment: appointment,
        extendedData: _cachedExtendedData[appointment.appointmentId]!,
        isExpanded: _expandedCards[appointment.appointmentId] ?? false,
        onExpansionChanged: (expanded) {
          _expandedCards[appointment.appointmentId] = expanded;
        },
        onShowDetails: (appointment, extendedData) => 
            _showAppointmentDetails(appointment, extendedData),
        onCancel: _cancelAppointment,
        onPayNow: _showPaymentOptions,
        onNavigate: _openWazeNavigation,
      );
    }
    
    return FutureBuilder<Map<String, dynamic>>(
      future: _getAppointmentExtendedData(appointment),
      builder: (context, detailSnapshot) {
        final extendedData = detailSnapshot.data ?? {};
        
        // Cache the data once loaded
        if (detailSnapshot.hasData) {
          _cachedExtendedData[appointment.appointmentId] = extendedData;
        }
        
        return AppointmentCardWidget(
          appointment: appointment,
          extendedData: extendedData,
          isExpanded: _expandedCards[appointment.appointmentId] ?? false,
          onExpansionChanged: (expanded) {
            _expandedCards[appointment.appointmentId] = expanded;
          },
          onShowDetails: (appointment, extendedData) => 
              _showAppointmentDetails(appointment, extendedData),
          onCancel: _cancelAppointment,
          onPayNow: _showPaymentOptions,
          onNavigate: _openWazeNavigation,
        );
      },
    );
  }

  // ... (保留所有其他方法不變)
  
  List<Appointment> _filterAppointmentsByTab(List<Appointment> appointments) {
    if (_selectedTab == 0) {
      // ONGOING tab: pending, confirmed, in_progress
      return appointments.where((appointment) {
        return ['pending', 'confirmed', 'in_progress'].contains(appointment.appointmentStatus.toLowerCase());
      }).toList();
    } else {
      // PAST tab: ready_for_pickup, completed, cancelled
      return appointments.where((appointment) {
        return ['ready_for_pickup', 'completed', 'overdue', 'cancelled'].contains(appointment.appointmentStatus.toLowerCase());
      }).toList();
    }
  }

  Future<List<Appointment>> _getFilteredAppointments() async {
    try {
      if (_selectedTab == 0) {
        // ONGOING: pending, confirmed, in_progress
        List<Appointment> ongoingAppointments = [];
        
        final futures = await Future.wait([
          AppointmentRepository.getAppointmentsByStatus('pending'),
          AppointmentRepository.getAppointmentsByStatus('confirmed'),
          AppointmentRepository.getAppointmentsByStatus('in_progress'),
        ]);
        
        for (List<Appointment> statusList in futures) {
          ongoingAppointments.addAll(statusList);
        }
        
        return ongoingAppointments;
      } else {
        // PAST: ready_for_pickup, completed, cancelled
        List<Appointment> pastAppointments = [];
        
        final futures = await Future.wait([
          AppointmentRepository.getAppointmentsByStatus('ready_for_pickup'),
          AppointmentRepository.getAppointmentsByStatus('completed'),
          AppointmentRepository.getAppointmentsByStatus('overdue'),
          AppointmentRepository.getAppointmentsByStatus('cancelled'),
        ]);
        
        for (List<Appointment> statusList in futures) {
          pastAppointments.addAll(statusList);
        }
        
        return pastAppointments;
      }
    } catch (e) {
      print('Error getting filtered appointments: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> _getAppointmentExtendedData(Appointment appointment) async {
    Map<String, dynamic> extendedData = {};

    try {
      // 獲取工作坊信息
      final workshopDoc = await FirebaseFirestore.instance
          .collection('workshop')
          .doc(appointment.workshopId)
          .get();
      if (workshopDoc.exists) {
        final workshopData = workshopDoc.data()!;
        extendedData['workshopName'] = workshopData['name'] ?? workshopData['workshopName'] ?? 'Unnamed Workshop';
        extendedData['workshopPhone'] = workshopData['phone'] ?? workshopData['contactNumber'] ?? 'No Phone';
        extendedData['workshopAddress'] = workshopData['address'] ?? workshopData['location'] ?? '';
        extendedData['workshopLatitude'] = workshopData['latitude'] ?? 0.0;
        extendedData['workshopLongitude'] = workshopData['longitude'] ?? 0.0;
      }

      final carDoc = await FirebaseFirestore.instance
          .collection('cars')
          .doc(appointment.carId)
          .get();
      if (carDoc.exists) {
        final carData = carDoc.data()!;
        String brand = carData['brand'] ?? 'Unknown';
        String model = carData['model'] ?? 'Model';
        String plateNumber = carData['plateNumber'] ?? carData['carNumber'] ?? 'N/A';
        String year = carData['year']?.toString() ?? '';
        
        if (year.isNotEmpty && year != 'null') {
          extendedData['carModel'] = '$brand $model ($year)';
        } else {
          extendedData['carModel'] = '$brand $model';
        }
        extendedData['plateNumber'] = plateNumber;
      }

      final services = await AppointmentRepository.getAppointmentServices(appointment.appointmentId);
      if (services.isNotEmpty) {
        List<String> serviceNames = [];
        List<double> servicePrices = [];
        List<String> serviceDescriptions = [];
        List<int> serviceDurations = [];
        String primaryServiceName = '';
        String primaryServiceCategory = '';
        
        // 獲取每個服務的詳細信息
        for (AppointmentService appointmentService in services) {
          try {
            final serviceDoc = await FirebaseFirestore.instance
                .collection('services')
                .doc(appointmentService.serviceId)
                .get();
                
            if (serviceDoc.exists) {
              final serviceData = serviceDoc.data()!;
              String serviceName = serviceData['serviceName'] ?? serviceData['name'] ?? 'Unknown Service';
              double price = (serviceData['price'] ?? 0).toDouble();
              String description = serviceData['description'] ?? '';
              int duration = serviceData['durationMinutes'] ?? 0;
              
              serviceNames.add(serviceName);
              servicePrices.add(price);
              serviceDescriptions.add(description);
              serviceDurations.add(duration);
              
              if (primaryServiceName.isEmpty) {
                primaryServiceName = serviceName;
                String serviceCategoryID = serviceData['serviceCategoryID'] ?? '';
                
                if (serviceCategoryID.isNotEmpty) {
                  try {
                    final categoryDoc = await FirebaseFirestore.instance
                        .collection('service_category')
                        .doc(serviceCategoryID)
                        .get();
                    if (categoryDoc.exists) {
                      final categoryData = categoryDoc.data()!;
                      primaryServiceCategory = categoryData['serviceCategoryName'] ?? categoryData['name'] ?? 'Service';
                    }
                  } catch (e) {
                    print('Error fetching service category: $e');
                  }
                }
              }
            } else {
              serviceNames.add('Service ${appointmentService.serviceId}');
              servicePrices.add(0.0);
              serviceDescriptions.add('');
              serviceDurations.add(0);
            }
          } catch (e) {
            print('Error fetching service ${appointmentService.serviceId}: $e');
            serviceNames.add('Service ${appointmentService.serviceId}');
            servicePrices.add(0.0);
            serviceDescriptions.add('');
            serviceDurations.add(0);
          }
        }
        
        extendedData['serviceNames'] = serviceNames;
        extendedData['servicePrices'] = servicePrices;
        extendedData['serviceDescriptions'] = serviceDescriptions;
        extendedData['serviceDurations'] = serviceDurations;
        extendedData['serviceCategory'] = primaryServiceCategory;
        extendedData['primaryService'] = primaryServiceName.isNotEmpty 
            ? primaryServiceName 
            : (serviceNames.isNotEmpty ? serviceNames.first : 'Service Details');
            
        if (serviceNames.length > 1) {
          double totalPrice = servicePrices.fold(0.0, (sum, price) => sum + price);
          String priceText = totalPrice > 0 ? ' (Total: RM${totalPrice.toStringAsFixed(2)})' : '';
          extendedData['primaryService'] = '${serviceNames.first} (+${serviceNames.length - 1} more)$priceText';
        }
      }

    } catch (e) {
      print('Error fetching extended data: $e');
    }

    return extendedData;
  }

  // Method to open Waze navigation
  void _openWazeNavigation(Map<String, dynamic> extendedData) async {
    try {
      String workshopName = extendedData['workshopName'] ?? 'Workshop';
      String address = extendedData['workshopAddress'] ?? '';
      String location = extendedData['workshopLocation'] ?? '';
      double latitude = (extendedData['workshopLatitude'] ?? 0.0).toDouble();
      double longitude = (extendedData['workshopLongitude'] ?? 0.0).toDouble();
      
      String wazeUrl;
      if (latitude != 0.0 && longitude != 0.0) {
        wazeUrl = 'waze://?ll=$latitude,$longitude&navigate=yes';
      } else if (address.isNotEmpty) {
        String encodedAddress = Uri.encodeComponent(address);
        wazeUrl = 'waze://?q=$encodedAddress&navigate=yes';
      }else if (location.isNotEmpty) {
        String encodedLocation = Uri.encodeComponent(location);
        wazeUrl = 'waze://?q=$encodedLocation&navigate=yes';
      }
        else {
        String encodedName = Uri.encodeComponent(workshopName);
        wazeUrl = 'waze://?q=$encodedName&navigate=yes';
      }
      
      final Uri wazeUri = Uri.parse(wazeUrl);
      
      if (await canLaunchUrl(wazeUri)) {
        await launchUrl(wazeUri, mode: LaunchMode.externalApplication);
      } else {
        _showNavigationOptions(extendedData);
      }
    } catch (e) {
      print('Error opening Waze: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 8),
              Text('Failed to open navigation app'),
            ],
          ),
          backgroundColor: Colors.red[600],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  void _showNavigationOptions(Map<String, dynamic> extendedData) {
    String workshopName = extendedData['workshopName'] ?? 'Workshop';
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.navigation, size: 48, color: Colors.blue),
              SizedBox(height: 16),
              Text(
                'Choose Navigation App',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Navigate to $workshopName',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _openGoogleMaps(extendedData);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: Icon(Icons.map),
                  label: Text('Open Google Maps'),
                ),
              ),
              
              SizedBox(height: 12),
              
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    String wazePlayStore = 'https://play.google.com/store/apps/details?id=com.waze';
                    final Uri playStoreUri = Uri.parse(wazePlayStore);
                    if (await canLaunchUrl(playStoreUri)) {
                      await launchUrl(playStoreUri, mode: LaunchMode.externalApplication);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.blue),
                    padding: EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: Icon(Icons.download, color: Colors.blue),
                  label: Text('Install Waze', style: TextStyle(color: Colors.blue)),
                ),
              ),
              
              SizedBox(height: 12),
              
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openGoogleMaps(Map<String, dynamic> extendedData) async {
    try {
      String address = extendedData['workshopAddress'] ?? '';
      double latitude = (extendedData['workshopLatitude'] ?? 0.0).toDouble();
      double longitude = (extendedData['workshopLongitude'] ?? 0.0).toDouble();
      
      String googleMapsUrl;
      if (latitude != 0.0 && longitude != 0.0) {
        googleMapsUrl = 'google.navigation:q=$latitude,$longitude&mode=d';
      } else if (address.isNotEmpty) {
        String encodedAddress = Uri.encodeComponent(address);
        googleMapsUrl = 'google.navigation:q=$encodedAddress&mode=d';
      } else {
        String workshopName = extendedData['workshopName'] ?? 'Workshop';
        String encodedName = Uri.encodeComponent(workshopName);
        googleMapsUrl = 'google.navigation:q=$encodedName&mode=d';
      }
      
      final Uri googleMapsUri = Uri.parse(googleMapsUrl);
      
      if (await canLaunchUrl(googleMapsUri)) {
        await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      } else {
        String webUrl;
        if (latitude != 0.0 && longitude != 0.0) {
          webUrl = 'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';
        } else if (address.isNotEmpty) {
          String encodedAddress = Uri.encodeComponent(address);
          webUrl = 'https://www.google.com/maps/dir/?api=1&destination=$encodedAddress';
        } else {
          String workshopName = extendedData['workshopName'] ?? 'Workshop';
          String encodedName = Uri.encodeComponent(workshopName);
          webUrl = 'https://www.google.com/maps/search/$encodedName';
        }
        
        final Uri webUri = Uri.parse(webUrl);
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      print('Error opening Google Maps: $e');
    }
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const weekdays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 
                     'Thursday', 'Friday', 'Saturday'];
    
    return "${date.day} ${months[date.month - 1]} ${date.year}, ${weekdays[date.weekday % 7]}";
  }

  void _showAppointmentDetails(Appointment appointment, Map<String, dynamic> extendedData) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceProgressScreen(
          appointment: appointment,
          extendedData: extendedData,
        ),
      ),
    );
  }

  void _cancelAppointment(Appointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10.0,
                offset: Offset(0.0, 10.0),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_rounded,
                  color: Colors.red[400],
                  size: 30,
                ),
              ),
              
              SizedBox(height: 16),
              
              Text(
                'Cancel Appointment',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              
              SizedBox(height: 12),
              
              Text(
                'Are you sure you want to cancel this appointment?\n\nThis action cannot be undone and you may need to reschedule.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  height: 1.4,
                ),
              ),
              
              SizedBox(height: 20),
              
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                        SizedBox(width: 6),
                        Text(
                          '${_formatDate(appointment.scheduledDate)} ${appointment.startTime}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.build, size: 16, color: Colors.grey[600]),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            appointment.appointmentId,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 24),
              
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Keep Appointment',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  
                  SizedBox(width: 12),
                  
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[400],
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Yes, Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await AppointmentRepository.updateAppointmentStatus(
          appointment.appointmentId,
          'cancelled',
        );
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Appointment cancelled successfully'),
              ],
            ),
            backgroundColor: Colors.green[600],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: EdgeInsets.all(16),
          ),
        );
        
        setState(() {});
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text('Failed to cancel appointment: $e')),
              ],
            ),
            backgroundColor: Colors.red[600],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  void _showPaymentOptions(Appointment appointment) async {
    try {
      // Get linked appointment services
      final services = await AppointmentRepository.getAppointmentServices(appointment.appointmentId);

      double totalPrice = 0.0;

      // For each appointment service, fetch the service details
      for (final apptService in services) {
        final serviceDoc = await FirebaseFirestore.instance
            .collection('services')
            .doc(apptService.serviceId)
            .get();

        if (serviceDoc.exists) {
          final serviceData = serviceDoc.data()!;
          double price = (serviceData['price'] ?? 0).toDouble();
          totalPrice += price;
        }
      }

      if (totalPrice <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No valid services or prices found")),
        );
        return;
      }

      // Convert to sen (Stripe expects smallest currency unit)
      final amountInSen = (totalPrice * 100).toInt() + 5000; // Adding RM50.00 service fee

      await makeStripePayment(
        context,
        amountInSen: amountInSen,
        description: "Payment for ${appointment.appointmentId}",
        appointment: appointment,
      );
    } catch (e) {
      print('Payment error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment failed: ${e.toString()}")),
      );
    }
  }
}

// 分離出來的預約卡片 Widget
class AppointmentCardWidget extends StatefulWidget {
  final Appointment appointment;
  final Map<String, dynamic> extendedData;
  final bool isExpanded;
  final Function(bool) onExpansionChanged;
  final Function(Appointment, Map<String, dynamic>) onShowDetails;
  final Function(Appointment) onCancel;
  final Function(Appointment) onPayNow;
  final Function(Map<String, dynamic>) onNavigate;

  const AppointmentCardWidget({
    Key? key,
    required this.appointment,
    required this.extendedData,
    required this.isExpanded,
    required this.onExpansionChanged,
    required this.onShowDetails,
    required this.onCancel,
    required this.onPayNow,
    required this.onNavigate,
  }) : super(key: key);

  @override
  _AppointmentCardWidgetState createState() => _AppointmentCardWidgetState();
}

class _AppointmentCardWidgetState extends State<AppointmentCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    
    if (_isExpanded) {
      _animationController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      widget.onExpansionChanged(_isExpanded);
      
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    String serviceCenter = widget.extendedData['workshopName'] ?? 'Loading...';
    String phone = widget.extendedData['workshopPhone'] ?? 'N/A';
    String carModel = widget.extendedData['carModel'] ?? 'Loading...';
    String plateNumber = widget.extendedData['plateNumber'] ?? 'N/A';
    String serviceType = widget.extendedData['primaryService'] ?? 'Service Details Loading...';
    String date = _formatDate(widget.appointment.scheduledDate);
    String time = '${widget.appointment.startTime} - ${widget.appointment.endTime}';
    String status = widget.appointment.appointmentStatus;

    // Status styling with corrected logic
    Color statusColor;
    String statusText;
    bool showCancel = false;
    bool showPayNow = false;

    switch (status.toLowerCase()) {
      case 'pending':
        statusColor = Colors.orange;
        statusText = 'PENDING';
        showCancel = true;
        break;
      case 'confirmed':
        statusColor = Colors.blue;
        statusText = 'CONFIRMED';
        showCancel = true;
        break;
      case 'in_progress':
        statusColor = Colors.orange;
        statusText = 'IN PROGRESS';
        showCancel = false;
        break;
      case 'ready_for_pickup':
        statusColor = Colors.green;
        statusText = 'READY FOR PICKUP';
        showPayNow = true;
        break;
      case 'completed':
        statusColor = Colors.green;
        statusText = 'COMPLETED';
        showPayNow = false;
        break;
      case 'overdue':
        statusColor = Colors.red[800]!;
        statusText = 'OVERDUE';
        showPayNow = false;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusText = 'CANCELLED';
        break;
      default:
        statusColor = Colors.grey;
        statusText = status.toUpperCase();
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16),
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
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with service center and car info
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        serviceCenter,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "📞 $phone",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                // Car badge with plate number
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.grey[800],
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.directions_car, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            plateNumber,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        carModel,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Service info with icon - Enhanced with expand/collapse
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.build_circle, color: Colors.grey[600], size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          serviceType,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: statusColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  
                  // Basic service info (always visible)
                  ...(_buildBasicServiceDetails()),
                  
                  // Expandable detailed service info with animation
                  AnimatedBuilder(
                    animation: _expandAnimation,
                    builder: (context, child) {
                      return SizeTransition(
                        sizeFactor: _expandAnimation,
                        child: child,
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildDetailedServiceInfo(),
                    ),
                  ),
                  
                  // Expand/Collapse button
                  if (widget.extendedData['serviceNames'] != null && 
                      List<String>.from(widget.extendedData['serviceNames']).length > 1)
                    GestureDetector(
                      onTap: _toggleExpansion,
                      child: Container(
                        margin: EdgeInsets.only(top: 8),
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isExpanded ? 'Show Less Details' : 'Show More Details',
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(width: 4),
                            AnimatedRotation(
                              turns: _isExpanded ? 0.5 : 0.0,
                              duration: Duration(milliseconds: 300),
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.blue,
                                size: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(height: 12),

            // Navigation to workshop (only for pending/confirmed appointments)
            if (['pending', 'confirmed'].contains(status.toLowerCase()) && 
                widget.extendedData['workshopAddress'] != null && 
                widget.extendedData['workshopAddress'].toString().isNotEmpty)
              Container(
                margin: EdgeInsets.only(bottom: 12),
                child: OutlinedButton.icon(
                  onPressed: () => widget.onNavigate(widget.extendedData),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.blue[600]!),
                    backgroundColor: Colors.blue[50],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  ),
                  icon: Icon(
                    Icons.navigation,
                    color: Colors.blue[700],
                    size: 18,
                  ),
                  label: Text(
                    'Navigate with Waze',
                    style: TextStyle(
                      color: Colors.blue[700],
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),

            // Service type badge - Dynamic
            if (widget.extendedData['serviceCategory'] != null)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_getServiceIcon(widget.extendedData['serviceCategory']), 
                         size: 14, color: Colors.grey[600]),
                    SizedBox(width: 4),
                    Text(
                      widget.extendedData['serviceCategory'] ?? "Service",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),

            SizedBox(height: 16),

            // Date and time info
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "DATE",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        date,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        showPayNow ? "PICK-UP TIME" : "APPOINTMENT TIME",
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        showPayNow ? widget.appointment.endTime : time,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => widget.onShowDetails(widget.appointment, widget.extendedData),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.blue),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      "View",
                      style: TextStyle(color: Colors.blue),
                    ),
                  ),
                ),


                if (showCancel) ...[
                  SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => widget.onCancel(widget.appointment),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        "CANCEL",
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],



                if (showPayNow) ...[
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => widget.onPayNow(widget.appointment),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        "Pay Now",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to build basic service details (always visible)
  List<Widget> _buildBasicServiceDetails() {
    List<Widget> details = [];
    
    // Show primary service with price if available
    if (widget.extendedData['serviceNames'] != null && widget.extendedData['serviceNames'] is List) {
      List<String> names = List<String>.from(widget.extendedData['serviceNames']);
      List<double> prices = widget.extendedData['servicePrices'] != null ? 
          List<double>.from(widget.extendedData['servicePrices']) : [];
      
      if (names.isNotEmpty) {
        String primaryService = names.first;
        String priceText = prices.isNotEmpty ? ' - RM${prices.first.toStringAsFixed(2)}' : '';
        
        details.add(
          Row(
            children: [
              Expanded(
                child: Text(
                  "• $primaryService$priceText",
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
        
        // Show count if multiple services
        if (names.length > 1) {
          double totalPrice = prices.fold(0.0, (sum, price) => sum + price);
          details.add(
            Text(
              "and ${names.length - 1} more service ${names.length > 2 ? 's' : ''}${totalPrice > 0 ? " - Total: RM${totalPrice.toStringAsFixed(2)}" : ""}",
              style: TextStyle(
                color: Colors.grey[600], 
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            ),
          );
        }
      }
    }
    
    // If no specific details available, show loading message
    if (details.isEmpty) {
      details.add(
        Text(
          "Loading service details...",
          style: TextStyle(color: Colors.grey[500], fontSize: 12, fontStyle: FontStyle.italic),
        ),
      );
    }
    
    return details;
  }

  // Helper method to build detailed service info (expandable)
  List<Widget> _buildDetailedServiceInfo() {
    List<Widget> details = [];
    
    if (widget.extendedData['serviceNames'] != null && widget.extendedData['serviceNames'] is List) {
      List<String> names = List<String>.from(widget.extendedData['serviceNames']);
      List<double> prices = widget.extendedData['servicePrices'] != null ? 
          List<double>.from(widget.extendedData['servicePrices']) : [];
      List<String> descriptions = widget.extendedData['serviceDescriptions'] != null ? 
          List<String>.from(widget.extendedData['serviceDescriptions']) : [];
      List<int> durations = widget.extendedData['serviceDurations'] != null ? 
          List<int>.from(widget.extendedData['serviceDurations']) : [];
      
      details.add(
        Padding(
          padding: EdgeInsets.only(top: 12, bottom: 8),
          child: Text(
            "Service Details:",
            style: TextStyle(
              color: Colors.grey[700],
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
      
      // Show all services in expanded view
      for (int i = 0; i < names.length; i++) {
        String serviceName = names[i];
        String priceText = prices.length > i && prices[i] > 0 ? 
            ' - RM${prices[i].toStringAsFixed(2)}' : '';
        String durationText = durations.length > i && durations[i] > 0 ? 
            ' (${durations[i]}min)' : '';
        String description = descriptions.length > i ? descriptions[i] : '';
        
        details.add(
          Container(
            margin: EdgeInsets.only(bottom: 8),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 14, color: Colors.green),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "$serviceName$priceText$durationText",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[800],
                        ),
                      ),
                    ),
                  ],
                ),
                if (description.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 4, left: 20),
                    child: Text(
                      description,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      }
      
      // Total price summary
      if (prices.isNotEmpty && prices.any((price) => price > 0)) {
        double totalPrice = prices.fold(0.0, (sum, price) => sum + price);
        details.add(
          Container(
            margin: EdgeInsets.only(top: 8),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.receipt, size: 14, color: Colors.blue[700]),
                SizedBox(width: 6),
                Text(
                  "Total Service Cost: ",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  "RM${totalPrice.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
    
    return details;
  }

  // Helper method to get appropriate icon for service category
  IconData _getServiceIcon(String? category) {
    if (category == null) return Icons.build;
    
    switch (category.toLowerCase()) {
      case 'tyres & wheel care':
      case 'tire':
      case 'wheel':
        return Icons.tire_repair;
      case 'engine':
      case 'motor':
        return Icons.precision_manufacturing;
      case 'brake':
      case 'brakes':
        return Icons.disc_full;
      case 'oil change':
      case 'oil':
        return Icons.oil_barrel;
      case 'battery':
        return Icons.battery_full;
      case 'air conditioning':
      case 'ac':
        return Icons.ac_unit;
      case 'inspection':
        return Icons.search;
      case 'maintenance':
      case 'periodic maintenance':
        return Icons.build_circle;
      default:
        return Icons.build;
    }
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const weekdays = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 
                     'Thursday', 'Friday', 'Saturday'];
    
    return "${date.day} ${months[date.month - 1]} ${date.year}, ${weekdays[date.weekday % 7]}";
  }
}