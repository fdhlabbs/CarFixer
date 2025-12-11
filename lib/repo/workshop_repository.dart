import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/workshop.dart';
import '../services/firebase_service.dart';

class WorkshopRepository {
  // CREATE - Add a new workshop
  Future<String> createWorkshop(Workshop workshop) async {
    try {
      return await FirebaseService.addWorkshop(workshop.toMap());
    } catch (e) {
      throw Exception('Failed to create workshop: $e');
    }
  }

  // READ - Get workshop by ID
  Future<Workshop?> getWorkshopById(String id) async {
    try {
      final doc = await FirebaseService.getWorkshop(id);
      if (doc.exists) {
        return Workshop.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get workshop: $e');
    }
  }

  // READ - Get all workshops
  Future<List<Workshop>> getAllWorkshops() async {
    try {
      final querySnapshot = await FirebaseService.getAllWorkshops();
      return querySnapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get workshops: $e');
    }
  }

  // READ - Get workshops with real-time updates
  Stream<List<Workshop>> getWorkshopsStream() {
    return FirebaseService.getAllWorkshopsStream().map((snapshot) {
      return snapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    });
  }

  // READ - Get top 5 best-rated workshops
  Future<List<Workshop>> getTopRatedWorkshops({int limit = 5}) async {
    try {
      final querySnapshot = await FirebaseService.getTopRatedWorkshops(limit: limit);
      return querySnapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get top rated workshops: $e');
    }
  }

  // READ - Get top rated workshops with real-time updates
  Stream<List<Workshop>> getTopRatedWorkshopsStream({int limit = 5}) {
    return FirebaseService.getTopRatedWorkshopsStream(limit: limit).map((snapshot) {
      return snapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    });
  }

  // READ - Search workshops by name
  Future<List<Workshop>> searchWorkshopsByName(String searchTerm) async {
    try {
      final querySnapshot = await FirebaseService.searchWorkshopsByName(searchTerm);
      return querySnapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to search workshops: $e');
    }
  }

  // READ - Get workshops by location
  Future<List<Workshop>> getWorkshopsByLocation(String location) async {
    try {
      final querySnapshot = await FirebaseService.getWorkshopsByLocation(location);
      return querySnapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get workshops by location: $e');
    }
  }

  // READ - Get workshops by rating range
  Future<List<Workshop>> getWorkshopsByRatingRange(
      double minRating, double maxRating) async {
    try {
      final querySnapshot = await FirebaseService.getWorkshopsByRatingRange(
        minRating,
        maxRating,
      );
      return querySnapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get workshops by rating range: $e');
    }
  }

  // UPDATE - Update workshop
  Future<void> updateWorkshop(String id, Workshop workshop) async {
    try {
      await FirebaseService.updateWorkshop(id, workshop.toMap());
    } catch (e) {
      throw Exception('Failed to update workshop: $e');
    }
  }

  // UPDATE - Update specific fields
  Future<void> updateWorkshopFields(String id, Map<String, dynamic> fields) async {
    try {
      await FirebaseService.updateDocumentFields(
        FirebaseService.workshopCollectionName,
        id,
        fields,
      );
    } catch (e) {
      throw Exception('Failed to update workshop fields: $e');
    }
  }

  // UPDATE - Update workshop rating
  Future<void> updateWorkshopRating(String id, double newRating) async {
    try {
      await FirebaseService.updateWorkshopRating(id, newRating);
    } catch (e) {
      throw Exception('Failed to update workshop rating: $e');
    }
  }

  // DELETE - Delete workshop by ID
  Future<void> deleteWorkshop(String id) async {
    try {
      await FirebaseService.deleteWorkshop(id);
    } catch (e) {
      throw Exception('Failed to delete workshop: $e');
    }
  }

  // DELETE - Delete multiple workshops
  Future<void> deleteMultipleWorkshops(List<String> ids) async {
    try {
      await FirebaseService.deleteMultipleWorkshops(ids);
    } catch (e) {
      throw Exception('Failed to delete multiple workshops: $e');
    }
  }

  // UTILITY - Check if workshop exists
  Future<bool> workshopExists(String id) async {
    try {
      return await FirebaseService.workshopExists(id);
    } catch (e) {
      throw Exception('Failed to check workshop existence: $e');
    }
  }

  // UTILITY - Get workshop count
  Future<int> getWorkshopCount() async {
    try {
      return await FirebaseService.getWorkshopCount();
    } catch (e) {
      throw Exception('Failed to get workshop count: $e');
    }
  }

  // Advanced query operations
  Future<List<Workshop>> getWorkshopsWithAdvancedQuery({
    String? location,
    double? minRating,
    double? maxRating,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    try {
      final querySnapshot = await FirebaseService.executeWorkshopQuery(
        location: location,
        minRating: minRating,
        maxRating: maxRating,
        orderBy: orderBy,
        descending: descending,
        limit: limit,
      );

      return querySnapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to execute advanced workshop query: $e');
    }
  }

  // Paginated queries
  Future<List<Workshop>> getWorkshopsPaginated({
    int limit = 10,
    DocumentSnapshot? startAfter,
    String orderBy = 'rating',
    bool descending = true,
  }) async {
    try {
      final querySnapshot = await FirebaseService.getWorkshopsPaginated(
        limit: limit,
        startAfter: startAfter,
        orderBy: orderBy,
        descending: descending,
      );

      return querySnapshot.docs
          .map((doc) => Workshop.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get paginated workshops: $e');
    }
  }
}