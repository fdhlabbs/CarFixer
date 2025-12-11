import '../model/service_category.dart';
import '../services/firebase_service.dart';

class ServiceCategoryRepository {
  // CREATE - Add a new service category
  Future<String> createServiceCategory(ServiceCategory category) async {
    try {
      return await FirebaseService.addServiceCategory(category.toMap());
    } catch (e) {
      throw Exception('Failed to create service category: $e');
    }
  }

  // READ - Get service category by ID
  Future<ServiceCategory?> getServiceCategoryById(String id) async {
    try {
      final doc = await FirebaseService.getServiceCategory(id);
      if (doc.exists) {
        return ServiceCategory.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get service category: $e');
    }
  }

  // READ - Get all service categories
  Future<List<ServiceCategory>> getAllServiceCategories() async {
    try {
      final querySnapshot = await FirebaseService.getAllServiceCategories();
      return querySnapshot.docs
          .map((doc) => ServiceCategory.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get service categories: $e');
    }
  }

  // READ - Get service categories with real-time updates
  Stream<List<ServiceCategory>> getServiceCategoriesStream() {
    return FirebaseService.getAllServiceCategoriesStream().map((snapshot) {
      return snapshot.docs
          .map((doc) => ServiceCategory.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    });
  }

  // UPDATE - Update service category
  Future<void> updateServiceCategory(String id, ServiceCategory category) async {
    try {
      await FirebaseService.updateServiceCategory(id, category.toMap());
    } catch (e) {
      throw Exception('Failed to update service category: $e');
    }
  }

  // UPDATE - Update specific fields
  Future<void> updateServiceCategoryFields(String id, Map<String, dynamic> fields) async {
    try {
      await FirebaseService.updateDocumentFields(
        FirebaseService.serviceCategoryCollectionName,
        id,
        fields,
      );
    } catch (e) {
      throw Exception('Failed to update service category fields: $e');
    }
  }

  // UPDATE - Update category name
  Future<void> updateServiceCategoryName(String id, String newName) async {
    try {
      await FirebaseService.updateDocumentFields(
        FirebaseService.serviceCategoryCollectionName,
        id,
        {'serviceCategoryName': newName},
      );
    } catch (e) {
      throw Exception('Failed to update service category name: $e');
    }
  }

  // DELETE - Delete service category by ID
  Future<void> deleteServiceCategory(String id) async {
    try {
      await FirebaseService.deleteServiceCategory(id);
    } catch (e) {
      throw Exception('Failed to delete service category: $e');
    }
  }

  // DELETE - Delete multiple service categories
  Future<void> deleteMultipleServiceCategories(List<String> ids) async {
    try {
      await FirebaseService.batchDelete(FirebaseService.serviceCategoryCollectionName, ids);
    } catch (e) {
      throw Exception('Failed to delete multiple service categories: $e');
    }
  }

  // UTILITY - Check if service category exists
  Future<bool> serviceCategoryExists(String id) async {
    try {
      return await FirebaseService.documentExists(FirebaseService.serviceCategoryCollectionName, id);
    } catch (e) {
      throw Exception('Failed to check service category existence: $e');
    }
  }

  // UTILITY - Get service category count
  Future<int> getServiceCategoryCount() async {
    try {
      return await FirebaseService.getCollectionCount(FirebaseService.serviceCategoryCollectionName);
    } catch (e) {
      throw Exception('Failed to get service category count: $e');
    }
  }
}