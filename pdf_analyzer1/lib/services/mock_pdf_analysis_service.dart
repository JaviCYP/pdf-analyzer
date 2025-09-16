import 'dart:math';
import '../models/pdf_analysis_result.dart';
import '../config/app_config.dart';

class MockPdfAnalysisService {
  static final Random _random = Random();

  /// Simula el análisis de un archivo PDF
  /// Devuelve un Future que se completa después del tiempo configurado con datos mock
  static Future<PdfAnalysisResult> analyzePdf(String fileName) async {
    // Simular el tiempo de procesamiento del backend
    await Future.delayed(AppConfig.simulationDelay);

    // Generar datos mock aleatorios
    final selectedLanguage =
        AppConfig.supportedLanguages[_random.nextInt(
          AppConfig.supportedLanguages.length,
        )];

    return PdfAnalysisResult(
      fileName: fileName,
      celdasVacias: _random.nextBool(),
      idioma: selectedLanguage,
      dibujos: _random.nextBool(),
    );
  }

  /// Analiza múltiples PDFs en paralelo
  static Future<List<PdfAnalysisResult>> analyzeMultiplePdfs(
    List<String> fileNames,
  ) async {
    final futures = fileNames.map((fileName) => analyzePdf(fileName)).toList();
    return await Future.wait(futures);
  }
}
