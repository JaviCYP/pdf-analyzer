import 'package:flutter/material.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';

class DragDropArea extends StatefulWidget {
  final Function(List<String>) onFilesDropped;

  const DragDropArea({super.key, required this.onFilesDropped});

  @override
  State<DragDropArea> createState() => _DragDropAreaState();
}

class _DragDropAreaState extends State<DragDropArea> {
  bool _isDragOver = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: _isDragOver ? Colors.blue : Colors.grey.shade300,
          width: 2,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(12),
        color: _isDragOver ? Colors.blue.shade50 : Colors.grey.shade50,
      ),
      child: DropTarget(
        onDragDone: (detail) {
          final pdfFiles = detail.files
              .where((file) => file.path.toLowerCase().endsWith('.pdf'))
              .map((file) => file.path)
              .toList();

          if (pdfFiles.isNotEmpty) {
            widget.onFilesDropped(pdfFiles);
          } else {
            _showErrorSnackBar('Solo se permiten archivos PDF');
          }
        },
        onDragEntered: (detail) {
          setState(() {
            _isDragOver = true;
          });
        },
        onDragExited: (detail) {
          setState(() {
            _isDragOver = false;
          });
        },
        child: Container(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_upload_outlined,
                size: 48,
                color: _isDragOver ? Colors.blue : Colors.grey.shade600,
              ),
              const SizedBox(height: 16),
              Text(
                'Arrastra y suelta archivos PDF aquí',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: _isDragOver ? Colors.blue : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'o',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _selectFiles,
                icon: const Icon(Icons.folder_open),
                label: const Text('Seleccionar archivos'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final filePaths = result.files
            .where((file) => file.path != null)
            .map((file) => file.path!)
            .toList();

        if (filePaths.isNotEmpty) {
          widget.onFilesDropped(filePaths);
        }
      }
    } catch (e) {
      _showErrorSnackBar('Error al seleccionar archivos: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }
}
