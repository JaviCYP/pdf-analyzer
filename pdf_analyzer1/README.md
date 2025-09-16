# PDF Analyzer - Aplicación de Escritorio Flutter

Una aplicación de escritorio moderna desarrollada en Flutter para analizar archivos PDF de manera rápida y eficiente.

## 🚀 Características

- **Drag & Drop**: Arrastra y suelta archivos PDF directamente en la aplicación
- **Selección de archivos**: Botón alternativo para seleccionar múltiples archivos PDF
- **Análisis en tiempo real**: Indicadores de progreso durante el análisis
- **Resultados organizados**: Tabla clara con los resultados del análisis
- **Datos simulados**: Sistema mock preparado para conectar con backend real
- **Interfaz moderna**: Diseño limpio y responsivo

## 📊 Información que se analiza

Para cada PDF, la aplicación muestra:

1. **Nombre del archivo**
2. **Celdas vacías**: ¿Contiene celdas vacías? (Sí/No)
3. **Idioma alemán**: ¿Está en alemán? (Sí/No)
4. **Dibujos/Planos**: ¿Contiene dibujos o planos técnicos? (Sí/No)

## 🛠️ Requisitos del sistema

- Windows 10/11, macOS 10.14+, o Linux (Ubuntu 18.04+)
- Flutter SDK 3.8.1 o superior

## 📦 Instalación

1. **Clonar el repositorio**:

   ```bash
   git clone <repository-url>
   cd pdf_analyzer
   ```

2. **Instalar dependencias**:

   ```bash
   flutter pub get
   ```

3. **Ejecutar la aplicación**:

   ```bash
   # Para Windows
   flutter run -d windows

   # Para macOS
   flutter run -d macos

   # Para Linux
   flutter run -d linux
   ```

## 🏗️ Arquitectura del proyecto

```
lib/
├── models/
│   └── pdf_analysis_result.dart    # Modelo de datos para resultados
├── screens/
│   └── pdf_analyzer_screen.dart    # Pantalla principal
├── services/
│   └── mock_pdf_analysis_service.dart  # Servicio de análisis mock
├── widgets/
│   ├── drag_drop_area.dart         # Widget para drag & drop
│   └── results_table.dart          # Widget para mostrar resultados
└── main.dart                       # Punto de entrada de la aplicación
```

## 🎯 Uso de la aplicación

1. **Iniciar la aplicación**: Ejecuta el comando `flutter run -d <platform>`
2. **Agregar archivos PDF**:
   - **Opción 1**: Arrastra archivos PDF desde el explorador de archivos
   - **Opción 2**: Haz clic en "Seleccionar archivos" y elige los PDFs
3. **Ver resultados**: Los archivos se analizan automáticamente y los resultados aparecen en la tabla
4. **Limpiar resultados**: Usa el botón de limpiar en la barra superior

## 🔧 Personalización

### Cambiar el tiempo de simulación

En `lib/services/mock_pdf_analysis_service.dart`, modifica la línea:

```dart
await Future.delayed(const Duration(seconds: 2)); // Cambiar aquí
```

### Modificar los idiomas disponibles

En `lib/services/mock_pdf_analysis_service.dart`:

```dart
final languages = ['de', 'es', 'en', 'fr', 'it']; // Agregar/quitar idiomas
```

### Conectar con backend real

1. Reemplaza `MockPdfAnalysisService` con llamadas HTTP reales
2. Modifica el método `analyzePdf` para usar tu API
3. Actualiza el modelo `PdfAnalysisResult` según tu respuesta del backend

## 🎨 Tema y estilos

La aplicación usa Material Design 3 con un esquema de colores azul. Para personalizar:

1. Edita `lib/main.dart` en la sección `theme:`
2. Modifica colores, fuentes y estilos según tus preferencias

## 🔮 Próximas mejoras

- [ ] Integración con API real de análisis de PDFs
- [ ] Exportar resultados a CSV/Excel
- [ ] Vista previa de archivos PDF
- [ ] Configuración de parámetros de análisis
- [ ] Historial de análisis
- [ ] Soporte para más formatos de documento

## 🤝 Contribuir

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/nueva-caracteristica`)
3. Commit tus cambios (`git commit -am 'Agregar nueva característica'`)
4. Push a la rama (`git push origin feature/nueva-caracteristica`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo LICENSE para más detalles.

## 🆘 Soporte

Si encuentras algún problema o tienes sugerencias:

1. Abre un issue en GitHub
2. Proporciona información detallada sobre el problema
3. Incluye los pasos para reproducir el error
