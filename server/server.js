const express = require('express');
const http = require('http');
const socketIo = require('socket.io');
const cors = require('cors');
const path = require('path');

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST", "PUT", "DELETE"]
  }
});

// Middleware
app.use(cors());
app.use(express.json());

// Servir archivos estáticos si es necesario
app.use(express.static(path.join(__dirname, 'public')));

// Ruta de salud para Railway
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Almacenamiento en memoria (en producción usar base de datos)
let trips = new Map();
let activeConnections = new Map();

// Rutas API
app.get('/api/trips', (req, res) => {
  const tripsArray = Array.from(trips.values());
  res.json(tripsArray);
});

app.post('/api/trips', (req, res) => {
  const trip = req.body;
  trips.set(trip.id, trip);
  
  // Notificar a todos los viewers conectados
  io.emit('trip_created', trip);
  
  res.json({ success: true, trip });
});

app.put('/api/trips/:id', (req, res) => {
  const tripId = req.params.id;
  const updatedTrip = req.body;
  
  if (trips.has(tripId)) {
    trips.set(tripId, updatedTrip);
    
    // Notificar a todos los viewers conectados
    io.emit('trip_updated', updatedTrip);
    
    res.json({ success: true, trip: updatedTrip });
  } else {
    res.status(404).json({ error: 'Trip not found' });
  }
});

app.post('/api/trips/:id/location', (req, res) => {
  const tripId = req.params.id;
  const location = req.body;
  
  if (trips.has(tripId)) {
    const trip = trips.get(tripId);
    trip.locations.push(location);
    trips.set(tripId, trip);
    
    // Notificar a todos los viewers conectados
    io.emit('location_update', { tripId, location });
    
    res.json({ success: true });
  } else {
    res.status(404).json({ error: 'Trip not found' });
  }
});

// WebSocket connections
io.on('connection', (socket) => {
  console.log('Cliente conectado:', socket.id);
  
  // Registrar conexión como viewer
  activeConnections.set(socket.id, { type: 'viewer', socket });
  
  // Enviar todos los trips existentes al nuevo viewer
  const tripsArray = Array.from(trips.values());
  socket.emit('initial_data', tripsArray);
  
  socket.on('disconnect', () => {
    console.log('Cliente desconectado:', socket.id);
    activeConnections.delete(socket.id);
  });
});

const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '0.0.0.0';

server.listen(PORT, HOST, () => {
  console.log(`🚀 Servidor ejecutándose en puerto ${PORT}`);
  console.log(`📡 API disponible en http://localhost:${PORT}/api`);
  console.log(`🔌 WebSocket disponible en ws://localhost:${PORT}`);
  console.log(`💚 Health check disponible en http://localhost:${PORT}/health`);
});

