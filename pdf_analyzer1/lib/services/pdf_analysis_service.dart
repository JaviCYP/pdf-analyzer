import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/pdf_analysis_result.dart';
import '../config/app_config.dart';

class PdfAnalysisService {
  // URL base del backend FastAPI desde la configuración
  static const String BASE_URL = AppConfig.backendBaseUrl;

  /// Analiza un archivo PDF usando el backend real de FastAPI
  ///
  /// [filePath] - Ruta completa al archivo PDF a analizar
  ///
  /// Retorna un [PdfAnalysisResult] con los datos del análisis
  ///
  /// Lanza una [Exception] en caso de error de red o del servidor
  static Future<PdfAnalysisResult> analyzePdf(String filePath) async {
    try {
      // Verificar que el archivo existe
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('El archivo no existe: $filePath');
      }

      // Crear la petición multipart
      final uri = Uri.parse('$BASE_URL${AppConfig.analyzePdfEndpoint}');
      final request = http.MultipartRequest('POST', uri);

      // Agregar el archivo PDF
      final fileName = filePath.split(Platform.pathSeparator).last;
      request.files.add(
        await http.MultipartFile.fromPath(
          'files', // Nombre del campo que espera el backend
          filePath,
          filename: fileName,
        ),
      );

      // Configurar headers
      request.headers.addAll({'Accept': 'application/json'});

      // Enviar la petición
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      // Verificar el código de respuesta
      if (response.statusCode == 200) {
        // Parsear la respuesta JSON
        final List<dynamic> jsonList = jsonDecode(response.body);

        if (jsonList.isEmpty) {
          throw Exception('El servidor no devolvió resultados para el archivo');
        }

        // Tomar el primer resultado (asumiendo que enviamos un solo archivo)
        final Map<String, dynamic> jsonData = jsonList.first;

        // Mapear los datos al modelo
        return PdfAnalysisResult(
          fileName: jsonData['fileName'] ?? fileName,
          celdasVacias: jsonData['celdasVacias'] ?? false,
          idioma: _mapIdioma(jsonData['idioma']),
          dibujos: jsonData['dibujos'] ?? false,
        );
      } else {
        // Error del servidor
        String errorMessage = 'Error del servidor (${response.statusCode})';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData['detail'] != null) {
            errorMessage = errorData['detail'];
          }
        } catch (e) {
          // Si no se puede parsear el error, usar el mensaje por defecto
          errorMessage += ': ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } on SocketException {
      throw Exception(
        'No se pudo conectar al servidor. Verifica que el backend esté ejecutándose en $BASE_URL',
      );
    } on FormatException {
      throw Exception('Error al parsear la respuesta del servidor');
    } on http.ClientException catch (e) {
      throw Exception('Error de red: $e');
    } catch (e) {
      // Re-lanzar la excepción si ya es una Exception, sino crear una nueva
      if (e is Exception) {
        rethrow;
      } else {
        throw Exception('Error inesperado: $e');
      }
    }
  }

  /// Analiza múltiples archivos PDF
  ///
  /// [filePaths] - Lista de rutas a los archivos PDF
  ///
  /// Retorna una lista de [PdfAnalysisResult] con los resultados
  ///
  /// Los archivos se procesan secuencialmente para evitar sobrecargar el servidor
  static Future<List<PdfAnalysisResult>> analyzeMultiplePdfs(
    List<String> filePaths,
  ) async {
    final List<PdfAnalysisResult> results = [];

    for (String filePath in filePaths) {
      try {
        final result = await analyzePdf(filePath);
        results.add(result);
      } catch (e) {
        // En caso de error con un archivo específico, crear un resultado de error
        final fileName = filePath.split(Platform.pathSeparator).last;
        results.add(
          PdfAnalysisResult(
            fileName: fileName,
            celdasVacias: false,
            idioma: 'Error',
            dibujos: false,
          ),
        );
        // El error se manejará en la interfaz
        rethrow;
      }
    }

    return results;
  }

  /// Envía múltiples archivos en una sola petición (para futuras implementaciones)
  ///
  /// [filePaths] - Lista de rutas a los archivos PDF
  ///
  /// Retorna una lista de [PdfAnalysisResult] con los resultados
  static Future<List<PdfAnalysisResult>> analyzeBatchPdfs(
    List<String> filePaths,
  ) async {
    try {
      // Crear la petición multipart
      final uri = Uri.parse('$BASE_URL${AppConfig.analyzePdfEndpoint}');
      final request = http.MultipartRequest('POST', uri);

      // Agregar todos los archivos PDF
      for (String filePath in filePaths) {
        final file = File(filePath);
        if (await file.exists()) {
          final fileName = filePath.split(Platform.pathSeparator).last;
          request.files.add(
            await http.MultipartFile.fromPath(
              'files', // Nombre del campo que espera el backend
              filePath,
              filename: fileName,
            ),
          );
        }
      }

      // Configurar headers
      request.headers.addAll({'Accept': 'application/json'});

      // Enviar la petición
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // Parsear la respuesta JSON
        final List<dynamic> jsonList = jsonDecode(response.body);

        // Mapear todos los resultados
        return jsonList.map<PdfAnalysisResult>((jsonData) {
          return PdfAnalysisResult(
            fileName: jsonData['fileName'] ?? 'archivo_desconocido.pdf',
            celdasVacias: jsonData['celdasVacias'] ?? false,
            idioma: _mapIdioma(jsonData['idioma']),
            dibujos: jsonData['dibujos'] ?? false,
          );
        }).toList();
      } else {
        throw Exception('Error del servidor: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error procesando múltiples archivos: $e');
    }
  }

  /// Verifica si el backend está disponible
  ///
  /// Retorna [true] si el backend responde correctamente, [false] en caso contrario
  static Future<bool> checkServerHealth() async {
    try {
      final response = await http
          .get(
            Uri.parse('$BASE_URL${AppConfig.healthEndpoint}'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Mapea el código de idioma del backend a texto legible
  ///
  /// [idiomaCode] - Código de idioma del backend ("de", "es", etc.)
  ///
  /// Retorna el nombre del idioma o "Otro" si no se reconoce
  static String _mapIdioma(dynamic idiomaCode) {
    if (idiomaCode == null) return 'Otro';

    final String code = idiomaCode.toString().toLowerCase();

    switch (code) {
      case 'de':
        return 'Alemán';
      case 'es':
        return 'Español';
      case 'en':
        return 'Inglés';
      case 'fr':
        return 'Francés';
      case 'it':
        return 'Italiano';
      default:
        return 'Otro';
    }
  }
}
