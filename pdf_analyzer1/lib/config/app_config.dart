class AppConfig {
  // Configuración del backend
  static const String backendBaseUrl = "http://127.0.0.1:8000";
  static const String analyzePdfEndpoint = "/analyze-pdf";
  static const String healthEndpoint = "/health";

  // Configuración del análisis
  static const Duration simulationDelay = Duration(seconds: 2);
  static const List<String> supportedLanguages = ['de', 'es', 'en', 'fr', 'it'];

  // Configuración de la UI
  static const double dragDropHeight = 200.0;
  static const double cardBorderRadius = 12.0;
  static const double defaultPadding = 16.0;

  // Mensajes de la aplicación
  static const String appTitle = 'Análisis de PDFs';
  static const String dragDropText = 'Arrastra y suelta archivos PDF aquí';
  static const String selectFilesText = 'Seleccionar archivos';
  static const String analysisCompleted = '¡Análisis completado!';
  static const String onlyPdfAllowed = 'Solo se permiten archivos PDF';
  static const String clearConfirmTitle = 'Confirmar';
  static const String clearConfirmMessage =
      '¿Deseas eliminar todos los resultados?';

  // Configuración de colores (nombres para fácil referencia)
  static const Map<String, String> themeColors = {
    'primary': '#2196F3',
    'success': '#4CAF50',
    'warning': '#FF9800',
    'error': '#F44336',
    'info': '#2196F3',
  };
}
