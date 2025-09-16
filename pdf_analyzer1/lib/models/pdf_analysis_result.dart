class PdfAnalysisResult {
  final String fileName;
  final bool celdasVacias;
  final String idioma;
  final bool dibujos;
  final bool isAnalyzing;

  const PdfAnalysisResult({
    required this.fileName,
    required this.celdasVacias,
    required this.idioma,
    required this.dibujos,
    this.isAnalyzing = false,
  });

  PdfAnalysisResult copyWith({
    String? fileName,
    bool? celdasVacias,
    String? idioma,
    bool? dibujos,
    bool? isAnalyzing,
  }) {
    return PdfAnalysisResult(
      fileName: fileName ?? this.fileName,
      celdasVacias: celdasVacias ?? this.celdasVacias,
      idioma: idioma ?? this.idioma,
      dibujos: dibujos ?? this.dibujos,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
    );
  }

  bool get esAleman =>
      idioma.toLowerCase() == 'alemán' || idioma.toLowerCase() == 'de';
}
