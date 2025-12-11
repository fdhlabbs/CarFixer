// lib/services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  FirebaseService._();

  static final FirebaseFirestore db = FirebaseFirestore.instance;

  // Collection references
  static const String usersCollectionName = 'users';
  static const String workshopCollectionName = 'workshop';
  static const String servicesCollectionName = 'services';
  static const String serviceCategoryCollectionName = 'service_category';
  static const String carsCollectionName = 'cars';
  static const String appointmentsCollectionName = 'appointments';
  static const String appointmentServicesCollectionName = 'appointment_services';

  static CollectionReference get usersCollection =>
      db.collection(usersCollectionName);

  static CollectionReference get workshopCollection =>
      db.collection(workshopCollectionName);

  static CollectionReference get servicesCollection =>
      db.collection(servicesCollectionName);

  static CollectionReference get serviceCategoryCollection =>
      db.collection(serviceCategoryCollectionName);

  static CollectionReference get carsCollection =>
      db.collection(carsCollectionName);

  static CollectionReference get appointmentsCollection =>
      db.collection(appointmentsCollectionName);

  static CollectionReference get appointmentServicesCollection =>
      db.collection(appointmentServicesCollectionName);

  // Generic CRUD operations for any collection

  // CREATE operations
  static Future<String> addDocument(String collectionName,
      Map<String, dynamic> data) async {
    try {
      final docRef = await db.collection(collectionName).add(data);
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add document to $collectionName: $e');
    }
  }

  static Future<void> setDocument(String collectionName,
      String docId,
      Map<String, dynamic> data,
      {bool merge = false}) async {
    try {
      await db.collection(collectionName).doc(docId).set(
          data, SetOptions(merge: merge));
    } catch (e) {
      throw Exception('Failed to set document in $collectionName: $e');
    }
  }

  // READ operations
  static Future<DocumentSnapshot> getDocument(String collectionName,
      String docId) async {
    try {
      return await db.collection(collectionName).doc(docId).get();
    } catch (e) {
      throw Exception('Failed to get document from $collectionName: $e');
    }
  }

  static Future<QuerySnapshot> getCollection(String collectionName) async {
    try {
      return await db.collection(collectionName).get();
    } catch (e) {
      throw Exception('Failed to get collection $collectionName: $e');
    }
  }

  static Future<QuerySnapshot> getCollectionWithQuery(String collectionName,
      Query Function(CollectionReference) queryBuilder) async {
    try {
      final query = queryBuilder(db.collection(collectionName));
      return await query.get();
    } catch (e) {
      throw Exception('Failed to query collection $collectionName: $e');
    }
  }

  static Stream<DocumentSnapshot> getDocumentStream(String collectionName,
      String docId) {
    return db.collection(collectionName).doc(docId).snapshots();
  }

  static Stream<QuerySnapshot> getCollectionStream(String collectionName) {
    return db.collection(collectionName).snapshots();
  }

  static Stream<QuerySnapshot> getCollectionStreamWithQuery(
      String collectionName,
      Query Function(CollectionReference) queryBuilder) {
    final query = queryBuilder(db.collection(collectionName));
    return query.snapshots();
  }

  // UPDATE operations
  static Future<void> updateDocument(String collectionName,
      String docId,
      Map<String, dynamic> data) async {
    try {
      await db.collection(collectionName).doc(docId).update(data);
    } catch (e) {
      throw Exception('Failed to update document in $collectionName: $e');
    }
  }

  static Future<void> updateDocumentFields(String collectionName,
      String docId,
      Map<String, dynamic> fields) async {
    try {
      await db.collection(collectionName).doc(docId).update(fields);
    } catch (e) {
      throw Exception(
          'Failed to update document fields in $collectionName: $e');
    }
  }

  // DELETE operations
  static Future<void> deleteDocument(String collectionName,
      String docId) async {
    try {
      await db.collection(collectionName).doc(docId).delete();
    } catch (e) {
      throw Exception('Failed to delete document from $collectionName: $e');
    }
  }

  static Future<void> batchDelete(String collectionName,
      List<String> docIds) async {
    try {
      final batch = db.batch();
      for (String docId in docIds) {
        batch.delete(db.collection(collectionName).doc(docId));
      }
      await batch.commit();
    } catch (e) {
      throw Exception(
          'Failed to batch delete documents from $collectionName: $e');
    }
  }

  // UTILITY operations
  static Future<bool> documentExists(String collectionName,
      String docId) async {
    try {
      final doc = await db.collection(collectionName).doc(docId).get();
      return doc.exists;
    } catch (e) {
      throw Exception(
          'Failed to check document existence in $collectionName: $e');
    }
  }

  static Future<int> getCollectionCount(String collectionName) async {
    try {
      final snapshot = await db.collection(collectionName).get();
      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get collection count for $collectionName: $e');
    }
  }

  // USER-SPECIFIC OPERATIONS
  static Future<String> addUser(Map<String, dynamic> userData) async {
    return await addDocument(usersCollectionName, userData);
  }

  static Future<DocumentSnapshot> getUser(String userId) async {
    return await getDocument(usersCollectionName, userId);
  }

  static Future<QuerySnapshot> getAllUsers() async {
    return await getCollection(usersCollectionName);
  }

  static Future<QuerySnapshot> getUserByEmail(String email) async {
    return await getCollectionWithQuery(
      usersCollectionName,
          (collection) => collection.where('email', isEqualTo: email).limit(1),
    );
  }

  static Future<void> updateUser(String userId,
      Map<String, dynamic> userData,) async {
    return await updateDocument(usersCollectionName, userId, userData);
  }

  static Future<void> deleteUser(String userId) async {
    return await deleteDocument(usersCollectionName, userId);
  }

  static Future<bool> userExists(String userId) async {
    return await documentExists(usersCollectionName, userId);
  }

  static Future<int> getUserCount() async {
    return await getCollectionCount(usersCollectionName);
  }

  static Stream<DocumentSnapshot> getUserStream(String userId) {
    return getDocumentStream(usersCollectionName, userId);
  }

  static Stream<QuerySnapshot> getAllUsersStream() {
    return getCollectionStream(usersCollectionName);
  }

  // Workshop-specific operations

  static Future<String> addWorkshop(Map<String, dynamic> workshopData) async {
    return await addDocument(workshopCollectionName, workshopData);
  }

  static Future<DocumentSnapshot> getWorkshop(String workshopId) async {
    return await getDocument(workshopCollectionName, workshopId);
  }

  static Future<QuerySnapshot> getAllWorkshops() async {
    return await getCollection(workshopCollectionName);
  }

  static Future<QuerySnapshot> getTopRatedWorkshops({int limit = 5}) async {
    return await getCollectionWithQuery(
      workshopCollectionName,
          (collection) =>
          collection
              .orderBy('rating', descending: true)
              .limit(limit),
    );
  }

  static Future<QuerySnapshot> searchWorkshopsByName(String searchTerm) async {
    return await getCollectionWithQuery(
      workshopCollectionName,
          (collection) =>
          collection
              .where('workshopName', isGreaterThanOrEqualTo: searchTerm)
              .where('workshopName', isLessThanOrEqualTo: '$searchTerm\uf8ff'),
    );
  }

  static Future<QuerySnapshot> getWorkshopsByLocation(String location) async {
    return await getCollectionWithQuery(
      workshopCollectionName,
          (collection) => collection.where('location', isEqualTo: location),
    );
  }

  static Future<QuerySnapshot> getWorkshopsByRatingRange(double minRating,
      double maxRating,) async {
    return await getCollectionWithQuery(
      workshopCollectionName,
          (collection) =>
          collection
              .where('rating', isGreaterThanOrEqualTo: minRating)
              .where('rating', isLessThanOrEqualTo: maxRating)
              .orderBy('rating', descending: true),
    );
  }

  static Future<void> updateWorkshop(String workshopId,
      Map<String, dynamic> workshopData,) async {
    return await updateDocument(
        workshopCollectionName, workshopId, workshopData);
  }

  static Future<void> updateWorkshopRating(String workshopId,
      double rating,) async {
    return await updateDocumentFields(
      workshopCollectionName,
      workshopId,
      {'rating': rating},
    );
  }

  static Future<void> deleteWorkshop(String workshopId) async {
    return await deleteDocument(workshopCollectionName, workshopId);
  }

  static Future<void> deleteMultipleWorkshops(List<String> workshopIds) async {
    return await batchDelete(workshopCollectionName, workshopIds);
  }

  static Future<bool> workshopExists(String workshopId) async {
    return await documentExists(workshopCollectionName, workshopId);
  }

  static Future<int> getWorkshopCount() async {
    return await getCollectionCount(workshopCollectionName);
  }

  // Stream operations for workshops
  static Stream<DocumentSnapshot> getWorkshopStream(String workshopId) {
    return getDocumentStream(workshopCollectionName, workshopId);
  }

  static Stream<QuerySnapshot> getAllWorkshopsStream() {
    return getCollectionStream(workshopCollectionName);
  }

  static Stream<QuerySnapshot> getTopRatedWorkshopsStream({int limit = 5}) {
    return getCollectionStreamWithQuery(
      workshopCollectionName,
          (collection) =>
          collection
              .orderBy('rating', descending: true)
              .limit(limit),
    );
  }

  // Transaction operations
  static Future<T> runTransaction<T>(
      Future<T> Function(Transaction transaction) updateFunction,) async {
    try {
      return await db.runTransaction(updateFunction);
    } catch (e) {
      throw Exception('Transaction failed: $e');
    }
  }

  // Batch operations
  static WriteBatch createBatch() {
    return db.batch();
  }

  static Future<void> commitBatch(WriteBatch batch) async {
    try {
      await batch.commit();
    } catch (e) {
      throw Exception('Batch commit failed: $e');
    }
  }

  // Advanced query builders for complex operations
  static Query buildWorkshopQuery({
    String? location,
    double? minRating,
    double? maxRating,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    Query query = workshopCollection;

    if (location != null) {
      query = query.where('location', isEqualTo: location);
    }

    if (minRating != null) {
      query = query.where('rating', isGreaterThanOrEqualTo: minRating);
    }

    if (maxRating != null) {
      query = query.where('rating', isLessThanOrEqualTo: maxRating);
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query;
  }

  static Future<QuerySnapshot> executeWorkshopQuery({
    String? location,
    double? minRating,
    double? maxRating,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    try {
      final query = buildWorkshopQuery(
        location: location,
        minRating: minRating,
        maxRating: maxRating,
        orderBy: orderBy,
        descending: descending,
        limit: limit,
      );
      return await query.get();
    } catch (e) {
      throw Exception('Failed to execute workshop query: $e');
    }
  }

  // Service operations
  static Future<String> addService(Map<String, dynamic> serviceData) async {
    return await addDocument(servicesCollectionName, serviceData);
  }

  static Future<DocumentSnapshot> getService(String serviceId) async {
    return await getDocument(servicesCollectionName, serviceId);
  }

  static Future<QuerySnapshot> getAllServices() async {
    return await getCollection(servicesCollectionName);
  }

  static Future<QuerySnapshot> getServicesByCategory(String categoryId) async {
    return await getCollectionWithQuery(
      servicesCollectionName,
          (collection) =>
          collection.where('serviceCategoryID', isEqualTo: categoryId),
    );
  }

  static Future<QuerySnapshot> getServicesByPriceRange(double minPrice,
      double maxPrice,) async {
    return await getCollectionWithQuery(
      servicesCollectionName,
          (collection) =>
          collection
              .where('price', isGreaterThanOrEqualTo: minPrice)
              .where('price', isLessThanOrEqualTo: maxPrice)
              .orderBy('price'),
    );
  }

  static Future<QuerySnapshot> searchServicesByName(String searchTerm) async {
    return await getCollectionWithQuery(
      servicesCollectionName,
          (collection) =>
          collection
              .where('serviceName', isGreaterThanOrEqualTo: searchTerm)
              .where('serviceName', isLessThanOrEqualTo: '$searchTerm\uf8ff'),
    );
  }

  static Future<void> updateService(String serviceId,
      Map<String, dynamic> serviceData,) async {
    return await updateDocument(servicesCollectionName, serviceId, serviceData);
  }

  static Future<void> deleteService(String serviceId) async {
    return await deleteDocument(servicesCollectionName, serviceId);
  }

  static Stream<QuerySnapshot> getAllServicesStream() {
    return getCollectionStream(servicesCollectionName);
  }

  static Stream<QuerySnapshot> getServicesByCategoryStream(String categoryId) {
    return getCollectionStreamWithQuery(
      servicesCollectionName,
          (collection) =>
          collection.where('serviceCategoryID', isEqualTo: categoryId),
    );
  }

  // Service Category operations
  static Future<String> addServiceCategory(
      Map<String, dynamic> categoryData) async {
    return await addDocument(serviceCategoryCollectionName, categoryData);
  }

  static Future<DocumentSnapshot> getServiceCategory(String categoryId) async {
    return await getDocument(serviceCategoryCollectionName, categoryId);
  }

  static Future<QuerySnapshot> getAllServiceCategories() async {
    return await getCollection(serviceCategoryCollectionName);
  }

  static Future<void> updateServiceCategory(String categoryId,
      Map<String, dynamic> categoryData,) async {
    return await updateDocument(
        serviceCategoryCollectionName, categoryId, categoryData);
  }

  static Future<void> deleteServiceCategory(String categoryId) async {
    return await deleteDocument(serviceCategoryCollectionName, categoryId);
  }

  static Stream<QuerySnapshot> getAllServiceCategoriesStream() {
    return getCollectionStream(serviceCategoryCollectionName);
  }

  // Car operations
  static Future<String> addCar(Map<String, dynamic> carData) async {
    return await addDocument(carsCollectionName, carData);
  }

  static Future<DocumentSnapshot> getCar(String carId) async {
    return await getDocument(carsCollectionName, carId);
  }

  static Future<QuerySnapshot> getAllCars() async {
    return await getCollection(carsCollectionName);
  }

  static Future<QuerySnapshot> getCarsByUser(String? userId) async {
    return await getCollectionWithQuery(
      carsCollectionName,
          (collection) => collection.where('userId', isEqualTo: userId),
    );
  }

  static Future<QuerySnapshot> getDefaultCarByUser(String? userId) async {
    return await getCollectionWithQuery(
      carsCollectionName,
          (collection) =>
          collection
              .where('userId', isEqualTo: userId)
              .where('isDefault', isEqualTo: true)
              .limit(1),
    );
  }

  static Future<int> getCarCount() async {
    final snapshot = await carsCollection.get();
    return snapshot.size;
  }

  static Future<void> updateCar(String carId,
      Map<String, dynamic> carData,) async {
    return await updateDocument(carsCollectionName, carId, carData);
  }

  static Future<void> setDefaultCar(String userId, String carId) async {
    final batch = createBatch();

    // First, set all cars for this user to not default
    final userCars = await getCarsByUser(userId);
    for (var doc in userCars.docs) {
      batch.update(doc.reference, {'isDefault': false});
    }

    // Then set the specified car as default
    batch.update(
      carsCollection.doc(carId),
      {'isDefault': true},
    );

    await commitBatch(batch);
  }

  static Future<void> deleteCar(String carId) async {
    return await deleteDocument(carsCollectionName, carId);
  }

  static Stream<QuerySnapshot> getCarsByUserStream(String userId) {
    return getCollectionStreamWithQuery(
      carsCollectionName,
          (collection) => collection.where('userId', isEqualTo: userId),
    );
  }

  static Stream<QuerySnapshot> getDefaultCarByUserStream(String userId) {
    return getCollectionStreamWithQuery(
      carsCollectionName,
          (collection) =>
          collection
              .where('userId', isEqualTo: userId)
              .where('isDefault', isEqualTo: true)
              .limit(1),
    );
  }

  static Future<QuerySnapshot> getWorkshopsPaginated({
    int limit = 10,
    DocumentSnapshot? startAfter,
    String orderBy = 'rating',
    bool descending = true,
  }) async {
    try {
      Query query = workshopCollection
          .orderBy(orderBy, descending: descending)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      return await query.get();
    } catch (e) {
      throw Exception('Failed to get paginated workshops: $e');
    }
  }

  // APPOINTMENT OPERATIONS
  static Future<String> _generateCustomId(String prefix, String counterName) async {
    final counterDocRef = db.collection('counters').doc(counterName);

    return db.runTransaction((transaction) async {
      final snapshot = await transaction.get(counterDocRef);

      int newCount;
      if (!snapshot.exists ||
          snapshot.data() == null ||
          !snapshot.data()!.containsKey('lastId')) {
        // If counter doesn't exist, start at 1
        newCount = 1;
      } else {
        // Otherwise, increment the last ID
        newCount = (snapshot.data()!['lastId'] as int) + 1;
      }

      transaction.set(counterDocRef, {'lastId': newCount});

      // Format the new ID with padding (e.g., 1 -> 0001)
      return '${prefix}_${newCount.toString().padLeft(4, '0')}';
    });
  }

  // Create appointment with services (uses transaction)
  static Future<String> createAppointmentWithServices({
    required Map<String, dynamic> appointmentData,
    required List<String> serviceIds,
  }) async {
    try {
      // 1. Generate the custom ID for the new appointment
      final newAppointmentId = await _generateCustomId('APT', 'appointments');

      // Add the custom ID as a field within the document itself
      appointmentData['id'] = newAppointmentId;

      final appointmentDocRef = appointmentsCollection.doc(newAppointmentId);
      final batch = db.batch();

      // 2. Set the appointment document in the batch
      batch.set(appointmentDocRef, appointmentData);

      // 3. Loop through services and generate custom IDs for them
      for (final serviceId in serviceIds) {
        final newAppointmentServiceId =
        await _generateCustomId('APS', 'appointment_services');

        final appointmentServiceDocRef =
        appointmentServicesCollection.doc(newAppointmentServiceId);

        final appointmentServiceData = {
          'id': newAppointmentServiceId, // Store custom ID in a field
          'appointmentId': newAppointmentId,
          'serviceId': serviceId,
        };
        // 4. Set each appointment_service document in the batch
        batch.set(appointmentServiceDocRef, appointmentServiceData);
      }

      // 5. Commit the batch
      await batch.commit();
      return newAppointmentId; // Return the new custom ID
    } catch (e) {
      throw Exception('Failed to create appointment with services using batch: $e');
    }
  }

  static Future<String> addAppointment(
      Map<String, dynamic> appointmentData) async {
    return await addDocument(appointmentsCollectionName, appointmentData);
  }

  static Future<DocumentSnapshot> getAppointment(String appointmentId) async {
    return await getDocument(appointmentsCollectionName, appointmentId);
  }

  static Future<QuerySnapshot> getAllAppointments() async {
    return await getCollection(appointmentsCollectionName);
  }

  static Future<QuerySnapshot> getAppointmentsByUser(String userId) async {
    return await getCollectionWithQuery(
      appointmentsCollectionName,
          (collection) => collection.where('userId', isEqualTo: userId),
    );
  }

  static Future<QuerySnapshot> getAppointmentsByWorkshop(
      String workshopId) async {
    return await getCollectionWithQuery(
      appointmentsCollectionName,
          (collection) => collection.where('workshopId', isEqualTo: workshopId),
    );
  }

  static Future<QuerySnapshot> getAppointmentsByStatus(String status) async {
    return await getCollectionWithQuery(
      appointmentsCollectionName,
          (collection) =>
          collection.where('appointmentStatus', isEqualTo: status),
    );
  }

  static Future<QuerySnapshot> getAppointmentsByUserAndStatus(String userId,
      String status) async {
    return await getCollectionWithQuery(
      appointmentsCollectionName,
          (collection) =>
          collection
              .where('userId', isEqualTo: userId)
              .where('appointmentStatus', isEqualTo: status),
    );
  }

  static Future<QuerySnapshot> getUpcomingAppointmentsByUser(
      String userId) async {
    return await getCollectionWithQuery(
      appointmentsCollectionName,
          (collection) =>
          collection
              .where('userId', isEqualTo: userId)
              .where(
              'scheduledDate', isGreaterThan: DateTime.now().toIso8601String())
              .orderBy('scheduledDate', descending: false),
    );
  }

  static Future<QuerySnapshot> getAppointmentsByDateRange(DateTime startDate,
      DateTime endDate,
      {String? userId, String? workshopId}) async {
    return await getCollectionWithQuery(
      appointmentsCollectionName,
          (collection) {
        Query query = collection
            .where('scheduledDate',
            isGreaterThanOrEqualTo: startDate.toIso8601String())
            .where(
            'scheduledDate', isLessThanOrEqualTo: endDate.toIso8601String());

        if (userId != null) {
          query = query.where('userId', isEqualTo: userId);
        }

        if (workshopId != null) {
          query = query.where('workshopId', isEqualTo: workshopId);
        }

        return query.orderBy('scheduledDate');
      },
    );
  }

  static Future<void> updateAppointment(String appointmentId,
      Map<String, dynamic> appointmentData,) async {
    return await updateDocument(
        appointmentsCollectionName, appointmentId, appointmentData);
  }

  static Future<void> updateAppointmentStatus(String appointmentId,
      String status,) async {
    return await updateDocumentFields(
      appointmentsCollectionName,
      appointmentId,
      {'appointmentStatus': status},
    );
  }

  static Future<void> deleteAppointment(String appointmentId) async {
    // Delete appointment and its services in transaction
    return await runTransaction<void>((transaction) async {
      // Delete appointment services first
      final appointmentServices = await getAppointmentServicesByAppointment(
          appointmentId);
      for (var doc in appointmentServices.docs) {
        transaction.delete(doc.reference);
      }

      // Delete appointment
      transaction.delete(appointmentsCollection.doc(appointmentId));
    });
  }

  static Future<bool> appointmentExists(String appointmentId) async {
    return await documentExists(appointmentsCollectionName, appointmentId);
  }

  static Future<int> getAppointmentCount() async {
    return await getCollectionCount(appointmentsCollectionName);
  }

  // Stream operations for appointments
  static Stream<DocumentSnapshot> getAppointmentStream(String appointmentId) {
    return getDocumentStream(appointmentsCollectionName, appointmentId);
  }

  static Stream<QuerySnapshot> getAllAppointmentsStream() {
    return getCollectionStream(appointmentsCollectionName);
  }

  static Stream<QuerySnapshot> getAppointmentsByUserStream(String userId) {
    return getCollectionStreamWithQuery(
      appointmentsCollectionName,
          (collection) => collection.where('userId', isEqualTo: userId),
    );
  }

  static Stream<QuerySnapshot> getUpcomingAppointmentsByUserStream(
      String userId) {
    return getCollectionStreamWithQuery(
      appointmentsCollectionName,
          (collection) =>
          collection
              .where('userId', isEqualTo: userId)
              .where(
              'scheduledDate', isGreaterThan: DateTime.now().toIso8601String())
              .orderBy('scheduledDate', descending: false),
    );
  }

  static Stream<QuerySnapshot> getAppointmentsByStatusStream(String status) {
    return getCollectionStreamWithQuery(
      appointmentsCollectionName,
          (collection) =>
          collection.where('appointmentStatus', isEqualTo: status),
    );
  }

  // APPOINTMENT SERVICES OPERATIONS

  static Future<String> addAppointmentService(
      Map<String, dynamic> appointmentServiceData) async {
    try {
      final newId = await _generateCustomId('APS', 'appointment_services');
      appointmentServiceData['id'] = newId; // Also store the ID as a field
      await appointmentServicesCollection.doc(newId).set(appointmentServiceData);
      return newId;
    } catch (e) {
      throw Exception('Failed to add appointment service: $e');
    }
  }

  static Future<DocumentSnapshot> getAppointmentService(
      String appointmentServiceId) async {
    return await getDocument(
        appointmentServicesCollectionName, appointmentServiceId);
  }

  static Future<QuerySnapshot> getAllAppointmentServices() async {
    return await getCollection(appointmentServicesCollectionName);
  }

  static Future<QuerySnapshot> getAppointmentServicesByAppointment(
      String appointmentId) async {
    return await getCollectionWithQuery(
      appointmentServicesCollectionName,
          (collection) =>
          collection.where('appointmentId', isEqualTo: appointmentId),
    );
  }

  static Future<QuerySnapshot> getAppointmentServicesByService(
      String serviceId) async {
    return await getCollectionWithQuery(
      appointmentServicesCollectionName,
          (collection) => collection.where('serviceId', isEqualTo: serviceId),
    );
  }

  static Future<void> updateAppointmentService(String appointmentServiceId,
      Map<String, dynamic> appointmentServiceData,) async {
    return await updateDocument(
        appointmentServicesCollectionName, appointmentServiceId,
        appointmentServiceData);
  }

  static Future<void> deleteAppointmentService(
      String appointmentServiceId) async {
    return await deleteDocument(
        appointmentServicesCollectionName, appointmentServiceId);
  }

  static Future<void> deleteAppointmentServicesByAppointment(
      String appointmentId) async {
    final appointmentServices = await getAppointmentServicesByAppointment(
        appointmentId);
    final batch = createBatch();

    for (var doc in appointmentServices.docs) {
      batch.delete(doc.reference);
    }

    await commitBatch(batch);
  }

  static Future<bool> appointmentServiceExists(
      String appointmentServiceId) async {
    return await documentExists(
        appointmentServicesCollectionName, appointmentServiceId);
  }

  static Future<int> getAppointmentServiceCount() async {
    return await getCollectionCount(appointmentServicesCollectionName);
  }

  // Stream operations for appointment services
  static Stream<DocumentSnapshot> getAppointmentServiceStream(
      String appointmentServiceId) {
    return getDocumentStream(
        appointmentServicesCollectionName, appointmentServiceId);
  }

  static Stream<QuerySnapshot> getAllAppointmentServicesStream() {
    return getCollectionStream(appointmentServicesCollectionName);
  }

  static Stream<QuerySnapshot> getAppointmentServicesByAppointmentStream(
      String appointmentId) {
    return getCollectionStreamWithQuery(
      appointmentServicesCollectionName,
          (collection) =>
          collection.where('appointmentId', isEqualTo: appointmentId),
    );
  }

  // COMPLEX APPOINTMENT QUERIES

  static Future<List<Map<String, dynamic>>> getAppointmentWithDetails(
      String appointmentId) async {
    try {
      final appointmentDoc = await getAppointment(appointmentId);
      if (!appointmentDoc.exists) {
        throw Exception('Appointment not found');
      }

      final appointmentData = appointmentDoc.data() as Map<String, dynamic>;

      // Get workshop details
      final workshopDoc = await getWorkshop(appointmentData['workshopId']);
      final workshopData = workshopDoc.exists ? workshopDoc.data() as Map<
          String,
          dynamic> : null;

      // Get car details
      final carDoc = await getCar(appointmentData['carId']);
      final carData = carDoc.exists
          ? carDoc.data() as Map<String, dynamic>
          : null;

      // Get user details
      final userDoc = await getUser(appointmentData['userId']);
      final userData = userDoc.exists
          ? userDoc.data() as Map<String, dynamic>
          : null;

      // Get appointment services
      final appointmentServices = await getAppointmentServicesByAppointment(
          appointmentId);
      final List<Map<String, dynamic>> services = [];

      for (var appointmentServiceDoc in appointmentServices.docs) {
        final appointmentServiceData = appointmentServiceDoc.data() as Map<
            String,
            dynamic>;
        final serviceSnapshot = await getService(
            appointmentServiceData['serviceId']);
        if (serviceSnapshot.exists) {
          services.add(serviceSnapshot.data() as Map<String, dynamic>);
        }
      }

      return [
        {
          'appointment': appointmentData,
          'workshop': workshopData,
          'car': carData,
          'user': userData,
          'services': services,
        }
      ];
    } catch (e) {
      throw Exception('Failed to get appointment with details: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getUserAppointmentsWithDetails(
      String userId) async {
    try {
      final appointmentsQuery = await getAppointmentsByUser(userId);
      final List<Map<String, dynamic>> appointmentsWithDetails = [];

      for (var appointmentDoc in appointmentsQuery.docs) {
        final appointmentData = appointmentDoc.data() as Map<String, dynamic>;
        final appointmentId = appointmentDoc.id;

        // Get workshop details
        final workshopDoc = await getWorkshop(appointmentData['workshopId']);
        final workshopData = workshopDoc.exists ? workshopDoc.data() as Map<
            String,
            dynamic> : null;

        // Get car details
        final carDoc = await getCar(appointmentData['carId']);
        final carData = carDoc.exists
            ? carDoc.data() as Map<String, dynamic>
            : null;

        // Get appointment services
        final appointmentServices = await getAppointmentServicesByAppointment(
            appointmentId);
        final List<Map<String, dynamic>> services = [];

        for (var appointmentServiceDoc in appointmentServices.docs) {
          final appointmentServiceData = appointmentServiceDoc.data() as Map<
              String,
              dynamic>;
          final serviceSnapshot = await getService(
              appointmentServiceData['serviceId']);
          if (serviceSnapshot.exists) {
            services.add(serviceSnapshot.data() as Map<String, dynamic>);
          }
        }

        appointmentsWithDetails.add({
          'appointment': appointmentData,
          'workshop': workshopData,
          'car': carData,
          'services': services,
        });
      }

      return appointmentsWithDetails;
    } catch (e) {
      throw Exception('Failed to get user appointments with details: $e');
    }
  }
}