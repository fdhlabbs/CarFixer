import 'package:flutter/foundation.dart';
import '../model/workshop.dart';
import '../repo/workshop_repository.dart';

enum WorkshopViewState { idle, loading, success, error }

class WorkshopViewModel extends ChangeNotifier {
  final WorkshopRepository _repository = WorkshopRepository();

  // State management
  WorkshopViewState _state = WorkshopViewState.idle;
  String? _errorMessage;

  // Data
  List<Workshop> _workshops = [];
  List<Workshop> _topRatedWorkshops = [];
  Workshop? _selectedWorkshop;

  // Getters
  WorkshopViewState get state => _state;
  String? get errorMessage => _errorMessage;
  List<Workshop> get workshops => List.unmodifiable(_workshops);
  List<Workshop> get topRatedWorkshops => List.unmodifiable(_topRatedWorkshops);
  Workshop? get selectedWorkshop => _selectedWorkshop;
  bool get isLoading => _state == WorkshopViewState.loading;
  bool get hasError => _state == WorkshopViewState.error;

  // Private methods for state management
  void _setState(WorkshopViewState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    _setState(WorkshopViewState.error);
  }

  void _clearError() {
    _errorMessage = null;
  }

  // CREATE operations
  Future<String?> createWorkshop(Workshop workshop) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      final id = await _repository.createWorkshop(workshop);

      // Refresh workshops list
      await loadAllWorkshops();

      _setState(WorkshopViewState.success);
      return id;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // READ operations
  Future<void> loadAllWorkshops() async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      _workshops = await _repository.getAllWorkshops();

      _setState(WorkshopViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> loadWorkshopById(String id) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      _selectedWorkshop = await _repository.getWorkshopById(id);

      _setState(WorkshopViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> loadTopRatedWorkshops({int limit = 5}) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      _topRatedWorkshops = await _repository.getTopRatedWorkshops(limit: limit);

      _setState(WorkshopViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> searchWorkshops(String searchTerm) async {
    if (searchTerm.isEmpty) {
      await loadAllWorkshops();
      return;
    }

    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      _workshops = await _repository.searchWorkshopsByName(searchTerm);

      _setState(WorkshopViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> loadWorkshopsByLocation(String location) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      _workshops = await _repository.getWorkshopsByLocation(location);

      _setState(WorkshopViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> loadWorkshopsByRatingRange(double minRating, double maxRating) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      _workshops = await _repository.getWorkshopsByRatingRange(minRating, maxRating);

      _setState(WorkshopViewState.success);
    } catch (e) {
      _setError(e.toString());
    }
  }

  // UPDATE operations
  Future<bool> updateWorkshop(String id, Workshop workshop) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      await _repository.updateWorkshop(id, workshop);

      // Update local data
      final index = _workshops.indexWhere((w) => w.id == id);
      if (index != -1) {
        _workshops[index] = workshop.copyWith(id: id);
      }

      if (_selectedWorkshop?.id == id) {
        _selectedWorkshop = workshop.copyWith(id: id);
      }

      // Refresh top rated if needed
      await loadTopRatedWorkshops();

      _setState(WorkshopViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> updateWorkshopRating(String id, double newRating) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      await _repository.updateWorkshopRating(id, newRating);

      // Update local data
      final index = _workshops.indexWhere((w) => w.id == id);
      if (index != -1) {
        _workshops[index] = _workshops[index].copyWith(rating: newRating);
      }

      if (_selectedWorkshop?.id == id) {
        _selectedWorkshop = _selectedWorkshop!.copyWith(rating: newRating);
      }

      // Refresh top rated workshops
      await loadTopRatedWorkshops();

      _setState(WorkshopViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // DELETE operations
  Future<bool> deleteWorkshop(String id) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      await _repository.deleteWorkshop(id);

      // Remove from local data
      _workshops.removeWhere((w) => w.id == id);
      _topRatedWorkshops.removeWhere((w) => w.id == id);

      if (_selectedWorkshop?.id == id) {
        _selectedWorkshop = null;
      }

      _setState(WorkshopViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> deleteMultipleWorkshops(List<String> ids) async {
    try {
      _setState(WorkshopViewState.loading);
      _clearError();

      await _repository.deleteMultipleWorkshops(ids);

      // Remove from local data
      for (String id in ids) {
        _workshops.removeWhere((w) => w.id == id);
        _topRatedWorkshops.removeWhere((w) => w.id == id);

        if (_selectedWorkshop?.id == id) {
          _selectedWorkshop = null;
        }
      }

      _setState(WorkshopViewState.success);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Utility methods
  void setSelectedWorkshop(Workshop workshop) {
    _selectedWorkshop = workshop;
    notifyListeners();
  }

  void clearSelectedWorkshop() {
    _selectedWorkshop = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
    if (_state == WorkshopViewState.error) {
      _setState(WorkshopViewState.idle);
    }
  }

  void reset() {
    _workshops.clear();
    _topRatedWorkshops.clear();
    _selectedWorkshop = null;
    _clearError();
    _setState(WorkshopViewState.idle);
  }

  // Stream subscriptions (for real-time updates)
  void startListeningToWorkshops() {
    _repository.getWorkshopsStream().listen(
          (workshops) {
        _workshops = workshops;
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  void startListeningToTopRatedWorkshops({int limit = 5}) {
    _repository.getTopRatedWorkshopsStream(limit: limit).listen(
          (workshops) {
        _topRatedWorkshops = workshops;
        notifyListeners();
      },
      onError: (error) {
        _setError(error.toString());
      },
    );
  }

  // Validation helpers
  bool isValidWorkshop(Workshop workshop) {
    return workshop.name.isNotEmpty &&
        workshop.location.isNotEmpty &&
        workshop.startTime.isNotEmpty &&
        workshop.endTime.isNotEmpty &&
        workshop.operatingDay.isNotEmpty &&
        workshop.rating >= 0.0 &&
        workshop.rating <= 5.0 &&
        workshop.imageUrl.isNotEmpty;
  }

  String? validateWorkshopName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'Workshop name is required';
    }
    if (name.trim().length < 2) {
      return 'Workshop name must be at least 2 characters';
    }
    return null;
  }

  String? validateLocation(String? location) {
    if (location == null || location.trim().isEmpty) {
      return 'Location is required';
    }
    return null;
  }

  String? validateTime(String? time) {
    if (time == null || time.trim().isEmpty) {
      return 'Time is required';
    }
    // Validate HH:mm format
    final RegExp timeRegex = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
    if (!timeRegex.hasMatch(time)) {
      return 'Time must be in HH:mm format (24-hour)';
    }
    return null;
  }

  String? validateRating(double? rating) {
    if (rating == null) {
      return 'Rating is required';
    }
    if (rating < 0.0 || rating > 5.0) {
      return 'Rating must be between 0.0 and 5.0';
    }
    return null;
  }
}