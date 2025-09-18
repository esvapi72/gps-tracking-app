import 'package:latlong2/latlong.dart';

class LocationData {
  final String id;
  final double latitude;
  final double longitude;
  final double? altitude;
  final double? speed;
  final double? accuracy;
  final DateTime timestamp;

  LocationData({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.altitude,
    this.speed,
    this.accuracy,
    required this.timestamp,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      id: json['id'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      altitude: json['altitude']?.toDouble(),
      speed: json['speed']?.toDouble(),
      accuracy: json['accuracy']?.toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'altitude': altitude,
      'speed': speed,
      'accuracy': accuracy,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  LatLng toLatLng() {
    return LatLng(latitude, longitude);
  }
}

class TripData {
  final String id;
  String name;
  String? description;
  final DateTime startTime;
  DateTime? endTime;
  List<LocationData> locations;
  bool isActive;

  TripData({
    required this.id,
    required this.name,
    this.description,
    required this.startTime,
    this.endTime,
    this.locations = const [],
    this.isActive = true,
  });

  factory TripData.fromJson(Map<String, dynamic> json) {
    return TripData(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      locations: (json['locations'] as List)
          .map((locJson) => LocationData.fromJson(locJson))
          .toList(),
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'locations': locations.map((loc) => loc.toJson()).toList(),
      'isActive': isActive,
    };
  }
}

