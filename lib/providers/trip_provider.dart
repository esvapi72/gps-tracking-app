import 'dart:async';
import 'package:flutter/material.dart';
import '../models/trip_data.dart';
import '../services/location_service.dart';
import '../services/trip_service.dart';

class TripProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();
  final TripService _tripService = TripService();
  
  List<TripData> _trips = [];
  TripData? _currentTrip;
  bool _isTracking = false;
  StreamSubscription<LocationData>? _locationSubscription;

  List<TripData> get trips => _trips;
  TripData? get currentTrip => _currentTrip;
  bool get isTracking => _isTracking;

  TripProvider() {
    _loadTrips();
    _locationService.locationStream.listen(_onLocationUpdate);
  }

  Future<void> _loadTrips() async {
    _trips = await _tripService.getSavedTrips();
    notifyListeners();
  }

  Future<void> startNewTrip(String name, {String? description}) async {
    if (_isTracking) return;

    final hasPermission = await _locationService.requestPermissions();
    if (!hasPermission) {
      throw Exception('Permisos de ubicación no concedidos');
    }

    final isEnabled = await _locationService.isLocationServiceEnabled();
    if (!isEnabled) {
      throw Exception('Servicios de ubicación deshabilitados');
    }

    _currentTrip = TripData(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      startTime: DateTime.now(),
    );

    _isTracking = true;
    
    // Enviar al servidor
    await _tripService.sendTripToServer(_currentTrip!);
    
    // Iniciar seguimiento de ubicación
    _locationService.startLocationTracking();
    
    notifyListeners();
  }

  Future<void> stopCurrentTrip() async {
    if (!_isTracking || _currentTrip == null) return;

    _currentTrip!.endTime = DateTime.now();
    _currentTrip!.isActive = false;

    // Guardar localmente
    await _tripService.saveTrip(_currentTrip!);
    
    // Actualizar en servidor
    await _tripService.updateTripOnServer(_currentTrip!);
    
    // Agregar a la lista de trayectos
    _trips.insert(0, _currentTrip!);
    
    // Detener seguimiento
    _locationService.stopLocationTracking();
    
    _isTracking = false;
    _currentTrip = null;
    
    notifyListeners();
  }

  void _onLocationUpdate(LocationData location) {
    if (_currentTrip != null && _isTracking) {
      _currentTrip!.locations.add(location);
      
      // Enviar ubicación al servidor
      _tripService.sendLocationToServer(_currentTrip!.id, location);
      
      // Guardar localmente
      _tripService.saveTrip(_currentTrip!);
      
      notifyListeners();
    }
  }

  Future<void> deleteTrip(String tripId) async {
    await _tripService.deleteTrip(tripId);
    _trips.removeWhere((trip) => trip.id == tripId);
    notifyListeners();
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _locationService.dispose();
    super.dispose();
  }
}

