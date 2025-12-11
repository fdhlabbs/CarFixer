import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/car.dart';
import '../services/firebase_service.dart';

class CarRepository {
  // CREATE - Add a new car with custom ID
  Future<String> createCar(Car car) async {
    try {
      // Use the car's ID as the document ID (custom ID like CR_0001)
      await FirebaseService.setDocument(
        FirebaseService.carsCollectionName,
        car.carId,
        car.toMap(),
      );
      return car.carId;
    } catch (e) {
      throw Exception('Failed to create car: $e');
    }
  }

  // CREATE - Add a new car with auto-generated custom ID
  Future<String> createCarWithAutoId(Car carData) async {
    try {
      // Generate custom ID
      final carCount = await FirebaseService.getCollectionCount(FirebaseService.carsCollectionName);
      final customCarId = 'CR_${(carCount + 1).toString().padLeft(4, '0')}';

      // Create new car with custom ID
      final car = carData.copyWith(carId: customCarId);

      // Save with custom ID as document ID
      await FirebaseService.setDocument(
        FirebaseService.carsCollectionName,
        customCarId,
        car.toMap(),
      );

      return customCarId;
    } catch (e) {
      throw Exception('Failed to create car: $e');
    }
  }

  // CREATE - Add a new car with auto-generated custom ID
  Future<String> createCarWithAutoIdFromCarList(Car carData) async {
    try {
      // Generate custom ID
      final carCount = await FirebaseService.getCollectionCount(FirebaseService.carsCollectionName);
      final customCarId = 'CR_${(carCount + 2).toString().padLeft(4, '0')}';

      // Create new car with custom ID
      final car = carData.copyWith(carId: customCarId);

      // Save with custom ID as document ID
      await FirebaseService.setDocument(
        FirebaseService.carsCollectionName,
        customCarId,
        car.toMap(),
      );

      return customCarId;
    } catch (e) {
      throw Exception('Failed to create car: $e');
    }
  }

  // READ - Get car by ID
  Future<Car?> getCarById(String id) async {
    try {
      final doc = await FirebaseService.getCar(id);
      if (doc.exists) {
        return Car.fromMap(doc.data() as Map<String, dynamic>, docId: doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get car: $e');
    }
  }

  // READ - Get all cars
  Future<List<Car>> getAllCars() async {
    try {
      final querySnapshot = await FirebaseService.getAllCars();
      return querySnapshot.docs
          .map((doc) => Car.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get cars: $e');
    }
  }

  // READ - Get cars by user ID
  Future<List<Car>> getCarsByUser(String? userId) async {
    try {
      final querySnapshot = await FirebaseService.getCarsByUser(userId);
      return querySnapshot.docs
          .map((doc) => Car.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user cars: $e');
    }
  }

  // READ - Get default car for user
  Future<Car?> getDefaultCarByUser(String? userId) async {
    try {
      final querySnapshot = await FirebaseService.getDefaultCarByUser(userId);
      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        return Car.fromMap(
          doc.data() as Map<String, dynamic>,
          docId: doc.id,
        );
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get default car: $e');
    }
  }

  // READ - Get cars by user with real-time updates
  Stream<List<Car>> getCarsByUserStream(String userId) {
    return FirebaseService.getCarsByUserStream(userId).map((snapshot) {
      return snapshot.docs
          .map((doc) => Car.fromMap(
        doc.data() as Map<String, dynamic>,
        docId: doc.id,
      ))
          .toList();
    });
  }

  // READ - Get default car with real-time updates
  Stream<Car?> getDefaultCarByUserStream(String userId) {
    return FirebaseService.getDefaultCarByUserStream(userId).map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        return Car.fromMap(
          doc.data() as Map<String, dynamic>,
          docId: doc.id,
        );
      }
      return null;
    });
  }

  // UPDATE - Update car
  Future<void> updateCar(String id, Car car) async {
    try {
      final updateData = car.toMap();
      updateData['updatedAt'] = FieldValue.serverTimestamp();
      await FirebaseService.updateCar(id, updateData);
    } catch (e) {
      throw Exception('Failed to update car: $e');
    }
  }

  // UPDATE - Update specific fields
  Future<void> updateCarFields(String id, Map<String, dynamic> fields) async {
    try {
      fields['updatedAt'] = FieldValue.serverTimestamp();
      await FirebaseService.updateDocumentFields(
        FirebaseService.carsCollectionName,
        id,
        fields,
      );
    } catch (e) {
      throw Exception('Failed to update car fields: $e');
    }
  }

  // UPDATE - Set default car for user
  Future<void> setDefaultCar(String userId, String carId) async {
    try {
      await FirebaseService.setDefaultCar(userId, carId);
    } catch (e) {
      throw Exception('Failed to set default car: $e');
    }
  }

  // DELETE - Delete car by ID
  Future<void> deleteCar(String id) async {
    try {
      await FirebaseService.deleteCar(id);
    } catch (e) {
      throw Exception('Failed to delete car: $e');
    }
  }

  // DELETE - Delete multiple cars
  Future<void> deleteMultipleCars(List<String> ids) async {
    try {
      await FirebaseService.batchDelete(FirebaseService.carsCollectionName, ids);
    } catch (e) {
      throw Exception('Failed to delete multiple cars: $e');
    }
  }

  // UTILITY - Check if car exists
  Future<bool> carExists(String id) async {
    try {
      return await FirebaseService.documentExists(FirebaseService.carsCollectionName, id);
    } catch (e) {
      throw Exception('Failed to check car existence: $e');
    }
  }

  // UTILITY - Get user car count
  Future<int> getUserCarCount(String userId) async {
    try {
      final cars = await getCarsByUser(userId);
      return cars.length;
    } catch (e) {
      throw Exception('Failed to get user car count: $e');
    }
  }

  // UTILITY - Check if user has any cars
  Future<bool> userHasCars(String userId) async {
    try {
      final count = await getUserCarCount(userId);
      return count > 0;
    } catch (e) {
      throw Exception('Failed to check if user has cars: $e');
    }
  }

  // UTILITY - Ensure user has a default car
  Future<void> ensureDefaultCar(String userId) async {
    try {
      final defaultCar = await getDefaultCarByUser(userId);
      if (defaultCar == null) {
        // If no default car, set the first car as default
        final userCars = await getCarsByUser(userId);
        if (userCars.isNotEmpty) {
          await setDefaultCar(userId, userCars.first.carId);
        }
      }
    } catch (e) {
      throw Exception('Failed to ensure default car: $e');
    }
  }
}