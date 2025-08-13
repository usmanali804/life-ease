// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart';
import 'dart:io';

import '../providers/history_provider.dart';
import '../models/history_item.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<HistoryProvider>().initialize();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        centerTitle: true,
      ),
      body: Consumer<HistoryProvider>(
        builder: (context, historyProvider, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSearchAndFilters(historyProvider),
                const SizedBox(height: 16),
                _buildHistoryList(historyProvider),
                if (historyProvider.totalItems > 0) ...[
                  const SizedBox(height: 16),
                  _buildStats(historyProvider),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildSearchAndFilters(HistoryProvider historyProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Search
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search history...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: historyProvider.setSearchTerm,
            ),
            
            const SizedBox(height: 16),
            
            // Filters
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<HistoryItemType?>(
                    value: historyProvider.filterType,
                    decoration: const InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All Types')),
                      DropdownMenuItem(value: HistoryItemType.ocr, child: Text('OCR Only')),
                      DropdownMenuItem(value: HistoryItemType.speech, child: Text('Speech Only')),
                    ],
                    onChanged: historyProvider.setFilterType,
                  ),
                ),
                
                const SizedBox(width: 12),
                
                Expanded(
                  child: DropdownButtonFormField<bool>(
                    value: historyProvider.sortNewest,
                    decoration: const InputDecoration(
                      labelText: 'Sort',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: true, child: Text('Newest First')),
                      DropdownMenuItem(value: false, child: Text('Oldest First')),
                    ],
                    onChanged: (value) => historyProvider.setSortOrder(value ?? true),
                  ),
                ),
              ],
            ),
            
            if (historyProvider.totalItems > 0) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showClearAllDialog(historyProvider),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'Clear All History',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildHistoryList(HistoryProvider historyProvider) {
    final items = historyProvider.historyItems;
    
    if (items.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(
                historyProvider.searchTerm.isNotEmpty || historyProvider.filterType != null
                    ? Icons.search_off
                    : Icons.history,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(
                historyProvider.searchTerm.isNotEmpty || historyProvider.filterType != null
                    ? 'No Results Found'
                    : 'No History Yet',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                historyProvider.searchTerm.isNotEmpty || historyProvider.filterType != null
                    ? 'Try adjusting your search or filter criteria'
                    : 'Your OCR scans and speech recordings will appear here',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
    
    return Column(
      children: items.map((item) => _buildHistoryItem(item, historyProvider)).toList(),
    );
  }
  
  Widget _buildHistoryItem(HistoryItem item, HistoryProvider historyProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item.type == HistoryItemType.ocr
                        ? Colors.blue.withOpacity(0.1)
                        : Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    item.type == HistoryItemType.ocr ? Icons.document_scanner : Icons.mic,
                    size: 16,
                    color: item.type == HistoryItemType.ocr ? Colors.blue : Colors.green,
                  ),
                ),
                
                const SizedBox(width: 12),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.type == HistoryItemType.ocr ? 'OCR Scan' : 'Speech Recording',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            item.formattedTimestamp,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          if (item.language != null) ...[
                            const SizedBox(width: 8),
                            Text(
                              '• ${item.language}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                
                IconButton(
                  onPressed: () => _showDeleteDialog(item, historyProvider),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
            
            // Filename
            if (item.filename != null) ...[
              const SizedBox(height: 8),
              Text(
                '📁 ${item.filename}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
            
            const SizedBox(height: 12),
            
            // Content Preview
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.content,
                style: const TextStyle(fontSize: 14),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _copyToClipboard(item.content),
                    icon: const Icon(Icons.copy, size: 16),
                    label: const Text('Copy'),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _downloadItem(item),
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('Download'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStats(HistoryProvider historyProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistics',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatItem(
                    title: 'Total Items',
                    value: historyProvider.totalItems.toString(),
                    color: const Color(0xFF3B82F6),
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    title: 'OCR Scans',
                    value: historyProvider.ocrItems.toString(),
                    color: Colors.blue,
                  ),
                ),
                Expanded(
                  child: _StatItem(
                    title: 'Recordings',
                    value: historyProvider.speechItems.toString(),
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  void _copyToClipboard(String content) {
    Clipboard.setData(ClipboardData(text: content));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Text copied to clipboard!')),
      );
    }
  }
  
  Future<void> _downloadItem(HistoryItem item) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/${item.type.name}-${item.id}.txt');
      await file.writeAsString(item.content);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File saved to ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save file')),
        );
      }
    }
  }
  
  void _showDeleteDialog(HistoryItem item, HistoryProvider historyProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              historyProvider.deleteHistoryItem(item.id);
              Navigator.of(context).pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  
  void _showClearAllDialog(HistoryProvider historyProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All History'),
        content: const Text('Are you sure you want to clear all history? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              historyProvider.clearAllHistory();
              Navigator.of(context).pop();
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  
  const _StatItem({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
