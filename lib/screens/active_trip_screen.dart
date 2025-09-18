import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/trip_provider.dart';

class ActiveTripScreen extends StatelessWidget {
  const ActiveTripScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trayecto Activo'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Consumer<TripProvider>(
        builder: (context, tripProvider, child) {
          final trip = tripProvider.currentTrip;
          
          if (trip == null) {
            return const Center(
              child: Text('No hay trayecto activo'),
            );
          }

          final duration = DateTime.now().difference(trip.startTime);
          final locationCount = trip.locations.length;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          trip.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (trip.description != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            trip.description!,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.timer,
                                size: 32,
                                color: Colors.blue,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Duración',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${duration.inHours}h ${duration.inMinutes % 60}m',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 32,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Ubicaciones',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '$locationCount',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.gps_fixed,
                          size: 32,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Estado',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'ACTIVO',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Finalizar Trayecto'),
                        content: const Text('¿Estás seguro de que quieres finalizar este trayecto?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Finalizar'),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true && context.mounted) {
                      await tripProvider.stopCurrentTrip();
                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Icons.stop),
                  label: const Text('Finalizar Trayecto'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

