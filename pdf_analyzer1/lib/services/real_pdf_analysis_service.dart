import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pdf_analysis_result.dart';

// Este es un ejemplo de cómo integrar con un backend real
// Para usarlo, descomenta la dependencia http en pubspec.yaml

class RealPdfAnalysisService {
  static const String baseUrl = 'https://your-api-endpoint.com';

  /// Analiza un archivo PDF usando una API real
  ///
  /// Ejemplo de uso:
  /// ```dart
  /// try {
  ///   final result = await RealPdfAnalysisService.analyzePdf('/path/to/file.pdf');
  ///   print('Análisis completado: ${result.fileName}');
  /// } catch (e) {
  ///   print('Error: $e');
  /// }
  /// ```
  static Future<PdfAnalysisResult> analyzePdf(String filePath) async {
    try {
      // 1. Preparar el archivo para subir
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/analyze-pdf'),
      );

      // 2. Agregar el archivo PDF
      request.files.add(
        await http.MultipartFile.fromPath('pdf_file', filePath),
      );

      // 3. Agregar headers si es necesario (autenticación, etc.)
      request.headers.addAll({
        'Authorization': 'Bearer YOUR_API_TOKEN',
        'Content-Type': 'multipart/form-data',
      });

      // 4. Enviar la solicitud
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      // 5. Verificar el status code
      if (response.statusCode == 200) {
        // 6. Parsear la respuesta JSON
        final Map<String, dynamic> jsonData = jsonDecode(response.body);

        // 7. Crear el objeto resultado
        return PdfAnalysisResult(
          fileName: jsonData['fileName'] ?? filePath.split('/').last,
          celdasVacias: jsonData['celdasVacias'] ?? false,
          idioma: jsonData['idioma'] ?? 'unknown',
          dibujos: jsonData['dibujos'] ?? false,
        );
      } else {
        throw Exception(
          'Error del servidor: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      // Manejar errores de red, parsing, etc.
      throw Exception('Error analizando PDF: $e');
    }
  }

  /// Analiza múltiples PDFs secuencialmente
  static Future<List<PdfAnalysisResult>> analyzeMultiplePdfs(
    List<String> filePaths,
  ) async {
    final List<PdfAnalysisResult> results = [];

    for (String filePath in filePaths) {
      try {
        final result = await analyzePdf(filePath);
        results.add(result);
      } catch (e) {
        // En caso de error, agregar un resultado con error
        results.add(
          PdfAnalysisResult(
            fileName: filePath.split('/').last,
            celdasVacias: false,
            idioma: 'error',
            dibujos: false,
          ),
        );
      }
    }

    return results;
  }

  /// Verifica el estado del servidor
  static Future<bool> checkServerHealth() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/health'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}

// Instrucciones para integrar con backend real:
//
// 1. Agregar dependencia http en pubspec.yaml:
//    dependencies:
//      http: ^1.1.0
//
// 2. Reemplazar MockPdfAnalysisService con RealPdfAnalysisService
//    en pdf_analyzer_screen.dart
//
// 3. Configurar la URL del backend en la constante baseUrl
//
// 4. Ajustar los headers de autenticación si es necesario
//
// 5. Modificar el modelo PdfAnalysisResult si la respuesta
//    del backend tiene una estructura diferente
//
// Ejemplo de respuesta JSON esperada del backend:
// {
//   "fileName": "documento.pdf",
//   "celdasVacias": true,
//   "idioma": "de",
//   "dibujos": false
// }
