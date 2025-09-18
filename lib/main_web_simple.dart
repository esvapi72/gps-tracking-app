import 'package:flutter/material.dart';

void main() {
  runApp(const SimpleWebApp());
}

class SimpleWebApp extends StatelessWidget {
  const SimpleWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPS Viewer - Web',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
      ),
      home: const SimpleViewerScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class SimpleViewerScreen extends StatefulWidget {
  const SimpleViewerScreen({super.key});

  @override
  State<SimpleViewerScreen> createState() => _SimpleViewerScreenState();
}

class _SimpleViewerScreenState extends State<SimpleViewerScreen> {
  bool _isConnected = false;
  String _connectionStatus = 'Desconectado';
  List<Map<String, dynamic>> _trips = [];

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  void _checkConnection() async {
    try {
      // Simular verificación de conexión
      await Future.delayed(const Duration(seconds: 2));
      setState(() {
        _isConnected = true;
        _connectionStatus = 'Conectado';
      });
    } catch (e) {
      setState(() {
        _isConnected = false;
        _connectionStatus = 'Error de conexión';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS Viewer'),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isConnected ? Icons.wifi : Icons.wifi_off,
                  color: _isConnected ? Colors.white : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _connectionStatus,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _isConnected
          ? _buildConnectedView()
          : _buildDisconnectedView(),
    );
  }

  Widget _buildDisconnectedView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.wifi_off,
            size: 80,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          const Text(
            'Sin conexión al servidor',
            style: TextStyle(
              fontSize: 18,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _connectionStatus,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _checkConnection,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectedView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.location_searching,
            size: 80,
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          const Text(
            'GPS Viewer Conectado',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Esperando trayectos del dispositivo Android...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 32,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Instrucciones:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '1. Abre la aplicación GPS Tracker en tu dispositivo Android\n'
                    '2. Crea un nuevo trayecto\n'
                    '3. Inicia el seguimiento GPS\n'
                    '4. Los datos aparecerán aquí en tiempo real',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

