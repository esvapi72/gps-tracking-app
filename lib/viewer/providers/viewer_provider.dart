import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../models/trip_data.dart';

class ViewerProvider extends ChangeNotifier {
  static const String _baseUrl = 'http://192.168.1.103:3000/api';
  IO.Socket? _socket;
  
  List<TripData> _trips = [];
  bool _isConnected = false;
  String _connectionStatus = 'Desconectado';

  List<TripData> get trips => _trips;
  bool get isConnected => _isConnected;
  String get connectionStatus => _connectionStatus;

  ViewerProvider() {
    _connectToServer();
  }

  void _connectToServer() {
    try {
      _socket = IO.io('http://192.168.1.103:3000', <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': true,
      });

      _socket!.onConnect((_) {
        _isConnected = true;
        _connectionStatus = 'Conectado';
        notifyListeners();
        _loadTrips();
      });

      _socket!.onDisconnect((_) {
        _isConnected = false;
        _connectionStatus = 'Desconectado';
        notifyListeners();
      });

      _socket!.onConnectError((error) {
        _isConnected = false;
        _connectionStatus = 'Error de conexión';
        notifyListeners();
      });

      // Escuchar actualizaciones en tiempo real
      _socket!.on('trip_created', (data) {
        final trip = TripData.fromJson(data);
        _trips.insert(0, trip);
        notifyListeners();
      });

      _socket!.on('trip_updated', (data) {
        final updatedTrip = TripData.fromJson(data);
        final index = _trips.indexWhere((trip) => trip.id == updatedTrip.id);
        if (index >= 0) {
          _trips[index] = updatedTrip;
          notifyListeners();
        }
      });

      _socket!.on('location_update', (data) {
        final tripId = data['tripId'];
        final location = LocationData.fromJson(data['location']);
        
        final index = _trips.indexWhere((trip) => trip.id == tripId);
        if (index >= 0) {
          _trips[index].locations.add(location);
          notifyListeners();
        }
      });

      _socket!.on('initial_data', (data) {
        _trips = (data as List).map((tripJson) => TripData.fromJson(tripJson)).toList();
        notifyListeners();
      });

    } catch (e) {
      _connectionStatus = 'Error: $e';
      notifyListeners();
    }
  }

  Future<void> _loadTrips() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/trips'));
      if (response.statusCode == 200) {
        final List<dynamic> tripsJson = jsonDecode(response.body);
        _trips = tripsJson.map((tripJson) => TripData.fromJson(tripJson)).toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error cargando trayectos: $e');
    }
  }

  List<LocationData> getAllLocationsForTrip(TripData trip) {
    return trip.locations;
  }

  Duration calculateTripDuration(TripData trip) {
    final endTime = trip.endTime ?? DateTime.now();
    return endTime.difference(trip.startTime);
  }

  double calculateTripDistance(TripData trip) {
    if (trip.locations.length < 2) return 0.0;
    
    double totalDistance = 0.0;
    for (int i = 1; i < trip.locations.length; i++) {
      final prev = trip.locations[i - 1];
      final curr = trip.locations[i];
      
      // Cálculo simple de distancia (en metros)
      final latDiff = curr.latitude - prev.latitude;
      final lngDiff = curr.longitude - prev.longitude;
      final distance = (latDiff * latDiff + lngDiff * lngDiff) * 111000; // Aproximación
      
      totalDistance += distance;
    }
    
    return totalDistance;
  }

  LocationData? getLastKnownLocation(TripData trip) {
    if (trip.locations.isEmpty) return null;
    return trip.locations.last;
  }

  @override
  void dispose() {
    _socket?.disconnect();
    super.dispose();
  }
}
