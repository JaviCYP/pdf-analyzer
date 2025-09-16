# Integración con Backend FastAPI

Esta documentación explica cómo la aplicación PDF Analyzer se conecta al backend FastAPI.

## 🔌 Configuración del Backend

### URL Base

- **Desarrollo**: `http://127.0.0.1:8000`
- **Configuración**: Modificar `AppConfig.backendBaseUrl` en `lib/config/app_config.dart`

### Endpoints Utilizados

#### 1. Análisis de PDF

- **URL**: `POST /analyze-pdf`
- **Contenido**: `multipart/form-data`
- **Campo**: `files` (uno o múltiples archivos PDF)
- **Respuesta**: Lista de objetos JSON con el análisis

```json
[
  {
    "fileName": "documento.pdf",
    "celdasVacias": true,
    "idioma": "de",
    "dibujos": false
  }
]
```

#### 2. Verificación de Salud

- **URL**: `GET /health`
- **Respuesta**: Status 200 si el servidor está funcionando

## 🏗️ Arquitectura de la Integración

### PdfAnalysisService

Ubicación: `lib/services/pdf_analysis_service.dart`

#### Métodos Principales:

##### `analyzePdf(String filePath)`

- Analiza un solo archivo PDF
- Envía el archivo como `multipart/form-data`
- Retorna `PdfAnalysisResult`
- Maneja errores de red y del servidor

##### `analyzeMultiplePdfs(List<String> filePaths)`

- Procesa múltiples archivos secuencialmente
- Útil para evitar sobrecargar el servidor
- Maneja errores individuales por archivo

##### `analyzeBatchPdfs(List<String> filePaths)`

- Envía múltiples archivos en una sola petición
- Más eficiente para grandes cantidades
- Requiere que el backend soporte múltiples archivos

##### `checkServerHealth()`

- Verifica la disponibilidad del backend
- Timeout de 5 segundos
- Usado para el indicador de estado en la UI

## 🎯 Flujo de Trabajo

### 1. Verificación de Conexión

```dart
// Al iniciar la app
await PdfAnalysisService.checkServerHealth();
```

### 2. Análisis de Archivo

```dart
// Usuario arrastra/selecciona PDF
final result = await PdfAnalysisService.analyzePdf('/path/to/file.pdf');

// Actualizar UI con resultado
setState(() {
  _results.add(result);
});
```

### 3. Manejo de Errores

```dart
try {
  final result = await PdfAnalysisService.analyzePdf(filePath);
  // Éxito
} catch (e) {
  // Mostrar error al usuario
  _showSnackBar('Error: $e', Colors.red);
}
```

## 🔧 Configuración de Desarrollo

### Cambiar URL del Backend

```dart
// En lib/config/app_config.dart
class AppConfig {
  static const String backendBaseUrl = "http://tu-servidor.com:8000";
  // ...
}
```

### Mapeo de Idiomas

El servicio mapea automáticamente los códigos de idioma:

- `"de"` → `"Alemán"`
- `"es"` → `"Español"`
- `"en"` → `"Inglés"`
- `"fr"` → `"Francés"`
- `"it"` → `"Italiano"`
- Otros → `"Otro"`

## 🚨 Manejo de Errores

### Tipos de Error Manejados:

1. **Archivo no existe**: El archivo PDF no se encuentra
2. **Error de red**: No se puede conectar al servidor
3. **Error del servidor**: Backend devuelve error (400, 500, etc.)
4. **Timeout**: La petición tarda más de lo esperado
5. **Formato inválido**: Respuesta del servidor no parseable

### Mensajes de Error:

- Se muestran en SnackBar con color rojo
- Incluyen detalles técnicos para debugging
- Archivos fallidos se remueven de la lista automáticamente

## 🎨 Indicadores Visuales

### Estado del Servidor (AppBar)

- 🔄 **Verificando**: Spinner blanco
- ☁️ **Conectado**: Icono verde `cloud_done`
- ☁️ **Desconectado**: Icono rojo `cloud_off`

### Estados de Análisis

- ⏳ **Analizando**: Spinner en la fila del archivo
- ✅ **Completado**: Resultados con iconos de estado
- ❌ **Error**: Archivo removido, error en SnackBar

## 🔄 Migración desde Mock

### Antes (Mock):

```dart
import '../services/mock_pdf_analysis_service.dart';

// En el método
final result = await MockPdfAnalysisService.analyzePdf(fileName);
```

### Después (Real):

```dart
import '../services/pdf_analysis_service.dart';

// En el método
final result = await PdfAnalysisService.analyzePdf(filePath);
```

### Cambios Principales:

1. ✅ Usa rutas completas de archivos en lugar de solo nombres
2. ✅ Manejo real de errores de red
3. ✅ Verificación de estado del servidor
4. ✅ Timeouts y reintentos configurables
5. ✅ Mapeo de idiomas más robusto

## 📱 Testing

### Backend Mock para Testing:

```dart
// Para tests, puedes usar un mock server
class MockServer {
  static String get baseUrl => 'http://localhost:3000';

  static void setupMockResponses() {
    // Configurar respuestas mock
  }
}
```

### Verificación de Integración:

1. Iniciar backend FastAPI en `http://127.0.0.1:8000`
2. Ejecutar `flutter run -d windows`
3. Verificar icono verde en AppBar
4. Arrastrar archivo PDF y verificar análisis real

## 🔮 Futuras Mejoras

- [ ] **Retry automático**: Reintentar peticiones fallidas
- [ ] **Cache de resultados**: Evitar re-analizar archivos idénticos
- [ ] **Progreso granular**: Mostrar progreso de upload
- [ ] **Análisis en paralelo**: Configurar concurrencia máxima
- [ ] **Configuración de timeout**: Timeout ajustable por tamaño de archivo
