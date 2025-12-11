import 'package:flutter/material.dart';
import '../model/service.dart';
import '../model/service_category.dart';
import '../repo/service_category_repository.dart';
import '../repo/service_repository.dart';

enum ServiceViewState { idle, loading, success, error }

// UI Models for the existing ServiceListPage
class ServiceItem {
  final String serviceId;
  final int id;
  final String title;
  final double price;
  final String? paragraph;
  final List<String>? bullets;
  bool expanded;

  ServiceItem({
    required this.serviceId,
    required this.id,
    required this.title,
    required this.price,
    this.paragraph,
    this.bullets,
    this.expanded = false,
  });
}

class ServiceCategoryUI {
  final String title;
  final IconData icon;
  final bool singleSelect;
  final List<ServiceItem> items;
  bool expanded;
  int? selectedId; // for singleSelect
  Set<int> selectedIds; // for multiSelect

  ServiceCategoryUI({
    required this.title,
    required this.icon,
    required this.singleSelect,
    required this.items,
    this.expanded = false,
    this.selectedId,
    Set<int>? selectedIds,
  }) : selectedIds = selectedIds ?? <int>{};
}

class ServiceViewModel extends ChangeNotifier {
  final ServiceRepository _serviceRepository = ServiceRepository();
  final ServiceCategoryRepository _categoryRepository = ServiceCategoryRepository();

  // State management
  ServiceViewState _state = ServiceViewState.idle;
  String? _errorMessage;

  // Data
  List<Service> _services = [];
  List<ServiceCategory> _serviceCategories = [];
  List<ServiceCategoryUI> _uiCategories = [];

  // Getters
  ServiceViewState get state => _state;
  String? get errorMessage => _errorMessage;
  List<Service> get services => List.unmodifiable(_services);
  List<ServiceCategory> get serviceCategories => List.unmodifiable(_serviceCategories);
  List<ServiceCategoryUI> get categories => _uiCategories; // Mutable for UI
  bool get isLoading => _state == ServiceViewState.loading;
  bool get hasError => _state == ServiceViewState.error;

