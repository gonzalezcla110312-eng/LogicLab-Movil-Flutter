# MANGATA - Aplicación Flutter

La portada de acceso está implementada nativamente en Dart en `lib/views/home_view.dart`, replicando la estructura, colores y comportamiento responsive de `Login.jsx` y `Login.css`. No modifica el frontend React ni el backend.

El inicio de sesión desde Flutter consume `POST /api/usuarios/login` directamente. Después del acceso, las pantallas que aún no se han migrado (paneles de personal, menú cliente, recuperación y PQRS) continúan abriéndose desde el frontend React en un WebView. La sesión se transfiere al WebView para conservar esos flujos durante la migración progresiva.

El módulo nativo de catálogo usa las cuatro capas de la guía multicapa:

- `models/platillo.dart`: entidad del dominio.
- `repositories/platillos_repository.dart`: consumo de la API REST y transformación de la respuesta JSON.
- `controllers/platillos_controller.dart`: carga, filtros y estado con `ChangeNotifier`.
- `views/catalogo_view.dart`: interfaz nativa, que observa el controlador con `ListenableBuilder`.

El catálogo consulta `GET /api/platillos`, que devuelve platillos activos. Incluye actualización manual, filtros por platos/bebidas e indicadores de carga, error y lista vacía. La app consume la API REST; nunca se conecta directamente a MySQL.

## Ejecutar en Android por USB

Requisitos: Android con depuración USB, MySQL, el backend y Vite activos.

En una terminal, inicia el backend:

```powershell
cd ..\LogicLab-backend-main
npm run dev
```

En otra terminal, inicia el frontend React:

```powershell
cd ..\LogicLab-frontend-main
npm run dev -- --host 0.0.0.0
```

En una tercera terminal, desde `LogicLab-Movil-Flutter`:

```powershell
adb reverse tcp:5173 tcp:5173
adb reverse tcp:3001 tcp:3001
flutter run -d <ID_DEL_DISPOSITIVO> --dart-define=API_BASE_URL=http://127.0.0.1:3001/api --dart-define=FRONTEND_URL=http://127.0.0.1:5173
```

Obtén el ID con `flutter devices`. La API debe estar activa para iniciar sesión. El frontend React también debe estar activo para abrir las pantallas que aún no se han migrado. Después de desconectar o reiniciar el teléfono, vuelve a ejecutar ambos comandos `adb reverse`.

El frontend React también puede abrirse en Chrome en `http://localhost:5173`.

## Ejecutar pruebas

```powershell
flutter analyze
flutter test
```
