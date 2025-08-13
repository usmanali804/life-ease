import 'package:uuid/uuid.dart';

enum HistoryItemType { ocr, speech }

class HistoryItem {
  final String id;
  final HistoryItemType type;
  final String content;
  final DateTime timestamp;
  final String? language;
  final String? filename;
  
  HistoryItem({
    String? id,
    required this.type,
    required this.content,
    DateTime? timestamp,
    this.language,
    this.filename,
  }) : id = id ?? const Uuid().v4(),
       timestamp = timestamp ?? DateTime.now();
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'content': content,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'language': language,
      'filename': filename,
    };
  }
  
  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'],
      type: HistoryItemType.values.firstWhere(
        (e) => e.name == json['type'],
      ),
      content: json['content'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
      language: json['language'],
      filename: json['filename'],
    );
  }
  
  String get formattedTimestamp {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}