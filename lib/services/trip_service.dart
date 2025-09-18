import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip_data.dart';

class TripService {
  static const String _baseUrl = 'http://192.168.1.103:3000/api';
  static const String _tripsKey = 'saved_trips';

  Future<List<TripData>> getSavedTrips() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tripsJson = prefs.getStringList(_tripsKey) ?? [];
      
      return tripsJson.map((tripJson) {
        final Map<String, dynamic> tripMap = jsonDecode(tripJson);
        return TripData.fromJson(tripMap);
      }).toList();
    } catch (e) {
      print('Error cargando trayectos guardados: $e');
      return [];
    }
  }

  Future<void> saveTrip(TripData trip) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tripsJson = prefs.getStringList(_tripsKey) ?? [];
      
      // Actualizar o agregar el trayecto
      final tripJson = jsonEncode(trip.toJson());
      final existingIndex = tripsJson.indexWhere((t) {
        final Map<String, dynamic> tripMap = jsonDecode(t);
        return tripMap['id'] == trip.id;
      });
      
      if (existingIndex >= 0) {
        tripsJson[existingIndex] = tripJson;
      } else {
        tripsJson.add(tripJson);
      }
      
      await prefs.setStringList(_tripsKey, tripsJson);
    } catch (e) {
      print('Error guardando trayecto: $e');
    }
  }

  Future<void> deleteTrip(String tripId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tripsJson = prefs.getStringList(_tripsKey) ?? [];
      
      tripsJson.removeWhere((tripJson) {
        final Map<String, dynamic> tripMap = jsonDecode(tripJson);
        return tripMap['id'] == tripId;
      });
      
      await prefs.setStringList(_tripsKey, tripsJson);
    } catch (e) {
      print('Error eliminando trayecto: $e');
    }
  }

  Future<bool> sendTripToServer(TripData trip) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/trips'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(trip.toJson()),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error enviando trayecto al servidor: $e');
      return false;
    }
  }

  Future<bool> updateTripOnServer(TripData trip) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/trips/${trip.id}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(trip.toJson()),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error actualizando trayecto en servidor: $e');
      return false;
    }
  }

  Future<bool> sendLocationToServer(String tripId, LocationData location) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/trips/$tripId/location'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(location.toJson()),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error enviando ubicación al servidor: $e');
      return false;
    }
  }
}

