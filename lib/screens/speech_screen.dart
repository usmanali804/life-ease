import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import '../providers/speech_provider.dart';
import '../providers/history_provider.dart';
import '../models/history_item.dart';

class SpeechScreen extends StatefulWidget {
  const SpeechScreen({super.key});

  @override
  State<SpeechScreen> createState() => _SpeechScreenState();
}

class _SpeechScreenState extends State<SpeechScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SpeechProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Speech to Text'),
        centerTitle: true,
      ),
      body: Consumer<SpeechProvider>(
        builder: (context, speechProvider, _) {
          if (!speechProvider.isAvailable) {
            return _buildUnsupportedView();
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildLanguageSelection(speechProvider),
                const SizedBox(height: 16),
                _buildRecordingControls(speechProvider),
                const SizedBox(height: 16),
                _buildTranscriptView(speechProvider),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildUnsupportedView() {
    return const Center(
      child: Card(
        margin: EdgeInsets.all(32),
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.mic_off,
                size: 64,
                color: Colors.grey,
              ),
              SizedBox(height: 16),
              Text(
                'Speech Recognition Not Supported',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Your device doesn\'t support speech recognition or microphone permission was denied.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildLanguageSelection(SpeechProvider speechProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.language, color: Color(0xFF3B82F6)),
                SizedBox(width: 8),
                Text(
                  'Language',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: speechProvider.selectedLanguage,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: speechProvider.languages.map((lang) {
                return DropdownMenuItem(
                  value: lang['code'],
                  child: Text(lang['name']!),
                );
              }).toList(),
              onChanged: speechProvider.isListening 
                  ? null 
                  : (value) {
                      if (value != null) {
                        speechProvider.setSelectedLanguage(value);
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRecordingControls(SpeechProvider speechProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Microphone Button
            GestureDetector(
              onTap: speechProvider.isListening 
                  ? null 
                  : speechProvider.startListening,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: speechProvider.isListening 
                      ? Colors.red 
                      : const Color(0xFF3B82F6),
                  shape: BoxShape.circle,
                  boxShadow: speechProvider.isListening
                      ? [
                          BoxShadow(
                            // ignore: deprecated_member_use
                            color: Colors.red.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  speechProvider.isListening ? Icons.mic : Icons.mic_none,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              speechProvider.isListening
                  ? speechProvider.isPaused
                      ? 'Paused'
                      : 'Listening...'
                  : 'Ready to listen',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              speechProvider.isListening
                  ? 'Speak clearly into your microphone'
                  : 'Tap the microphone to start recording',
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 20),
            
            // Control Buttons
            if (!speechProvider.isListening)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: speechProvider.startListening,
                  icon: const Icon(Icons.mic),
                  label: const Text('Start Recording'),
                ),
              )
            else
              Row(
                children: [
                  if (!speechProvider.isPaused)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: speechProvider.pauseListening,
                        icon: const Icon(Icons.pause),
                        label: const Text('Pause'),
                      ),
                    )
                  else
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: speechProvider.resumeListening,
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Resume'),
                      ),
                    ),
                  
                  const SizedBox(width: 12),
                  
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: speechProvider.stopListening,
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTranscriptView(SpeechProvider speechProvider) {
    final hasText = speechProvider.transcript.isNotEmpty || 
                   speechProvider.interimTranscript.isNotEmpty;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Transcript',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (hasText)
                  TextButton(
                    onPressed: speechProvider.clearTranscript,
                    child: const Text(
                      'Clear',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 200),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                  children: [
                    TextSpan(text: speechProvider.transcript),
                    TextSpan(
                      text: speechProvider.interimTranscript,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            if (speechProvider.confidence > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Confidence: ${(speechProvider.confidence * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ),
            
            if (hasText) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copyToClipboard(speechProvider),
                      icon: const Icon(Icons.copy),
                      label: const Text('Copy'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _shareText(speechProvider),
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _downloadTranscript(speechProvider),
                      icon: const Icon(Icons.download),
                      label: const Text('Download'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _saveToHistory(speechProvider),
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  void _copyToClipboard(SpeechProvider speechProvider) {
    Clipboard.setData(ClipboardData(text: speechProvider.fullTranscript));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Text copied to clipboard!')),
    );
  }
  
  void _shareText(SpeechProvider speechProvider) {
    // ignore: deprecated_member_use
    Share.share(speechProvider.fullTranscript);
  }
  
  Future<void> _downloadTranscript(SpeechProvider speechProvider) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/speech-transcript.txt');
      await file.writeAsString(speechProvider.fullTranscript);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Transcript saved to ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save transcript')),
        );
      }
    }
  }
  
  void _saveToHistory(SpeechProvider speechProvider) {
    final historyItem = HistoryItem(
      type: HistoryItemType.speech,
      content: speechProvider.fullTranscript,
      language: speechProvider.languages
          .firstWhere((lang) => lang['code'] == speechProvider.selectedLanguage)['name'],
    );
    
    context.read<HistoryProvider>().addHistoryItem(historyItem);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to history!')),
    );
  }
}