import 'package:flutter/material.dart';
import '../models/pdf_analysis_result.dart';

class AnalysisStatsCard extends StatelessWidget {
  final List<PdfAnalysisResult> results;

  const AnalysisStatsCard({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return const SizedBox.shrink();
    }

    final completedResults = results.where((r) => !r.isAnalyzing).toList();
    final analyzingCount = results.where((r) => r.isAnalyzing).length;

    // Estadísticas de los archivos completados
    final withEmptyCells = completedResults.where((r) => r.celdasVacias).length;
    final germanFiles = completedResults.where((r) => r.esAleman).length;
    final withDrawings = completedResults.where((r) => r.dibujos).length;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics_outlined,
                  color: Colors.blue.shade700,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Estadísticas del Análisis',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progreso general
            if (analyzingCount > 0) ...[
              LinearProgressIndicator(
                value: completedResults.length / results.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
              ),
              const SizedBox(height: 8),
              Text(
                'Progreso: ${completedResults.length}/${results.length} archivos analizados',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
            ],

            // Estadísticas detalladas
            if (completedResults.isNotEmpty) ...[
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildStatChip(
                    'Con celdas vacías',
                    withEmptyCells,
                    completedResults.length,
                    Icons.grid_off,
                    Colors.orange,
                  ),
                  _buildStatChip(
                    'En alemán',
                    germanFiles,
                    completedResults.length,
                    Icons.language,
                    Colors.green,
                  ),
                  _buildStatChip(
                    'Con dibujos',
                    withDrawings,
                    completedResults.length,
                    Icons.draw,
                    Colors.purple,
                  ),
                ],
              ),
            ] else if (analyzingCount > 0) ...[
              Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(
                      'Analizando $analyzingCount archivo(s)...',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(
    String label,
    int count,
    int total,
    IconData icon,
    Color color,
  ) {
    final percentage = total > 0 ? (count / total * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            '$count/$total',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            '$percentage%',
            style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
