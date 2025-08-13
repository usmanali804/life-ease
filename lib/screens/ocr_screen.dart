// ignore_for_file: prefer_const_constructors, unused_element

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

import '../providers/ocr_provider.dart';
import '../providers/history_provider.dart';
import '../models/history_item.dart';
import '../theme/app_colors.dart';
// Bottom navigation removed as it's not part of the current implementation

class OCRScreen extends StatefulWidget {
  const OCRScreen({super.key});

  @override
  State<OCRScreen> createState() => _OCRScreenState();
}

class _OCRScreenState extends State<OCRScreen> {
  bool _showCamera = false;
  bool _showPreview = false;
  File? _capturedImage;
  final TextEditingController _questionController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    if (_showCamera) {
      context.read<OCRProvider>().disposeCamera();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Recognition'),
        centerTitle: true,
      ),
      body: Consumer<OCRProvider>(
        builder: (context, ocrProvider, _) {
          if (ocrProvider.isProcessing) {
            return _buildProcessingView(ocrProvider);
          }

          if (_capturedImage != null && _showPreview) {
            return _buildImagePreview(ocrProvider);
          }

          if (ocrProvider.extractedText.isNotEmpty) {
            return _buildResultView(ocrProvider);
          }

          if (_showCamera) {
            return _buildLiveCameraView(ocrProvider);
          }

          return _buildInputChoiceView(ocrProvider);
        },
      ),
      // Bottom navigation removed as it's not part of the current implementation
    );
  }

  Widget _buildInputChoiceView(OCRProvider ocrProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Image Source',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.camera_alt),
              label: const Text('Use Camera'),
              onPressed: () async {
                await ocrProvider.initializeCamera();
                if (mounted) {
                  setState(() {
                    _showCamera = true;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.photo_library),
              label: const Text('Pick from Gallery'),
              onPressed: () => ocrProvider.pickImageFromGallery(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveCameraView(OCRProvider ocrProvider) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Expanded(
          child: ocrProvider.cameraController?.value.isInitialized == true
              ? CameraPreview(ocrProvider.cameraController!)
              : const Center(child: CircularProgressIndicator()),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.camera),
              label: const Text('Capture'),
              onPressed: () async {
                try {
                  await ocrProvider.capturePhoto();
                  if (mounted) {
                    setState(() {
                      _showPreview = true;
                    });
                  }
                } catch (e) {
                  _handleError(e);
                }
              },
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.close),
              label: const Text('Cancel'),
              onPressed: () {
                if (mounted) {
                  setState(() => _showCamera = false);
                  ocrProvider.disposeCamera();
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildImagePreview(OCRProvider ocrProvider) {
    return Column(
      children: [
        Expanded(
          child: Image.file(_capturedImage!, fit: BoxFit.contain),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Retake'),
                onPressed: () {
                  setState(() {
                    _showPreview = false;
                    _capturedImage = null;
                  });
                },
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.check),
                label: const Text('Continue'),
                onPressed: () {
                  setState(() {
                    _showPreview = false;
                    ocrProvider.processImage(_capturedImage!);
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleError(dynamic error) {
    String errorMessage = 'An error occurred';

    if (error is CameraException) {
      errorMessage = 'Camera error: ${error.description}';
    } else if (error is PlatformException) {
      errorMessage = 'Platform error: ${error.message}';
    } else {
      errorMessage = 'Error: $error';
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  Widget _buildProcessingView(OCRProvider ocrProvider) {
    return Center(
      child: Card(
        margin: const EdgeInsets.all(32),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 24),
              const Text(
                'Processing Image',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Extracting text using OCR...'),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: ocrProvider.progress,
              ),
              const SizedBox(height: 8),
              Text('${(ocrProvider.progress * 100).toInt()}%'),
              if (ocrProvider.errorMessage != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Error: ${ocrProvider.errorMessage}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultView(OCRProvider ocrProvider) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (ocrProvider.extractedData != null)
                  ..._buildStructuredDataView(ocrProvider),
                if (ocrProvider.extractedData == null)
                  ..._buildPlainTextView(ocrProvider),
                if (ocrProvider.aiResponse.isNotEmpty)
                  ..._buildAIResponseView(ocrProvider),
              ],
            ),
          ),
        ),
        ..._buildActionButtons(ocrProvider),
      ],
    );
  }

  List<Widget> _buildStructuredDataView(OCRProvider ocrProvider) {
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Extracted Data',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildDataTable(ocrProvider.extractedData!),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildPlainTextView(OCRProvider ocrProvider) {
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Extracted Text',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      // Toggle the editing state
                      ocrProvider.updateEditableText(ocrProvider.extractedText);
                    },
                    icon: Icon(
                      ocrProvider.isEditing ? Icons.check : Icons.edit,
                      color: ocrProvider.isEditing
                          ? const Color(0xFF3B82F6)
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (ocrProvider.isEditing)
                TextField(
                  controller:
                      TextEditingController(text: ocrProvider.editableText),
                  onChanged: ocrProvider.updateEditableText,
                  maxLines: 10,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Edit extracted text...',
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 150),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      ocrProvider.extractedText.isEmpty
                          ? 'No text extracted'
                          : ocrProvider.extractedText,
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildAIResponseView(OCRProvider ocrProvider) {
    return [
      Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'AI Analysis',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: ocrProvider.clearAIResponse,
                    tooltip: 'Close analysis',
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                ocrProvider.aiResponse,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _showAIPromptDialog(context, ocrProvider),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Custom Prompt'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      Clipboard.setData(
                          ClipboardData(text: ocrProvider.aiResponse));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('AI analysis copied to clipboard')),
                      );
                    },
                    tooltip: 'Copy to clipboard',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildActionButtons(OCRProvider ocrProvider) {
    return [
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _copyToClipboard(ocrProvider),
                icon: const Icon(Icons.copy),
                label: const Text('Copy'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _shareText(ocrProvider),
                icon: const Icon(Icons.share),
                label: const Text('Share'),
              ),
            ),
          ],
        ),
      ),

      const SizedBox(height: 12),

      SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ElevatedButton(
            onPressed: () {
              ocrProvider.resetOCR();
              setState(() {
                _showCamera = true;
                _capturedImage = null;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child: const Text('New Scan'),
          ),
        ),
      ),

      // AI Question Input
      Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _questionController,
              decoration: InputDecoration(
                hintText: 'Ask AI something about this text...',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () async {
                    if (_questionController.text.trim().isNotEmpty) {
                      await ocrProvider.analyzeWithAI(
                        customPrompt: _questionController.text,
                      );
                      _questionController.clear();
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                ocrProvider.resetOCR();
                setState(() {
                  _showCamera = true;
                  _capturedImage = null;
                  _showPreview = false;
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retake Image'),
            ),
          ],
        ),
      ),
    ];
  }

  void _copyToClipboard(OCRProvider ocrProvider) {
    final text = ocrProvider.isEditing
        ? ocrProvider.editableText
        : ocrProvider.extractedText;

    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Text copied to clipboard!')),
    );
  }

  void _shareText(OCRProvider ocrProvider) {
    final text = ocrProvider.isEditing
        ? ocrProvider.editableText
        : ocrProvider.extractedText;

    // ignore: deprecated_member_use
    Share.share(text);
  }

  Future<void> _downloadAsPDF(OCRProvider ocrProvider) async {
    try {
      final pdf = pw.Document();
      final text = ocrProvider.isEditing
          ? ocrProvider.editableText
          : ocrProvider.extractedText;

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Text(text);
          },
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/extracted-text.pdf');
      await file.writeAsBytes(await pdf.save());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF saved to ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save PDF')),
        );
      }
    }
  }

  // Format field names to be more readable
  String _formatFieldName(String name) {
    return name
        .replaceAllMapped(
          RegExp(r'^([a-z])|([A-Z][a-z]+)'),
          (match) =>
              '${match[0]?[0].toUpperCase()}${match[0]?.substring(1).toLowerCase()}',
        )
        .replaceAll('_', ' ');
  }

  // Format simple values for display
  String _formatValue(dynamic value) {
    if (value == null) return 'N/A';
    if (value is DateTime) return DateFormat('MMM d, y HH:mm').format(value);
    if (value is double) return '\$${value.toStringAsFixed(2)}';
    if (value is String && value.isEmpty) return 'N/A';
    return value.toString();
  }

  // Format complex values (maps or lists) for display
  String _formatComplexValue(dynamic value) {
    if (value is Map) {
      return value.entries
          .map((e) => '${_formatFieldName(e.key)}: ${_formatValue(e.value)}')
          .join('\n');
    } else if (value is List) {
      return value.map((e) => '• ${_formatValue(e)}').join('\n');
    }
    return _formatValue(value);
  }

  // Build a data table for structured data
  Widget _buildDataTable(Map<String, dynamic> data) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 24,
        dataRowMinHeight: 44,
        dataRowMaxHeight: 120,
        columns: const [
          DataColumn(
              label:
                  Text('Field', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(
              label:
                  Text('Value', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
        rows: data.entries.map<DataRow>((entry) {
          return DataRow(
            cells: [
              DataCell(SizedBox(
                width: 150,
                child: Text(
                  _formatFieldName(entry.key),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              )),
              DataCell(Container(
                constraints: const BoxConstraints(maxWidth: 300),
                child: SingleChildScrollView(
                  child: entry.value is Map || entry.value is List
                      ? Text(_formatComplexValue(entry.value))
                      : Text(_formatValue(entry.value)),
                ),
              )),
            ],
          );
        }).toList(),
      ),
    );
  }

  void _showAIPromptDialog(BuildContext context, OCRProvider ocrProvider) {
    final promptController = TextEditingController(
      text:
          'Please analyze and summarize the following text in a clear and concise way:',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Custom AI Prompt'),
        content: TextField(
          controller: promptController,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Enter your custom prompt for the AI',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final prompt = promptController.text.trim();
              if (prompt.isNotEmpty) {
                ocrProvider.analyzeWithAI(customPrompt: prompt);
                Navigator.pop(context);
              }
            },
            child: const Text('Analyze'),
          ),
        ],
      ),
    );
  }

  // Clear the current scan and prepare for a new one
  // This method is kept for potential future use
  // ignore: duplicate_ignore
  // ignore: unused_element
  void _resetScan(OCRProvider ocrProvider) {
    ocrProvider.resetOCR();
    setState(() {
      _showCamera = false;
      _showPreview = false;
      _capturedImage = null;
      _questionController.clear();
    });
  }

  // Save the current scan to history
  Future<void> _saveToHistory(OCRProvider ocrProvider) async {
    final text = ocrProvider.isEditing
        ? ocrProvider.editableText
        : ocrProvider.extractedText;

    if (text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No text to save')),
        );
      }
      return;
    }

    try {
      final historyProvider = context.read<HistoryProvider>();

      final historyItem = HistoryItem(
        type: HistoryItemType.ocr,
        content: text,
        filename: 'ocr-scan-${DateTime.now().millisecondsSinceEpoch}.txt',
      );

      await historyProvider.addHistoryItem(historyItem);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to history')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving to history: $e')),
        );
      }
    }
  }
}
