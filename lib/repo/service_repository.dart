import '../model/service.dart';
import '../services/firebase_service.dart';

class ServiceRepository {
  // CREATE - Add a new service
  Future<String> createService(Service service) async {
    try {
      return await FirebaseService.addService(service.toMap());
    } catch (e) {
      throw Exception('Failed to create service: $e');
    }
  }

  // READ - Get service by ID
  Future<Service?> getServiceById(String id) async {
    try {
      final doc = await FirebaseService.getService(id);
      if (doc.exists) {
        return Service.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get service: $e');
    }
  }

  // READ - Get all services
  Future<List<Service>> getAllServices() async {
    try {
      final querySnapshot = await FirebaseService.getAllServices();
      return querySnapshot.docs
          .map((doc) => Service.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get services: $e');
    }
  }

  // READ - Get services by category
  Future<List<Service>> getServicesByCategory(String categoryId) async {
    try {
      final querySnapshot = await FirebaseService.getServicesByCategory(categoryId);
      return querySnapshot.docs
          .map((doc) => Service.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get services by category: $e');
    }
  }

  // READ - Get services by price range
  Future<List<Service>> getServicesByPriceRange(double minPrice, double maxPrice) async {
    try {
      final querySnapshot = await FirebaseService.getServicesByPriceRange(minPrice, maxPrice);
      return querySnapshot.docs
          .map((doc) => Service.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get services by price range: $e');
    }
  }

  // READ - Search services by name
  Future<List<Service>> searchServicesByName(String searchTerm) async {
    try {
      final querySnapshot = await FirebaseService.searchServicesByName(searchTerm);
      return querySnapshot.docs
          .map((doc) => Service.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to search services: $e');
    }
  }

  // READ - Get services with real-time updates
  Stream<List<Service>> getServicesStream() {
    return FirebaseService.getAllServicesStream().map((snapshot) {
      return snapshot.docs
          .map((doc) => Service.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    });
  }

  // READ - Get services by category with real-time updates
  Stream<List<Service>> getServicesByCategoryStream(String categoryId) {
    return FirebaseService.getServicesByCategoryStream(categoryId).map((snapshot) {
      return snapshot.docs
          .map((doc) => Service.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    });
  }

  // UPDATE - Update service
  Future<void> updateService(String id, Service service) async {
    try {
      await FirebaseService.updateService(id, service.toMap());
    } catch (e) {
      throw Exception('Failed to update service: $e');
    }
  }

  // UPDATE - Update specific fields
  Future<void> updateServiceFields(String id, Map<String, dynamic> fields) async {
    try {
      await FirebaseService.updateDocumentFields(
        FirebaseService.servicesCollectionName,
        id,
        fields,
      );
    } catch (e) {
      throw Exception('Failed to update service fields: $e');
    }
  }

  // UPDATE - Update service price
  Future<void> updateServicePrice(String id, double newPrice) async {
    try {
      await FirebaseService.updateDocumentFields(
        FirebaseService.servicesCollectionName,
        id,
        {'price': newPrice},
      );
    } catch (e) {
      throw Exception('Failed to update service price: $e');
    }
  }

  // DELETE - Delete service by ID
  Future<void> deleteService(String id) async {
    try {
      await FirebaseService.deleteService(id);
    } catch (e) {
      throw Exception('Failed to delete service: $e');
    }
  }

  // DELETE - Delete multiple services
  Future<void> deleteMultipleServices(List<String> ids) async {
    try {
      await FirebaseService.batchDelete(FirebaseService.servicesCollectionName, ids);
    } catch (e) {
      throw Exception('Failed to delete multiple services: $e');
    }
  }

  // UTILITY - Check if service exists
  Future<bool> serviceExists(String id) async {
    try {
      return await FirebaseService.documentExists(FirebaseService.servicesCollectionName, id);
    } catch (e) {
      throw Exception('Failed to check service existence: $e');
    }
  }

  // UTILITY - Get service count
  Future<int> getServiceCount() async {
    try {
      return await FirebaseService.getCollectionCount(FirebaseService.servicesCollectionName);
    } catch (e) {
      throw Exception('Failed to get service count: $e');
    }
  }

  // UTILITY - Get services grouped by category
  Future<Map<String, List<Service>>> getServicesGroupedByCategory() async {
    try {
      final services = await getAllServices();
      final Map<String, List<Service>> grouped = {};

      for (final service in services) {
        if (!grouped.containsKey(service.serviceCategoryID)) {
          grouped[service.serviceCategoryID] = [];
        }
        grouped[service.serviceCategoryID]!.add(service);
      }

      return grouped;
    } catch (e) {
      throw Exception('Failed to get services grouped by category: $e');
    }
  }
}