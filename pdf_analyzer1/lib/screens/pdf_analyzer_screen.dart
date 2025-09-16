import 'package:flutter/material.dart';
import 'dart:io';
import '../models/pdf_analysis_result.dart';
import '../services/pdf_analysis_service.dart';
import '../widgets/drag_drop_area.dart';
import '../widgets/results_table.dart';
import '../widgets/analysis_stats_card.dart';

class PdfAnalyzerScreen extends StatefulWidget {
  const PdfAnalyzerScreen({super.key});

  @override
  State<PdfAnalyzerScreen> createState() => _PdfAnalyzerScreenState();
}

class _PdfAnalyzerScreenState extends State<PdfAnalyzerScreen> {
  final List<PdfAnalysisResult> _results = [];
  bool _isServerConnected = false;
  bool _isCheckingConnection = true;

  @override
  void initState() {
    super.initState();
    _checkServerConnection();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Análisis de PDFs',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Indicador de estado del servidor
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: _buildServerStatusIcon(),
          ),
          if (_results.isNotEmpty)
            IconButton(
              onPressed: _clearResults,
              icon: const Icon(Icons.clear_all),
              tooltip: 'Limpiar resultados',
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Zona de drag & drop
            DragDropArea(onFilesDropped: _handleFilesDropped),

            // Estadísticas del análisis
            AnalysisStatsCard(results: _results),

            // Tabla de resultados
            ResultsTable(results: _results),
          ],
        ),
      ),
    );
  }

  Future<void> _handleFilesDropped(List<String> filePaths) async {
    // Agregar archivos con estado "analizando"
    final List<PdfAnalysisResult> newResults = [];
    for (String filePath in filePaths) {
      final fileName = _extractFileName(filePath);

      // Verificar si el archivo ya existe en la lista
      if (!_results.any((result) => result.fileName == fileName)) {
        newResults.add(
          PdfAnalysisResult(
            fileName: fileName,
            celdasVacias: false,
            idioma: '',
            dibujos: false,
            isAnalyzing: true,
          ),
        );
      }
    }

    if (newResults.isEmpty) {
      _showSnackBar('Todos los archivos ya están en la lista', Colors.orange);
      return;
    }

    setState(() {
      _results.addAll(newResults);
    });

    _showSnackBar('Analizando ${newResults.length} archivo(s)...', Colors.blue);

    // Analizar archivos uno por uno para mostrar progreso
    for (int i = 0; i < newResults.length; i++) {
      try {
        final result = await PdfAnalysisService.analyzePdf(
          filePaths[i], // Usar la ruta completa del archivo
        );

        setState(() {
          final index = _results.indexWhere(
            (r) => r.fileName == newResults[i].fileName && r.isAnalyzing,
          );
          if (index != -1) {
            _results[index] = result;
          }
        });
      } catch (e) {
        _showSnackBar(
          'Error analizando ${newResults[i].fileName}: $e',
          Colors.red,
        );

        // Remover el archivo que falló
        setState(() {
          _results.removeWhere(
            (r) => r.fileName == newResults[i].fileName && r.isAnalyzing,
          );
        });
      }
    }

    _showSnackBar('¡Análisis completado!', Colors.green);
  }

  String _extractFileName(String filePath) {
    return filePath.split(Platform.pathSeparator).last;
  }

  void _clearResults() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar'),
        content: const Text('¿Deseas eliminar todos los resultados?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _results.clear();
              });
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  /// Verifica la conexión con el servidor backend
  Future<void> _checkServerConnection() async {
    setState(() {
      _isCheckingConnection = true;
    });

    try {
      final isConnected = await PdfAnalysisService.checkServerHealth();
      if (mounted) {
        setState(() {
          _isServerConnected = isConnected;
          _isCheckingConnection = false;
        });

        if (!isConnected) {
          _showSnackBar(
            'No se pudo conectar al servidor backend. Verifica que esté ejecutándose en http://127.0.0.1:8000',
            Colors.orange,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isServerConnected = false;
          _isCheckingConnection = false;
        });
        _showSnackBar('Error verificando conexión: $e', Colors.red);
      }
    }
  }

  /// Construye el icono de estado del servidor en la AppBar
  Widget _buildServerStatusIcon() {
    if (_isCheckingConnection) {
      return const Center(
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      );
    }

    return IconButton(
      onPressed: _checkServerConnection,
      icon: Icon(
        _isServerConnected ? Icons.cloud_done : Icons.cloud_off,
        color: _isServerConnected ? Colors.green : Colors.red,
      ),
      tooltip: _isServerConnected
          ? 'Servidor conectado - Clic para verificar'
          : 'Servidor desconectado - Clic para reintentar',
    );
  }
}
