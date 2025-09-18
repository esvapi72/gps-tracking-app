# GPS Tracking Server

Servidor backend para la aplicación de seguimiento GPS con comunicación en tiempo real.

## Características

- ✅ API REST para gestión de trayectos
- ✅ WebSocket para actualizaciones en tiempo real
- ✅ CORS habilitado para conexiones externas
- ✅ Health check para Railway
- ✅ Almacenamiento en memoria (ideal para desarrollo)

## Endpoints API

### Trayectos
- `GET /api/trips` - Obtener todos los trayectos
- `POST /api/trips` - Crear nuevo trayecto
- `PUT /api/trips/:id` - Actualizar trayecto

### Ubicaciones
- `POST /api/trips/:id/location` - Agregar ubicación a un trayecto

### Health Check
- `GET /health` - Verificar estado del servidor

## WebSocket Events

### Cliente → Servidor
- `connection` - Conectar al servidor
- `disconnect` - Desconectar del servidor

### Servidor → Cliente
- `trip_created` - Nuevo trayecto creado
- `trip_updated` - Trayecto actualizado
- `location_update` - Nueva ubicación recibida
- `initial_data` - Datos iniciales al conectar

## Instalación Local

```bash
npm install
npm start
```

## Deployment en Railway

1. Conectar repositorio GitHub a Railway
2. Railway detectará automáticamente el proyecto Node.js
3. El servidor se desplegará automáticamente
4. Railway proporcionará una URL pública

## Variables de Entorno

- `PORT` - Puerto del servidor (Railway lo asigna automáticamente)
- `HOST` - Host del servidor (Railway lo asigna automáticamente)
