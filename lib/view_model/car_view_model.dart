import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../model/car.dart';
import '../repo/car_repository.dart';

enum CarViewState { idle, loading, success, error }

class CarViewModel extends ChangeNotifier {
  final CarRepository _repository = CarRepository();

  // State management
  CarViewState _state = CarViewState.idle;
  String? _errorMessage;

  // Data
  List<Car> _userCars = [];
  Car? _defaultCar;
  int _currentCarIndex = 0;
  String? _currentUserId = FirebaseAuth.instance.currentUser?.uid;

  // Getters
  CarViewState get state => _state;
  String? get errorMessage => _errorMessage;
  List<Car> get userCars => List.unmodifiable(_userCars);
  Car? get defaultCar => _defaultCar;
  Car? get currentCar => _userCars.isNotEmpty ? _userCars[_currentCarIndex] : null;
  int get currentCarIndex => _currentCarIndex;
  bool get isLoading => _state == CarViewState.loading;
  bool get hasError => _state == CarViewState.error;
  bool get hasNoCars => _userCars.isEmpty;
  bool get hasCars => _userCars.isNotEmpty;
  String? get currentUserId => _currentUserId;

  // Private methods for state management
  void _setState(CarViewState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _setState(CarViewState.error);
  }

  void _clearError() {
    _errorMessage = null;
  }

  // Set current user ID (call this when user logs in)
  void setCurrentUserId(String userId) {
    // Only proceed if the user ID is actually different
    if (_currentUserId != userId) {
      _currentUserId = userId;

      // Clear previous user's data immediately
      _userCars.clear();
      _defaultCar = null;
      _currentCarIndex = 0;
      _clearError();

      notifyListeners();
    }
  }

  // Load user cars and set initial state
  Future<void> loadUserCars(String userId) async {
    try {
      _setState(CarViewState.loading);
      _clearError();

      _userCars = await _repository.getCarsByUser(userId);

      _userCars.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return 0;
      });

      if (_userCars.isNotEmpty) {
        // Load default car
        _defaultCar = await _repository.getDefaultCarByUser(userId);

        // If no default car but has cars, ensure first car is default
        if (_defaultCar == null) {
          await _repository.setDefaultCar(userId, _userCars.first.carId);
          _defaultCar = _userCars.first.copyWith(isDefault: true);
          // Update the car in the list
          _userCars[0] = _defaultCar!;
        }

        // Set current index to default car
        final defaultIndex = _userCars.indexWhere((car) => car.isDefault);
        if (defaultIndex != -1) {
          _currentCarIndex = defaultIndex;
        }
      }

      _setState(CarViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Get default car index
  int getDefaultCarIndex() {
    final defaultIndex = _userCars.indexWhere((car) => car.isDefault);
    return defaultIndex != -1 ? defaultIndex : 0;
  }

  // Change current car selection
  void setCurrentCarIndex(int index) {
    if (index >= 0 && index < _userCars.length) {
      _currentCarIndex = index;
      notifyListeners();
    }
  }

  // Set car as default
  Future<bool> setAsDefaultCar(Car car) async {
    try {
      _setState(CarViewState.loading);
      _clearError();

      await _repository.setDefaultCar(_currentUserId!, car.carId);

      // Update local data
      _userCars = _userCars.map((c) =>
          c.copyWith(isDefault: c.carId == car.carId ? true : false)
      ).toList();

      _defaultCar = _userCars.firstWhere((c) => c.carId == car.carId);

      // Update current index to the new default
      _currentCarIndex = _userCars.indexWhere((c) => c.carId == car.carId);

      _setState(CarViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Create new car
  Future<String?> createCar(Car car) async {
    try {
      _setState(CarViewState.loading);
      _clearError();

      // If this is the first car, make it default
      final isFirstCar = _userCars.isEmpty;
      final carToCreate = car.copyWith(
        userId: _currentUserId,
        isDefault: isFirstCar,
      );

      final carId = await _repository.createCar(carToCreate);

      // Reload cars to get updated data
      await loadUserCars(_currentUserId!);

      _setState(CarViewState.success);
      return carId;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Create new car
  Future<String?> createCarFromCarList(Car car) async {
    try {
      _setState(CarViewState.loading);
      _clearError();

      // If this is the first car, make it default
      final isFirstCar = _userCars.isEmpty;
      final carToCreate = car.copyWith(
        userId: _currentUserId,
        isDefault: isFirstCar,
      );

      final carId = await _repository.createCarWithAutoIdFromCarList(carToCreate);

      // Reload cars to get updated data
      await loadUserCars(_currentUserId!);

      _setState(CarViewState.success);
      return carId;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Update car
  Future<bool> updateCar(String id, Car car) async {
    try {
      _setState(CarViewState.loading);
      _clearError();

      await _repository.updateCar(id, car);

      // Update local data
      final index = _userCars.indexWhere((c) => c.carId == id);
      if (index != -1) {
        _userCars[index] = car;
        if (car.isDefault) {
          _defaultCar = car;
        }
      }

      _setState(CarViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Delete car
  Future<bool> deleteCar(String id) async {
    try {
      _setState(CarViewState.loading);
      _clearError();

      // Check if this is the default car
      final carToDelete = _userCars.firstWhere((car) => car.carId == id);
      final isDefaultCar = carToDelete.isDefault;

      await _repository.deleteCar(id);

      // Remove from local data
      _userCars.removeWhere((car) => car.carId == id);

      if (isDefaultCar && _userCars.isNotEmpty) {
        // Set first remaining car as default
        await _repository.setDefaultCar(_currentUserId!, _userCars.first.carId);
        _userCars[0] = _userCars.first.copyWith(isDefault: true);
        _defaultCar = _userCars.first;
      } else if (_userCars.isEmpty) {
        _defaultCar = null;
      }

      // Adjust current index if necessary
      if (_currentCarIndex >= _userCars.length) {
        _currentCarIndex = _userCars.isNotEmpty ? 0 : 0;
      }

      _setState(CarViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Check if user can make appointments (has cars)
  bool canMakeAppointment() {
    return _userCars.isNotEmpty;
  }

  // Get display message for no cars state
  String getNoCarMessage() {
    return 'No vehicles found. Please add a vehicle before making an appointment.';
  }

  // Utility methods
  bool isCarDefault(String carId) {
    return _defaultCar?.carId == carId;
  }

  bool isCurrentCar(String carId) {
    return currentCar?.carId == carId;
  }

  Car? getCarById(String carId) {
    try {
      return _userCars.firstWhere((car) => car.carId == carId);
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _clearError();
    if (_state == CarViewState.error) {
      _setState(CarViewState.idle);
    }
  }

  void reset() {
    _userCars.clear();
    _defaultCar = null;
    _currentCarIndex = 0;
    _clearError();
    _setState(CarViewState.idle);
  }

  // Real-time updates
  void startListeningToUserCars() {
    _repository.getCarsByUserStream(_currentUserId!).listen(
          (cars) {
        _userCars = cars;

        // Update default car
        try {
          _defaultCar = cars.firstWhere((car) => car.isDefault);
          final defaultIndex = cars.indexWhere((car) => car.isDefault);
          if (defaultIndex != -1 && _currentCarIndex >= cars.length) {
            _currentCarIndex = defaultIndex;
          }
        } catch (e) {
          _defaultCar = null;
        }

        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }
}