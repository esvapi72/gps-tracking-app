import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../providers/viewer_provider.dart';
import '../../models/trip_data.dart';

class TripViewerScreen extends StatefulWidget {
  final TripData trip;

  const TripViewerScreen({super.key, required this.trip});

  @override
  State<TripViewerScreen> createState() => _TripViewerScreenState();
}

class _TripViewerScreenState extends State<TripViewerScreen> {
  Timer? _updateTimer;
  MapController? _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    
    // Actualizar cada 5 segundos si el trayecto está activo
    if (widget.trip.isActive) {
      _updateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
        if (mounted) {
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _updateTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.trip.name),
        backgroundColor: widget.trip.isActive ? Colors.green : Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ViewerProvider>(
        builder: (context, viewerProvider, child) {
          final allLocations = viewerProvider.getAllLocationsForTrip(widget.trip);
          final duration = viewerProvider.calculateTripDuration(widget.trip);
          final distance = viewerProvider.calculateTripDistance(widget.trip);
          final lastLocation = viewerProvider.getLastKnownLocation(widget.trip);

          return Column(
            children: [
              // Información del trayecto
              Container(
                padding: const EdgeInsets.all(16.0),
                color: Colors.grey.shade100,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            'Duración',
                            '${duration.inHours}h ${duration.inMinutes % 60}m',
                            Icons.timer,
                            Colors.blue,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildInfoCard(
                            'Ubicaciones',
                            '${allLocations.length}',
                            Icons.location_on,
                            Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoCard(
                            'Distancia',
                            '${(distance / 1000).toStringAsFixed(2)} km',
                            Icons.straighten,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildInfoCard(
                            'Estado',
                            widget.trip.isActive ? 'Activo' : 'Finalizado',
                            widget.trip.isActive ? Icons.gps_fixed : Icons.check_circle,
                            widget.trip.isActive ? Colors.green : Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    if (lastLocation != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.my_location, color: Colors.green),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Última ubicación',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    '${lastLocation.latitude.toStringAsFixed(6)}, ${lastLocation.longitude.toStringAsFixed(6)}',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  Text(
                                    'Precisión: ${lastLocation.accuracy?.toStringAsFixed(1) ?? 'N/A'}m',
                                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Mapa
              Expanded(
                child: _buildMap(allLocations),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(List<LocationData> allLocations) {
    if (allLocations.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'No hay ubicaciones disponibles',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    final center = _calculateCenter(allLocations);
    final markers = _createMarkers(allLocations);

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        center: center,
        zoom: 15.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.gps_tracking_app',
        ),
        MarkerLayer(markers: markers),
        if (allLocations.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: allLocations.map((loc) => LatLng(loc.latitude, loc.longitude)).toList(),
                color: widget.trip.isActive ? Colors.green : Colors.blue,
                strokeWidth: 4.0,
              ),
            ],
          ),
      ],
    );
  }

  LatLng _calculateCenter(List<LocationData> locations) {
    if (locations.isEmpty) {
      return const LatLng(0, 0);
    }

    double totalLat = 0;
    double totalLng = 0;

    for (final location in locations) {
      totalLat += location.latitude;
      totalLng += location.longitude;
    }

    return LatLng(
      totalLat / locations.length,
      totalLng / locations.length,
    );
  }

  List<Marker> _createMarkers(List<LocationData> locations) {
    final markers = <Marker>[];

    // Marcador de inicio
    if (locations.isNotEmpty) {
      markers.add(
        Marker(
          point: LatLng(locations.first.latitude, locations.first.longitude),
          width: 40,
          height: 40,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.play_arrow,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }

    // Marcador de fin (si el trayecto está finalizado)
    if (!widget.trip.isActive && locations.length > 1) {
      markers.add(
        Marker(
          point: LatLng(locations.last.latitude, locations.last.longitude),
          width: 40,
          height: 40,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(
              Icons.stop,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }

    // Marcador de ubicación actual (si está activo)
    if (widget.trip.isActive && locations.isNotEmpty) {
      markers.add(
        Marker(
          point: LatLng(locations.last.latitude, locations.last.longitude),
          width: 50,
          height: 50,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.3),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue, width: 3),
            ),
            child: const Icon(
              Icons.my_location,
              color: Colors.blue,
              size: 24,
            ),
          ),
        ),
      );
    }

    return markers;
  }
}