  // Private methods for state management
  void _setState(ServiceViewState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _setState(ServiceViewState.error);
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Load data and convert to UI format
  Future<void> loadServicesAndCategories() async {
    try {
      _setState(ServiceViewState.loading);
      _clearError();

      // Load categories and services in parallel
      final futures = await Future.wait([
        _categoryRepository.getAllServiceCategories(),
        _serviceRepository.getAllServices(),
      ]);

      _serviceCategories = futures[0] as List<ServiceCategory>;
      _services = futures[1] as List<Service>;

      // Convert to UI format
      _convertToUICategories();

      _setState(ServiceViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Convert Firebase data to UI categories
  void _convertToUICategories() {
    _uiCategories = _serviceCategories.map((category) {
      // Get services for this category
      final categoryServices = _services
          .where((service) => service.serviceCategoryID == category.id)
          .toList();

      // Convert services to ServiceItems with incremental IDs
      final items = categoryServices.asMap().entries.map((entry) {
        final index = entry.key;
        final service = entry.value;

        return ServiceItem(
          serviceId: service.id,
          id: index + 1, // Simple incremental ID for UI
          title: service.name,
          price: service.price,
          paragraph: service.description,
          bullets:
          _generateServiceBullets(service), // Generate bullets based on service
        );
      }).toList();

      return ServiceCategoryUI(
        title: category.name,
        icon: _getCategoryIcon(category.name), // Map category name to icon
        singleSelect: _isSingleSelect(category.name), // Determine selection type
        items: items,
      );
    }).toList();
  }

  // Helper methods for UI conversion
  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'periodic maintenance':
        return Icons.playlist_add_check_circle_outlined;
      case 'tyres & wheels':
        return Icons.tire_repair;
      case 'diagnostics':
        return Icons.search;
      case 'engine oil & filters':
        return Icons.settings;
      case 'battery':
        return Icons.electrical_services;
      case 'brakes':
        return Icons.disc_full;
      case 'air-conditioning':
        return Icons.ac_unit;
      case 'transmission':
        return Icons.settings_applications;
      default:
        return Icons.build;
    }
  }

  bool _isSingleSelect(String categoryName) {
    // Define which categories should be single select
    switch (categoryName.toLowerCase()) {
      case 'periodic maintenance':
        return true;
      default:
        return false;
    }
  }

  List<String>? _generateServiceBullets(Service service) {
    // Generate bullets based on service name or description
    if (service.description != null && service.description!.contains('•')) {
      return service.description!.split('•')
          .where((item) => item.trim().isNotEmpty)
          .map((item) => item.trim())
          .toList();
    }

    // Generate some bullets based on service name for common services
    switch (service.name.toLowerCase()) {
      case '10,000 – 15,000 km':
      case '10000 - 15000 km':
        return [
          'Replace engine air filter',
          'Wheel alignment and balancing',
          'Inspect belts and hoses',
          'Check suspension system',
        ];
      case 'tire replacement':
        return [
          'Inspect tire condition',
          'Check tire pressure',
          'Balance wheels',
          'Alignment check',
        ];
      case 'safety system diagnostics':
        return [
          'Check brake system',
          'Test safety sensors',
          'Inspect seat belts',
          'Verify airbag system',
        ];
      default:
        return null;
    }
  }

  // Service CRUD operations
  Future<String?> createService(Service service) async {
    try {
      _setState(ServiceViewState.loading);
      _clearError();

      final id = await _serviceRepository.createService(service);
      await loadServicesAndCategories(); // Refresh data

      _setState(ServiceViewState.success);
      return id;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Future<bool> updateService(String id, Service service) async {
    try {
      _setState(ServiceViewState.loading);
      _clearError();

      await _serviceRepository.updateService(id, service);
      await loadServicesAndCategories(); // Refresh data

      _setState(ServiceViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> deleteService(String id) async {
    try {
      _setState(ServiceViewState.loading);
      _clearError();

      await _serviceRepository.deleteService(id);
      await loadServicesAndCategories(); // Refresh data

      _setState(ServiceViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Service Category CRUD operations
  Future<String?> createServiceCategory(ServiceCategory category) async {
    try {
      _setState(ServiceViewState.loading);
      _clearError();

      final id = await _categoryRepository.createServiceCategory(category);
      await loadServicesAndCategories(); // Refresh data

      _setState(ServiceViewState.success);
      return id;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Future<bool> updateServiceCategory(String id, ServiceCategory category) async {
    try {
      _setState(ServiceViewState.loading);
      _clearError();

      await _categoryRepository.updateServiceCategory(id, category);
      await loadServicesAndCategories(); // Refresh data

      _setState(ServiceViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> deleteServiceCategory(String id) async {
    try {
      _setState(ServiceViewState.loading);
      _clearError();

      await _categoryRepository.deleteServiceCategory(id);
      await loadServicesAndCategories(); // Refresh data

      _setState(ServiceViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Utility methods
  Service? getServiceByName(String serviceName) {
    try {
      return _services.firstWhere((service) => service.name == serviceName);
    } catch (e) {
      return null;
    }
  }

  ServiceCategory? getCategoryByName(String categoryName) {
    try {
      return _serviceCategories.firstWhere((category) => category.name == categoryName);
    } catch (e) {
      return null;
    }
  }

  List<Service> getServicesByCategory(String categoryId) {
    return _services.where((service) => service.serviceCategoryID == categoryId).toList();
  }

  double getTotalSelectedPrice() {
    double total = 0.0;
    for (final category in _uiCategories) {
      if (category.singleSelect && category.selectedId != null) {
        final item = category.items.firstWhere((e) => e.id == category.selectedId);
        total += item.price;
      } else if (!category.singleSelect) {
        for (final id in category.selectedIds) {
          final item = category.items.firstWhere((e) => e.id == id);
          total += item.price;
        }
      }
    }
    return total;
  }

  List<Map<String, dynamic>> getSelectedServices() {
    final List<Map<String, dynamic>> selected = [];

    for (final category in categories) {
      if (category.singleSelect && category.selectedId != null) {
        // Find the selected item in this category
        final selectedItem = category.items.firstWhere(
              (item) => item.id == category.selectedId,
          orElse: () => throw Exception('Selected service not found'),
        );

        selected.add({
          'serviceId': selectedItem.serviceId,
          'id': selectedItem.id,
          'title': selectedItem.title,
          'price': selectedItem.price,
          'category': category.title,
          'paragraph': selectedItem.paragraph,
          'bullets': selectedItem.bullets,
        });
      } else if (!category.singleSelect) {
        // Handle multiple selection
        for (final selectedId in category.selectedIds) {
          final selectedItem = category.items.firstWhere(
                (item) => item.id == selectedId,
            orElse: () => throw Exception('Selected service not found'),
          );

          selected.add({
            'serviceId': selectedItem.serviceId,
            'id': selectedItem.id,
            'title': selectedItem.title,
            'price': selectedItem.price,
            'category': category.title,
            'paragraph': selectedItem.paragraph,
            'bullets': selectedItem.bullets,
          });
        }
      }
    }

    return selected;
  }

  void clearSelections() {
    for (final category in _uiCategories) {
      category.selectedId = null;
      category.selectedIds.clear();
    }
    notifyListeners();
  }

  void clearError() {
    _clearError();
    if (_state == ServiceViewState.error) {
      _setState(ServiceViewState.idle);
    }
  }

  void reset() {
    _services.clear();
    _serviceCategories.clear();
    _uiCategories.clear();
    _clearError();
    _setState(ServiceViewState.idle);
  }

  // Real-time updates
  void startListeningToServices() {
    _serviceRepository.getServicesStream().listen(
          (services) {
        _services = services;
        _convertToUICategories();
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  void startListeningToServiceCategories() {
    _categoryRepository.getServiceCategoriesStream().listen(
          (categories) {
        _serviceCategories = categories;
        _convertToUICategories();
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }
}